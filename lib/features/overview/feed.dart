import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/art.dart';
import '../../core/ui.dart';
import '../../data/scenario.dart';
import 'service_pages.dart';
import 'statement.dart';

String _date(String day) {
  final d = DateTime.parse(day);
  return '${d.year}年${d.month}月${d.day}日';
}

class SectionLink extends StatelessWidget {
  const SectionLink(this.label, this.open, {this.compact = false, super.key});
  final String label;
  final VoidCallback open;
  final bool compact;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: open,
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: compact ? 33 : 38),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(label, style: jp(12.5, color: muted, weight: 600)),
          ),
          Flexible(
            child: Text('もっと見る', style: jp(12.5, color: blue, weight: 600)),
          ),
        ],
      ),
    ),
  );
}

class DashboardFeed extends StatefulWidget {
  const DashboardFeed({
    required this.openStatement,
    required this.hidden,
    required this.campaigns,
    super.key,
  });
  final VoidCallback openStatement;
  final bool hidden;
  final GlobalKey campaigns;
  @override
  State<DashboardFeed> createState() => _DashboardFeedState();
}

class _DashboardFeedState extends State<DashboardFeed> {
  bool expanded = true;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<ScenarioCubit>().state;
    final day = s.businessDay;
    final first = DateTime(day.year, day.month - 3);
    final lastDay = DateUtils.getDaysInMonth(first.year, first.month);
    final cutoff = DateTime(first.year, first.month, day.day.clamp(1, lastDay));
    final entries = s.ledger.reversed
        .takeWhile(
          (entry) => !DateTime.parse(
            entry.fields['at'].substring(0, 10),
          ).isBefore(cutoff),
        )
        .take(3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          key: const Key('benefits-toggle'),
          onTap: () => setState(() => expanded = !expanded),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '今月の無料特典',
                    style: jp(13, weight: 600, color: muted),
                  ),
                ),
                AnimatedRotation(
                  turns: expanded ? 0 : .5,
                  duration: motion(context, 210),
                  child: const Padding(
                    padding: EdgeInsets.only(right: 4),
                    child: Art('up', 16, tint: Colors.black),
                  ),
                ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: motion(context, 230),
          alignment: Alignment.topCenter,
          curve: Curves.easeOutCubic,
          child: !expanded ? const SizedBox.shrink() : _FreeBenefits(s.home),
        ),
        const SizedBox(height: 6),
        SectionLink(
          '取引明細',
          widget.openStatement,
          key: const Key('more-statement'),
        ),
        InkWell(
          onTap: widget.openStatement,
          child: Surface(
            entries.isEmpty
                ? Center(
                    child: Text(
                      '直近３ヶ月以内のお取引はありません',
                      style: jp(12.5, color: muted),
                    ),
                  )
                : Column(
                    children: [
                      for (final (i, entry) in entries.indexed) ...[
                        if (i > 0) const Divider(height: 22, color: line),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    japanTime(
                                      entry.fields['at'],
                                    ).split(' ').first,
                                    style: jp(11, color: muted),
                                  ),
                                  Text(
                                    entry.fields['label'],
                                    style: jp(13, weight: 600),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Money(
                                  widget.hidden
                                      ? '—'
                                      : yen(entry.fields['amountYen']),
                                  color: entry.credit
                                      ? const Color(0xff299f63)
                                      : const Color(0xffef5355),
                                  size: 17,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 6),
        SectionLink(
          'おすすめ',
          () => showService(context, const OffersPage()),
          key: widget.campaigns,
        ),
        const _Offers(),
        const SizedBox(height: 6),
        SectionLink(
          'お知らせ',
          () => showService(context, const NewsPage()),
          key: const Key('more-news'),
        ),
        _NewsList(s.newestNews.take(5).toList()),
      ],
    );
  }
}

class _FreeBenefits extends StatelessWidget {
  const _FreeBenefits(this.home);
  final Json home;

  @override
  Widget build(BuildContext context) {
    Widget benefit(String field, String label) => Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: jp(11, color: muted, weight: 500),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text.rich(
              TextSpan(
                text: '${home[field]} ',
                style: jp(
                  17.5,
                  weight: 700,
                  color: Colors.black,
                ).copyWith(height: 1.3),
                children: [
                  TextSpan(
                    text: '回無料',
                    style: jp(13, weight: 500, color: Colors.black),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
    const separator = SizedBox(
      height: 40,
      child: VerticalDivider(width: 16, thickness: 1, color: Color(0xffd1d1d6)),
    );
    return Surface(
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            benefit('freeTransfers', '他行振込'),
            separator,
            benefit('freeDeposits', 'ATM入金'),
            separator,
            benefit('freeWithdrawals', 'ATM出金'),
          ],
        ),
      ),
      padding: 0,
    );
  }
}

class OffersPage extends StatelessWidget {
  const OffersPage({super.key});
  @override
  Widget build(BuildContext context) => ServicePage(
    'キャンペーン情報',
    ListView(
      padding: const EdgeInsets.all(16),
      children: const [_Offers(all: true)],
    ),
  );
}

class _Offers extends StatelessWidget {
  const _Offers({this.all = false});
  final bool all;
  @override
  Widget build(BuildContext context) {
    final home = context.watch<ScenarioCubit>().state.home;
    final width = (MediaQuery.sizeOf(context).width * .425).clamp(144.0, 210.0);
    final items = [
      (
        'lottery',
        home['pointOffer'] as String,
        home['pointUntil'] as String,
        'PayPayポイント　${yen(home['points'])} pt',
      ),
      (
        'deposit',
        home['depositOffer'] as String,
        home['depositUntil'] as String,
        '1年もの　年${rate(home['campaignRateBps'])}%（税引前）',
      ),
      ('atm', 'スマホATM', 'ご利用ガイド', '入金方法を確認する'),
    ];
    final cards = [
      for (final (id, title, until, details) in items)
        SizedBox(
          width: all ? double.infinity : width,
          child: PressScale(
            key: Key('offer-$id'),
            onTap: () => showGuide(context, title, '$details\n$until'),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(
                      label: title,
                      child: AspectRatio(
                        aspectRatio: 318 / 309,
                        child:
                            (id == 'deposit' &&
                                    title == homeOffers['depositOffer'] &&
                                    home['campaignRateBps'] == 170) ||
                                (id == 'lottery' &&
                                    title == homeOffers['pointOffer'])
                            ? Image.asset(
                                'assets/benefits/$id.png',
                                filterQuality: FilterQuality.high,
                                fit: BoxFit.cover,
                              )
                            : _CustomOffer(id, title, details),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 3,
                        horizontal: 4,
                      ),
                      child: Text(
                        until,
                        textAlign: TextAlign.center,
                        style: jp(10, color: muted, weight: 600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
    ];
    if (all) {
      return Column(
        children: [
          for (final card in cards)
            Padding(padding: const EdgeInsets.only(bottom: 16), child: card),
        ],
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final card in cards)
            Padding(padding: const EdgeInsets.only(right: 8), child: card),
        ],
      ),
    );
  }
}

class _CustomOffer extends StatelessWidget {
  const _CustomOffer(this.id, this.title, this.details);
  final String id, title, details;
  @override
  Widget build(BuildContext context) {
    final accent = switch (id) {
      'deposit' => const Color(0xffb86806),
      'lottery' => const Color(0xffcb1648),
      _ => const Color(0xff1c70c3),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accent.withValues(alpha: .12),
            accent.withValues(alpha: .33),
          ],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -30,
            right: -40,
            child: Icon(
              Icons.circle_outlined,
              size: 143,
              color: Colors.white.withValues(alpha: .5),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: Text(
                      title,
                      style: jp(13, color: accent, weight: 700),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Expanded(
                  flex: 2,
                  child: Surface(
                    Column(
                      children: [
                        Art(
                          id == 'deposit'
                              ? 'svc_term'
                              : id == 'lottery'
                              ? 'promo'
                              : 'svc_atm',
                          26,
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              details,
                              style: jp(12, weight: 650),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                    padding: 6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NewsList extends StatelessWidget {
  const _NewsList(this.items, {this.full = false});
  final bool full;
  final List<Json> items;
  @override
  Widget build(BuildContext context) => Surface(
    padding: items.isEmpty ? 14 : 0,
    items.isEmpty
        ? Text('お知らせはありません', style: jp(13, color: muted))
        : Column(
            children: [
              for (final (i, item) in items.indexed) ...[
                if (i > 0 && !full)
                  const Divider(
                    indent: 14,
                    endIndent: 14,
                    height: 1,
                    color: Color(0xffc5c6c9),
                  ),
                InkWell(
                  onTap: () => showService(
                    context,
                    ServicePage(
                      'お知らせ',
                      ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          Surface(
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _date(item['day']),
                                  style: jp(12, color: muted),
                                ),
                                const SizedBox(height: 8),
                                Text(item['title'], style: jp(17, weight: 650)),
                                const Divider(height: 32),
                                Text(
                                  item['body'],
                                  style: jp(14).copyWith(height: 1.75),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: full ? 15 : 9,
                      horizontal: full ? 0 : 14,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _date(item['day']),
                                style: jp(
                                  full ? 13.5 : 11,
                                  color: full ? ink : muted,
                                ),
                              ),
                              if (full) const SizedBox(height: 5),
                              Text(
                                item['title'],
                                style: jp(
                                  full ? 13.3 : 13.6,
                                  weight: 630,
                                ).copyWith(height: full ? 1.6 : 1.7),
                              ),
                            ],
                          ),
                        ),
                        if (!full) ...[
                          const SizedBox(width: 6),
                          const Icon(
                            CupertinoIcons.chevron_right,
                            size: 14,
                            color: Color(0xffbabcbe),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
  );
}

class NewsPage extends StatefulWidget {
  const NewsPage({super.key});
  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  String? year;
  @override
  Widget build(BuildContext context) {
    final news = context.watch<ScenarioCubit>().state.newestNews;
    final years = news.map((n) => (n['day'] as String).substring(0, 4)).toSet();
    return FlowScaffold(
      title: 'お知らせ一覧',
      showHelp: false,
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (years.isNotEmpty)
              Align(
                alignment: Alignment.centerRight,
                child: SizedBox(
                  width: 144,
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: year,
                    hint: Text('年を選択', style: jp(13)),
                    items: [
                      for (final y in ['すべて', ...years])
                        DropdownMenuItem(
                          value: y,
                          child: Text(y == 'すべて' ? y : '$y年', style: jp(14)),
                        ),
                    ],
                    onChanged: (v) =>
                        setState(() => year = v == 'すべて' ? null : v),
                  ),
                ),
              ),
            for (final y in years)
              if (year == null || year == y) ...[
                Center(child: Text('$y年', style: jp(21, weight: 650))),
                const SizedBox(height: 20),
                _NewsList(
                  news.where((n) => n['day'].startsWith(y)).toList(),
                  full: true,
                ),
              ],
            if (news.isEmpty) const _NewsList([]),
          ],
        ),
      ),
    );
  }
}

class TransactionNotices extends StatelessWidget {
  const TransactionNotices({super.key});
  @override
  Widget build(BuildContext context) {
    final data = context.watch<ScenarioCubit>().state;
    final ledger = data.ledger;
    final rows = ledger.reversed.where((r) => r.fields['kind'] == 'debit');
    Iterable<(String, String)> recipientDetails(String id) sync* {
      final person = data.recipient(id);
      yield ('振込先金融機関名', data.personBank(person)['name'] as String);
      yield ('振込先支店名', data.branch(person)['name'] as String);
      yield (
        '預金科目 口座番号',
        "${accountKind(person['accountType'])}　${person['accountNumber']}",
      );
      yield ('受取人名', person['nameKana'] as String);
    }

    return ServicePage(
      '取引に関するお知らせ',
      ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('デモ用の取引情報です。実際の送金は行われません。', style: jp(12, color: muted)),
          const SizedBox(height: 10),
          if (rows.isEmpty) const Surface(Text('お知らせはありません')),
          for (final row in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Surface(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _date(row.fields['at'].substring(0, 10)),
                      style: jp(12, color: muted),
                    ),
                    const SizedBox(height: 6),
                    Text('振り込みのご確認（練習）', style: jp(15, weight: 650)),
                    const Divider(height: 25),
                    for (final (label, value) in [
                      ('受付番号', row.fields['ref']),
                      ('振込日時', japanTime(row.fields['at'])),
                      if (row.fields['recipientId'] case final String id)
                        ...recipientDetails(id)
                      else
                        ('摘要', row.fields['label']),
                      ('振込金額', '${yen(row.fields['amountYen'])}円'),
                      for (final fee in ledger.where(
                        (r) =>
                            r.fields['kind'] == 'fee' &&
                            r.fields['at'] == row.fields['at'] &&
                            r.fields['ref'] == row.fields['ref'],
                      ))
                        ('手数料', '${yen(fee.fields['amountYen'])}円'),
                      if (row.fields['memo'] != '') ('メモ', row.fields['memo']),
                    ])
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 42,
                              child: Text(label, style: jp(13.5)),
                            ),
                            Expanded(
                              flex: 58,
                              child: Text(value, style: jp(14)),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          TextButton(
            onPressed: () => showService(context, const NewsPage()),
            child: const Text('お知らせ一覧'),
          ),
        ],
      ),
      footer: ActionButton('閉じる', () => Navigator.pop(context)),
    );
  }
}
