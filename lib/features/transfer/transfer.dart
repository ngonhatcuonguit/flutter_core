import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/ui.dart';
import '../../data/scenario.dart';
import '../overview/statement.dart';

enum _Step { history, banks, branches, account, confirmName, amount }

class TransferPage extends StatefulWidget {
  const TransferPage({super.key});
  @override
  State<TransferPage> createState() => _TransferPageState();
}

/// A local, non-posting rehearsal. No transaction object is ever submitted.
class _TransferPageState extends State<TransferPage> {
  late final scenario = context.read<ScenarioCubit>().state;
  final lookup = TextEditingController();
  final number = TextEditingController();
  final amount = TextEditingController();
  _Step step = _Step.history;
  Json? bank, branch, recipient;
  String type = 'ordinary';
  String? error;
  bool accepted = false, waiting = false;
  int get value => int.tryParse(amount.text) ?? 0;
  bool get valid => value > 0 && value <= scenario.balance;

  @override
  void dispose() {
    lookup.dispose();
    number.dispose();
    amount.dispose();
    super.dispose();
  }

  void clearName() {
    accepted = false;
    recipient = null;
    error = null;
    amount.clear();
  }

  void go(_Step to) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      if (to.index <= _Step.branches.index) {
        lookup.clear();
        number.clear();
        clearName();
        type = 'ordinary';
      }
      step = to;
    });
  }

  void back() {
    switch (step) {
      case _Step.history:
        Navigator.pop(context);
      case _Step.banks:
        go(_Step.history);
      case _Step.branches:
        go(_Step.banks);
      case _Step.account:
        go(_Step.branches);
      case _Step.confirmName:
        clearName();
        go(_Step.account);
      case _Step.amount:
        go(_Step.account);
    }
  }

  void findName() {
    final match = scenario.recipients
        .where(
          (r) =>
              r['bankId'] == bank!['id'] &&
              r['branchCode'] == branch!['code'] &&
              r['accountType'] == type &&
              r['accountNumber'] == number.text,
        )
        .firstOrNull;
    if (match == null) {
      setState(
        () => error = number.text.length < 7 ? '7桁で入力してください' : 'デモデータにありません',
      );
      return;
    }
    accepted = false;
    recipient = match;
    go(_Step.confirmName);
  }

  Future<void> finish() async {
    if (waiting || !valid || !accepted) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => waiting = true);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    go(_Step.history);
    waiting = false;
    final exercise = scenario.exercise;
    await showModalBottomSheet<void>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      barrierColor: Colors.black54,
      backgroundColor: Colors.white,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheet) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 17, 28, 29),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                size: 58,
                color: Color(0xfff19c61),
              ),
              const SizedBox(height: 26),
              Text(
                exercise['errorTitle'],
                textAlign: TextAlign.center,
                style: jp(17, weight: 700),
              ),
              const SizedBox(height: 20),
              Text(
                exercise['errorMessage'],
                textAlign: TextAlign.center,
                style: jp(14, color: muted),
              ),
              const SizedBox(height: 22),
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

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: step == _Step.history && !waiting,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && !waiting) back();
      },
      child: AbsorbPointer(
        absorbing: waiting,
        child: Scaffold(
          appBar: flowBar(context),
          body: SafeArea(
            top: false,
            child: Stack(
              children: [
                Column(
                  children: [
                    Expanded(
                      child: ListView(
                        key: ValueKey(step),
                        padding: EdgeInsets.zero,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        children: [
                          Container(
                            color: panel,
                            alignment: Alignment.center,
                            height: 66,
                            child: Text(
                              step == _Step.confirmName ? '受取人名の確認' : '振り込み',
                              style: jp(18, weight: 700),
                            ),
                          ),
                          switch (step) {
                            _Step.history => history(),
                            _Step.banks => bankPicker(),
                            _Step.branches => branchPicker(),
                            _Step.account => accountForm(),
                            _Step.confirmName => confirm(),
                            _Step.amount => amountForm(),
                          },
                        ],
                      ),
                    ),
                    if (MediaQuery.viewInsetsOf(context).bottom > 0)
                      ColoredBox(
                        color: panel,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => FocusScope.of(context).unfocus(),
                            child: const Text('完了'),
                          ),
                        ),
                      )
                    else if (step != _Step.confirmName)
                      footer(),
                  ],
                ),
                if (waiting)
                  const Positioned.fill(
                    child: ColoredBox(
                      color: Color(0xccffffff),
                      child: Center(child: Dots()),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget footer() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x11000000),
            blurRadius: 14,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: switch (step) {
        _Step.history => ActionButton('新しい振込先', () => go(_Step.banks)),
        _Step.banks ||
        _Step.branches => TextButton(onPressed: back, child: const Text('戻る')),
        _ => Row(
          children: [
            ActionButton('戻る', back, outline: true),
            const SizedBox(width: 12),
            Expanded(
              child: step == _Step.account
                  ? ActionButton('次へ', accepted ? () => go(_Step.amount) : null)
                  : ActionButton('確認へ進む', valid ? finish : null),
            ),
          ],
        ),
      },
    );
  }

  Widget history() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        color: panel,
        padding: const EdgeInsets.fromLTRB(23, 0, 23, 17),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(vertical: 15),
              child: Row(
                children: [
                  for (final item in const [
                    (Icons.receipt_long_outlined, '振込明細'),
                    (Icons.currency_yen, '振込限度額'),
                    (Icons.event_busy_outlined, '予約取消'),
                    (CupertinoIcons.trash, '振込先の削除'),
                  ])
                    Expanded(
                      child: GestureDetector(
                        onTap: () => outside(context),
                        child: Column(
                          children: [
                            Icon(item.$1, size: 27, color: navy),
                            const SizedBox(height: 12),
                            Text(
                              item.$2,
                              textAlign: TextAlign.center,
                              style: jp(11),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            notice('デモ用の振り込みです。実際の送金はありません。'),
          ],
        ),
      ),
      FractionallySizedBox(
        widthFactor: .5,
        child: Container(
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: blue, width: 2)),
          ),
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: Text('履歴', style: jp(14, weight: 600, color: blue)),
        ),
      ),
      for (final id in scenario.recent) recent(scenario.recipient(id)),
    ],
  );

  Widget recent(Json item) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
    title: Text(item['nameKana'], style: jp(15, weight: 650)),
    subtitle: Text(
      "${scenario.bank(item['bankId'])['name']}\n${scenario.branch(item)['name']}\n${accountKind(item['accountType'])}${item['accountNumber']}",
      style: jp(14),
    ),
    trailing: const Icon(CupertinoIcons.chevron_right, size: 14),
    onTap: () => outside(context),
  );

  Widget notice(String text) => Container(
    padding: const EdgeInsets.all(11),
    decoration: BoxDecoration(
      color: const Color(0xffe1f0fe),
      borderRadius: BorderRadius.circular(7),
    ),
    child: Row(
      children: [
        const Icon(Icons.info, color: blue, size: 18),
        const SizedBox(width: 7),
        Expanded(child: Text(text, style: jp(12))),
      ],
    ),
  );

  Widget search(String hint) => CupertinoSearchTextField(
    key: const Key('directory'),
    controller: lookup,
    padding: const EdgeInsets.all(10),
    style: jp(15),
    placeholder: hint,
    placeholderStyle: jp(14, color: muted),
    onChanged: (_) => setState(() {}),
  );
  Widget bankPicker() {
    final q = normalize(lookup.text);
    final filtered = scenario.banks
        .where(
          (b) => [
            b['name'],
            b['code'],
            ...b['aliases'],
          ].any((v) => normalize(v).contains(q)),
        )
        .toList();
    return Padding(
      padding: const EdgeInsets.all(23),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          search('金融機関名で検索'),
          const SizedBox(height: 23),
          Text('主な金融機関', style: jp(16, weight: 700)),
          const SizedBox(height: 18),
          if (filtered.isEmpty) const Text('該当なし'),
          LayoutBuilder(
            builder: (context, c) => Wrap(
              spacing: 8,
              runSpacing: 14,
              children: [
                for (final b in filtered)
                  GestureDetector(
                    onTap: () {
                      bank = b;
                      go(_Step.branches);
                    },
                    child: Container(
                      width: (c.maxWidth - 16) / 3,
                      constraints: const BoxConstraints(minHeight: 112),
                      decoration: BoxDecoration(
                        border: Border.all(color: line, width: 1.4),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.fromLTRB(4, 14, 4, 9),
                      child: Column(
                        children: [
                          Icon(
                            Icons.account_balance_rounded,
                            size: 34,
                            color: const [
                              Colors.red,
                              Colors.teal,
                              Colors.deepOrange,
                              Colors.green,
                              Colors.indigo,
                              Colors.pink,
                              Colors.blue,
                              Colors.redAccent,
                              Colors.lightGreen,
                            ][scenario.banks.indexOf(b)],
                          ),
                          const SizedBox(height: 11),
                          Text(
                            b['name'],
                            textAlign: TextAlign.center,
                            style: jp(11, weight: 650),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget branchPicker() {
    final q = normalize(lookup.text);
    final results = (bank!['branches'] as List).cast<Json>().where(
      (e) =>
          normalize(e['name']).contains(q) || normalize(e['code']).contains(q),
    );
    return Column(
      children: [
        summary(showBranch: false),
        Padding(
          padding: const EdgeInsets.fromLTRB(17, 25, 17, 0),
          child: search('支店名または支店番号で検索'),
        ),
        if (q.isNotEmpty && results.isEmpty)
          const Padding(padding: EdgeInsets.all(24), child: Text('該当なし')),
        if (q.isNotEmpty)
          for (final location in results)
            ListTile(
              title: Text(
                "${location['name']} (${location['code']})",
                style: jp(14),
              ),
              trailing: const Icon(CupertinoIcons.chevron_right, size: 15),
              onTap: () {
                branch = location;
                go(_Step.account);
              },
            ),
      ],
    );
  }

  Widget pair(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Text(label, style: jp(13, color: muted)),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: jp(14, weight: 650),
          ),
        ),
      ],
    ),
  );
  Widget summary({bool showBranch = true, bool full = false}) => Container(
    color: panel,
    padding: const EdgeInsets.fromLTRB(17, 0, 17, 17),
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          pair('金融機関名', bank!['name']),
          if (showBranch) pair('支店名', branch!['name']),
          if (full) ...[
            pair('預金科目・口座番号', '${accountKind(type)}　${number.text}'),
            pair('受取人名', "${recipient!['nameKana']} 様"),
          ],
        ],
      ),
    ),
  );

  Widget accountForm() => Column(
    children: [
      summary(),
      Padding(
        padding: const EdgeInsets.fromLTRB(17, 30, 17, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('預金科目', style: jp(13, color: muted)),
            Wrap(
              spacing: 8,
              children: [
                for (final item in ['ordinary', 'current', 'savings'])
                  ChoiceChip(
                    showCheckmark: false,
                    shape: const StadiumBorder(),
                    label: Text(
                      accountKind(item),
                      style: jp(13, color: item == type ? Colors.white : muted),
                    ),
                    selectedColor: blue,
                    selected: type == item,
                    onSelected: (_) {
                      if (type != item) {
                        setState(() {
                          type = item;
                          clearName();
                        });
                      }
                    },
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Text('口座番号', style: jp(13, color: muted)),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('account-number'),
                    controller: number,
                    keyboardType: TextInputType.number,
                    enableSuggestions: false,
                    autocorrect: false,
                    inputFormatters: [
                      japaneseDigits,
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(7),
                    ],
                    onChanged: (_) => setState(clearName),
                  ),
                ),
                const SizedBox(width: 12),
                ActionButton(
                  '受取人名確認',
                  number.text.isEmpty ? null : findName,
                  outline: true,
                ),
              ],
            ),
            if (error != null) Text(error!, style: jp(13, color: Colors.red)),
            const SizedBox(height: 17),
            if (number.text.isNotEmpty && !accepted)
              notice('練習用の口座番号を入力してください。実際の情報は使用しないでください。'),
            const SizedBox(height: 22),
            Text('受取人名', style: jp(13, color: muted)),
            const SizedBox(height: 13),
            Text(accepted ? recipient!['nameKana'] : '', style: jp(16)),
            const Divider(height: 11),
          ],
        ),
      ),
    ],
  );
  Widget confirm() => Column(
    children: [
      summary(full: true),
      const SizedBox(height: 49),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: SizedBox(
          width: double.infinity,
          child: ActionButton('次へ', () {
            accepted = true;
            go(_Step.account);
          }),
        ),
      ),
      const SizedBox(height: 20),
      TextButton(onPressed: back, child: const Text('戻る')),
    ],
  );
  Widget amountForm() => Column(
    children: [
      summary(full: true),
      Padding(
        padding: const EdgeInsets.fromLTRB(17, 12, 17, 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const Key('amount'),
              controller: amount,
              textAlign: TextAlign.right,
              keyboardType: TextInputType.number,
              style: jp(21),
              inputFormatters: [
                japaneseDigits,
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(9),
              ],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                prefixIcon: Align(
                  widthFactor: 1,
                  alignment: Alignment.centerLeft,
                  child: Text('振込金額', style: jp(13, color: muted)),
                ),
                suffixText: '円',
                hintText: '0',
                errorText: value > scenario.balance ? '残高が不足しています' : null,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: line),
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.all(12),
              child: pair('普通預金残高', '${yen(scenario.balance)}円'),
            ),
            const SizedBox(height: 23),
            Text('振込指定日', style: jp(13, color: muted)),
            const SizedBox(height: 14),
            Text(scenario.exercise['dateLabel'], style: jp(15)),
            const Divider(),
            Text(
              "※ 練習の目安は${yen(scenario.exercise['suggestedYen'])}円です。実際の送金はありません。",
              style: jp(12, color: muted),
            ),
            const SizedBox(height: 23),
            Text('振込人名', style: jp(13, color: muted)),
            const SizedBox(height: 10),
            Text(scenario.owner['senderKana'], style: jp(15)),
            const Divider(color: blue),
          ],
        ),
      ),
    ],
  );
}
