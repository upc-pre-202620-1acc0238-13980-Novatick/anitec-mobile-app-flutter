import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../l10n/app_localizations.dart';
import '../../../ui/components/shapes.dart';
import '../../../ui/components/svg_icon.dart';
import '../../../ui/theme/colors.dart';
import '../../../ui/theme/typography.dart';
import '../../livestock/presentation/animal_screens.dart';
import '../../livestock/presentation/livestock_visuals.dart';
import '../domain/linking_repository.dart';
import 'civil_date_picker.dart';
import 'linking_view_model.dart';
import 'vet_home_screen.dart';
import 'visit_visuals.dart';

String _civilDate(int millis) {
  final value = DateTime.fromMillisecondsSinceEpoch(millis);
  return '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
}

VisitDay _shiftDay(VisitDay day, int amount) {
  final value = DateTime.fromMillisecondsSinceEpoch(day.start);
  return VisitDay.current(now: DateTime(value.year, value.month, value.day + amount).millisecondsSinceEpoch);
}

class VisitsAgendaScreen extends StatefulWidget {
  const VisitsAgendaScreen({
    super.key,
    required this.onSchedule,
    required this.onVisit,
  });

  final VoidCallback onSchedule;
  final ValueChanged<HomeVisit> onVisit;

  @override
  State<VisitsAgendaScreen> createState() => _VisitsAgendaScreenState();
}

class _VisitsAgendaScreenState extends State<VisitsAgendaScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<VisitsViewModel>().load());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<VisitsViewModel>();
    final state = vm.state;
    final day = state.day ?? VisitDay.current();
    return ColoredBox(
      color: Colors.white,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const CattleHeaderBand(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 3,
                    children: [
                      LsText(l.vis_agenda, size: 24, bold: true, color: primaryGreen),
                      LsText(l.vis_agenda_sub, size: 13, color: neutralSlate),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        key: const ValueKey('vis_previous_days'),
                        tooltip: l.vis_previous,
                        onPressed: () => vm.load(_shiftDay(day, -5)),
                        icon: const SvgIcon('ic_arrow_left', size: 18, color: primaryGreen),
                      ),
                      Expanded(
                        child: TextButton(
                          key: const ValueKey('vis_calendar'),
                          onPressed: () async {
                            final picked = await showCivilDatePicker(
                              context,
                              selection: _civilDate(day.start),
                            );
                            if (picked != null) {
                              final value = DateTime.tryParse('${picked}T12:00:00');
                              if (value != null) vm.load(VisitDay.current(now: value.millisecondsSinceEpoch));
                            }
                          },
                          child: LsText(visitDate(context, day.start, 'MMMM yyyy'), size: 12, bold: true, color: primaryGreen),
                        ),
                      ),
                      IconButton(
                        key: const ValueKey('vis_next_days'),
                        tooltip: l.vis_next,
                        onPressed: () => vm.load(_shiftDay(day, 5)),
                        icon: const SvgIcon('link_chevron_official', size: 17, color: primaryGreen),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      for (var offset = -2; offset <= 2; offset++) ...[
                        Expanded(
                          child: GestureDetector(
                            key: ValueKey('vis_day_${_civilDate(_shiftDay(day, offset).start)}'),
                            onTap: () => vm.load(_shiftDay(day, offset)),
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 57),
                              padding: const EdgeInsets.symmetric(vertical: 7),
                              decoration: BoxDecoration(
                                color: offset == 0 ? primaryGreenMedium : LivestockVisuals.pale,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                children: [
                                  LsText(
                                    visitDate(context, _shiftDay(day, offset).start, 'EEE').toUpperCase(),
                                    size: 9,
                                    color: offset == 0 ? Colors.white : neutralSlate,
                                  ),
                                  LsText(
                                    visitDate(context, _shiftDay(day, offset).start, 'd'),
                                    size: 20,
                                    bold: true,
                                    color: offset == 0 ? Colors.white : neutralSlate,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (offset < 2) const SizedBox(width: 8),
                      ],
                    ],
                  ),
                  LsAction(
                    l.lk_schedule,
                    expand: true,
                    primary: true,
                    icon: 'ls_plus_official',
                    actionKey: const ValueKey('vis_schedule'),
                    onPressed: widget.onSchedule,
                  ),
                  LsText(visitDate(context, day.start, 'EEEE, d MMMM'), bold: true),
                  if (state.agenda.loading) LsLoading(l.lk_loading),
                  if (state.agenda.error != null) ...[
                    VisitReadError(state.agenda.error!),
                    LsAction(l.lk_reload, onPressed: vm.load),
                  ],
                  if (state.agenda.value case final items?)
                    if (items.isEmpty && !state.agenda.loading && state.agenda.error == null)
                      const VeterinaryAgendaPlaceholder(today: true, available: true)
                    else if (items.isNotEmpty)
                      VisitRows(items: items, select: widget.onVisit),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VisitDetailScreen extends StatefulWidget {
  const VisitDetailScreen({
    super.key,
    required this.id,
    required this.at,
    required this.vetName,
    required this.onBack,
    this.onRegisterCare,
    this.onRescheduled,
    this.associatedCare,
  });

  final String id;
  final int at;
  final String vetName;
  final VoidCallback onBack;
  final ValueChanged<HomeVisit>? onRegisterCare;
  final ValueChanged<HomeVisit>? onRescheduled;
  final Widget Function(HomeVisit visit)? associatedCare;

  @override
  State<VisitDetailScreen> createState() => _VisitDetailScreenState();
}

class _VisitDetailScreenState extends State<VisitDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VisitsViewModel>().loadDetail(widget.id, VisitDay.current(now: widget.at));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<VisitsViewModel>();
    final state = vm.state;
    return VisitClock(
      visits: state.detail == null ? const [] : [state.detail!],
      builder: (context, now) {
        final item = state.detail?.id == widget.id ? state.detail : null;
        return AnimalPage(
          title: l.vis_detail,
          titleSize: 20,
          onBack: widget.onBack,
          subtitle: item?.reason,
          children: [
            if (state.detailLoading) LsLoading(l.lk_loading),
            if (state.detailError != null) ...[
              VisitReadError(state.detailError!),
              LsAction(
                l.lk_reload,
                onPressed: () => vm.loadDetail(widget.id, VisitDay.current(now: widget.at)),
              ),
            ],
            if (item != null) ...[
              VisitDetailInformation(item: item, vetName: widget.vetName),
              const SizedBox(height: 10),
              if (widget.onRegisterCare != null &&
                  state.detailVerified &&
                  hasCareRegistrationContext(item))
                LsAction(
                  l.lk_record_care,
                  expand: true,
                  primary: true,
                  icon: 'link_attention_official',
                  actionKey: const ValueKey('visit_register_care'),
                  onPressed: () => widget.onRegisterCare!(item),
                ),
              if (widget.onRescheduled != null && vm.canReschedule(instant: now))
                LsAction(
                  l.vis_reschedule,
                  expand: true,
                  icon: 'link_calendar_official',
                  actionKey: const ValueKey('visit_reschedule'),
                  onPressed: () => showVisitRescheduleModal(context, (visit) => widget.onRescheduled?.call(visit)),
                ),
              if (state.detailVerified && item.status == 'COMPLETADA' && item.attentionId != null)
                widget.associatedCare?.call(item) ?? const SizedBox.shrink(),
            ],
          ],
        );
      },
    );
  }
}

class VisitScheduleScreen extends StatefulWidget {
  const VisitScheduleScreen({super.key, required this.onBack, required this.onConfirmed});

  final VoidCallback onBack;
  final VoidCallback onConfirmed;

  @override
  State<VisitScheduleScreen> createState() => _VisitScheduleScreenState();
}

class _VisitScheduleScreenState extends State<VisitScheduleScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<VisitsViewModel>().begin());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<VisitsViewModel>();
    final state = vm.state;
    final form = state.form;
    final locked = form.busy || form.uncertain;
    if (form.confirmed != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (vm.dismiss()) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.vis_saved)));
          widget.onConfirmed();
        }
      });
    }
    return AnimalPage(
      title: l.lk_schedule,
      pinnedHeader: true,
      titleSize: 20,
      onBack: () {
        if (vm.dismiss()) widget.onBack();
      },
      busy: locked,
      subtitle: l.vis_access_only,
      children: [
        VisitFormFields(vm: vm, form: form, modal: false),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(color: vetShortcutBackground, borderRadius: BorderRadius.circular(12)),
          child: Row(
            children: [
              const SvgIcon('link_calendar_official', size: 20, color: primaryGreen),
              const SizedBox(width: 8),
              Expanded(
                child: LsText(l.vis_private_agenda, size: 9, color: LivestockVisuals.secondary),
              ),
            ],
          ),
        ),
        if (form.busy || form.error != null || form.uncertain)
          VisitFormFeedback(vm: vm, state: state),
        LsAction(
          l.vis_save,
          expand: true,
          primary: true,
          actionKey: const ValueKey('vis_save'),
          enabled: !locked && form.confirmed == null,
          onPressed: vm.save,
        ),
      ],
    );
  }
}


class VisitScheduleModalBody extends StatelessWidget {
  const VisitScheduleModalBody({super.key, this.onCancel, this.onConfirmed});

  final VoidCallback? onCancel;
  final VoidCallback? onConfirmed;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<VisitsViewModel>();
    final state = vm.state;
    final locked = state.form.busy || state.form.uncertain;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        VisitFormFields(vm: vm, form: state.form, modal: true),
        VisitFormFeedback(vm: vm, state: state),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                key: const ValueKey('vis_cancel'),
                onPressed: locked
                    ? null
                    : () {
                        if (vm.dismiss()) {
                          Navigator.of(context).pop();
                          onCancel?.call();
                        }
                      },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  backgroundColor: const Color(0xFFFFF0F0),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: LsText(l.lk_cancel, size: 12, bold: true, color: const Color(0xFFDF6262)),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: LsAction(
                l.vis_save_short,
                primary: true,
                actionKey: const ValueKey('vis_save'),
                enabled: !locked && state.form.confirmed == null,
                onPressed: vm.save,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class VisitFormFields extends StatefulWidget {
  const VisitFormFields({super.key, required this.vm, required this.form, required this.modal});

  final VisitsViewModel vm;
  final VisitFormState form;
  final bool modal;

  @override
  State<VisitFormFields> createState() => _VisitFormFieldsState();
}

class _VisitFormFieldsState extends State<VisitFormFields> {
  final _reason = TextEditingController();

  @override
  void initState() {
    super.initState();
    _reason.text = widget.form.reason;
  }

  @override
  void didUpdateWidget(covariant VisitFormFields oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_reason.text != widget.form.reason) _reason.text = widget.form.reason;
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final form = widget.form;
    final vm = widget.vm;
    final enabled = !form.busy && !form.uncertain;
    final animalEnabled =
        enabled && (form.animals.value?.any((item) => item.id == form.animal) == true || !widget.modal);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.modal) ...[
          if (form.farmers.loading) LsLoading(l.lk_loading),
          if (form.farmers.error != null) ...[
            VisitReadError(form.farmers.error!),
            LsAction(l.lk_reload, onPressed: vm.begin),
          ],
          AnimalSelect(
            label: '${l.vis_farmer} *',
            value: form.farmers.value?.where((item) => item.id == form.owner).firstOrNull?.name ?? l.vis_select,
            choices: [
              for (final farmer in form.farmers.value ?? const <LinkedFarmer>[]) (farmer.id, farmer.name),
            ],
            enabled: enabled,
            tag: 'vis_farmer',
            valueColor: form.owner == null ? neutralSlate : LivestockVisuals.ink,
            onSelect: vm.chooseOwner,
          ),
          const SizedBox(height: 12),
          if (form.animals.loading) LsLoading(l.lk_loading),
          if (form.animals.error != null) ...[
            VisitReadError(form.animals.error!),
            if (form.owner != null) LsAction(l.lk_reload, onPressed: () => vm.chooseOwner(form.owner!)),
          ],
          AnimalSelect(
            label: '${l.vis_animal} *',
            value: form.animals.value
                    ?.where((item) => item.id == form.animal)
                    .firstOrNull
                    ?.let((item) => item.name ?? item.code) ??
                l.vis_select,
            choices: [
              for (final animal in form.animals.value ?? const []) (animal.id, animal.name ?? animal.code),
            ],
            enabled: animalEnabled && form.owner != null && !form.animals.loading,
            tag: 'vis_animal',
            valueColor: form.animal == null ? neutralSlate : LivestockVisuals.ink,
            onSelect: vm.chooseAnimal,
          ),
        ] else ...[
          if (form.farmers.loading || form.animals.loading) LsLoading(l.lk_loading),
          if (form.animals.error != null) VisitReadError(form.animals.error!),
          if (form.farmers.value != null && form.farmers.value!.every((item) => item.id != form.owner))
            LsNotice(l.lk_denied, error: true),
          if (form.animals.value != null && form.animals.value!.every((item) => item.id != form.animal))
            LsNotice(l.animal_missing, error: true),
        ],
        const SizedBox(height: 10),
        LsText('${l.vis_reason} *', size: 12),
        const SizedBox(height: 6),
        TextField(
          key: const ValueKey('vis_reason'),
          controller: _reason,
          enabled: enabled,
          maxLength: 255,
          onChanged: vm.reason,
          style: poppinsStyle(fontSize: 12, color: LivestockVisuals.ink),
          decoration: InputDecoration(
            labelText: l.vis_reason,
            floatingLabelBehavior: FloatingLabelBehavior.never,
            hintText: l.vis_reason_hint,
            hintStyle: poppinsStyle(fontSize: 12, color: neutralSlate),
            filled: true,
            fillColor: LivestockVisuals.pale,
            isDense: true,
            counterText: '',
            constraints: const BoxConstraints(minHeight: 48),
            contentPadding: const EdgeInsets.all(14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _PickerField(
                label: '${l.vis_date} *',
                value: visitLocalMillis(form.date, '12:00') == null
                    ? l.vis_date_hint
                    : visitDate(context, visitLocalMillis(form.date, '12:00')!, 'dd/MM/yyyy'),
                icon: 'link_calendar_official',
                tag: 'vis_date',
                enabled: enabled,
                onTap: () async {
                  final picked = await showCivilDatePicker(
                    context,
                    selection: form.date.isEmpty ? _civilDate(DateTime.now().millisecondsSinceEpoch) : form.date,
                  );
                  if (picked != null) vm.date(picked);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _PickerField(
                label: '${l.vis_time} *',
                value: form.time.isEmpty ? '--:--' : form.time,
                icon: 'visit_clock_official',
                tag: 'vis_time',
                enabled: enabled,
                onTap: () async {
                  final picked = await showCivilTimePicker(context, form.time);
                  if (picked != null) vm.time(picked);
                },
              ),
            ),
          ],
        ),
        if (form.attempted && !vm.canSave()) ...[
          const SizedBox(height: 8),
          LsNotice(l.vis_invalid, error: true),
        ],
      ],
    );
  }
}

class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.value,
    required this.icon,
    required this.tag,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final String value;
  final String icon;
  final String tag;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LsText(label, size: 12),
          const SizedBox(height: 6),
          Semantics(
            label: label,
            button: true,
            enabled: enabled,
            child: GestureDetector(
              key: ValueKey(tag),
              onTap: enabled ? onTap : null,
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(color: LivestockVisuals.pale, borderRadius: BorderRadius.circular(14)),
                child: Row(
                  children: [
                    Expanded(child: LsText(value, size: 12, color: neutralSlate)),
                    SvgIcon(icon, size: icon == 'visit_clock_official' ? 16 : 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
}

class VisitFormFeedback extends StatelessWidget {
  const VisitFormFeedback({super.key, required this.vm, required this.state});

  final VisitsViewModel vm;
  final VisitsState state;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final form = state.form;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (form.busy) LsLoading(l.vis_saving),
        if (form.error != null) VisitReadError(form.error!),
        if (form.uncertain) ...[
          LsNotice(l.vis_uncertain, error: true),
          LsAction(l.vis_check, onPressed: vm.checkUncertain, enabled: !form.busy),
          for (final visit in state.agenda.value ?? const <HomeVisit>[])
            LsText(
              '${visitTime(context, visit.time)} · ${visit.reason ?? ''} · ${visit.animal ?? ''}',
              size: 10,
            ),
          LsAction(
            l.vis_ack,
            onPressed: vm.acknowledgeUncertain,
            enabled: form.checked && !form.busy,
          ),
        ],
      ],
    );
  }
}

class VisitRescheduleModal extends StatefulWidget {
  const VisitRescheduleModal({super.key, required this.onRescheduled});

  final ValueChanged<HomeVisit> onRescheduled;

  @override
  State<VisitRescheduleModal> createState() => _VisitRescheduleModalState();
}

class _VisitRescheduleModalState extends State<VisitRescheduleModal> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reschedule = context.watch<VisitsViewModel>().state.reschedule;
    if (reschedule.confirmed != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final vm = context.read<VisitsViewModel>();
        final confirmed = vm.state.reschedule.confirmed;
        if (confirmed != null && vm.closeReschedule()) {
          Navigator.of(context).maybePop();
          widget.onRescheduled(confirmed);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = context.watch<VisitsViewModel>();
    final form = vm.state.reschedule;
    final locked = form.busy || form.uncertain;
    return Container(
      key: const ValueKey('visit_reschedule_modal'),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.vis_reschedule,
            textAlign: TextAlign.center,
            style: poppinsStyle(fontSize: 20, height: 25, fontWeight: FontWeight.w700, color: primaryGreen),
          ),
          const SizedBox(height: 12),
          _PickerField(
            label: l.vis_date,
            value: visitLocalMillis(form.date, '12:00') == null
                ? l.vis_date_hint
                : visitDate(context, visitLocalMillis(form.date, '12:00')!, 'dd/MM/yyyy'),
            icon: 'link_calendar_official',
            tag: 'vis_reschedule_date',
            enabled: !locked,
            onTap: () async {
              final picked = await showCivilDatePicker(
                context,
                selection: form.date.isEmpty ? _civilDate(DateTime.now().millisecondsSinceEpoch) : form.date,
              );
              if (picked != null) vm.rescheduleDate(picked);
            },
          ),
          const SizedBox(height: 10),
          _PickerField(
            label: l.vis_time,
            value: form.time.isEmpty ? '--:--' : form.time,
            icon: 'visit_clock_official',
            tag: 'vis_reschedule_time',
            enabled: !locked,
            onTap: () async {
              final picked = await showCivilTimePicker(context, form.time);
              if (picked != null) vm.rescheduleTime(picked);
            },
          ),
          const SizedBox(height: 10),
          if (form.busy) LsLoading(l.vis_saving),
          if (form.error != null)
            if (form.error!.status == 409)
              LsNotice(l.vis_reschedule_conflict, error: true)
            else if (!form.uncertain)
              VisitReadError(form.error!),
          if (form.uncertain) ...[
            LsNotice(l.vis_reschedule_uncertain, error: true),
            LsAction(l.vis_check, onPressed: vm.checkReschedule, enabled: !form.busy),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: LsAction(
                  l.lk_cancel,
                  enabled: !locked,
                  onPressed: () {
                    if (vm.closeReschedule()) Navigator.of(context).maybePop();
                  },
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: LsAction(
                  l.vis_save_short,
                  primary: true,
                  actionKey: const ValueKey('vis_reschedule_save'),
                  enabled: !locked &&
                      vm.canReschedule() &&
                      vm.state.detail?.time == form.visit?.time,
                  onPressed: vm.saveReschedule,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Opens the reschedule modal from a visit detail screen.
Future<void> showVisitRescheduleModal(BuildContext context, ValueChanged<HomeVisit> onRescheduled) async {
  final vm = context.read<VisitsViewModel>();
  vm.beginReschedule();
  if (vm.state.reschedule.visit == null) return;
  await showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.44),
    builder: (context) => Dialog(
      insetPadding: const EdgeInsets.all(22),
      backgroundColor: Colors.transparent,
      child: VisitRescheduleModal(onRescheduled: onRescheduled),
    ),
  );
}

extension _Let<T> on T {
  R let<R>(R Function(T value) block) => block(this);
}
