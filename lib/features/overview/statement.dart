import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/ui.dart';
import '../../data/scenario.dart';

const flowToolbarHeight = 40.0;

AppBar flowBar(BuildContext context) => AppBar(
  toolbarHeight: flowToolbarHeight,
  scrolledUnderElevation: 0,
  leading: IconButton(
    key: const Key('close-flow'),
    icon: const Icon(CupertinoIcons.xmark, size: 22, color: muted),
    onPressed: () => Navigator.pop(context),
  ),
  actions: [
    IconButton(
      onPressed: () => outside(context),
      icon: const Icon(CupertinoIcons.question_circle, color: navy, size: 24),
    ),
  ],
  bottom: const PreferredSize(
    preferredSize: Size.fromHeight(1),
    child: Divider(height: 1, color: line),
  ),
);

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
  final _filterStyle = TextButton.styleFrom(
    foregroundColor: blue,
    textStyle: jp(14),
    minimumSize: const Size(72, 39),
    padding: const EdgeInsets.symmetric(horizontal: 7),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  );
  @override
  Widget build(BuildContext context) {
    final data = context.watch<ScenarioCubit>().state;
    final period = data.statement;
    final rows = data.ledger;
    return Scaffold(
      appBar: flowBar(context),
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                color: panel,
                alignment: Alignment.center,
                height: 68,
                child: Text('普通預金取引明細照会', style: jp(18, weight: 700)),
              ),
            ),
            PinnedHeaderSliver(
              child: Container(
                color: Colors.white,
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    Text(
                      "${_day(period['from'])}〜${_day(period['to'])}",
                      style: jp(14),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextButton.icon(
                          style: _filterStyle,
                          onPressed: () =>
                              setState(() => newestFirst = !newestFirst),
                          icon: Icon(
                            newestFirst
                                ? Icons.arrow_drop_down_circle_outlined
                                : Icons.arrow_circle_up_outlined,
                            size: 17,
                          ),
                          label: const Text('表示順'),
                        ),
                        TextButton.icon(
                          style: _filterStyle,
                          onPressed: () => outside(context),
                          icon: const Icon(
                            Icons.calendar_month_outlined,
                            size: 17,
                          ),
                          label: const Text('期間選択'),
                        ),
                      ],
                    ),
                    const Divider(height: 1, color: Color(0xffc3c3c3)),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList.list(
                children: [
                  for (final row in newestFirst ? rows.reversed : rows)
                    _Entry(row),
                  const SizedBox(height: 74),
                  Text(
                    '摘要欄にリンクがある場合、お利息の内訳やお取引内容の明細をご確認いただけます。\n\n入金は青色、出金と振込手数料は赤色で表示されます。\n\nメモや期間の変更はこのデモでは保存されません。',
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
        ? const Color(0xff214c9d)
        : const Color(0xfffd5252);
    return Column(
      children: [
        const SizedBox(height: 18),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 21,
              backgroundColor: color,
              child: Text(
                row.credit ? '入金' : '出金',
                style: jp(12, color: Colors.white),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(japanTime(f['at']), style: jp(13, color: muted)),
                  Text(f['label'], style: jp(14, weight: 650)),
                ],
              ),
            ),
            Text('メモ', style: jp(13, color: blue)),
          ],
        ),
        const SizedBox(height: 7),
        Align(
          alignment: Alignment.centerRight,
          child: Money(yen(f['amountYen']), color: color),
        ),
        const SizedBox(height: 14),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            "取引番号：${f['ref']}　 残高：${yen(row.balance)}円",
            style: jp(12, color: muted),
          ),
        ),
        const SizedBox(height: 10),
        const Divider(height: 1, color: Color(0xffc3c3c3)),
      ],
    );
  }
}
