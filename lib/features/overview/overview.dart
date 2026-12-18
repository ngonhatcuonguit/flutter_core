import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/ui.dart';
import '../../core/art.dart';
import '../../data/scenario.dart';
import '../editor/editor.dart';
import '../transfer/transfer.dart';
import 'statement.dart';
import 'feed.dart';
import 'service_pages.dart';
import 'savings.dart';

typedef Service = (String, String);
const services = <Service>[
  ('svc_transfer', '振り込み'),
  ('svc_atm', 'スマホATM'),
  ('svc_history', '取引明細'),
  ('svc_loan', 'カードローン'),
  ('svc_term', '円定期預金'),
  ('svc_debit', 'Visaデビット'),
  ('svc_savings', '預金革命'),
  ('svc_securities', 'PayPay証券'),
  ('svc_exchange', '外貨預金'),
  ('svc_fx', 'FX'),
  ('svc_mortgage', '住宅ローン'),
  ('svc_fund', '投資信託'),
  ('svc_gift', 'キャンペーン'),
  ('svc_welcome', 'Welcome\nPage'),
  ('svc_autodebit', '口座振替'),
  ('svc_direct', 'ペイジー'),
  ('svc_overseas', '海外送金'),
  ('svc_link', 'URL入金'),
  ('svc_fees', '手数料'),
  ('svc_rates', '金利'),
  ('svc_cards', 'ローン'),
  ('svc_chart', 'FX'),
  ('svc_token', 'トークン'),
];

class Overview extends StatefulWidget {
  const Overview({this.loading = false, super.key});
  final bool loading;
  @override
  State<Overview> createState() => _OverviewState();
}

class _OverviewState extends State<Overview> {
  int tab = 0;
  void select(int index) {
    if (index == 3) {
      _openFlow(context, _Flow.savings);
      return;
    }
    if (index == 2) {
      showGuide(context, '支払う', 'お支払いの練習画面です。実際の決済はできません。');
      return;
    }
    setState(() => tab = index);
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<ScenarioCubit>().state;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        minimum: EdgeInsets.only(
          top: MediaQuery.paddingOf(context).top + headerGap(context),
        ),
        child: widget.loading
            ? _Dashboard(data, loading: true)
            : IndexedStack(
                index: tab == 4 ? 2 : tab,
                children: [_Dashboard(data), const _Catalog(), _Account(data)],
              ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Color(0x15000000), blurRadius: 7)],
        ),
        child: SafeArea(
          top: false,
          // A Home-button phone has no bottom inset for the raised centre tab.
          minimum: const EdgeInsets.only(bottom: 14),
          child: SizedBox(
            height:
                50 +
                (MediaQuery.textScalerOf(context).scale(10) - 10).clamp(0, 24),
            child: Row(
              children: [
                for (final (i, item) in const <Service>[
                  ('house', 'ホーム'),
                  ('all', 'すべて'),
                  ('training', '支払う'),
                  ('svc_savings', '預金革命'),
                  ('profile', 'アカウント'),
                ].indexed)
                  Expanded(
                    child: Semantics(
                      selected: i == tab,
                      button: true,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        key: Key('tab-$i'),
                        onTap: () => select(i),
                        onLongPress: i == 4
                            ? () => EditorPage.open(context)
                            : null,
                        child: i == 2
                            ? OverflowBox(
                                minWidth: 0,
                                minHeight: 0,
                                maxHeight: 70,
                                maxWidth: 70,
                                child: Transform.translate(
                                  offset: const Offset(0, -3),
                                  child: Container(
                                    height: 61,
                                    width: 61,
                                    padding: const EdgeInsets.all(6),
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0xff545c76),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black26,
                                          blurRadius: 6,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Image.asset(
                                            'assets/benefits/pay.png',
                                            width: 24,
                                            height: 24,
                                          ),
                                          Text(
                                            item.$2,
                                            style: jp(
                                              10,
                                              color: Colors.white,
                                              weight: 600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(height: 7),
                                  Badge(
                                    isLabelVisible: i == 4 && !widget.loading,
                                    backgroundColor: const Color(0xffef525b),
                                    smallSize: 7,
                                    child: Art(
                                      item.$1,
                                      24,
                                      tint: i == tab ? blue : muted,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Flexible(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        item.$2,
                                        style: jp(
                                          10,
                                          color: i == tab ? linkBlue : muted,
                                          weight: 465,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Dashboard extends StatefulWidget {
  const _Dashboard(this.data, {this.loading = false});
  final bool loading;
  final Scenario data;
  @override
  State<_Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<_Dashboard> {
  bool hidden = false, expanded = true, banner = true;
  final campaigns = GlobalKey();
  final scroll = ScrollController();
  bool nearTop = true;

  @override
  void initState() {
    super.initState();
    scroll.addListener(() {
      if (nearTop != (scroll.offset < 32)) {
        setState(() => nearTop = scroll.offset < 32);
      }
    });
  }

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.data;
    final loading = widget.loading;
    // The initial grid places Visa on row three until the account loads.
    final grid = _Grid(
      items: loading
          ? const [0, 1, 2, 3, 4, 6, 7, 8, 5, 9, 10, 11, 12, 13]
          : List.generate(expanded ? 14 : 4, (i) => i),
    );
    return Stack(
      children: [
        SingleChildScrollView(
          controller: scroll,
          key: const PageStorageKey('dashboard'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 16, 0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Image.asset(
                          'assets/benefits/bank.png',
                          width: 17,
                          height: 17,
                        ),
                        const SizedBox(width: 5),
                        if (loading)
                          const Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Padding(
                                padding: EdgeInsets.only(left: 16),
                                child: Art('copy', 15, tint: muted),
                              ),
                            ),
                          )
                        else
                          Expanded(
                            child: LayoutBuilder(
                              builder: (context, c) {
                                final scaler = MediaQuery.textScalerOf(context);
                                final branch = Text(
                                  s.bankAndBranch,
                                  style: jp(13, weight: 525),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                );
                                final number = InkWell(
                                  key: const Key('copy-account'),
                                  onTap: () async {
                                    await Clipboard.setData(
                                      ClipboardData(
                                        text: s.owner['accountNumber'],
                                      ),
                                    );
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                        ..hideCurrentSnackBar()
                                        ..showSnackBar(
                                          const SnackBar(
                                            content: Text('口座番号をコピーしました'),
                                            duration: Duration(seconds: 1),
                                          ),
                                        );
                                    }
                                  },
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        s.owner['accountNumber'],
                                        style: jp(
                                          15,
                                          weight: 410,
                                        ).copyWith(letterSpacing: .25),
                                      ),
                                      const SizedBox(width: 6),
                                      const Art('copy', 15, tint: muted),
                                    ],
                                  ),
                                );
                                if (c.maxWidth <
                                    scaler.scale(13) * 9 +
                                        scaler.scale(15) * 4.5 +
                                        29) {
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      branch,
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: number,
                                      ),
                                    ],
                                  );
                                }
                                return Row(
                                  children: [
                                    Flexible(child: branch),
                                    const SizedBox(width: 8),
                                    number,
                                  ],
                                );
                              },
                            ),
                          ),
                        IconButton(
                          key: const Key('toggle-balance'),
                          padding: const EdgeInsets.all(3),
                          constraints: const BoxConstraints(
                            minWidth: 44,
                            minHeight: 44,
                          ),
                          onPressed: () => setState(() => hidden = !hidden),
                          icon: CircleAvatar(
                            radius: 17,
                            backgroundColor: panel,
                            child: hidden
                                ? const Icon(
                                    CupertinoIcons.eye_slash,
                                    size: 20,
                                    color: muted,
                                  )
                                : const Art('eye', 21, tint: muted),
                          ),
                        ),
                      ],
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('円普通預金', style: jp(12, weight: 500)),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: AnimatedSwitcher(
                            duration: motion(context, 140),
                            layoutBuilder: (child, previous) => Stack(
                              alignment: Alignment.centerLeft,
                              children: [...previous, ?child],
                            ),
                            child: Money(
                              loading
                                  ? '0'
                                  : hidden
                                  ? '•••••'
                                  : yen(s.balance),
                              size: 30,
                              key: ValueKey(hidden),
                            ),
                          ),
                        ),
                        TextButton(
                          style: TextButton.styleFrom(
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            minimumSize: const Size(60, 37),
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                          ),
                          onPressed: () => showService(
                            context,
                            BalancesPage(hidden: hidden),
                          ),
                          key: const Key('balances'),
                          child: Text(
                            '各種残高 〉',
                            style: jp(13.5, color: linkBlue, weight: 550),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: (MediaQuery.sizeOf(context).height * .1 - 36).clamp(
                  42.0,
                  46.0,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: MediaQuery.disableAnimationsOf(context)
                    ? grid
                    : AnimatedSize(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOutCubic,
                        alignment: Alignment.topCenter,
                        child: grid,
                      ),
              ),
              SizedBox(
                height: 48,
                child: IconButton(
                  key: const Key('toggle-services'),
                  onPressed: () => setState(() => expanded = !expanded),
                  icon: Icon(
                    expanded
                        ? CupertinoIcons.chevron_up
                        : CupertinoIcons.chevron_down,
                    color: blue,
                    size: 16,
                  ),
                ),
              ),
              ColoredBox(
                color: panel,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  child: Column(
                    children: [
                      if (banner && !loading)
                        _card(
                          border: true,
                          Row(
                            children: [
                              const SizedBox(width: 13),
                              Image.asset(
                                'assets/benefits/atm.png',
                                width: 28,
                                height: 33,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  s.home['banner'],
                                  style: jp(12.5, weight: 570),
                                ),
                              ),
                              IconButton(
                                onPressed: () => setState(() => banner = false),
                                icon: const Art('close', 22, tint: muted),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 3),
                        ),
                      SectionLink(
                        '預金革命',
                        () => _openFlow(context, _Flow.savings),
                        key: const Key('more-savings'),
                      ),
                      if (loading)
                        _card(
                          Column(
                            children: [
                              for (final label in [
                                '金利',
                                'ポイント',
                                'これまでの獲得額',
                              ]) ...[
                                if (label != '金利')
                                  const Divider(height: 22, color: line),
                                Row(
                                  children: [
                                    Expanded(child: Text(label, style: jp(14))),
                                    const SizedBox(width: 8),
                                    const Flexible(
                                      child: SizedBox(
                                        width: 130,
                                        height: 22,
                                        child: ColoredBox(color: line),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                          padding: const EdgeInsets.all(16),
                        )
                      else
                        _card(
                          Column(
                            children: [
                              Row(
                                children: [
                                  Text('金利', style: jp(14)),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Row(
                                          children: [
                                            const _CurrencyFlag(japan: false),
                                            const SizedBox(width: 5),
                                            Text(
                                              "${rate(s.home['foreignRateBps'])}%",
                                              style: jp(
                                                17,
                                                weight: 670,
                                                color: muted,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            const _CurrencyFlag(japan: true),
                                            const SizedBox(width: 5),
                                            Text(
                                              "${rate(savingsRateBps(s.home, s.home['averageYen']))}%",
                                              style: jp(
                                                17,
                                                weight: 700,
                                                color: const Color(0xff079775),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 22, color: line),
                              InkWell(
                                onTap: () => _openFlow(context, _Flow.savings),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text('PayPayポイント', style: jp(13)),
                                    ),
                                    Flexible(
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          Image.asset(
                                            'assets/benefits/points.png',
                                            width: 16,
                                          ),
                                          const SizedBox(width: 5),
                                          Flexible(
                                            child: Text(
                                              s.home['points'] == 0
                                                  ? '設定する'
                                                  : "${yen(s.home['points'])} pt",
                                              style: jp(
                                                12,
                                                color: blue,
                                                weight: 600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Divider(height: 22, color: line),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text('これまでの獲得額', style: jp(13.5)),
                                  ),
                                  Flexible(
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: Money(
                                        hidden ? '—' : yen(s.home['earnedYen']),
                                        size: 19,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 11,
                          ),
                        ),
                      if (!loading)
                        DashboardFeed(
                          openStatement: () =>
                              _openFlow(context, _Flow.statement),
                          hidden: hidden,
                          campaigns: campaigns,
                        ),
                      if (!loading)
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('最初に戻る'),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!loading)
          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: IgnorePointer(
              ignoring: !nearTop,
              child: AnimatedOpacity(
                duration: motion(context, 170),
                opacity: nearTop ? 1 : 0,
                child: Center(
                  child: FilledButton.icon(
                    key: const Key('campaign-jump'),
                    onPressed: () {
                      final target = campaigns.currentContext;
                      if (target != null) {
                        Scrollable.ensureVisible(
                          target,
                          duration: motion(context, 430),
                          curve: Curves.easeOutCubic,
                        );
                      }
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: blue,
                      elevation: 6,
                      shadowColor: Colors.black38,
                      minimumSize: const Size(152, 31),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    iconAlignment: IconAlignment.end,
                    icon: const Icon(
                      Icons.keyboard_double_arrow_down,
                      size: 17,
                      color: Colors.white70,
                    ),
                    label: Text(
                      'キャンペーン情報',
                      style: jp(13, color: Colors.white, weight: 600),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

enum _Flow { transfer, statement, savings }

void _openFlow(BuildContext context, _Flow flow) {
  Navigator.push(
    context,
    PageRouteBuilder<void>(
      transitionDuration: motion(
        context,
        flow == _Flow.statement ? 2250 : 1900,
      ),
      reverseTransitionDuration: motion(
        context,
        flow == _Flow.statement ? 1150 : 460,
      ),
      pageBuilder: (_, _, _) => switch (flow) {
        _Flow.transfer => const TransferPage(),
        _Flow.statement => const StatementPage(),
        _Flow.savings => const SavingsPage(),
      },
      transitionsBuilder: (context, animation, _, child) {
        final t = animation.value;
        if (t >= 1) return child;
        final closing = animation.status == AnimationStatus.reverse;
        final veil = closing ? const Interval(0, .5).transform(t) : 1.0;
        final body = Interval(
          closing ? .84 : .94,
          1,
          curve: Curves.easeOutCubic,
        ).transform(t);
        final frame = closing
            ? 0.0
            : Interval(
                flow == _Flow.statement ? .18 : .15,
                .30,
                curve: Curves.easeOutCubic,
              ).transform(t);
        return AbsorbPointer(
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: Colors.white.withValues(alpha: .7 * veil)),
              if (frame > 0)
                FractionalTranslation(
                  translation: Offset(0, 1 - frame),
                  child: const FlowScaffold(),
                ),
              if (body > 0) Opacity(opacity: body, child: child),
              if (t > .005 && (closing || t < .95))
                Opacity(
                  opacity: closing
                      ? (1 - body) * veil
                      : 1 - const Interval(.90, .95).transform(t),
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: closing ? 18 : 18 + frame * 58,
                    ),
                    child: const Center(child: Dots()),
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );
}

class _Grid extends StatelessWidget {
  const _Grid({required this.items, this.grouped = false});
  final List<int> items;
  final bool grouped;
  bool _hasLink(int i) =>
      const {10, 12, 13, 16, 18, 19, 20, 21, 22}.contains(i);
  void open(BuildContext context, int i) {
    if (i == 0) {
      _openFlow(context, _Flow.transfer);
    } else if (i == 2) {
      _openFlow(context, _Flow.statement);
    } else if ([3, 4, 8, 9, 10, 11].contains(i)) {
      showService(context, BalancesPage(loan: i == 3 || i == 10));
    } else if (i == 12) {
      showService(context, const OffersPage());
    } else if (i == 14) {
      showService(context, const ProceduresPage());
    } else if (i == 6 || i == 19) {
      _openFlow(context, _Flow.savings);
    } else {
      outside(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = grouped ? 103.0 : 74.0;
    return LayoutBuilder(
      builder: (context, c) {
        // Measure at the label's size for nonlinear system text scaling.
        final label = MediaQuery.textScalerOf(context).scale(11.2);
        final columns = c.maxWidth >= label * 6.4 * 4
            ? 4
            : c.maxWidth >= label * 5.5 * 3
            ? 3
            : 2;
        return Wrap(
          children: [
            for (final i in items)
              SizedBox(
                width: c.maxWidth / columns,
                child: Semantics(
                  button: true,
                  child: PressScale(
                    onTap: () => open(context, i),
                    key: Key('${grouped ? "all" : "home"}-$i'),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: h),
                      child: Column(
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: grouped ? 58 : 35,
                                height: grouped ? 58 : 35,
                                decoration: BoxDecoration(
                                  color: grouped ? panel : Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Art(services[i].$1, 32),
                              ),
                              if (grouped && _hasLink(i))
                                const Positioned(
                                  right: 0,
                                  bottom: 0,
                                  child: Art('external', 12),
                                ),
                            ],
                          ),
                          SizedBox(height: grouped ? 7 : 3),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 1),
                            child: Text.rich(
                              TextSpan(
                                text: services[i].$2,
                                children: [
                                  if (!grouped && _hasLink(i))
                                    const WidgetSpan(
                                      alignment: PlaceholderAlignment.middle,
                                      child: Padding(
                                        padding: EdgeInsets.only(left: 2),
                                        child: Art('external', 11),
                                      ),
                                    ),
                                ],
                              ),
                              textAlign: TextAlign.center,
                              style: jp(
                                c.maxWidth < 320 ? 10 : 11.2,
                                color: const Color(0xff606060),
                                weight: 570,
                              ).copyWith(height: 1.55),
                            ),
                          ),
                          const SizedBox(height: 5),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

Widget _title(String name, {bool bell = false}) => ConstrainedBox(
  constraints: const BoxConstraints(minHeight: 44),
  child: SizedBox(
    width: double.infinity,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 6),
          child: Text(
            name,
            textAlign: TextAlign.center,
            style: jp(16.6, weight: 650),
          ),
        ),
        if (bell)
          Positioned(
            right: 4,
            child: Builder(
              builder: (context) => IconButton(
                key: const Key('account-bell'),
                onPressed: () =>
                    showService(context, const TransactionNotices()),
                icon: const Badge(
                  backgroundColor: Color(0xffef525b),
                  smallSize: 7,
                  child: Art("bell", 24),
                ),
              ),
            ),
          ),
      ],
    ),
  ),
);

class _Catalog extends StatelessWidget {
  const _Catalog();
  @override
  Widget build(BuildContext context) => Column(
    children: [
      _title('すべて'),
      Expanded(
        child: ListView(
          key: const Key('catalog-scroll'),
          padding: EdgeInsets.zero,
          children: [
            for (final group in const {
              '取引': [0, 1, 2, 5, 14, 15, 16, 17],
              '資産運用': [4, 8, 7, 9, 11],
              'ローン': [3, 10],
              'おトク情報': [6, 12],
              'その他': [18, 19, 13],
              '関連アプリ': [20, 21, 22],
            }.entries) ...[
              Container(
                color: panel,
                padding: const EdgeInsets.symmetric(
                  horizontal: 17,
                  vertical: 12,
                ),
                child: Text(group.key, style: jp(12, weight: 650)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 37, 8, 2),
                child: _Grid(items: group.value, grouped: true),
              ),
            ],
          ],
        ),
      ),
    ],
  );
}

Widget _card(
  Widget child, {
  bool border = false,
  EdgeInsets padding = const EdgeInsets.all(16),
}) => Container(
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(border ? 8 : 12),
    border: border
        ? Border.all(color: const Color(0xffdfdfdf), width: .85)
        : null,
  ),
  padding: padding,
  child: child,
);
Widget _pair(String name, String value) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 4),
  child: Row(
    children: [
      Expanded(
        flex: 2,
        child: Text(name, style: jp(12, color: ink)),
      ),
      const SizedBox(width: 8),
      Expanded(
        flex: 3,
        child: Text(
          value,
          textAlign: TextAlign.right,
          style: jp(15.5, weight: 620).copyWith(letterSpacing: .18),
        ),
      ),
    ],
  ),
);

class _Account extends StatelessWidget {
  const _Account(this.data);
  void openItem(BuildContext context, String label) {
    if (label == '限度額変更') {
      showService(context, const LimitsPage());
      return;
    }
    if (label == 'お手続き') {
      showService(context, const ProceduresPage());
      return;
    }
    if (label == 'ライセンス情報') {
      showLicensePage(
        context: context,
        applicationName: data.launcher['displayName'],
        applicationVersion: data.home['versionLabel'],
      );
      return;
    }
    final text = switch (label) {
      '利用規約' => '研修専用のアプリです。架空の情報だけを入力してください。実際の口座への接続や送金は行いません。',
      'よくあるご質問' =>
        'ホーム画面のアプリアイコンか、下部の「アカウント」を長押しすると設定を変更できます。振り込み画面の「？」で練習する振込先を確認できます。',
      'お問い合わせ' => '設定や練習内容については研修担当者にお問い合わせください。',
      'ログインパターン再登録' => '練習用のパターンは保存されません。次回も自由に描けます。',
      'バージョン' => data.home['versionLabel'] as String,
      _ => null,
    };
    if (text != null) {
      showGuide(context, label, text);
    } else {
      outside(context);
    }
  }

  final Scenario data;
  @override
  Widget build(BuildContext context) {
    final owner = data.owner;
    final privacy = context.watch<HideTraceCubit>();
    return Column(
      children: [
        _title('アカウント', bell: true),
        Expanded(
          child: ColoredBox(
            color: panel,
            child: ListView(
              key: const Key('account-scroll'),
              padding: EdgeInsets.zero,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: _card(
                    Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                "${owner['displayName']} 様",
                                style: jp(16, weight: 700),
                              ),
                            ),
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth:
                                    MediaQuery.sizeOf(context).width * .34,
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xffe1f0fe),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  owner['accountLabel'],
                                  style: jp(11, color: blue, weight: 600),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 9),
                        _pair('銀行コード', data.bank(owner['bankId'])['code']),
                        _pair('支店名 (店番号)', data.bankAndBranch),
                        _pair('口座番号', owner['accountNumber']),
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final item in const [
                              ('promo', 'PayPay', 'PayPayマネーにチャージ可能'),
                              ('svc_securities', 'PayPay証券', '銀行口座からシームレスに入金'),
                            ])
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  child: PressScale(
                                    onTap: () => showGuide(
                                      context,
                                      item.$2,
                                      '${item.$3}。練習画面のためアカウントは連携されません。',
                                    ),
                                    child: Column(
                                      children: [
                                        DecoratedBox(
                                          decoration: BoxDecoration(
                                            color: const Color(0xfff4ab10),
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 1,
                                            ),
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Text(
                                                item.$3,
                                                style: jp(
                                                  9,
                                                  weight: 600,
                                                  color: Colors.white,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Container(
                                          padding: const EdgeInsets.fromLTRB(
                                            9,
                                            8,
                                            6,
                                            8,
                                          ),
                                          decoration: BoxDecoration(
                                            color: panel,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              if (item.$1 == 'promo')
                                                Image.asset(
                                                  'assets/benefits/points.png',
                                                  width: 24,
                                                )
                                              else
                                                Art(item.$1, 25),
                                              const SizedBox(width: 6),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      item.$2,
                                                      style: jp(11.5),
                                                    ),
                                                    Text(
                                                      '連携する',
                                                      style: jp(
                                                        11.5,
                                                        color: blue,
                                                        weight: 575,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const Icon(
                                                CupertinoIcons.chevron_right,
                                                size: 14,
                                                color: muted,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const Divider(height: 34, color: line),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('前回ログイン日時', style: jp(12, color: muted)),
                                  Text(
                                    japanTime(owner['lastLogin']),
                                    style: jp(14, weight: 630),
                                  ),
                                ],
                              ),
                            ),
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth:
                                    MediaQuery.sizeOf(context).width * .32,
                              ),
                              child: FilledButton(
                                onPressed: () => Navigator.pop(context),
                                style: FilledButton.styleFrom(
                                  backgroundColor: blue,
                                  minimumSize: const Size(80, 34),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                ),
                                child: Text(
                                  'ログアウト',
                                  style: jp(12, color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                for (final group in const <String, List<Service>>{
                  '口座管理': [('limits', '限度額変更'), ('forms', 'お手続き')],
                  '設定': [('privacy', 'プライバシー設定'), ('pattern', 'ログインパターン再登録')],
                  'サポート': [('help', 'お問い合わせ'), ('chat', 'よくあるご質問')],
                  'このアプリについて': [
                    ('terms', '利用規約'),
                    ('license', 'ライセンス情報'),
                    ('phone', 'バージョン'),
                  ],
                }.entries)
                  Container(
                    margin: const EdgeInsets.only(bottom: 15),
                    padding: const EdgeInsets.fromLTRB(17, 21, 17, 0),
                    color: Colors.white,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(group.key, style: jp(13, weight: 700)),
                        const SizedBox(height: 8),
                        for (final item in group.value) ...[
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            minLeadingWidth: 22,
                            minTileHeight: item.$2 == 'プライバシー設定' ? 72 : 58,
                            leading: Art(item.$1, 23),
                            title: item.$2 == 'バージョン'
                                ? Wrap(
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: 8,
                                    children: [
                                      Text(item.$2, style: jp(15)),
                                      Text(
                                        data.home['versionLabel'],
                                        style: jp(
                                          13.5,
                                          weight: 580,
                                          color: muted,
                                        ),
                                      ),
                                    ],
                                  )
                                : Text(item.$2, style: jp(15)),
                            subtitle: item.$2 == 'プライバシー設定'
                                ? Text(
                                    'ログインパターンの軌跡を非表示にします。',
                                    style: jp(11, color: muted),
                                  )
                                : null,
                            onTap: item.$2 == 'プライバシー設定'
                                ? () => privacy.setHidden(!privacy.state)
                                : () => openItem(context, item.$2),
                            trailing: item.$2 == 'プライバシー設定'
                                ? CupertinoSwitch(
                                    key: const Key('hide-trace'),
                                    value: privacy.state,
                                    onChanged: privacy.setHidden,
                                  )
                                : item.$2 == 'バージョン'
                                ? null
                                : const Icon(
                                    CupertinoIcons.chevron_right,
                                    size: 15,
                                  ),
                          ),
                          const Divider(height: 1, color: line),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CurrencyFlag extends StatelessWidget {
  const _CurrencyFlag({required this.japan});
  final bool japan;

  @override
  Widget build(BuildContext context) => Container(
    width: 18,
    height: 18,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white,
      border: Border.all(color: line),
    ),
    child: japan
        ? const Center(
            child: Icon(Icons.circle, color: Color(0xffd32638), size: 9),
          )
        : Stack(
            children: [
              Column(
                children: [
                  for (var i = 0; i < 9; i++)
                    Expanded(
                      child: ColoredBox(
                        color: i.isEven
                            ? const Color(0xffd74d56)
                            : Colors.white,
                        child: const SizedBox.expand(),
                      ),
                    ),
                ],
              ),
              const ColoredBox(
                color: navy,
                child: SizedBox.square(
                  dimension: 9,
                  child: Icon(Icons.star, color: Colors.white, size: 6),
                ),
              ),
            ],
          ),
  );
}
