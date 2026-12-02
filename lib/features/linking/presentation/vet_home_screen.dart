import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../l10n/app_localizations.dart';
import '../../../ui/components/shapes.dart';
import '../../../ui/components/svg_icon.dart';
import '../../../ui/theme/colors.dart';
import '../../../ui/theme/typography.dart';
import '../../livestock/presentation/livestock_visuals.dart';
import '../domain/linking_repository.dart';
import 'linking_view_model.dart';
import 'visit_visuals.dart';

/// Figma 104:3913; veterinary home and available shortcuts.
class VeterinaryHome extends StatefulWidget {
  const VeterinaryHome({
    super.key,
    required this.profileName,
    required this.profileInitials,
    required this.onFarmers,
    required this.onInvitations,
    required this.onAccount,
    this.onSchedule,
    this.onAgenda,
    this.onVisit,
    this.revision = 0,
    this.onRegisterCare,
  });

  final String profileName;
  final String profileInitials;
  final VoidCallback onFarmers;
  final VoidCallback onInvitations;
  final VoidCallback onAccount;
  final VoidCallback? onSchedule;
  final VoidCallback? onAgenda;
  final ValueChanged<HomeVisit>? onVisit;
  final int revision;
  final VoidCallback? onRegisterCare;

  @override
  State<VeterinaryHome> createState() => _VeterinaryHomeState();
}

class _VeterinaryHomeState extends State<VeterinaryHome> {
  Timer? _midnight;

  @override
  void initState() {
    super.initState();
    _scheduleAfterBuild();
  }

  @override
  void didUpdateWidget(covariant VeterinaryHome oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.revision != widget.revision) {
      _scheduleAfterBuild();
    }
  }

  void _scheduleAfterBuild() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scheduleMidnight();
    });
  }

  void _scheduleMidnight() {
    _midnight?.cancel();
    final vm = context.read<LinkingViewModel>();
    vm.readToday();
    final now = DateTime.now();
    final end = DateTime(now.year, now.month, now.day + 1);
    _midnight = Timer(end.difference(now) + const Duration(seconds: 1), _scheduleMidnight);
  }

  @override
  void dispose() {
    _midnight?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = context.watch<LinkingViewModel>().state;
    final vm = context.read<LinkingViewModel>();
    final top = MediaQuery.paddingOf(context).top;
    return ColoredBox(
      color: Colors.white,
      child: SingleChildScrollView(
        child: Column(
          children: [
            HeaderShape(
              clipper: const RancherHeaderClipper(),
              child: Container(
                width: double.infinity,
                color: primaryGreenAccent,
                padding: EdgeInsets.only(left: 28, right: 28, top: 30 + top, bottom: 24),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LsText(l.lk_my_day, size: 11, bold: true, color: Colors.white.withValues(alpha: 0.84)),
                          const SizedBox(height: 4),
                          Text(
                            l.ls_greeting(widget.profileName),
                            style: poppinsStyle(fontSize: 28, height: 32, fontWeight: FontWeight.w700, color: Colors.white),
                          ),
                          const SizedBox(height: 4),
                          LsText(l.lk_home_sub, size: 12, color: Colors.white),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: widget.onAccount,
                      child: Container(
                        width: 49,
                        height: 49,
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        alignment: Alignment.center,
                        child: LsText(widget.profileInitials, size: 20, bold: true, color: primaryGreen),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _HomeMetric(
                          label: l.lk_visits_today,
                          count: state.today.value?.length.toString() ?? '—',
                          icon: 'link_visit_metric_official',
                          tag: 'home_visit_count',
                          iconWidth: 25,
                          iconHeight: 26,
                          onTap: widget.onAgenda,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _HomeMetric(
                          label: l.lk_linked_farmers,
                          count: state.farmers.value?.length.toString() ?? '—',
                          icon: 'link_home_farmers_official',
                          tag: 'home_link_count',
                          iconWidth: 23,
                          onTap: widget.onFarmers,
                        ),
                      ),
                    ],
                  ),
                  if (state.farmers.error != null) ...[
                    VisitReadError(state.farmers.error!),
                    LsAction(l.lk_reload, onPressed: vm.refresh),
                  ],
                  if (state.pending.value?.isNotEmpty ?? false) ...[
                    const SizedBox(height: 16),
                    GestureDetector(
                      key: const ValueKey('home_pending'),
                      onTap: widget.onInvitations,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: primaryGreenMedium, borderRadius: BorderRadius.circular(15)),
                        child: Row(
                          children: [
                            const SvgIcon('link_mail_official', size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  LsText(
                                    l.lk_pending_count(state.pending.value!.length),
                                    size: 11,
                                    bold: true,
                                    color: Colors.white,
                                  ),
                                  LsText(l.lk_review_invites, size: 9, color: Colors.white),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (state.pending.error != null) ...[
                    VisitReadError(state.pending.error!),
                    LsAction(l.lk_reload, onPressed: vm.refresh),
                  ],
                  const SizedBox(height: 16),
                  LsText(l.lk_shortcuts, bold: true),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: VeterinaryShortcut(
                          label: l.lk_schedule,
                          icon: 'link_schedule_official',
                          tag: 'home_schedule_unavailable',
                          available: widget.onSchedule != null,
                          onTap: widget.onSchedule,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: VeterinaryShortcut(
                          label: l.lk_record_care,
                          icon: 'link_attention_official',
                          tag: widget.onRegisterCare == null ? 'home_care_unavailable' : 'home_care_register',
                          available: widget.onRegisterCare != null,
                          onTap: widget.onRegisterCare,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: LsText(l.lk_agenda_today, bold: true)),
                      TextButton(
                        onPressed: widget.onAgenda,
                        child: LsText(
                          l.lk_view_agenda,
                          size: 10,
                          color: widget.onAgenda == null ? neutralSlate : primaryGreen,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (state.today.loading) LsLoading(l.lk_loading),
                  if (state.today.error != null) ...[
                    VisitReadError(state.today.error!),
                    LsAction(l.lk_reload, onPressed: vm.readToday),
                  ],
                  if (state.today.value case final items?)
                    if (items.isEmpty)
                      VeterinaryAgendaPlaceholder(today: true, available: widget.onAgenda != null)
                    else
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

class _HomeMetric extends StatelessWidget {
  const _HomeMetric({
    required this.label,
    required this.count,
    required this.icon,
    required this.tag,
    required this.iconWidth,
    this.iconHeight,
    this.onTap,
  });

  final String label;
  final String count;
  final String icon;
  final String tag;
  final double iconWidth;
  final double? iconHeight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      constraints: const BoxConstraints(minHeight: 97),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: LivestockVisuals.border),
        boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 5)],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: LivestockVisuals.mint, borderRadius: BorderRadius.circular(8)),
            alignment: Alignment.center,
            child: SvgIcon(icon, width: iconWidth, height: iconHeight ?? iconWidth),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LsText(count, size: 24, bold: true, modifier: ValueKey(tag)),
                LsText(label, size: 9, color: LivestockVisuals.secondary),
              ],
            ),
          ),
          const SvgIcon('link_home_chevron_official', width: 8.25, height: 14.5),
        ],
      ),
    );
    return onTap == null
        ? content
        : GestureDetector(onTap: onTap, child: content);
  }
}

class VeterinaryShortcut extends StatelessWidget {
  const VeterinaryShortcut({
    super.key,
    required this.label,
    required this.icon,
    this.available = true,
    this.onTap,
    this.tag,
  });

  final String label;
  final String icon;
  final bool available;
  final VoidCallback? onTap;
  final String? tag;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GestureDetector(
      key: tag == null ? null : ValueKey(tag!),
      onTap: available ? onTap : null,
      child: Opacity(
        opacity: available ? 1 : 0.7,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: vetShortcutBackground,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: LivestockVisuals.mint),
          ),
          child: Row(
            children: [
              Container(
                width: 33,
                height: 33,
                decoration: BoxDecoration(color: primaryGreenAccent, borderRadius: BorderRadius.circular(11)),
                alignment: Alignment.center,
                child: SvgIcon(icon, size: 20),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    LsText(label, size: 10, bold: true),
                    if (!available) LsText(l.lk_action_soon, size: 9, color: LivestockVisuals.secondary),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class VeterinaryAgendaPlaceholder extends StatelessWidget {
  const VeterinaryAgendaPlaceholder({super.key, this.today = false, this.available = false});

  final bool today;
  final bool available;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: LivestockVisuals.border),
      ),
      child: Column(
        children: [
          const SvgIcon('link_calendar_official', size: 20, color: neutralSlate),
          const SizedBox(height: 10),
          LsText(
            today ? l.lk_today_empty : l.lk_upcoming_empty,
            size: 12,
            color: LivestockVisuals.secondary,
            textAlign: TextAlign.center,
          ),
          if (!available) ...[
            const SizedBox(height: 6),
            LsText(l.lk_agenda_soon, size: 10, color: neutralSlate),
          ],
        ],
      ),
    );
  }
}
