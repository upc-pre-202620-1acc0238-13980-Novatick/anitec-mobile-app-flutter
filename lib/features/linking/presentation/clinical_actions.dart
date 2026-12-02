import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../../../ui/components/svg_icon.dart';
import '../../../ui/theme/colors.dart';
import '../../../ui/theme/typography.dart';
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
            return AnimalSelect(
              label: l.care_farmer,
              value: farmers.where((item) => item.id == _owner).firstOrNull?.name ?? l.vis_select,
              choices: [for (final farmer in farmers) (farmer.id, farmer.name)],
              enabled: !_navigating,
              tag: 'care_farmer_select',
              valueColor: _owner == null ? neutralSlate : LivestockVisuals.ink,
              onSelect: (id) {
                setState(() {
                  _owner = id;
                  _animals = widget.repository.animals(id);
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
    required this.title,
    this.initialDate = '',
    this.initialContent = '',
    this.draft = false,
  });

  final ClinicalAction action;
  final String title;
  final String initialDate;
  final String initialContent;
  final bool draft;

  @override
  State<ClinicalActionDialog> createState() => _ClinicalActionDialogState();
}

class _ClinicalActionDialogState extends State<ClinicalActionDialog> {
  final _name = TextEditingController();
  late final _content = TextEditingController(text: widget.initialContent);
  late String _date = widget.action == ClinicalAction.followUp
      ? ''
      : widget.initialDate;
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
      ClinicalAction.instructions => widget.draft ? l.cl_care_content : l.care_instructions,
      ClinicalAction.followUp => l.vis_reason,
    };
    final name = _name.text.trim();
    final content = _content.text.trim();
    final scheduledAt = visitLocalMillis(_date, _time);
    final selectedDate = DateTime.tryParse(_date);
    final maxDate = clinicalDateLimit();
    final dateFormat = DateFormat.yMMMd(l.localeName);
    final valid = switch (action) {
      ClinicalAction.treatment => treatmentValid(
        CareTreatment(name: name, description: content, date: _date),
        maxDate,
      ),
      ClinicalAction.vaccination => vaccinationValid(
        CareVaccination(
          name: name,
          observations: content.isEmpty ? null : content,
          date: _date,
        ),
        maxDate,
      ),
      ClinicalAction.instructions => careItemValid(content),
      ClinicalAction.followUp =>
        scheduledAt != null &&
            scheduledAt > DateTime.now().millisecondsSinceEpoch &&
            content.isNotEmpty &&
            content.length <= 255,
    };
    final dateLabel = switch (action) {
      ClinicalAction.treatment => l.cl_treatment_date,
      ClinicalAction.vaccination => l.cl_vaccine_date,
      _ => l.vis_date,
    };
    final contentHint = switch (action) {
      ClinicalAction.treatment => l.cl_treatment_detail_hint,
      ClinicalAction.vaccination => l.cl_vaccine_notes_hint,
      ClinicalAction.instructions => l.cl_care_hint,
      ClinicalAction.followUp => l.vis_reason_hint,
    };
    return Dialog(
      insetPadding: const EdgeInsets.all(22),
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 332, maxHeight: 620),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: poppinsStyle(
                  fontSize: 20,
                  height: 25,
                  fontWeight: FontWeight.w700,
                  color: primaryGreen,
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 10,
                    children: [
                      if (named)
                        ClinicalInput(
                          fieldKey: ValueKey(action == ClinicalAction.treatment ? 'cl_treatment_name' : 'cl_vaccine_name'),
                          controller: _name,
                          enabled: true,
                          maxLength: ClinicalTextLimits.short,
                          label: action == ClinicalAction.treatment
                              ? l.cl_treatment_name
                              : l.cl_vaccine_name,
                          hint: action == ClinicalAction.treatment
                              ? l.cl_treatment_hint
                              : l.cl_vaccine_hint,
                          onChanged: (_) => setState(() {}),
                        ),
                      if (action != ClinicalAction.instructions)
                        ClinicalPicker(
                          tag: 'clinical_action_date',
                          label: dateLabel,
                          value: selectedDate == null
                              ? l.vis_date_hint
                              : dateFormat.format(selectedDate),
                          hasValue: selectedDate != null,
                          icon: 'link_calendar_official',
                          onTap: () async {
                            final day = await showCivilDatePicker(
                              context,
                              selection: _date,
                              maxDate: action == ClinicalAction.followUp
                                  ? null
                                  : maxDate,
                            );
                            if (mounted && day != null) {
                              setState(() => _date = day);
                            }
                          },
                        ),
                      if (named)
                        LsText(
                          l.care_date_help(dateFormat.format(DateTime.parse(maxDate))),
                          size: 11,
                          color: LivestockVisuals.secondary,
                        ),
                      if (action == ClinicalAction.followUp)
                        ClinicalPicker(
                          tag: 'clinical_action_time',
                          label: l.vis_time,
                          value: _time.isEmpty ? '--:--' : _time,
                          hasValue: _time.isNotEmpty,
                          icon: 'visit_clock_official',
                          onTap: () async {
                            final time = await showCivilTimePicker(
                              context,
                              _time,
                            );
                            if (mounted && time != null) {
                              setState(() => _time = time);
                            }
                          },
                        ),
                      ClinicalInput(
                        fieldKey: ValueKey(switch (action) {
                          ClinicalAction.treatment => 'cl_treatment_detail',
                          ClinicalAction.vaccination => 'cl_vaccine_notes',
                          ClinicalAction.instructions => 'cl_care_content',
                          ClinicalAction.followUp => 'clinical_action_reason',
                        }),
                        controller: _content,
                        enabled: true,
                        label: contentLabel,
                        hint: contentHint,
                        multiline: true,
                        helper: action == ClinicalAction.followUp ? null : l.cl_text_interface_limit,
                        maxLength: switch (action) {
                          ClinicalAction.followUp => 255,
                          ClinicalAction.treatment =>
                            ClinicalTextLimits.treatmentDescription,
                          ClinicalAction.vaccination =>
                            ClinicalTextLimits.vaccinationNotes,
                          ClinicalAction.instructions =>
                            ClinicalTextLimits.careContent,
                        },
                        onChanged: (_) => setState(() {}),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                spacing: 9,
                children: [
                  Expanded(
                    child: LsAction(
                      l.lk_cancel,
                      onPressed: Navigator.of(context).pop,
                    ),
                  ),
                  Expanded(
                    child: LsAction(
                      widget.draft ? l.cl_add : l.cl_save,
                      actionKey: const ValueKey('cl_apply'),
                      primary: true,
                      enabled: valid,
                      onPressed: () => Navigator.of(context).pop(
                        ClinicalActionEntry(name, content, _date, scheduledAt),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ClinicalInput extends StatelessWidget {
  const ClinicalInput({
    super.key,
    required this.controller,
    required this.enabled,
    required this.label,
    required this.hint,
    required this.maxLength,
    required this.onChanged,
    this.multiline = false,
    this.fieldKey,
    this.helper,
  });

  final TextEditingController controller;
  final bool enabled;
  final String label;
  final String hint;
  final int maxLength;
  final ValueChanged<String> onChanged;
  final bool multiline;
  final Key? fieldKey;
  final String? helper;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 4,
    children: [
      ExcludeSemantics(child: LsText(label, size: 12)),
      Semantics(
        label: label,
        child: TextField(
          key: fieldKey,
          controller: controller,
          enabled: enabled,
          minLines: multiline ? 3 : 1,
          maxLines: multiline ? 5 : 1,
          maxLength: maxLength,
          onChanged: onChanged,
          style: poppinsStyle(
            fontSize: 12,
            height: 19,
            color: LivestockVisuals.ink,
          ),
          decoration: livestockInputDecoration(
            hint: hint,
            minHeight: multiline ? 86 : 56,
            radius: 13,
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 13,
            ),
          ).copyWith(counterText: ''),
        ),
      ),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Expanded(child: helper == null
              ? const SizedBox.shrink()
              : LsText(helper!, size: 10, color: LivestockVisuals.secondary)),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) => LsText(
              '${value.text.characters.length}/$maxLength',
              size: 10,
              color: LivestockVisuals.secondary,
            ),
          ),
        ],
      ),
    ],
  );
}

class ClinicalPicker extends StatelessWidget {
  const ClinicalPicker({
    super.key,
    required this.tag,
    required this.label,
    required this.value,
    required this.icon,
    required this.hasValue,
    required this.onTap,
  });

  final String tag;
  final String label;
  final String value;
  final String icon;
  final bool hasValue;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 6,
    children: [
      LsText(label, size: 12),
      Semantics(
        label: label,
        child: TextButton(
          key: ValueKey(tag),
          onPressed: onTap,
          style: TextButton.styleFrom(
            backgroundColor: LivestockVisuals.pale,
            minimumSize: const Size(0, 48),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: LsText(
                  value,
                  size: 12,
                  color: hasValue ? LivestockVisuals.ink : neutralSlate,
                ),
              ),
              SvgIcon(
                icon,
                size: icon == 'visit_clock_official' ? 16 : 20,
                color: neutralSlate,
              ),
            ],
          ),
        ),
      ),
    ],
  );
}
