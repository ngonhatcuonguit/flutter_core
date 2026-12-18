import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/ui.dart';
import '../../core/art.dart';
import '../../data/scenario.dart';
import '../editor/editor.dart';
import 'statement.dart';

void showService(BuildContext context, Widget page) {
  Navigator.push(context, CupertinoPageRoute<void>(builder: (_) => page));
}

class ServicePage extends StatelessWidget {
  const ServicePage(
    this.title,
    this.body, {
    this.footer,
    this.dismissible = false,
    super.key,
  });
  final String title;
  final Widget body;
  final Widget? footer;
  final bool dismissible;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: panel,
    appBar: AppBar(
      leading: IconButton(
        key: const Key('back-service'),
        tooltip: dismissible
            ? MaterialLocalizations.of(context).closeButtonTooltip
            : MaterialLocalizations.of(context).backButtonTooltip,
        onPressed: () => Navigator.pop(context),
        icon: dismissible
            ? const Art('close', 25, tint: muted)
            : const Icon(CupertinoIcons.chevron_left, size: 21),
      ),
      title: Text(title, style: jp(16, weight: 700, color: Colors.black)),
      centerTitle: true,
      toolbarHeight: 44,
      scrolledUnderElevation: 0,
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(.5),
        child: Divider(height: .5, color: line),
      ),
    ),
    body: SafeArea(top: false, bottom: footer == null, child: body),
    bottomNavigationBar: footer == null
        ? null
        : ColoredBox(
            color: Colors.white,
            child: SafeArea(
              top: false,
              child: Padding(padding: const EdgeInsets.all(16), child: footer),
            ),
          ),
  );
}

class Surface extends StatelessWidget {
  const Surface(
    this.child, {
    this.color = Colors.white,
    this.padding = 16,
    super.key,
  });
  final Widget child;
  final Color color;
  final double padding;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: EdgeInsets.all(padding),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(12),
    ),
    child: child,
  );
}

class _Section extends StatelessWidget {
  const _Section(this.heading, this.children);
  final String heading;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Surface(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (heading.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 13),
              child: Text(heading, style: jp(12.75, color: muted, weight: 650)),
            ),
            const Divider(height: 1, thickness: .5, color: line),
          ],
          for (final (i, child) in children.indexed) ...[
            if (i > 0)
              Divider(
                indent: heading.isEmpty ? 8 : 16,
                endIndent: heading.isEmpty ? 8 : 16,
                height: 1,
                thickness: .5,
                color: line,
              ),
            child,
          ],
        ],
      ),
      padding: 0,
    ),
  );
}

const limitTypes = {
  'debitLimit': 'Visaデビット利用限度額',
  'transferLimit': '振込限度額',
  'atmLimit': 'ATM出金限度額',
};

void showLimit(BuildContext context, String field) {
  final s = context.read<ScenarioCubit>().state;
  showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheet) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(limitTypes[field]!, style: jp(17, weight: 650)),
            const SizedBox(height: 16),
            Money(yen(s.home[field])),
            const SizedBox(height: 18),
            Text('練習用の設定値です。「各種残高・限度額」で変更できます。', style: jp(13, color: muted)),
            const SizedBox(height: 16),
            ActionButton('デモ設定を開く', () => EditorPage.open(sheet)),
            TextButton(
              onPressed: () => Navigator.pop(sheet),
              child: const Text('閉じる'),
            ),
          ],
        ),
      ),
    ),
  );
}

class LimitsPage extends StatelessWidget {
  const LimitsPage({super.key});
  @override
  Widget build(BuildContext context) => ServicePage(
    '限度額変更',
    ListView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      children: [
        _Section('', [
          for (final entry in limitTypes.entries)
            _MenuRow('${entry.value}変更', () => showLimit(context, entry.key)),
        ]),
      ],
    ),
    dismissible: true,
  );
}

class _MenuRow extends StatelessWidget {
  const _MenuRow(this.label, this.open, {this.subtitle, this.external = false});
  final String label;
  final String? subtitle;
  final VoidCallback open;
  final bool external;
  @override
  Widget build(BuildContext context) => ListTile(
    minTileHeight: subtitle == null ? 56 : 71,
    contentPadding: const EdgeInsets.only(left: 16, right: 12),
    title: Text(label, style: jp(15, weight: 500)),
    subtitle: subtitle == null
        ? null
        : Text(subtitle!, style: jp(10.25, color: muted, weight: 600)),
    trailing: external
        ? const Art('external', 17, tint: muted)
        : const Art('next', 16),
    onTap: open,
  );
}

class ProceduresPage extends StatelessWidget {
  const ProceduresPage({super.key});
  static const sections = {
    'カード・トークン': ['再発行'],
    '口座自動振替': ['契約申込', '契約照会'],
    'お客さま情報': [
      'お客さま情報の変更',
      'メールアドレスの変更・削除',
      'マイナンバーのアップロード',
      '暗証番号変更',
      '公金受取口座登録・預貯金口座付番申請',
      '口座解約',
    ],
  };
  @override
  Widget build(BuildContext context) => ServicePage(
    'お手続き',
    ListView(
      key: const Key('procedures-list'),
      padding: const EdgeInsets.all(16),
      children: [
        for (final group in sections.entries)
          _Section(group.key, [
            for (final label in group.value)
              _MenuRow(
                label,
                () {
                  if (label == 'お客さま情報の変更') {
                    EditorPage.open(context);
                    return;
                  }
                  showGuide(context, label, switch (label) {
                    '再発行' => 'キャッシュカードやトークンを紛失した場合の手続きです。練習用のため再発行の申請はできません。',
                    '契約照会' => '現在、登録されている口座振替契約はありません。',
                    '契約申込' => '公共料金などの引き落としを設定するメニューです。練習用のため契約は行いません。',
                    _ => 'この画面は手続きの場所を確認するための練習です。個人情報や暗証番号は入力しないでください。',
                  });
                },
                subtitle: label == '再発行' ? 'キャッシュカード・トークン' : null,
                external: label == '口座解約',
              ),
          ]),
      ],
    ),
    dismissible: true,
  );
}

class BalancesPage extends StatefulWidget {
  const BalancesPage({this.hidden = false, this.loan = false, super.key});
  final bool hidden, loan;
  @override
  State<BalancesPage> createState() => _BalancesPageState();
}

class _BalancesPageState extends State<BalancesPage> {
  bool offer = true;
  Widget product(String title, String field, String action, {String? label}) {
    final values = context.watch<ScenarioCubit>().state.home;
    final amount = values[field] as int;
    return _Section(title, [
      Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (label != null) Text(label, style: jp(13, color: muted)),
            if (amount > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Money(widget.hidden ? '•••••' : yen(amount), size: 22),
                ),
              ),
            ActionButton(
              action,
              () => showGuide(
                context,
                title,
                '$actionのご案内です。練習画面のため、口座開設や入出金は行いません。',
              ),
              outline: true,
            ),
            if (field == 'termYen' && offer) ...[
              const SizedBox(height: 14),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xffe6f2ff),
                  borderRadius: BorderRadius.circular(6),
                ),
                padding: const EdgeInsets.only(left: 12),
                child: Row(
                  children: [
                    const Art('megaphone', 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '1年預けると金利${rate(values['campaignRateBps'])}%（税引前）',
                        style: jp(12),
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() => offer = false),
                      icon: const Icon(Icons.close, size: 16),
                    ),
                  ],
                ),
              ),
            ],
            if (field == 'fxYen') ...[
              const SizedBox(height: 18),
              Text('積立', style: jp(13, color: muted)),
              const SizedBox(height: 6),
              ActionButton(
                '口座開設',
                () => showGuide(
                  context,
                  'FX積立',
                  '毎月一定額を積み立てる口座です。練習画面では開設されません。',
                ),
                outline: true,
              ),
            ],
          ],
        ),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) => ServicePage(
    '各種残高',
    DefaultTabController(
      initialIndex: widget.loan ? 1 : 0,
      length: 2,
      child: Column(
        children: [
          Material(
            color: Colors.white,
            child: TabBar(
              labelStyle: jp(14, weight: 600),
              labelColor: blue,
              unselectedLabelColor: muted,
              indicatorColor: blue,
              indicatorSize: TabBarIndicatorSize.tab,
              tabs: const [
                Tab(text: '運用'),
                Tab(text: 'ローン'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                ListView(
                  key: const PageStorageKey('investments'),
                  padding: const EdgeInsets.all(16),
                  children: [
                    product('円定期預金', 'termYen', '預け入れ'),
                    product('外貨預金', 'foreignYen', '口座開設'),
                    product('FX', 'fxYen', '口座開設', label: '一般'),
                    product('投資信託', 'fundYen', '口座開設'),
                  ],
                ),
                ListView(
                  key: const PageStorageKey('loans'),
                  padding: const EdgeInsets.all(16),
                  children: [
                    product('カードローン', 'loanYen', 'ご利用案内'),
                    product('住宅ローン', 'mortgageYen', 'ご利用案内'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
