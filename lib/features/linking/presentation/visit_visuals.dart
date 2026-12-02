import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../../../ui/components/svg_icon.dart';
import '../../../ui/theme/colors.dart';
import '../../../ui/theme/typography.dart';
import '../../auth/domain/auth_repository.dart';
import '../../livestock/presentation/livestock_visuals.dart';
import '../domain/linking_repository.dart';

String visitDate(BuildContext context, int value, String pattern) =>
    DateFormat(pattern, Localizations.localeOf(context).toString())
        .format(DateTime.fromMillisecondsSinceEpoch(value));

String visitTime(BuildContext context, int value) => DateFormat.Hm(
      Localizations.localeOf(context).toString(),
    ).format(DateTime.fromMillisecondsSinceEpoch(value));

class VisitStatusStyle {
  const VisitStatusStyle({
    required this.label,
    required this.dot,
    required this.halo,
    required this.fill,
    required this.ink,
    required this.icon,
  });

  final String label;
  final Color dot;
  final Color halo;
  final Color fill;
  final Color ink;
  final String icon;
}

VisitStatusStyle visitStatusStyle(AppLocalizations l, VisitDisplayStatus status) => switch (status) {
      VisitDisplayStatus.scheduled => VisitStatusStyle(
          label: l.vis_pending,
          dot: const Color(0xFFE8CF32),
          halo: const Color(0xFFFFFBE6),
          fill: const Color(0xFFFFEB9C),
          ink: const Color(0xFF806000),
          icon: 'visit_clock_official',
        ),
      VisitDisplayStatus.completed => VisitStatusStyle(
          label: l.lk_visit_completed,
          dot: const Color(0xFF10B981),
          halo: const Color(0xFFE7F7EF),
          fill: const Color(0xFFCEF2DA),
          ink: const Color(0xFF087443),
          icon: 'visit_status_check',
        ),
      VisitDisplayStatus.overdue => VisitStatusStyle(
          label: l.vis_overdue,
          dot: const Color(0xFFEF5350),
          halo: const Color(0xFFFDEEEE),
          fill: const Color(0xFFFFD2D2),
          ink: const Color(0xFFB52D35),
          icon: 'visit_status_warning',
        ),
      VisitDisplayStatus.cancelled => _neutral(l.lk_visit_cancelled),
      VisitDisplayStatus.unknown => _neutral(l.vis_status_unavailable),
    };

VisitStatusStyle _neutral(String label) => VisitStatusStyle(
      label: label,
      dot: const Color(0xFF697888),
      halo: const Color(0xFFF1F3F5),
      fill: const Color(0xFFE5EAF0),
      ink: const Color(0xFF455363),
      icon: 'visit_status_warning',
    );

class VisitStatusDot extends StatelessWidget {
  const VisitStatusDot(this.status, {super.key});

  final VisitDisplayStatus status;

  @override
  Widget build(BuildContext context) {
    final style = visitStatusStyle(AppLocalizations.of(context), status);
    return Semantics(
      label: style.label,
      child: Container(
        width: 15,
        height: 15,
        decoration: BoxDecoration(color: style.halo, shape: BoxShape.circle),
        padding: const EdgeInsets.all(4),
        child: Container(decoration: BoxDecoration(color: style.dot, shape: BoxShape.circle)),
      ),
    );
  }
}

class VisitStatusStrip extends StatelessWidget {
  const VisitStatusStrip(this.status, {super.key});

  final VisitDisplayStatus status;

  @override
  Widget build(BuildContext context) {
    final style = visitStatusStyle(AppLocalizations.of(context), status);
    return Container(
      key: const ValueKey('visit_status_strip'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(color: style.fill, borderRadius: BorderRadius.circular(10)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgIcon(style.icon, size: 13, color: style.ink),
          const SizedBox(width: 5),
          LsText(style.label, size: 11, bold: true, color: style.ink),
        ],
      ),
    );
  }
}

/// A timer that re-evaluates status labels at upcoming scheduled instants.
class VisitClock extends StatefulWidget {
  const VisitClock({super.key, required this.visits, required this.builder});

  final List<HomeVisit> visits;
  final Widget Function(BuildContext context, int now) builder;

  @override
  State<VisitClock> createState() => _VisitClockState();
}

class _VisitClockState extends State<VisitClock> {
  int _now = DateTime.now().millisecondsSinceEpoch;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(covariant VisitClock oldWidget) {
    super.didUpdateWidget(oldWidget);
    _schedule();
  }

  void _schedule() {
    if (_timer != null) {
      _timer!.cancel();
      _timer = null;
    }
    final sample = DateTime.now().millisecondsSinceEpoch;
    if (sample != _now) {
      if (mounted) setState(() => _now = sample);
    }
    final next = widget.visits
        .where((visit) => displayStatus(visit, sample) == VisitDisplayStatus.scheduled)
        .map((visit) => visit.time)
        .fold<int?>(null, (value, time) => value == null || time < value ? time : value);
    if (next == null || !mounted) return;
    final delay = (next - sample).clamp(1, 60_000).toInt();
    _timer = Timer(Duration(milliseconds: delay), _schedule);
  }

  @override
  void dispose() {
    if (_timer != null) _timer!.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _now);
}

class VisitReadError extends StatelessWidget {
  const VisitReadError(this.error, {super.key});

  final AuthFailure error;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = switch (error) {
      AuthFailure(status: 403) => l.lk_denied,
      AuthFailure(status: 404) => l.vis_missing,
      AuthFailure(status: 400) => l.vis_invalid,
      AuthFailure(code: 'INVALID_DATE') => l.vis_invalid,
      AuthFailure(problem: AuthProblem.relogin) => l.lk_session,
      AuthFailure(problem: AuthProblem.unauthorized) => l.lk_session,
      _ => l.vis_read_error,
    };
    return LsNotice(text, error: true);
  }
}

class VisitRows extends StatelessWidget {
  const VisitRows({super.key, required this.items, this.select});

  final List<HomeVisit> items;
  final ValueChanged<HomeVisit>? select;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return VisitClock(
      visits: items,
      builder: (context, now) => Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: LivestockVisuals.border),
        ),
        child: Column(
          children: [
            for (var index = 0; index < items.length; index++) ...[
              if (index > 0) const Divider(height: 1, color: LivestockVisuals.border),
              InkWell(
                key: ValueKey('visit_${items[index].id}'),
                onTap: select == null ? null : () => select!(items[index]),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
                  child: Row(
                    children: [
                      LsText(visitTime(context, items[index].time), size: 10, bold: true, color: primaryGreen),
                      const SizedBox(width: 9),
                      VisitStatusDot(displayStatus(items[index], now)),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LsText(
                              (items[index].reason?.trim().isNotEmpty ?? false) ? items[index].reason! : l.lk_visit,
                              size: 11,
                              bold: true,
                            ),
                            LsText(
                              [items[index].animal, items[index].farmer].whereType<String>().join(' · '),
                              size: 9,
                              color: neutralSlate,
                            ),
                          ],
                        ),
                      ),
                      if (select != null) const SvgIcon('visit_chevron_official', size: 17),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class VisitDetailInformation extends StatelessWidget {
  const VisitDetailInformation({
    super.key,
    required this.item,
    required this.vetName,
    this.animalLabel,
    this.activityType,
  });

  final HomeVisit item;
  final String vetName;
  final String? animalLabel;
  final String? activityType;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return VisitClock(
      visits: [item],
      builder: (context, now) {
        final state = displayStatus(item, now);
        final banner = switch (state) {
          VisitDisplayStatus.overdue => const Color(0xFFB84047),
          VisitDisplayStatus.cancelled || VisitDisplayStatus.unknown => const Color(0xFF596572),
          _ => primaryGreenAccent,
        };
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: banner, borderRadius: BorderRadius.circular(18)),
              child: Row(
                children: [
                  Container(
                    width: 53,
                    height: 53,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    alignment: Alignment.center,
                    child: state == VisitDisplayStatus.overdue
                        ? Container(
                            width: 32,
                            height: 32,
                            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                            alignment: Alignment.center,
                            child: LsText('!', size: 20, bold: true, color: banner),
                          )
                        : const SvgIcon('visit_banner_calendar_official', size: 32),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LsText(
                          visitDate(context, item.time, 'EEEE, d MMMM').toUpperCase(),
                          size: 8,
                          bold: true,
                          color: Colors.white,
                        ),
                        LsText(visitTime(context, item.time), size: 28, bold: true, color: Colors.white),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            VisitStatusStrip(state),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: LsText(l.vis_information, bold: true),
            ),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: LivestockVisuals.border),
              ),
              child: Column(
                children: [
                  _VisitInfo(
                    icon: 'visit_animal_official',
                    label: l.vis_animal,
                    value: animalLabel ?? item.animal ?? item.animalId ?? '',
                  ),
                  _VisitInfo(icon: 'visit_person_official', label: l.vis_farmer, value: item.farmer),
                  _VisitInfo(icon: 'visit_vet_official', label: l.lk_veterinarian_role, value: vetName),
                  _VisitInfo(
                    icon: 'visit_reason_official',
                    label: l.vis_reason,
                    value: (item.reason?.trim().isNotEmpty ?? false) ? item.reason! : l.lk_visit,
                    last: activityType == null,
                  ),
                  if (activityType != null)
                    _VisitInfo(
                      icon: 'visit_reason_official',
                      label: l.fv_type,
                      value: activityType!,
                      last: true,
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _VisitInfo extends StatelessWidget {
  const _VisitInfo({required this.icon, required this.label, required this.value, this.last = false});

  final String icon;
  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                SizedBox(width: 25, child: SvgIcon(icon, size: 22)),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LsText(label, size: 10, color: neutralSlate),
                      LsText(value, size: 11, bold: true, color: primaryGreen),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (!last) const Divider(height: 1, color: LivestockVisuals.border),
        ],
      );
}

/// Plain dialog shell matching the `VisitOverlay` scrim pattern.
Future<void> showVisitOverlay(
  BuildContext context, {
  required String title,
  required bool locked,
  required VoidCallback dismiss,
  required Widget content,
  required List<Widget> actions,
  Key? overlayKey,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: !locked,
    barrierColor: Colors.black.withValues(alpha: 0.44),
    builder: (context) => Dialog(
      insetPadding: const EdgeInsets.all(22),
      backgroundColor: Colors.transparent,
      child: Container(
        key: overlayKey,
        constraints: const BoxConstraints(maxWidth: 332, maxHeight: 620),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: poppinsStyle(fontSize: 20, height: 25, fontWeight: FontWeight.w700, color: primaryGreen),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [content],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(children: [for (final action in actions) ...[Expanded(child: action), const SizedBox(width: 9)]]),
          ],
        ),
      ),
    ),
  );
}
