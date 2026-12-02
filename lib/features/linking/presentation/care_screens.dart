import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../l10n/app_localizations.dart';
import '../../../app_container.dart';
import '../../../ui/components/svg_icon.dart';
import '../../../ui/theme/colors.dart';
import '../../../ui/theme/typography.dart';
import '../../auth/domain/auth_repository.dart';
import '../../livestock/domain/livestock_repository.dart';
import '../../livestock/presentation/animal_screens.dart';
import '../../livestock/presentation/livestock_visuals.dart';
import '../domain/linking_repository.dart';
import 'care_view_models.dart';
import 'civil_date_picker.dart';
import 'clinical_actions.dart';
import 'linking_view_model.dart';

String careFailureText(AppLocalizations l, AuthFailure error) => switch (error) {
      AuthFailure(status: 403) => l.lk_denied,
      AuthFailure(status: 404) => l.lk_not_found,
      AuthFailure(status: 409) => l.lk_conflict,
      AuthFailure(problem: AuthProblem.relogin) => l.lk_session,
      AuthFailure(problem: AuthProblem.unauthorized) => l.lk_session,
      AuthFailure(problem: AuthProblem.network) => l.care_save_network,
      _ => l.lk_error,
    };

class CareHistoryScreen extends StatefulWidget {
  const CareHistoryScreen({
    super.key,
    required this.farmerId,
    required this.animalId,
    required this.onBack,
    required this.onCare,
    this.onCreate,
  });

  final String farmerId;
  final String animalId;
  final VoidCallback onBack;
  final ValueChanged<String> onCare;
  final VoidCallback? onCreate;

  @override
  State<CareHistoryScreen> createState() => _CareHistoryScreenState();
}

class _CareHistoryScreenState extends State<CareHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<BasicCareViewModel>().loadHistory(widget.animalId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<BasicCareViewModel>();
    final history = vm.state.history;
    return AnimalPage(
      title: l.care_history,
      onBack: widget.onBack,
      subtitle: l.care_latest,
      children: [
        if (history.loading) LsLoading(l.lk_loading),
        if (history.error != null) LsNotice(careFailureText(l, history.error!), error: true),
        if (history.value case final items?) ...[
          if (items.isEmpty) LsNotice(l.care_empty),
          for (final item in items)
            GestureDetector(
              key: ValueKey('care_${item.id}'),
              onTap: () => widget.onCare(item.id),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: LivestockVisuals.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: LivestockVisuals.mint,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      alignment: Alignment.center,
                      child: const SvgIcon('ls_document_official', size: 22, color: primaryGreen),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LsText(item.title, size: 12, bold: true),
                          LsText(l.care_byline(item.date, item.vetName), size: 10, color: neutralSlate),
                        ],
                      ),
                    ),
                    const SvgIcon('link_chevron_official', size: 15),
                  ],
                ),
              ),
            ),
        ],
        if (widget.onCreate != null && vm.canWrite) ...[
          const SizedBox(height: 6),
          LsAction(
            l.lk_record_care,
            expand: true,
            primary: true,
            icon: 'link_attention_official',
            onPressed: widget.onCreate,
          ),
        ],
      ],
    );
  }
}

class CareDetailScreen extends StatefulWidget {
  const CareDetailScreen({
    super.key,
    required this.farmerId,
    required this.careId,
    required this.animalId,
    required this.onBack,
    this.onEdit,
    this.onHistory,
  });

  final String farmerId;
  final String careId;
  final String animalId;
  final VoidCallback onBack;
  final ValueChanged<BasicCare>? onEdit;
  final VoidCallback? onHistory;

  @override
  State<CareDetailScreen> createState() => _CareDetailScreenState();
}

class _CareDetailScreenState extends State<CareDetailScreen> {
  bool _working = false;
  bool _uncertain = false;
  AuthFailure? _failure;

  Future<void> _clinicalAction(BasicCare care, ClinicalAction action, String title) async {
    if (_working || _uncertain) return;
    setState(() { _working = true; _failure = null; });
    try {
      final entry = await showDialog<ClinicalActionEntry>(
        context: context,
        builder: (_) => ClinicalActionDialog(action: action, care: care, title: title),
      );
      if (!mounted || entry == null) return;
      final repository = context.read<AppContainer>().linking;
      final vm = context.read<BasicCareViewModel>();
      switch (action) {
        case ClinicalAction.treatment:
          await repository.addTreatment(care, CareTreatment(name: entry.name, description: entry.content, date: entry.date));
        case ClinicalAction.vaccination:
          await repository.addVaccination(care, CareVaccination(name: entry.name, date: entry.date,
            observations: entry.content.isEmpty ? null : entry.content));
        case ClinicalAction.instructions:
          await repository.saveInstructions(care, entry.content);
        case ClinicalAction.followUp:
          await repository.scheduleFollowUp(care, entry.scheduledAt!, entry.content);
      }
      if (!mounted) return;
      if (action == ClinicalAction.followUp) {
        await context.read<VisitsViewModel>().load();
      } else {
        await vm.openCare(care.id, care.animalId);
      }
    } on AuthFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _failure = failure;
        _uncertain = failure.problem == AuthProblem.network ||
            failure.problem == AuthProblem.invalidResponse || failure.status >= 500;
      });
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<BasicCareViewModel>().openCare(widget.careId, widget.animalId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<BasicCareViewModel>();
    final detail = vm.state.detail;
    final care = detail.value?.id == widget.careId ? detail.value : null;
    final items = vm.state.itemsCareId == widget.careId ? vm.state.items.value : null;
    final profile = context.read<AppContainer>().profile.value;
    final canEdit = care != null && vm.canWrite && care.veterinarianId == profile?.id;
    final locked = _working || _uncertain;
    return AnimalPage(
      title: l.care_detail,
      onBack: widget.onBack,
      subtitle: care?.title,
      children: [
        if (detail.loading) LsLoading(l.lk_loading),
        if (detail.error != null) LsNotice(careFailureText(l, detail.error!), error: true),
        if (care != null) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: primaryGreenAccent, borderRadius: BorderRadius.circular(18)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LsText(care.title, size: 16, bold: true, color: Colors.white),
                const SizedBox(height: 4),
                LsText(l.care_byline(care.date, care.vetName), size: 11, color: Colors.white),
              ],
            ),
          ),
          const SizedBox(height: 12),
          LsText(l.care_summary, bold: true),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: LivestockVisuals.pale,
              borderRadius: BorderRadius.circular(14),
            ),
            child: LsText(care.description, size: 12),
          ),
          const SizedBox(height: 12),
          LsText(l.care_treatments, bold: true),
          if (care.treatments.isEmpty)
            LsText(l.care_no_treatments, size: 11, color: neutralSlate)
          else
            for (final treatment in care.treatments)
              _ComponentRow(
                title: treatment.name ?? treatment.description,
                detail: treatment.description,
                date: treatment.date,
              ),
          const SizedBox(height: 10),
          LsText(l.care_vaccinations, bold: true),
          if (care.vaccinations.isEmpty)
            LsText(l.care_no_vaccinations, size: 11, color: neutralSlate)
          else
            for (final vaccination in care.vaccinations)
              _ComponentRow(
                title: vaccination.name,
                detail: vaccination.observations,
                date: vaccination.date,
              ),
          const SizedBox(height: 10),
          LsText(l.care_instructions, bold: true),
          if (care.instructions == null)
            LsText(l.care_no_instructions, size: 11, color: neutralSlate)
          else
            Container(
              margin: const EdgeInsets.only(top: 6),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: LivestockVisuals.mint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: LsText(care.instructions!.content, size: 12),
            ),
        ],
        if (items != null) ...[
          const SizedBox(height: 12),
          LsText(l.cl_care_list, bold: true),
          const SizedBox(height: 6),
          if (items.isEmpty) LsText(l.clinical_recent_empty, size: 11, color: neutralSlate),
          for (final item in items)
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: LivestockVisuals.pale,
                borderRadius: BorderRadius.circular(12),
              ),
              child: LsText(item.content, size: 12),
            ),
        ],
        if (_failure case final failure?)
          LsNotice(careFailureText(l, failure), error: true),
        if (_uncertain) ...[
          LsNotice(l.care_uncertain, error: true),
          LsAction(l.lk_reload, onPressed: () => vm.openCare(widget.careId, widget.animalId)),
        ],
        if (_working) LsLoading(l.lk_loading),
        if (care != null && vm.canWrite) ...[
          Wrap(
            spacing: 8,
            children: [
              if (canEdit) ...[
                LsAction(l.cl_add_treatment, onPressed: locked ? null :
                  () => _clinicalAction(care, ClinicalAction.treatment, l.cl_add_treatment)),
                LsAction(l.cl_add_vaccine, onPressed: locked ? null :
                  () => _clinicalAction(care, ClinicalAction.vaccination, l.cl_add_vaccine)),
                LsAction(l.care_instructions, onPressed: locked ? null :
                  () => _clinicalAction(care, ClinicalAction.instructions, l.care_instructions)),
              ],
              LsAction(l.care_schedule_followup, onPressed: locked ? null :
                () => _clinicalAction(care, ClinicalAction.followUp, l.care_schedule_followup)),
            ],
          ),
        ],
        if (canEdit && !locked && care.version != null)
          _CareItemComposer(care: care),
        if (canEdit && !locked && care.version != null && widget.onEdit != null) ...[
          const SizedBox(height: 10),
          LsAction(
            l.cl_edit,
            expand: true,
            icon: 'ic_edit',
            actionKey: const ValueKey('care_edit'),
            onPressed: () => widget.onEdit?.call(care),
          ),
        ],
        if (widget.onHistory != null)
          TextButton(
            onPressed: widget.onHistory,
            child: LsText(l.care_view_all, size: 11, color: primaryGreen),
          ),
      ],
    );
  }
}

class _ComponentRow extends StatelessWidget {
  const _ComponentRow({required this.title, this.detail, required this.date});

  final String title;
  final String? detail;
  final String date;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 6),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: LivestockVisuals.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LsText(title, size: 12, bold: true),
            if (detail != null && detail!.trim().isNotEmpty) LsText(detail!, size: 11, color: LivestockVisuals.secondary),
            LsText(date, size: 10, color: neutralSlate),
          ],
        ),
      );
}

class CareFormScreen extends StatefulWidget {
  const CareFormScreen({
    super.key,
    required this.onBack,
    required this.onSaved,
    this.farmerId,
    this.animalId,
    this.visitId,
    this.editing,
  });

  final VoidCallback onBack;
  final ValueChanged<BasicCare> onSaved;
  final String? farmerId;
  final String? animalId;
  final String? visitId;
  final BasicCare? editing;

  @override
  State<CareFormScreen> createState() => _CareFormScreenState();
}

class _CareFormScreenState extends State<CareFormScreen> {
  final _title = TextEditingController();
  final _description = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<BasicCareViewModel>();
      final edit = widget.editing;
      if (edit != null) {
        vm.beginEdit(edit, farmerId: widget.farmerId ?? '');
      } else if (widget.farmerId != null && widget.animalId != null) {
        vm.beginCreate(
          farmerId: widget.farmerId!,
          animalId: widget.animalId!,
          visitId: widget.visitId,
        );
      }
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<BasicCareViewModel>();
    final form = vm.state.form;
    if (form == null) return const SizedBox.shrink();
    if (_title.text != form.title) _title.text = form.title;
    if (_description.text != form.description) _description.text = form.description;
    final locked = form.busy || form.uncertain;
    if (form.confirmed != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (vm.closeForm()) widget.onSaved(form.confirmed!);
      });
    }
    return AnimalPage(
      title: form.editingCare ? l.cl_edit_attention : l.lk_record_care,
      onBack: () {
        if (vm.closeForm()) widget.onBack();
      },
      busy: locked,
      subtitle: form.editingCare ? l.cl_edit_sub : l.care_form_sub,
      children: [
        LsText(l.care_reason, size: 12, bold: true),
        const SizedBox(height: 6),
        TextField(
          controller: _title,
          enabled: !locked,
          maxLength: ClinicalTextLimits.short,
          onChanged: vm.title,
          decoration: InputDecoration(hintText: l.care_reason_hint, filled: true, fillColor: LivestockVisuals.pale),
        ),
        LsText('${l.care_description} *', size: 12, bold: true),
        const SizedBox(height: 6),
        TextField(
          controller: _description,
          enabled: !locked,
          maxLines: 4,
          maxLength: ClinicalTextLimits.attentionDescription,
          onChanged: vm.description,
          decoration: InputDecoration(hintText: l.care_description_hint, filled: true, fillColor: LivestockVisuals.pale),
        ),
        GestureDetector(
          key: const ValueKey('care_date'),
          onTap: locked
              ? null
              : () async {
                  final picked = await showCivilDatePicker(
                    context,
                    selection: form.date,
                    maxDate: clinicalDateLimit(),
                  );
                  if (picked != null) vm.date(picked);
                },
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: LivestockVisuals.pale, borderRadius: BorderRadius.circular(14)),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LsText(l.care_date, size: 10, color: neutralSlate),
                      LsText(form.date.isEmpty ? l.cl_date_hint : form.date, size: 12, bold: true),
                    ],
                  ),
                ),
                const SvgIcon('link_calendar_official', size: 20),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        if (!form.editingCare) ...[
          LsText(l.cl_draft_heading, bold: true),
          LsText(l.cl_form_notice, size: 10, color: LivestockVisuals.secondary),
          const SizedBox(height: 8),
          for (var index = 0; index < form.treatments.length; index++)
            _DraftRow(
              label: '${form.treatments[index].name} · ${form.treatments[index].date}',
              onRemove: () => vm.removeTreatment(index),
            ),
          for (var index = 0; index < form.vaccinations.length; index++)
            _DraftRow(
              label: '${form.vaccinations[index].name} · ${form.vaccinations[index].date}',
              onRemove: () => vm.removeVaccination(index),
            ),
          for (var index = 0; index < form.careItems.length; index++)
            _DraftRow(label: form.careItems[index], onRemove: () => vm.removeCareItem(index)),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _AddButton(
                key: const ValueKey('cl_add_treatment'),
                label: l.cl_add_treatment,
                onTap: () => _addTreatment(context, vm, form.date),
              ),
              _AddButton(
                key: const ValueKey('cl_add_vaccine'),
                label: l.cl_add_vaccine,
                onTap: () => _addVaccination(context, vm, form.date),
              ),
              _AddButton(
                key: const ValueKey('cl_add_care'),
                label: l.cl_add_care,
                onTap: () => _addCareItem(context, vm),
              ),
            ],
          ),
        ] else
          LsNotice(l.cl_edit_existing),
        const SizedBox(height: 10),
        if (form.busy) LsLoading(l.lk_loading),
        if (form.error != null) ...[
          LsNotice(careFailureText(l, form.error!), error: true),
          if (form.error!.status == 409) LsNotice(l.cl_edit_conflict, error: true),
        ],
        if (form.uncertain) ...[
          LsNotice(l.care_uncertain, error: true),
          LsAction(l.vis_check, onPressed: vm.checkUncertain, enabled: !form.busy),
          LsAction(
            l.lk_ack,
            onPressed: vm.acknowledgeUncertain,
            enabled: form.checked && !form.busy,
          ),
        ],
        const SizedBox(height: 10),
        LsAction(
          l.cl_save,
          expand: true,
          primary: true,
          actionKey: const ValueKey('care_save'),
          enabled: !locked && form.confirmed == null,
          onPressed: vm.save,
        ),
      ],
    );
  }

  Future<void> _addTreatment(BuildContext context, BasicCareViewModel vm, String date) async {
    final l = AppLocalizations.of(context);
    final name = TextEditingController();
    final detail = TextEditingController();
    String selected = date.isEmpty ? clinicalDateLimit() : date;
    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(l.cl_treatment_title, style: poppinsStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  key: const ValueKey('cl_treatment_name'),
                  controller: name,
                  decoration: InputDecoration(labelText: l.cl_treatment_name, hintText: l.cl_treatment_hint),
                ),
                TextField(
                  key: const ValueKey('cl_treatment_detail'),
                  controller: detail,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: l.cl_treatment_detail,
                    hintText: l.cl_treatment_detail_hint,
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    final picked = await showCivilDatePicker(
                      context,
                      selection: selected,
                      maxDate: clinicalDateLimit(),
                    );
                    if (picked != null) setState(() => selected = picked);
                  },
                  child: Text('${l.cl_treatment_date}: $selected', style: poppinsStyle(fontSize: 12)),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.lk_cancel)),
            TextButton(
              key: const ValueKey('cl_apply'),
              onPressed: () {
                if (name.text.trim().isEmpty || detail.text.trim().isEmpty) return;
                vm.addTreatment(CareTreatment(name: name.text.trim(), description: detail.text.trim(), date: selected));
                Navigator.of(context).pop();
              },
              child: Text(l.cl_add),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addVaccination(BuildContext context, BasicCareViewModel vm, String date) async {
    final l = AppLocalizations.of(context);
    final name = TextEditingController();
    final notes = TextEditingController();
    String selected = date.isEmpty ? clinicalDateLimit() : date;
    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(l.cl_vaccine_title, style: poppinsStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  key: const ValueKey('cl_vaccine_name'),
                  controller: name,
                  decoration: InputDecoration(labelText: l.cl_vaccine_name, hintText: l.cl_vaccine_hint),
                ),
                TextField(
                  key: const ValueKey('cl_vaccine_notes'),
                  controller: notes,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: l.cl_vaccine_notes,
                    hintText: l.cl_vaccine_notes_hint,
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    final picked = await showCivilDatePicker(
                      context,
                      selection: selected,
                      maxDate: clinicalDateLimit(),
                    );
                    if (picked != null) setState(() => selected = picked);
                  },
                  child: Text('${l.cl_vaccine_date}: $selected', style: poppinsStyle(fontSize: 12)),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.lk_cancel)),
            TextButton(
              key: const ValueKey('cl_apply'),
              onPressed: () {
                if (name.text.trim().isEmpty) return;
                vm.addVaccination(CareVaccination(
                  name: name.text.trim(),
                  date: selected,
                  observations: notes.text.trim().isEmpty ? null : notes.text.trim(),
                ));
                Navigator.of(context).pop();
              },
              child: Text(l.cl_add),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addCareItem(BuildContext context, BasicCareViewModel vm) async {
    final l = AppLocalizations.of(context);
    final content = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.cl_care_title, style: poppinsStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: TextField(
          key: const ValueKey('cl_care_content'),
          controller: content,
          maxLines: 4,
          maxLength: ClinicalTextLimits.careContent,
          decoration: InputDecoration(labelText: l.cl_care_content, hintText: l.cl_care_hint),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.lk_cancel)),
          TextButton(
            key: const ValueKey('cl_apply'),
            onPressed: () {
              if (!careItemValid(content.text)) return;
              vm.addCareItem(content.text);
              Navigator.of(context).pop();
            },
            child: Text(l.cl_add),
          ),
        ],
      ),
    );
  }
}

class _DraftRow extends StatelessWidget {
  const _DraftRow({required this.label, required this.onRemove});

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(color: LivestockVisuals.mint, borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            Expanded(child: LsText(label, size: 11)),
            GestureDetector(onTap: onRemove, child: LsText(AppLocalizations.of(context).cl_remove, size: 10, bold: true, color: const Color(0xFFDF6262))),
          ],
        ),
      );
}

class _AddButton extends StatelessWidget {
  const _AddButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: primaryGreenAccent),
          ),
          child: LsText(label, size: 11, bold: true, color: primaryGreen),
        ),
      );
}

class RecentCareScreen extends StatefulWidget {
  const RecentCareScreen({
    super.key,
    required this.onBack,
    required this.onAnimal,
  });

  final VoidCallback onBack;
  final ValueChanged<RecentCare> onAnimal;

  @override
  State<RecentCareScreen> createState() => _RecentCareScreenState();
}

class _RecentCareScreenState extends State<RecentCareScreen> {
  final _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<RecentCareViewModel>().load());
    _controller.addListener(() {
      final position = _controller.position;
      if (position.pixels >= position.maxScrollExtent - 80) {
        context.read<RecentCareViewModel>().loadMore();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<RecentCareViewModel>();
    final state = vm.state;
    return AnimalPage(
      title: l.ls_recent_indications,
      onBack: widget.onBack,
      children: [
        if (state.error != null) LsNotice(careFailureText(l, state.error!), error: true),
        if (!state.enabled) LsNotice(l.care_unavailable),
        if (state.entries.isEmpty && state.loading) LsLoading(l.lk_loading),
        if (state.entries.isEmpty && !state.loading && state.enabled) LsNotice(l.clinical_recent_empty),
        for (final entry in state.entries)
          GestureDetector(
            key: ValueKey('recent_care_${entry.summary.id}'),
            onTap: () => widget.onAnimal(entry),
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: LivestockVisuals.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: LivestockVisuals.mint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: const SvgIcon('ls_document_official', size: 23, color: primaryGreen),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LsText(
                          entry.animalName ?? l.care_animal,
                          size: 12,
                          bold: true,
                        ),
                        LsText(entry.summary.title, size: 11),
                        LsText(
                          l.care_byline(entry.summary.date, entry.summary.vetName),
                          size: 9,
                          color: neutralSlate,
                        ),
                      ],
                    ),
                  ),
                  const SvgIcon('link_chevron_official', size: 15),
                ],
              ),
            ),
          ),
        if (state.hasNext)
          LsAction(l.clinical_more, onPressed: vm.loadMore, enabled: !state.loading)
      ],
    );
  }
}

/// Minimal summary used by vet-side animal detail.
class LatestCareSection extends StatelessWidget {
  const LatestCareSection({
    super.key,
    required this.animal,
    required this.onCare,
    required this.onHistory,
  });

  final AnimalDetail animal;
  final ValueChanged<String> onCare;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final items = animal.recentCare;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: LsText(l.care_latest, bold: true)),
            TextButton(
              key: const ValueKey('care_view_all'),
              onPressed: onHistory,
              child: LsText(l.care_view_all, size: 11, color: primaryGreen),
            ),
          ],
        ),
        if (items == null)
          const SizedBox.shrink()
        else if (items.isEmpty)
          LsText(l.care_empty, size: 11, color: neutralSlate)
        else
          for (final item in items)
            GestureDetector(
              onTap: () => onCare(item.id),
              child: Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: LivestockVisuals.pale,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LsText(item.title, size: 11, bold: true),
                          LsText(l.care_byline(item.date, item.vetName), size: 9, color: neutralSlate),
                        ],
                      ),
                    ),
                    const SvgIcon('link_chevron_official', size: 14),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

class _CareItemComposer extends StatefulWidget {
  const _CareItemComposer({required this.care});

  final BasicCare care;

  @override
  State<_CareItemComposer> createState() => _CareItemComposerState();
}

class _CareItemComposerState extends State<_CareItemComposer> {
  final _content = TextEditingController();

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<BasicCareViewModel>();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const ValueKey('cl_item_input'),
            controller: _content,
            maxLength: ClinicalTextLimits.careContent,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: l.cl_care_hint,
              filled: true,
              fillColor: LivestockVisuals.pale,
            ),
          ),
          LsAction(
            l.cl_add_care,
            expand: true,
            enabled: careItemValid(_content.text),
            actionKey: const ValueKey('cl_add_existing'),
            onPressed: () async {
              await vm.addItem(widget.care.id, widget.care.animalId, _content.text);
              _content.clear();
            },
          ),
        ],
      ),
    );
  }
}
