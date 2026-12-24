import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/ui.dart';
import 'dates.dart';
import '../../core/art.dart';
import '../../data/scenario.dart';

const flowToolbarHeight = 44.0;

double flowContentTop(BuildContext context) =>
    MediaQuery.paddingOf(context).top +
    headerGap(context) +
    flowToolbarHeight +
    1;

class FlowScaffold extends StatelessWidget {
  const FlowScaffold({
    super.key,
    this.body,
    this.title,
    this.help,
    this.showHelp = true,
    this.showDivider = true,
    this.background = Colors.white,
  });
  final Widget? body;
  final String? title;
  final VoidCallback? help;
  final bool showHelp, showDivider;
  final Color background;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: background,
    appBar: PreferredSize(
      preferredSize: Size.fromHeight(
        headerGap(context) + flowToolbarHeight + (showDivider ? 1 : 0),
      ),
      child: ColoredBox(
        color: Colors.white,
        child: Padding(
          padding: EdgeInsets.only(top: headerGap(context)),
          child: flowBar(
            context,
            help: help,
            title: title,
            showHelp: showHelp,
            showDivider: showDivider,
          ),
        ),
      ),
    ),
    body: body,
  );
}

void showGuide(BuildContext context, String title, String details) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (sheet) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: jp(18.3, weight: 625)),
            const SizedBox(height: 16),
            Text(details, style: jp(15).copyWith(height: 1.65)),
            const SizedBox(height: 20),
            ActionButton('閉じる', () => Navigator.pop(sheet), outline: true),
          ],
        ),
      ),
    ),
  );
}

AppBar flowBar(
  BuildContext context, {
  VoidCallback? help,
  String? title,
  bool showHelp = true,
  bool showDivider = true,
}) => AppBar(
  centerTitle: true,
  title: title == null
      ? null
      : Text(title, style: jp(16, weight: 700, color: Colors.black)),
  toolbarHeight: flowToolbarHeight,
  scrolledUnderElevation: 0,
  leading: IconButton(
    key: const Key('close-flow'),
    icon: const Art('close', 23, tint: muted),
    onPressed: () => Navigator.pop(context),
  ),
  actions: [
    if (showHelp)
      IconButton(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        key: const Key('flow-help'),
        onPressed:
            help ??
            () => showGuide(
              context,
              '明細の見方',
              '「期間選択」で表示する日付を絞り込めます。「表示順」で新しい順と古い順を切り替えます。明細の「メモ」を押すと取引内容を確認できます。',
            ),
        icon: const Art('help', 24),
      ),
  ],
  bottom: !showDivider
      ? null
      : const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: line),
        ),
);

// Use the iOS system's tabular numerals for dates, amounts and references.
String? get _numberFont =>
    defaultTargetPlatform == TargetPlatform.iOS ? 'Helvetica Neue' : null;

String _day(String raw) {
  final day = DateTime.parse(raw);
  return '${day.year}/${day.month}/${day.day}';
}

class StatementPage extends StatefulWidget {
  const StatementPage({super.key});
  @override
  State<StatementPage> createState() => _StatementPageState();
}

class _StatementPageState extends State<StatementPage> {
  bool newestFirst = true;
  DateTimeRange? filter;
  Future<void> selectPeriod(Json period) async {
    final first = DateTime.parse(period['from']);
    final last = DateTime.parse(period['to']);
    final range = await showDialog<DateTimeRange>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: .73),
      builder: (_) => PeriodDialog(
        first: first,
        last: last,
        selected: filter ?? DateTimeRange(start: first, end: last),
      ),
    );
    if (!mounted || range == null) return;
    setState(() => filter = range);
  }

  Widget filterAction(Widget icon, String label, VoidCallback onPressed) =>
      TextButton(
        style: _filterStyle,
        onPressed: onPressed,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [icon, const SizedBox(width: 4), Text(label)],
        ),
      );

  final _filterStyle = TextButton.styleFrom(
    foregroundColor: linkBlue,
    textStyle: jp(14),
    minimumSize: const Size(72, 38),
    alignment: Alignment.center,
    padding: const EdgeInsets.symmetric(horizontal: 7),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  );
  @override
  Widget build(BuildContext context) {
    final data = context.watch<ScenarioCubit>().state;
    final period = data.statement;
    final from =
        filter?.start.toIso8601String().split('T').first ?? period['from'];
    final to = filter?.end.toIso8601String().split('T').first ?? period['to'];
    // The running balance always includes entries outside the displayed range.
    final rows = data.ledger.where((e) {
      final date = (e.fields['at'] as String).substring(0, 10);
      return date.compareTo(from) >= 0 && date.compareTo(to) <= 0;
    }).toList();
    return FlowScaffold(
      showDivider: false,
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          key: const Key('statement-scroll'),
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                color: panel,
                alignment: Alignment.center,
                constraints: const BoxConstraints(minHeight: 66),
                child: Text('普通預金取引明細照会', style: jp(18, weight: 625)),
              ),
            ),
            PinnedHeaderSliver(
              child: Container(
                color: Colors.white,
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Transform.translate(
                      offset: const Offset(0, 3),
                      child: Text(
                        "${_day(from)}〜${_day(to)}",
                        style: jp(
                          14,
                        ).copyWith(fontFamily: _numberFont, letterSpacing: 0),
                      ),
                    ),
                    Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        filterAction(
                          AnimatedRotation(
                            duration: motion(context, 180),
                            turns: newestFirst ? 0 : .5,
                            child: const Art('sort', 17),
                          ),
                          '表示順',
                          () => setState(() => newestFirst = !newestFirst),
                        ),
                        filterAction(
                          const Art('calendar', 17),
                          '期間選択',
                          () => selectPeriod(period),
                        ),
                        if (filter != null)
                          TextButton(
                            style: _filterStyle,
                            onPressed: () => setState(() => filter = null),
                            child: const Text('全期間'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: Color(0xffbababa),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList.list(
                children: [
                  if (rows.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 60),
                      child: Center(child: Text('表示する明細はありません')),
                    ),
                  for (final row in newestFirst ? rows.reversed : rows)
                    _Entry(row),
                  const SizedBox(height: 74),
                  Text(
                    '明細の「メモ」から、取引日時・摘要・取引番号と取引後の残高をご確認いただけます。\n\n入金は青色、出金と振込手数料は赤色で表示されます。同じ取引番号でも手数料は別の明細に表示されます。\n\n「期間選択」で日付を指定すると、開始日から終了日までの明細が表示されます。「全期間」で元の表示に戻ります。\n\n「表示順」を切り替えても、各明細の残高はお取引直後の金額です。指定した期間より前のお取引も含まれます。',
                    style: jp(14, color: muted),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry(this.row);
  final AccountEntry row;
  @override
  Widget build(BuildContext context) {
    final f = row.fields;
    final color = row.credit
        ? const Color(0xff2455aa)
        : const Color(0xfffd5c5c);
    return Column(
      children: [
        const SizedBox(height: 18),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: color,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    row.credit ? '入金' : '出金',
                    style: jp(12, color: Colors.white, weight: 380),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Transform.translate(
                    offset: const Offset(0, -1),
                    child: Text(
                      japanTime(f['at']),
                      style: jp(
                        14,
                        color: muted,
                      ).copyWith(fontFamily: _numberFont, letterSpacing: 0),
                    ),
                  ),
                  Text(f['label'], style: jp(14, weight: 600)),
                ],
              ),
            ),
            TextButton(
              style: TextButton.styleFrom(
                alignment: Alignment.topRight,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                minimumSize: const Size(44, 40),
                padding: EdgeInsets.zero,
              ),
              onPressed: () => showGuide(
                context,
                f['label'],
                "${japanTime(f['at'])}\n取引番号：${f['ref']}\n${row.credit ? '入金' : '出金'}：${yen(f['amountYen'])}円\n残高：${yen(row.balance)}円\n\nメモ\n${(f['memo'] as String).isEmpty ? 'メモはありません' : f['memo']}",
              ),
              child: Text('メモ', style: jp(13, color: linkBlue)),
            ),
          ],
        ),
        if ((f['memo'] as String).isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              f['memo'],
              style: jp(13, color: muted),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        const SizedBox(height: 4),
        Align(
          alignment: Alignment.centerRight,
          child: Money(
            yen(f['amountYen']),
            color: color,
            numberFont: _numberFont,
          ),
        ),
        const SizedBox(height: 14),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            "取引番号：${f['ref']}　 残高：${yen(row.balance)}円",
            style: jp(12, color: muted).copyWith(fontFamily: _numberFont),
          ),
        ),
        const SizedBox(height: 9),
        const Divider(height: 1, thickness: 1, color: Color(0xffbababa)),
      ],
    );
  }
}
