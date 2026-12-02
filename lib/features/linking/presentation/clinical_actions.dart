import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../auth/domain/auth_repository.dart';
import '../../livestock/domain/livestock_repository.dart';
import '../../livestock/presentation/animal_screens.dart';
import '../../livestock/presentation/livestock_visuals.dart';
import '../domain/linking_repository.dart';
import 'civil_date_picker.dart';

String careFailureText(AppLocalizations l, AuthFailure error) =>
    switch (error) {
      AuthFailure(status: 403) => l.lk_denied,
      AuthFailure(status: 404) => l.lk_not_found,
      AuthFailure(status: 409) => l.lk_conflict,
      AuthFailure(problem: AuthProblem.relogin) => l.lk_session,
      AuthFailure(problem: AuthProblem.unauthorized) => l.lk_session,
      AuthFailure(problem: AuthProblem.network) => l.care_save_network,
      _ => l.lk_error,
    };

class CareTargetScreen extends StatefulWidget {
  const CareTargetScreen({
    super.key,
    required this.repository,
    required this.onBack,
    required this.onSelect,
  });

  final LinkingRepository repository;
  final VoidCallback onBack;
  final Future<void> Function(String farmerId, String animalId) onSelect;

  @override
  State<CareTargetScreen> createState() => _CareTargetScreenState();
}

class _CareTargetScreenState extends State<CareTargetScreen> {
  late Future<List<LinkedFarmer>> _farmers = widget.repository.farmers();
  Future<Inventory>? _animals;
  String? _owner;
  bool _navigating = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AnimalPage(
      title: l.lk_record_care,
      subtitle: l.care_target_required,
      onBack: widget.onBack,
      children: [
        FutureBuilder<List<LinkedFarmer>>(
          future: _farmers,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return LsLoading(l.lk_loading);
            }
            if (snapshot.hasError) {
              return _readError(
                l,
                snapshot.error,
                () => setState(() => _farmers = widget.repository.farmers()),
              );
            }
            final farmers = snapshot.requireData;
            if (farmers.isEmpty) return LsNotice(l.care_no_farmers);
            return DropdownButtonFormField<String>(
              initialValue: _owner,
              decoration: InputDecoration(labelText: l.care_farmer),
              isExpanded: true,
              items: [
                for (final farmer in farmers)
                  DropdownMenuItem(
                    value: farmer.id,
                    child: Text(farmer.name, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (id) {
                setState(() {
                  _owner = id;
                  _animals = id == null ? null : widget.repository.animals(id);
                });
              },
            );
          },
        ),
        if (_animals != null)
          FutureBuilder<Inventory>(
            key: ValueKey(_owner),
            future: _animals,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return LsLoading(l.lk_loading);
              }
              if (snapshot.hasError) {
                return _readError(
                  l,
                  snapshot.error,
                  () => setState(
                    () => _animals = widget.repository.animals(_owner!),
                  ),
                );
              }
              final animals = snapshot.requireData.content;
              if (animals.isEmpty) return LsNotice(l.lk_no_animals);
              return Column(
                children: [
                  for (final animal in animals)
                    ListTile(
                      title: Text(animal.name ?? animal.code),
                      subtitle: Text(animal.code),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () async {
                        if (_navigating) return;
                        setState(() => _navigating = true);
                        try {
                          await widget.onSelect(_owner!, animal.id);
                        } finally {
                          if (mounted) setState(() => _navigating = false);
                        }
                      },
                    ),
                ],
              );
            },
          ),
      ],
    );
  }

  Widget _readError(AppLocalizations l, Object? error, VoidCallback retry) =>
      Column(
        children: [
          LsNotice(
            error is AuthFailure ? careFailureText(l, error) : l.lk_error,
            error: true,
          ),
          LsAction(l.lk_reload, onPressed: retry),
        ],
      );
}

enum ClinicalAction { treatment, vaccination, instructions, followUp }

class ClinicalActionEntry {
  const ClinicalActionEntry(
    this.name,
    this.content,
    this.date,
    this.scheduledAt,
  );

  final String name;
  final String content;
  final String date;
  final int? scheduledAt;
}

class ClinicalActionDialog extends StatefulWidget {
  const ClinicalActionDialog({
    super.key,
    required this.action,
    required this.care,
    required this.title,
  });

  final ClinicalAction action;
  final BasicCare care;
  final String title;

  @override
  State<ClinicalActionDialog> createState() => _ClinicalActionDialogState();
}

class _ClinicalActionDialogState extends State<ClinicalActionDialog> {
  final _name = TextEditingController();
  late final _content = TextEditingController(
    text: widget.action == ClinicalAction.instructions
        ? widget.care.instructions?.content
        : null,
  );
  late String _date = widget.action == ClinicalAction.followUp
      ? ''
      : widget.care.date;
  String _time = '';

  @override
  void dispose() {
    _name.dispose();
    _content.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final action = widget.action;
    final named =
        action == ClinicalAction.treatment ||
        action == ClinicalAction.vaccination;
    final contentLabel = switch (action) {
      ClinicalAction.treatment => l.cl_treatment_detail,
      ClinicalAction.vaccination => l.cl_vaccine_notes,
      ClinicalAction.instructions => l.care_instructions,
      ClinicalAction.followUp => l.vis_reason,
    };
    final name = _name.text.trim();
    final content = _content.text.trim();
    final scheduledAt = visitLocalMillis(_date, _time);
    final valid = switch (action) {
      ClinicalAction.treatment => treatmentValid(
        CareTreatment(name: name, description: content, date: _date),
        clinicalDateLimit(),
      ),
      ClinicalAction.vaccination => vaccinationValid(
        CareVaccination(
          name: name,
          observations: content.isEmpty ? null : content,
          date: _date,
        ),
        clinicalDateLimit(),
      ),
      ClinicalAction.instructions => careItemValid(content),
      ClinicalAction.followUp =>
        scheduledAt != null &&
            scheduledAt > DateTime.now().millisecondsSinceEpoch &&
            content.isNotEmpty &&
            content.length <= 255,
    };
    return AlertDialog(
      scrollable: true,
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (named)
            TextField(
              controller: _name,
              maxLength: ClinicalTextLimits.short,
              decoration: InputDecoration(
                labelText: action == ClinicalAction.treatment
                    ? l.cl_treatment_name
                    : l.cl_vaccine_name,
              ),
              onChanged: (_) => setState(() {}),
            ),
          TextField(
            controller: _content,
            decoration: InputDecoration(labelText: contentLabel),
            maxLines: 3,
            maxLength: switch (action) {
              ClinicalAction.followUp => 255,
              ClinicalAction.treatment =>
                ClinicalTextLimits.treatmentDescription,
              ClinicalAction.vaccination => ClinicalTextLimits.vaccinationNotes,
              ClinicalAction.instructions => ClinicalTextLimits.careContent,
            },
            onChanged: (_) => setState(() {}),
          ),
          if (action != ClinicalAction.instructions)
            TextButton(
              onPressed: () async {
                final day = await showCivilDatePicker(
                  context,
                  selection: _date,
                  maxDate: action == ClinicalAction.followUp
                      ? null
                      : clinicalDateLimit(),
                );
                if (mounted && day != null) setState(() => _date = day);
              },
              child: Text(
                _date.isEmpty ? l.vis_date : '${l.vis_date} · $_date',
              ),
            ),
          if (action == ClinicalAction.followUp)
            TextButton(
              onPressed: () async {
                final time = await showCivilTimePicker(context, _time);
                if (mounted && time != null) setState(() => _time = time);
              },
              child: Text(
                _time.isEmpty ? l.vis_time : '${l.vis_time} · $_time',
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: Navigator.of(context).pop,
          child: Text(l.lk_cancel),
        ),
        FilledButton(
          onPressed: valid
              ? () => Navigator.of(context)
                    .pop(ClinicalActionEntry(name, content, _date, scheduledAt))
              : null,
          child: Text(l.cl_save),
        ),
      ],
    );
  }
}
