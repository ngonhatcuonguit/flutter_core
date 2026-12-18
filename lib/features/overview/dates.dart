import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/ui.dart';

/// All presets use the end of the stored statement, even on a different day.
class PeriodDialog extends StatefulWidget {
  const PeriodDialog({
    required this.first,
    required this.last,
    required this.selected,
    super.key,
  });
  final DateTime first, last;
  final DateTimeRange selected;
  @override
  State<PeriodDialog> createState() => _PeriodDialogState();
}

class _PeriodDialogState extends State<PeriodDialog> {
  late DateTime start = widget.selected.start, end = widget.selected.end;
  DateTime clamp(DateTime date) => date.isBefore(widget.first)
      ? widget.first
      : date.isAfter(widget.last)
      ? widget.last
      : date;

  void change(DateTime value, bool from) {
    setState(() {
      if (from) {
        start = clamp(value);
        if (start.isAfter(end)) end = start;
      } else {
        end = clamp(value);
        if (end.isBefore(start)) start = end;
      }
    });
  }

  Widget dateRow(DateTime date, bool from) {
    final first = widget.first, last = widget.last;
    final firstMonth = date.year == first.year ? first.month : 1;
    final lastMonth = date.year == last.year ? last.month : 12;
    final firstDay = DateUtils.isSameMonth(date, first) ? first.day : 1;
    final lastDay = DateUtils.isSameMonth(date, last)
        ? last.day
        : DateUtils.getDaysInMonth(date.year, date.month);
    void update(int year, int month, int day) {
      final d = math.min(DateUtils.getDaysInMonth(year, month), day);
      change(DateTime(year, month, d), from);
    }

    Widget component(
      int current,
      int min,
      int max,
      String unit,
      ValueChanged<int> select,
    ) {
      return Expanded(
        flex: unit == '年' ? 4 : 3,
        child: Row(
          children: [
            Expanded(
              child: DropdownButton<int>(
                key: Key('period-${from ? "from" : "to"}-$unit'),
                value: current,
                isExpanded: true,
                menuMaxHeight: 310,
                icon: const Icon(
                  Icons.keyboard_arrow_down,
                  size: 16,
                  color: muted,
                ),
                items: [
                  for (int i = min; i <= max; i++)
                    DropdownMenuItem(
                      value: i,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('$i', style: jp(15)),
                      ),
                    ),
                ],
                onChanged: (v) {
                  if (v != null) select(v);
                },
              ),
            ),
            const SizedBox(width: 3),
            Text(unit, style: jp(13)),
            const SizedBox(width: 5),
          ],
        ),
      );
    }

    return Row(
      children: [
        component(
          date.year,
          first.year,
          last.year,
          '年',
          (v) => update(v, date.month, date.day),
        ),
        component(
          date.month,
          firstMonth,
          lastMonth,
          '月',
          (v) => update(date.year, v, date.day),
        ),
        component(
          date.day,
          firstDay,
          lastDay,
          '日',
          (v) => update(date.year, date.month, v),
        ),
      ],
    );
  }

  Future<void> calendar() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: widget.first,
      lastDate: widget.last,
      currentDate: widget.last,
      initialDateRange: DateTimeRange(start: start, end: end),
      helpText: '期間選択',
      saveText: '表示',
      confirmText: '表示',
    );
    if (mounted && picked != null) Navigator.pop(context, picked);
  }

  @override
  Widget build(BuildContext context) {
    final today = widget.last;
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    final presets = [
      ('本日', today, today),
      ('前日', yesterday, yesterday),
      ('1週間前〜本日', DateTime(today.year, today.month, today.day - 7), today),
      ('今月', DateTime(today.year, today.month), today),
      (
        '先月',
        DateTime(today.year, today.month - 1),
        DateTime(today.year, today.month, 0),
      ),
    ];
    Widget preset((String, DateTime, DateTime) item) {
      final (label, from, to) = item;
      final selected = clamp(from) == start && to == end;
      return OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 30),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          side: BorderSide(color: selected ? blue : const Color(0xffc4c4c4)),
          backgroundColor: selected ? const Color(0xffebf5ff) : Colors.white,
        ),
        onPressed: to.isBefore(widget.first)
            ? null
            : () => setState(() {
                start = clamp(from);
                end = to;
              }),
        child: Text(
          label,
          style: jp(
            12,
            color: to.isBefore(widget.first)
                ? const Color(0xffbcbcbc)
                : selected
                ? blue
                : muted,
          ),
        ),
      );
    }

    return Dialog(
      key: const Key('statement-period'),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(child: Text('期間を選択', style: jp(15, weight: 650))),
                IconButton(
                  key: const Key('period-calendar'),
                  tooltip: 'カレンダー',
                  onPressed: calendar,
                  icon: const Icon(
                    Icons.calendar_month_outlined,
                    size: 20,
                    color: blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: presets.take(3).map(preset).toList(),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: presets.skip(3).map(preset).toList(),
            ),
            const SizedBox(height: 14),
            dateRow(start, true),
            const SizedBox(height: 6),
            dateRow(end, false),
            const SizedBox(height: 22),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: ActionButton(
                '照会',
                () => Navigator.pop(
                  context,
                  DateTimeRange(start: start, end: end),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('閉じる', style: jp(14, color: blue)),
            ),
          ],
        ),
      ),
    );
  }
}

Future<DateTime?> transferDay(
  BuildContext context,
  DateTime first,
  DateTime? current,
  String earliest,
) async {
  final last = DateTime(9999, 12, 31);
  final formatter = DateFormat('M月d日（EEEE）', 'ja_JP');
  final dates = [
    first,
    for (int i = 1; i <= 31; i++)
      if (!DateTime(first.year, first.month, first.day + i).isAfter(last))
        DateTime(first.year, first.month, first.day + i),
  ];
  if (current != null && !dates.contains(current)) dates.add(current);
  final index = await showDialog<int>(
    context: context,
    barrierColor: Colors.black38,
    builder: (dialog) => Dialog(
      insetPadding: const EdgeInsets.fromLTRB(30, 0, 30, 24),
      constraints: const BoxConstraints(maxWidth: 250),
      backgroundColor: const Color(0xfff4f4f6),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      child: ListView.separated(
        key: const Key('transfer-dates'),
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: dates.length + 1,
        separatorBuilder: (_, _) =>
            const Divider(height: .5, color: Color(0xffc4c4c6)),
        itemBuilder: (_, i) {
          final calendar = i == dates.length;
          final selected = !calendar && dates[i] == (current ?? first);
          return InkWell(
            key: Key('transfer-date-$i'),
            onTap: () => Navigator.pop(dialog, calendar ? -1 : i),
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 22,
                    child: selected ? const Icon(Icons.check, size: 18) : null,
                  ),
                  Expanded(
                    child: Text(
                      calendar
                          ? 'カレンダーから選択'
                          : i == 0
                          ? earliest
                          : formatter.format(dates[i]),
                      style: jp(15, color: calendar ? blue : ink),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );
  if (index == null || !context.mounted) return null;
  if (index >= 0) return dates[index];
  return showDatePicker(
    context: context,
    initialDate: current ?? first,
    firstDate: first,
    lastDate: last,
    currentDate: first,
    helpText: '振込指定日',
  );
}
