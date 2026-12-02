import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../l10n/app_localizations.dart';
import '../../../app_container.dart';
import '../../../ui/components/svg_icon.dart';
import '../../../ui/theme/colors.dart';
import '../../auth/domain/auth_repository.dart';
import '../../livestock/domain/livestock_repository.dart';
import '../../livestock/presentation/animal_screens.dart';
import '../../livestock/presentation/livestock_visuals.dart';
import '../domain/linking_repository.dart';
import 'care_view_models.dart';
import 'civil_date_picker.dart';
import 'clinical_actions.dart';
import 'linking_view_model.dart';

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
      pinnedHeader: true,
      titleSize: 19,
      onBack: widget.onBack,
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
        barrierColor: Colors.black.withValues(alpha: 0.44),
        builder: (_) => ClinicalActionDialog(
          action: action,
          title: title,
          initialDate: care.date,
          initialContent: action == ClinicalAction.instructions ? care.instructions?.content ?? '' : '',
        ),
      );
      if (!mounted || entry == null) return;
      final repository = context.read<AppContainer>().linking;
      final vm = context.read<BasicCareViewModel>();
      await vm.trackWrite(() async {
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
      });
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
      busy: _working,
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
    final animal = context.select<LinkingViewModel, AnimalDetail?>((linking) {
      final state = linking.state;
      final animal = state.animal.value;
      return state.farmerContext == form.farmerId && animal?.id == form.animalId
          ? animal
          : null;
    });
    final visit = context.select<VisitsViewModel, HomeVisit?>((visits) {
      final visit = visits.state.detail;
      return visit?.id == widget.visitId ? visit : null;
    });
    if (_title.text != form.title) _title.text = form.title;
    if (_description.text != form.description) _description.text = form.description;
    final locked = form.busy || form.uncertain;
    final maxDate = clinicalDateLimit();
    final selectedDate = DateTime.tryParse(form.date);
    final dateFormat = DateFormat.yMMMd(l.localeName);
    if (form.confirmed != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (vm.closeForm()) widget.onSaved(form.confirmed!);
      });
    }
    return AnimalPage(
      title: form.editingCare ? l.cl_edit_attention : l.lk_record_care,
      pinnedHeader: true,
      onBack: () {
        if (vm.closeForm()) widget.onBack();
      },
      busy: locked,
      subtitle: form.editingCare ? l.cl_edit_sub : l.care_form_sub,
      children: [
        if (visit != null) LsNotice(visit.farmer),
        if (animal != null)
          LsNotice(
            l.care_byline(
              animal.name?.trim().isNotEmpty == true
                  ? l.care_animal_context(animal.name!, animal.code)
                  : animal.code,
              animal.farmName,
            ),
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 5,
          children: [
            ClinicalPicker(
              tag: 'care_date',
              label: l.care_date,
              value: selectedDate == null ? l.cl_date_hint : dateFormat.format(selectedDate),
              hasValue: selectedDate != null,
              icon: 'link_calendar_official',
              onTap: locked
                  ? null
                  : () async {
                      final picked = await showCivilDatePicker(
                        context,
                        selection: form.date,
                        maxDate: maxDate,
                      );
                      if (picked != null) vm.date(picked);
                    },
            ),
            LsText(
              l.care_date_help(dateFormat.format(DateTime.parse(maxDate))),
              size: 11,
              color: LivestockVisuals.secondary,
            ),
          ],
        ),
        ClinicalInput(
          controller: _title,
          enabled: !locked,
          maxLength: ClinicalTextLimits.short,
          label: l.care_reason,
          hint: l.care_reason_hint,
          onChanged: vm.title,
        ),
        ClinicalInput(
          controller: _description,
          enabled: !locked,
          maxLength: ClinicalTextLimits.attentionDescription,
          multiline: true,
          label: l.care_description,
          hint: l.care_description_hint,
          helper: l.cl_text_interface_limit,
          onChanged: vm.description,
        ),
        if (!form.editingCare) ...[
          _AddButton(
            key: const ValueKey('cl_add_treatment'),
            label: l.cl_add_treatment,
            icon: 'ic_book',
            accent: const Color(0xFFB45309),
            onTap: locked ? null : () => _addComponent(context, vm, ClinicalAction.treatment, form.date),
          ),
          for (var index = 0; index < form.treatments.length; index++)
            _DraftRow(
              label: '${form.treatments[index].name} · ${form.treatments[index].date}',
              onRemove: () => vm.removeTreatment(index),
            ),
          _AddButton(
            key: const ValueKey('cl_add_vaccine'),
            label: l.cl_add_vaccine,
            icon: 'ic_vaccine',
            accent: const Color(0xFF3366DD),
            onTap: locked ? null : () => _addComponent(context, vm, ClinicalAction.vaccination, form.date),
          ),
          for (var index = 0; index < form.vaccinations.length; index++)
            _DraftRow(
              label: '${form.vaccinations[index].name} · ${form.vaccinations[index].date}',
              onRemove: () => vm.removeVaccination(index),
            ),
          LsText(l.cl_draft_heading, bold: true),
          for (var index = 0; index < form.careItems.length; index++)
            _DraftRow(label: form.careItems[index], onRemove: () => vm.removeCareItem(index)),
          _AddButton(
            key: const ValueKey('cl_add_care'),
            label: l.cl_add_care,
            icon: 'ls_document_official',
            accent: primaryGreen,
            onTap: locked ? null : () => _addComponent(context, vm, ClinicalAction.instructions, form.date),
          ),
          DecoratedBox(
            decoration: BoxDecoration(color: LivestockVisuals.mint, borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(11),
              child: Row(
                spacing: 9,
                children: [
                  const SvgIcon('ls_document_official', size: 19, color: primaryGreen),
                  Expanded(child: LsText(l.cl_form_notice, size: 11, color: primaryGreen)),
                ],
              ),
            ),
          ),
        ] else
          LsNotice(l.cl_edit_existing),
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

  Future<void> _addComponent(
    BuildContext context,
    BasicCareViewModel vm,
    ClinicalAction action,
    String date,
  ) async {
    final l = AppLocalizations.of(context);
    final title = switch (action) {
      ClinicalAction.treatment => l.cl_treatment_title,
      ClinicalAction.vaccination => l.cl_vaccine_title,
      ClinicalAction.instructions => l.cl_care_title,
      ClinicalAction.followUp => l.care_schedule_followup,
    };
    final entry = await showDialog<ClinicalActionEntry>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.44),
      builder: (_) => ClinicalActionDialog(
        action: action,
        title: title,
        initialDate: date.isEmpty ? clinicalDateLimit() : date,
        draft: true,
      ),
    );
    if (!mounted || entry == null) return;
    switch (action) {
      case ClinicalAction.treatment:
        vm.addTreatment(CareTreatment(name: entry.name, description: entry.content, date: entry.date));
      case ClinicalAction.vaccination:
        vm.addVaccination(CareVaccination(
          name: entry.name,
          date: entry.date,
          observations: entry.content.isEmpty ? null : entry.content,
        ));
      case ClinicalAction.instructions:
        vm.addCareItem(entry.content);
      case ClinicalAction.followUp:
        break;
    }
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
  const _AddButton({
    super.key,
    required this.label,
    required this.icon,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final String icon;
  final Color accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: accent,
          minimumSize: const Size(0, 48),
          side: BorderSide(color: accent.withValues(alpha: onTap == null ? 0.25 : 0.65)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            SvgIcon(icon, size: 21, color: accent),
            Flexible(child: LsText(
              label,
              bold: true,
              color: onTap == null ? neutralSlate : accent,
            )),
          ],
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
      pinnedHeader: true,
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
          ClinicalInput(
            fieldKey: const ValueKey('cl_item_input'),
            controller: _content,
            enabled: !vm.writing,
            label: l.cl_care_content,
            hint: l.cl_care_hint,
            maxLength: ClinicalTextLimits.careContent,
            multiline: true,
            onChanged: (_) => setState(() {}),
          ),
          LsAction(
            l.cl_add_care,
            expand: true,
            enabled: !vm.writing && careItemValid(_content.text),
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
