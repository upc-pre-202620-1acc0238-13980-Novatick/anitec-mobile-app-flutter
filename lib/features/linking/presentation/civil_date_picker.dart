import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../../../ui/theme/colors.dart';
import '../../../ui/theme/typography.dart';
import '../../livestock/presentation/livestock_visuals.dart';

/// Port of the Compose `CivilDatePicker` overlay; returns a `yyyy-MM-dd` day.
Future<String?> showCivilDatePicker(
  BuildContext context, {
  required String selection,
  String? maxDate,
  Key? monthKey,
}) {
  return showDialog<String>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.44),
    builder: (context) => _CivilDatePickerDialog(
      selection: selection,
      maxDate: maxDate,
      monthKey: monthKey,
    ),
  );
}

class _CivilDatePickerDialog extends StatefulWidget {
  const _CivilDatePickerDialog({required this.selection, this.maxDate, this.monthKey});

  final String selection;
  final String? maxDate;
  final Key? monthKey;

  @override
  State<_CivilDatePickerDialog> createState() => _CivilDatePickerDialogState();
}

class _CivilDatePickerDialogState extends State<_CivilDatePickerDialog> {
  late int _displayedMonth;
  late final DateTime _today;

  @override
  void initState() {
    super.initState();
    _today = DateTime.now();
    final anchor = _valid(widget.selection) ? widget.selection : _civil(_today);
    _displayedMonth = int.parse(anchor.substring(0, 4)) * 12 + int.parse(anchor.substring(5, 7)) - 1;
  }

  static bool _valid(String value) =>
      RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value) && DateTime.tryParse('${value}T00:00:00Z') != null;

  static String _civil(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final today = _civil(_today);
    final year = _displayedMonth ~/ 12;
    final month = _displayedMonth % 12;
    final first = DateTime.utc(year, month + 1, 1);
    final firstColumn = (first.weekday + 6) % 7;
    final dayCount = DateTime.utc(year, month + 2, 0).day;
    final monthKey = '${year.toString().padLeft(4, '0')}-${(month + 1).toString().padLeft(2, '0')}';
    final previousEnabled = year > 1 || month > 0;
    final nextEnabled =
        (year < 9999 || month < 11) && (widget.maxDate == null || monthKey.compareTo(widget.maxDate!.substring(0, 7)) < 0);
    final weekdays = [for (var column = 0; column < 7; column++) DateTime.utc(2024, 1, 1 + column)];

    return Dialog(
      insetPadding: const EdgeInsets.all(22),
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 332, maxHeight: 620),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l.vis_date,
                textAlign: TextAlign.center,
                style: poppinsStyle(fontSize: 20, height: 25, fontWeight: FontWeight.w700, color: primaryGreen),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  IconButton(
                    key: const ValueKey('vis_month_previous'),
                    tooltip: l.calendar_previous,
                    onPressed: previousEnabled ? () => setState(() => _displayedMonth--) : null,
                    icon: Text(
                      '‹',
                      style: poppinsStyle(fontSize: 22, color: previousEnabled ? primaryGreen : neutralSlate),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      DateFormat.yMMMM(locale).format(first),
                      key: widget.monthKey ?? const ValueKey('calendar_month'),
                      textAlign: TextAlign.center,
                      style: poppinsStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('vis_month_next'),
                    tooltip: l.calendar_next,
                    onPressed: nextEnabled ? () => setState(() => _displayedMonth++) : null,
                    icon: Text(
                      '›',
                      style: poppinsStyle(fontSize: 22, color: nextEnabled ? primaryGreen : neutralSlate),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  for (final day in weekdays)
                    Expanded(
                      child: Text(
                        DateFormat.E(locale).format(day).substring(0, 1),
                        textAlign: TextAlign.center,
                        style: poppinsStyle(fontSize: 9, color: LivestockVisuals.secondary),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              for (var week = 0; week < (firstColumn + dayCount + 6) ~/ 7; week++)
                Row(
                  children: [
                    for (var column = 0; column < 7; column++)
                      _dayCell(l, locale, today, monthKey, week * 7 + column - firstColumn + 1),
                  ],
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    key: const ValueKey('calendar_cancel'),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l.lk_cancel, style: poppinsStyle(fontSize: 13, color: primaryGreen)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dayCell(AppLocalizations l, String locale, String today, String monthKey, int day) {
    if (day < 1 || day > 31) return const Expanded(child: SizedBox(height: 44));
    final monthLast = DateTime.utc(_displayedMonth ~/ 12, _displayedMonth % 12 + 2, 0).day;
    if (day > monthLast) return const Expanded(child: SizedBox(height: 44));
    final civilDay = '$monthKey-${day.toString().padLeft(2, '0')}';
    final isToday = civilDay == today;
    final isSelected = civilDay == widget.selection;
    final enabled = widget.maxDate == null || civilDay.compareTo(widget.maxDate!) <= 0;
    return Expanded(
      child: InkWell(
        key: ValueKey('vis_pick_$civilDay'),
        onTap: enabled ? () => Navigator.of(context).pop(civilDay) : null,
        customBorder: const CircleBorder(),
        child: SizedBox(
          height: 44,
          child: Center(
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: isSelected ? LivestockVisuals.mint : Colors.transparent,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$day',
                    style: poppinsStyle(
                      fontSize: 12,
                      fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                      color: enabled ? LivestockVisuals.ink : neutralGrayDark,
                    ),
                  ),
                  if (isToday)
                    Container(
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(color: primaryGreen, shape: BoxShape.circle),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Port of the Compose `VisitTimePicker` overlay; returns `HH:mm`.
Future<String?> showCivilTimePicker(BuildContext context, String value) {
  return showDialog<String>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.44),
    builder: (_) => _CivilTimePickerDialog(value: value),
  );
}

class _CivilTimePickerDialog extends StatefulWidget {
  const _CivilTimePickerDialog({required this.value});

  final String value;

  @override
  State<_CivilTimePickerDialog> createState() => _CivilTimePickerDialogState();
}

class _CivilTimePickerDialogState extends State<_CivilTimePickerDialog> {
  late final _hour = TextEditingController(text: _part(0));
  late final _minute = TextEditingController(text: _part(1));
  final _hourFocus = FocusNode();
  final _minuteFocus = FocusNode();

  String _part(int index) {
    final parts = widget.value.split(':');
    return parts.length == 2 ? parts[index] : '';
  }

  void _selectOnFocus(FocusNode focus, TextEditingController controller) {
    if (!focus.hasFocus || controller.text.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && focus.hasFocus) {
        controller.selection = TextSelection(
          baseOffset: 0,
          extentOffset: controller.text.length,
        );
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _hourFocus.addListener(() => _selectOnFocus(_hourFocus, _hour));
    _minuteFocus.addListener(() => _selectOnFocus(_minuteFocus, _minute));
  }

  @override
  void dispose() {
    _hourFocus.dispose();
    _minuteFocus.dispose();
    _hour.dispose();
    _minute.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final hour = int.tryParse(_hour.text);
    final minute = int.tryParse(_minute.text);
    final valid = hour != null && hour >= 0 && hour <= 23 &&
        minute != null && minute >= 0 && minute <= 59;
    return Dialog(
      insetPadding: const EdgeInsets.all(22),
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 332),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l.vis_time, style: poppinsStyle(
                fontSize: 20, height: 25, fontWeight: FontWeight.w700, color: primaryGreen,
              )),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _field('vis_hour', l.vis_hour, 'HH', _hour, _hourFocus)),
                  const SizedBox(width: 10),
                  Expanded(child: _field('vis_minute', l.vis_minute, 'MM', _minute, _minuteFocus)),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  TextButton(onPressed: Navigator.of(context).pop, child: Text(l.lk_cancel)),
                  Expanded(
                    child: LsAction(
                      l.vis_choose,
                      primary: true,
                      key: const ValueKey('vis_time_choose'),
                      onPressed: valid ? () => Navigator.of(context).pop(
                        '${_hour.text.padLeft(2, '0')}:${_minute.text.padLeft(2, '0')}',
                      ) : null,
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

  Widget _field(String key, String label, String hint,
      TextEditingController controller, FocusNode focus) => TextField(
    key: ValueKey(key),
    controller: controller,
    focusNode: focus,
    keyboardType: TextInputType.number,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(2),
    ],
    onChanged: (_) => setState(() {}),
    style: poppinsStyle(fontSize: 16, color: neutralDark),
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      hintStyle: poppinsStyle(fontSize: 16, color: neutralGrayDark),
      border: const OutlineInputBorder(),
    ),
  );
}
