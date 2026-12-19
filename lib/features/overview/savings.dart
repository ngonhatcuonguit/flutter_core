import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/art.dart';
import '../../core/ui.dart';
import '../../data/scenario.dart';
import '../editor/inputs.dart';
import 'service_pages.dart';
import 'statement.dart';

const savingsGreen = Color(0xff20bf7a);
const _faint = Color(0xffbababa);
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
    final heading = jp(14, weight: 600);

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
            child: Text(title, style: jp(14), textAlign: TextAlign.center),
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
                            const Art('calculator', 25),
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
                            const Art('svc_history', 26),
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
                        const SizedBox(height: 4),
                        _Offer(
                          icon: const Art('points', 18),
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
                        const SizedBox(height: 19),
                        _Offer(
                          icon: const Art('foreign_flags', 24),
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
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text('金利・ポイントが適用される残高', style: heading),
                              ),
                              _Help('円普通預金残高をもとに表示しています。'),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '円普通預金残高',
                                  style: jp(14, weight: 500),
                                ),
                              ),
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
                    padding: 0,
                  ),
                  const SizedBox(height: 16),
                  _InterestSchedule(nextMonth),
                  const SizedBox(height: 16),
                  Text(
                    '※これまでの獲得額は2025年以降の合計。米ドル利息は付与時の円換算レートで計算\n'
                    '※金利・ポイント付与率は、円普通預金の月中平均残高に適用します。各金利に含まれる年${(base / 100).toStringAsFixed(2)}%（通常分）は、当日の最終残高が1万円以上の場合のみ適用対象です\n'
                    '※金利は通常金利と特別金利の合算。金利、ポイント付与率は税引前・年利率で表示。受取額には20.315%（国税15.315%（復興特別所得税を含む）、地方税5%）の税金がかかります\n'
                    '※ステップアップ円預金の適用金利は現時点の残高を月末まで維持した場合の月中平均残高をもとに表示しています',
                    style: jp(
                      10,
                      color: const Color(0xff909090),
                    ).copyWith(height: 1.5),
                  ),
                  const SizedBox(height: 34),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InterestSchedule extends StatelessWidget {
  const _InterestSchedule(this.month);
  final int month;
  static const days = [1, 8, 15, 20];

  @override
  Widget build(BuildContext context) => Surface(
    Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 9, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 7),
            child: Row(
              children: [
                Expanded(
                  child: Text('今月・来月の付与スケジュール', style: jp(14, weight: 600)),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(44, 44),
                    padding: EdgeInsets.zero,
                    alignment: Alignment.centerRight,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () => showGuide(
                    context,
                    '付与スケジュール',
                    days.map((day) => '取扱予定日　$month月$day日　利息').join('\n'),
                  ),
                  child: Text('詳細', style: jp(14, color: blue, weight: 600)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text('$month月', style: jp(16, color: muted, weight: 600)),
          const SizedBox(height: 9),
          Row(
            children: [
              for (final day in days) ...[
                if (day != days.first) const SizedBox(width: 10),
                Expanded(child: _InterestDay(day)),
              ],
            ],
          ),
        ],
      ),
    ),
    padding: 0,
  );
}

class _InterestDay extends StatelessWidget {
  const _InterestDay(this.day);
  final int day;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) => Surface(
      // 72 × 82 pt on a 375 pt screen. Grow for larger type.
      ConstrainedBox(
        constraints: BoxConstraints(minHeight: bounds.maxWidth * 82 / 72),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('$day', style: jp(20, weight: 650)),
            const SizedBox(height: 6),
            Text('利息', style: jp(11, color: const Color(0xff909090))),
            const SizedBox(height: 4),
          ],
        ),
      ),
      key: Key('interest-day-$day'),
      color: panel,
      padding: 0,
    ),
  );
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
          const SizedBox(height: 7),
          Row(
            children: [
              const Art('step', 24),
              const SizedBox(width: 5),
              Expanded(
                flex: 2,
                child: Text(
                  '条件達成で金利アップ',
                  style: jp(14, color: muted, weight: 700),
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
          const SizedBox(height: 16),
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
          const SizedBox(height: 18),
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
            padding: 8,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Flexible(
                child: Text(
                  '1ヶ月間の平均円預金額が対象',
                  style: jp(11.5, color: muted, weight: 600),
                ),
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
    padding: EdgeInsets.zero,
    alignment: Alignment.centerRight,
    icon: const Art('help', 20),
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
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: foreign ? 42 : 0),
          child: Row(
            children: [
              icon,
              SizedBox(width: foreign ? 4 : 6),
              Expanded(
                flex: 2,
                child: Text(
                  title,
                  style: jp(foreign ? 14 : 12, weight: 600, color: muted),
                ),
              ),
              Flexible(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _Rate(bps, active ? savingsGreen : _faint),
                ),
              ),
            ],
          ),
        ),
        if (foreign) ...[
          const SizedBox(height: 10),
          _Condition('外貨預金口座を開設', active: active),
          const SizedBox(height: 8),
          _Condition('米ドルを預け入れ', active: active, pendingColor: _faint),
          const SizedBox(height: 16),
        ] else
          const SizedBox(height: 15),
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
                  SizedBox(height: foreign ? 13 : 12),
                  FilledButton(
                    onPressed: action,
                    style: FilledButton.styleFrom(
                      textStyle: jp(foreign ? 13 : 11, weight: 600),
                      minimumSize: Size(68, foreign ? 44 : 34),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(button),
                  ),
                ],
              ),
              padding: 12,
            ),
            const Positioned(
              left: 0,
              right: 0,
              top: -15,
              child: Icon(Icons.arrow_drop_up, size: 26, color: Colors.white),
            ),
            if (!foreign)
              for (final right in [false, true])
                for (final small in [false, true])
                  Positioned(
                    left: right ? null : (small ? 36 : -7),
                    right: right ? (small ? 36 : -7) : null,
                    top: small ? -4 : 12,
                    child: Transform.rotate(
                      angle: (small ? .47 : -.36) * (right ? -1 : 1),
                      child: Art('points', small ? 17 : 23),
                    ),
                  ),
          ],
        ),
      ],
    ),
    color: foreign ? panel : const Color(0xffe5f1ff),
  );
}

class _Condition extends StatelessWidget {
  const _Condition(
    this.label, {
    required this.active,
    this.pendingColor = muted,
  });
  final String label;
  final bool active;
  final Color pendingColor;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      CircleAvatar(
        radius: 13,
        backgroundColor: active ? savingsGreen : const Color(0xffe5e5e5),
        child: Art('condition_check', 26, tint: active ? Colors.white : _faint),
      ),
      const SizedBox(width: 16),
      Expanded(
        child: Text(
          label,
          style: jp(14, weight: 500, color: active ? ink : pendingColor),
        ),
      ),
    ],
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
