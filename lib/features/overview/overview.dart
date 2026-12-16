import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/ui.dart';
import '../../data/scenario.dart';
import '../transfer/transfer.dart';
import 'statement.dart';
import 'service_art.dart';

typedef Service = (IconData, String);
const services = <Service>[
  (Icons.account_balance_outlined, '振り込み'),
  (Icons.phone_android_outlined, 'スマホATM'),
  (Icons.history, '取引明細'),
  (Icons.payments_outlined, 'カードローン'),
  (Icons.calendar_month_outlined, '円定期預金'),
  (Icons.credit_card, 'Visaデビット'),
  (Icons.savings_outlined, '預金革命'),
  (Icons.show_chart, '証券'),
  (Icons.attach_money_outlined, '外貨預金'),
  (Icons.currency_exchange, 'FX'),
  (Icons.home_outlined, '住宅ローン'),
  (Icons.account_balance_wallet_outlined, '投資信託'),
  (CupertinoIcons.gift, 'キャンペーン'),
  (Icons.waving_hand_outlined, 'Welcome\nPage'),
  (Icons.receipt_long_outlined, '口座振替'),
  (Icons.qr_code, 'ペイジー'),
  (Icons.public, '海外送金'),
  (Icons.link, 'URL入金'),
  (Icons.currency_yen_rounded, '手数料'),
  (Icons.insights, '金利'),
  (Icons.credit_score, 'ローン'),
  (Icons.candlestick_chart, 'FX'),
  (Icons.verified_user_outlined, 'トークン'),
];

class Overview extends StatefulWidget {
  const Overview({super.key});
  @override
  State<Overview> createState() => _OverviewState();
}

class _OverviewState extends State<Overview> {
  int tab = 0;
  void select(int index) {
    if (index == 2 || index == 3) {
      outside(context);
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
        child: IndexedStack(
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
          child: SizedBox(
            height:
                53 +
                (MediaQuery.textScalerOf(context).scale(10) - 10).clamp(0, 24),
            child: Row(
              children: [
                for (final (i, item) in const <Service>[
                  (CupertinoIcons.house, 'ホーム'),
                  (CupertinoIcons.square_grid_2x2, 'すべて'),
                  (Icons.payment, '支払う'),
                  (Icons.savings_outlined, '預金革命'),
                  (CupertinoIcons.person_circle, 'アカウント'),
                ].indexed)
                  Expanded(
                    child: Semantics(
                      selected: i == tab,
                      button: true,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        key: Key('tab-$i'),
                        onTap: () => select(i),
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
                                      color: Color(0xff525c75),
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
                                          const Icon(
                                            CupertinoIcons.creditcard_fill,
                                            color: Colors.white,
                                            size: 27,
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
                                  Badge(
                                    isLabelVisible: i == 4,
                                    child: Icon(
                                      item.$1,
                                      color: i == tab ? blue : muted,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Flexible(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        item.$2,
                                        style: jp(
                                          10,
                                          color: i == tab ? blue : muted,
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
  const _Dashboard(this.data);
  final Scenario data;
  @override
  State<_Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<_Dashboard> {
  bool hidden = false, expanded = true, banner = true;
  @override
  Widget build(BuildContext context) {
    final s = widget.data;
    final grid = _Grid(items: List.generate(expanded ? 14 : 4, (i) => i));
    return ListView(
      key: const PageStorageKey('dashboard'),
      padding: EdgeInsets.zero,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 16, 0),
          child: Column(
            children: [
              Row(
                children: [
                  Image.asset(trainingLogo, width: 20, height: 20),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            s.bankAndBranch,
                            style: jp(13, weight: 570),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(s.owner['accountNumber'], style: jp(14)),
                        const SizedBox(width: 6),
                        const Icon(Icons.copy_outlined, size: 14, color: muted),
                      ],
                    ),
                  ),
                  IconButton(
                    key: const Key('toggle-balance'),
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.all(3),
                    constraints: const BoxConstraints(
                      minWidth: 40,
                      minHeight: 40,
                    ),
                    onPressed: () => setState(() => hidden = !hidden),
                    icon: CircleAvatar(
                      radius: 17,
                      backgroundColor: panel,
                      child: Icon(
                        hidden ? CupertinoIcons.eye_slash : CupertinoIcons.eye,
                        color: muted,
                        size: 20,
                      ),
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
                        hidden ? '•••••' : yen(s.balance),
                        size: 30,
                        key: ValueKey(hidden),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => outside(context),
                    child: Text(
                      '各種残高 〉',
                      style: jp(13, color: blue, weight: 600),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 36),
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
          height: 44,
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
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              children: [
                if (banner)
                  _card(
                    Row(
                      children: [
                        const SizedBox(width: 13),
                        const Icon(
                          CupertinoIcons.gift_fill,
                          color: Color(0xffdc0842),
                          size: 31,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            s.home['banner'],
                            style: jp(13, weight: 650),
                          ),
                        ),
                        IconButton(
                          onPressed: () => setState(() => banner = false),
                          icon: const Icon(Icons.close, color: muted),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 4),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    children: [
                      Text('預金革命', style: jp(13, weight: 600)),
                      const Spacer(),
                      Text('もっと見る', style: jp(13, weight: 600, color: blue)),
                    ],
                  ),
                ),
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
                                      style: jp(17, weight: 700, color: muted),
                                    ),
                                    const SizedBox(width: 12),
                                    const _CurrencyFlag(japan: true),
                                    const SizedBox(width: 5),
                                    Text(
                                      "${rate(s.home['domesticRateBps'])}%",
                                      style: jp(
                                        17,
                                        weight: 700,
                                        color: const Color(0xff0b9672),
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
                      _pair('ポイント', "${yen(s.home['points'])} pt"),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 11,
                  ),
                ),
                const SizedBox(height: 14),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('最初に戻る'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.items, this.grouped = false});
  final List<int> items;
  final bool grouped;
  void open(BuildContext context, int i) {
    if (i != 0 && i != 2) {
      outside(context);
      return;
    }
    Navigator.push(
      context,
      PageRouteBuilder<void>(
        transitionDuration: motion(context, 820),
        reverseTransitionDuration: motion(context, 470),
        pageBuilder: (_, _, _) =>
            i == 0 ? const TransferPage() : const StatementPage(),
        transitionsBuilder: (context, animation, _, child) {
          final t = animation.value;
          if (t >= 1) return child;
          final closing = animation.status == AnimationStatus.reverse;
          final veil = closing ? const Interval(0, .5).transform(t) : 1.0;
          final body = Interval(
            closing ? .65 : .72,
            1,
            curve: Curves.easeOutCubic,
          ).transform(t);
          final frame = closing ? 0.0 : const Interval(.1, .3).transform(t);
          return AbsorbPointer(
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: Colors.white.withValues(alpha: .7 * veil)),
                if (frame > 0)
                  Opacity(
                    opacity: frame,
                    child: Scaffold(appBar: flowBar(context)),
                  ),
                if (body > 0) Opacity(opacity: body, child: child),
                if (t > .07)
                  Opacity(
                    opacity: (1 - body) * veil,
                    child: const Center(child: Dots()),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final h = grouped ? 103.0 : 77.0;
    return LayoutBuilder(
      builder: (context, c) => Wrap(
        children: [
          for (final i in items)
            SizedBox(
              width: c.maxWidth / 4,
              child: Semantics(
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => open(context, i),
                  key: Key('${grouped ? "all" : "home"}-$i'),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: h),
                    child: Column(
                      children: [
                        Container(
                          width: grouped ? 57 : 35,
                          height: grouped ? 57 : 35,
                          decoration: BoxDecoration(
                            color: grouped ? panel : Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: i < 14
                                ? CustomPaint(
                                    size: Size.square(grouped ? 32 : 31),
                                    painter: ServiceArt(i),
                                  )
                                : Icon(
                                    services[i].$1,
                                    color: i > 19
                                        ? const Color(0xffdc1645)
                                        : navy,
                                    size: 28,
                                  ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 1),
                          child: Text(
                            services[i].$2,
                            textAlign: TextAlign.center,
                            style: jp(
                              c.maxWidth < 320 ? 10 : 11,
                              weight: 465,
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
      ),
    );
  }
}

Widget _title(String name, {bool bell = false}) => SizedBox(
  height: 38,
  child: Stack(
    alignment: Alignment.center,
    children: [
      Center(child: Text(name, style: jp(17, weight: 700))),
      if (bell)
        const Positioned(
          right: 17,
          child: Badge(child: Icon(CupertinoIcons.bell, size: 24, color: navy)),
        ),
    ],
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
                padding: const EdgeInsets.fromLTRB(8, 30, 8, 8),
                child: _Grid(items: group.value, grouped: true),
              ),
            ],
          ],
        ),
      ),
    ],
  );
}

Widget _card(Widget child, {EdgeInsets padding = const EdgeInsets.all(16)}) =>
    Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: padding,
      child: child,
    );
Widget _pair(String name, String value) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 5),
  child: Row(
    children: [
      Text(name, style: jp(12, color: muted)),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          value,
          textAlign: TextAlign.right,
          style: jp(15, weight: 650),
        ),
      ),
    ],
  ),
);

class _Account extends StatelessWidget {
  const _Account(this.data);
  void openItem(BuildContext context, String label) {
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
        '画面上部の「デモ・送金されません」を長押しすると設定を変更できます。振り込み画面の「？」で練習する振込先を確認できます。',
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
                        const SizedBox(height: 13),
                        _pair('銀行コード', data.bank(owner['bankId'])['code']),
                        _pair('支店名 (店番号)', data.bankAndBranch),
                        _pair('口座番号', owner['accountNumber']),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            for (final title in ['ポイント', '証券'])
                              Expanded(
                                child: Container(
                                  margin: const EdgeInsets.all(3),
                                  padding: const EdgeInsets.all(9),
                                  decoration: BoxDecoration(
                                    color: panel,
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        title == 'ポイント'
                                            ? CupertinoIcons.gift_fill
                                            : CupertinoIcons
                                                  .chart_bar_square_fill,
                                        color: const Color(0xffdb2540),
                                        size: 24,
                                      ),
                                      const SizedBox(width: 5),
                                      Flexible(
                                        child: Text(
                                          '$title\n連携する',
                                          style: jp(11, color: navy),
                                        ),
                                      ),
                                    ],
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
                                    style: jp(13, weight: 650),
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
                  '口座管理': [
                    (Icons.price_change_outlined, '限度額変更'),
                    (Icons.account_balance_outlined, 'お手続き'),
                  ],
                  '設定': [
                    (Icons.privacy_tip_outlined, 'プライバシー設定'),
                    (CupertinoIcons.settings, 'ログインパターン再登録'),
                  ],
                  'サポート': [
                    (CupertinoIcons.question_circle, 'お問い合わせ'),
                    (CupertinoIcons.chat_bubble_2, 'よくあるご質問'),
                  ],
                  'このアプリについて': [
                    (CupertinoIcons.doc_text, '利用規約'),
                    (CupertinoIcons.doc, 'ライセンス情報'),
                    (CupertinoIcons.device_phone_portrait, 'バージョン'),
                  ],
                }.entries)
                  Container(
                    margin: const EdgeInsets.only(bottom: 15),
                    padding: const EdgeInsets.fromLTRB(16, 19, 16, 0),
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
                            minTileHeight: 59,
                            leading: Icon(item.$1, color: navy, size: 21),
                            title: Text(item.$2, style: jp(15)),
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
                                ? Text(
                                    data.home['versionLabel'],
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  )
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
