import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/art.dart';
import '../../core/ui.dart';
import '../../data/scenario.dart';
import '../editor/inputs.dart';
import 'service_pages.dart';
import 'statement.dart';

const savingsGreen = Color(0xff18bc83);
const _faint = Color(0xffb7b9bd);
const _thresholds = [0, 50000, 100000, 1000000];

int _savingsTier(int amount) =>
    _thresholds.lastIndexWhere((threshold) => amount >= threshold);

int savingsRateBps(Json home, int amount) =>
    (home['domesticRateBps'] as int) + 10 * _savingsTier(amount);

class SavingsPage extends StatelessWidget {
  const SavingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<ScenarioCubit>().state;
    final home = data.home;
    final base = home['domesticRateBps'] as int;
    final level = _savingsTier(home['averageYen']);
    final nextMonth = data.businessDay.month % 12 + 1;
    const days = [1, 8, 15, 20];
    final heading = jp(14, weight: 650);

    Widget header(String text, Widget trailing) => Row(
      children: [
        Expanded(flex: 3, child: Text(text, style: heading)),
        const SizedBox(width: 6),
        Flexible(
          flex: 2,
          child: Align(alignment: Alignment.centerRight, child: trailing),
        ),
      ],
    );
    Widget link(String title, Widget icon, VoidCallback action) => TextButton(
      onPressed: action,
      style: TextButton.styleFrom(
        minimumSize: const Size(44, 40),
        backgroundColor: panel,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          icon,
          const SizedBox(width: 8),
          Flexible(
            child: Text(title, style: jp(13.5), textAlign: TextAlign.center),
          ),
        ],
      ),
    );

    return FlowScaffold(
      title: '預金革命',
      background: panel,
      help: () => showGuide(
        context,
        '預金革命',
        '月の平均預金額に応じた金利や、今月の特典を確認できます。金額は練習用の設定に基づきます。',
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          key: const Key('savings-scroll'),
          padding: EdgeInsets.zero,
          children: [
            ColoredBox(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 13, 16, 12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text('これまでの獲得額', style: jp(14))),
                        Flexible(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Money(yen(home['earnedYen']), size: 21),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 14,
                          child: link(
                            '利息シミュレーター',
                            Image.asset(
                              'assets/benefits/calculator.png',
                              width: 22,
                            ),
                            () {
                              showModalBottomSheet<void>(
                                isScrollControlled: true,
                                useSafeArea: true,
                                context: context,
                                builder: (_) => _Simulator(data),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 10,
                          child: link(
                            '獲得履歴',
                            const Art('svc_history', 23),
                            () => showGuide(
                              context,
                              '獲得履歴',
                              "これまでの獲得額　${yen(home['earnedYen'])}円\nPayPayポイント　${yen(home['points'])} pt",
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Surface(
                    Column(
                      children: [
                        header(
                          'ステップアップ円預金',
                          Text(
                            '金利最大年${rate(base + 30)}%',
                            style: jp(11.5, color: blue),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _StepUp(home, level, base),
                        const SizedBox(height: 16),
                        _Offer(
                          icon: Image.asset(
                            'assets/benefits/points.png',
                            width: 18,
                          ),
                          title: 'PayPayポイント',
                          bps: home['pointRateBps'],
                          message: 'PayPayユーザーなら\n利息に加えて毎月ポイントがもらえる',
                          button: 'ポイント受取をはじめる',
                          action: () => showGuide(
                            context,
                            'PayPayポイント',
                            "練習用のポイント残高　${yen(home['points'])} pt\n\nポイントの付与率はデモ設定で変更できます。",
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Surface(
                    Column(
                      children: [
                        header(
                          'ドル＆円${(home['foreignRateBps'] / 100).toStringAsFixed(home['foreignRateBps'] % 100 == 0 ? 0 : 2)}%預金',
                          Text(
                            "金利最大年${rate(home['foreignRateBps'])}%",
                            style: jp(11.5, color: blue),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _Offer(
                          icon: const Art('megaphone', 22),
                          title: '条件達成で金利アップ',
                          bps: home['foreignRateBps'],
                          message: home['foreignYen'] > 0
                              ? '外貨預金残高　${yen(home['foreignYen'])}円相当'
                              : 'まずは外貨預金口座を開設',
                          button: home['foreignYen'] > 0
                              ? '各種残高を見る'
                              : '外貨預金口座を開設する',
                          action: () =>
                              showService(context, const BalancesPage()),
                          foreign: true,
                          active: home['foreignYen'] > 0,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Surface(
                    Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text('金利・ポイントが適用される残高', style: heading),
                            ),
                            _Help('円普通預金残高をもとに表示しています。'),
                          ],
                        ),
                        Row(
                          children: [
                            Expanded(child: Text('円普通預金残高', style: jp(13))),
                            Flexible(
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Money(yen(data.balance), size: 20),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Surface(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text('今月・来月の付与スケジュール', style: heading),
                            ),
                            TextButton(
                              onPressed: () => showGuide(
                                context,
                                '付与スケジュール',
                                days
                                    .map((day) => '取扱予定日　$nextMonth月$day日　利息')
                                    .join('\n'),
                              ),
                              child: Text(
                                '詳細',
                                style: jp(14, color: blue, weight: 600),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '$nextMonth月',
                          style: jp(16, color: muted, weight: 650),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            for (final day in days) ...[
                              if (day != days.first) const SizedBox(width: 10),
                              Expanded(
                                child: Surface(
                                  Column(
                                    children: [
                                      FittedBox(
                                        child: Text(
                                          '$day',
                                          style: jp(20, weight: 650),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text('利息', style: jp(11, color: muted)),
                                    ],
                                  ),
                                  color: panel,
                                  padding: 10,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '※これまでの獲得額は、練習用の設定に基づく合計です。\n※金利・ポイント付与率は円普通預金の月中平均残高に適用する想定です。\n※金利・ポイント付与率は税引前・年利で表示しています。\n※ステップアップ円預金の適用金利は、設定した平均預金額をもとに表示しています。',
                    style: jp(10.5, color: muted).copyWith(height: 1.55),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepUp extends StatelessWidget {
  const _StepUp(this.home, this.level, this.base);
  final Json home;
  final int level, base;
  @override
  Widget build(BuildContext context) {
    final activeRate = base + level * 10;
    return Surface(
      Column(
        children: [
          Row(
            children: [
              Image.asset('assets/benefits/step.png', width: 22),
              const SizedBox(width: 5),
              Expanded(
                flex: 2,
                child: Text(
                  '条件達成で金利アップ',
                  style: jp(13, color: muted, weight: 600),
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _Rate(activeRate, savingsGreen),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (int i = 0; i < 4; i++)
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: _Rate(
                      base + i * 10,
                      i <= level
                          ? savingsGreen
                          : i == level + 1
                          ? muted
                          : _faint,
                      size: 17,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 7),
          SizedBox(
            height: 38,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 11),
                  child: TweenAnimationBuilder<double>(
                    duration: motion(context, 480),
                    curve: Curves.easeOutCubic,
                    tween: Tween(begin: 0, end: level / 3),
                    builder: (_, t, _) => LinearProgressIndicator(
                      value: t,
                      color: savingsGreen,
                      backgroundColor: const Color(0xffe5e7ea),
                      minHeight: 6,
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (int i = 0; i < 4; i++)
                      SizedBox.square(
                        dimension: 22,
                        child: Center(
                          child: Container(
                            height: i == level ? 22 : 16,
                            width: i == level ? 22 : 16,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i <= level
                                  ? savingsGreen
                                  : const Color(0xffd1d5db),
                              boxShadow: i == level
                                  ? const [
                                      BoxShadow(
                                        color: Color(0x4024c58f),
                                        spreadRadius: 7,
                                      ),
                                    ]
                                  : null,
                            ),
                            child: i <= level
                                ? const Icon(
                                    Icons.check_rounded,
                                    color: Colors.white,
                                    size: 15,
                                  )
                                : null,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 13),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final (i, label) in [
                '預金額：',
                '5万円以上',
                '10万円以上',
                '100万円以上',
              ].indexed)
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: jp(
                        11.5,
                        weight: 600,
                        color: i <= level + 1 ? muted : _faint,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Surface(
            Text.rich(
              TextSpan(
                style: jp(11.8, weight: 650),
                children: level == 3
                    ? const [TextSpan(text: '最高金利を達成しました')]
                    : [
                        const TextSpan(text: 'まずは'),
                        TextSpan(
                          text: "${yen(home['nextDepositYen'])}円以上",
                          style: const TextStyle(color: blue),
                        ),
                        const TextSpan(text: 'の預金で0.1%アップ'),
                      ],
              ),
              textAlign: TextAlign.center,
            ),
            padding: 9,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Flexible(
                child: Text('1ヶ月間の平均円預金額が対象', style: jp(11.5, color: muted)),
              ),
              _Help(
                "月の平均預金額　${yen(home['averageYen'])}円\n\n5万円・10万円・100万円の各段階で金利が変わります。",
              ),
            ],
          ),
        ],
      ),
      color: panel,
    );
  }
}

class _Rate extends StatelessWidget {
  const _Rate(this.bps, this.color, {this.size = 23});
  final int bps;
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text.rich(
      TextSpan(
        text: rate(bps),
        style: jp(size, color: color, weight: 700),
        children: [
          TextSpan(
            text: '%',
            style: jp(13, color: color),
          ),
        ],
      ),
    ),
  );
}

class _Help extends StatelessWidget {
  const _Help(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: () => showGuide(context, '預金革命', text),
    icon: const Art('help', 17),
    visualDensity: VisualDensity.compact,
  );
}

class _Offer extends StatelessWidget {
  const _Offer({
    required this.icon,
    required this.title,
    required this.message,
    required this.button,
    required this.action,
    required this.bps,
    this.foreign = false,
    this.active = false,
  });
  final Widget icon;
  final String title, message, button;
  final VoidCallback action;
  final bool foreign, active;
  final int bps;
  @override
  Widget build(BuildContext context) => Surface(
    Column(
      children: [
        Row(
          children: [
            icon,
            const SizedBox(width: 6),
            Expanded(
              flex: 2,
              child: Text(title, style: jp(12, weight: 650, color: muted)),
            ),
            Flexible(
              child: Align(
                alignment: Alignment.centerRight,
                child: _Rate(bps, active ? savingsGreen : _faint),
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),
        if (foreign)
          for (final text in ['外貨預金口座を開設', '米ドルを預け入れ'])
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle,
                    color: active ? savingsGreen : const Color(0xffd9d9dc),
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      text,
                      style: jp(12, color: active ? ink : muted),
                    ),
                  ),
                ],
              ),
            ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Surface(
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: foreign ? 0 : 12),
                    child: Text(
                      message,
                      textAlign: TextAlign.center,
                      style: jp(12, weight: 630),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ActionButton(button, action),
                ],
              ),
              padding: 12,
            ),
            if (!foreign) ...[
              const Positioned(
                left: 0,
                right: 0,
                top: -11,
                child: Icon(Icons.arrow_drop_up, size: 26, color: Colors.white),
              ),
              for (final right in [false, true])
                for (final small in [false, true])
                  Positioned(
                    left: right ? null : (small ? 36 : -7),
                    right: right ? (small ? 36 : -7) : null,
                    top: small ? -4 : 12,
                    child: Transform.rotate(
                      angle: (small ? .47 : -.36) * (right ? -1 : 1),
                      child: Image.asset(
                        'assets/benefits/points.png',
                        width: small ? 16 : 23,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
            ],
          ],
        ),
      ],
    ),
    color: foreign ? panel : const Color(0xffe4f1ff),
  );
}

class _Simulator extends StatefulWidget {
  const _Simulator(this.data);
  final Scenario data;
  @override
  State<_Simulator> createState() => _SimulatorState();
}

class _SimulatorState extends State<_Simulator> {
  late int? amount = widget.data.balance;
  @override
  Widget build(BuildContext context) {
    final value = amount ?? 0;
    final bps = savingsRateBps(widget.data.home, value);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24,
          24,
          24,
          24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('利息シミュレーター', style: jp(17, weight: 650)),
            const SizedBox(height: 24),
            TextFormField(
              key: const Key('simulator-yen'),
              initialValue: '$value',
              keyboardType: TextInputType.number,
              onChanged: (text) =>
                  setState(() => amount = japaneseInteger(text)),
              decoration: InputDecoration(
                labelText: '練習用の預金額',
                suffixText: '円',
                errorText: amount == null ? '9桁以内の金額を入力してください' : null,
              ),
            ),
            const SizedBox(height: 18),
            Text('1年間の利息の目安（年${rate(bps)}%・税引前）', style: jp(13, color: muted)),
            Money(amount == null ? '—' : yen(value * bps ~/ 10000)),
            const SizedBox(height: 20),
            ActionButton('閉じる', () => Navigator.pop(context)),
          ],
        ),
      ),
    );
  }
}
