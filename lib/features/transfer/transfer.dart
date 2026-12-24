import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/ui.dart';
import '../../core/art.dart';
import '../../data/scenario.dart';
import '../editor/editor.dart';
import '../overview/statement.dart';
import '../overview/dates.dart';
import '../overview/service_pages.dart';
import 'bank_mark.dart';

enum _Step { history, banks, branches, account, confirmName, amount }

class TransferPage extends StatefulWidget {
  const TransferPage({super.key});
  @override
  State<TransferPage> createState() => _TransferPageState();
}

/// A local, non-posting rehearsal. No transaction object is ever submitted.
class _TransferPageState extends State<TransferPage> {
  late Scenario scenario;
  final lookup = TextEditingController();
  final number = TextEditingController();
  final amount = TextEditingController();
  final amountFocus = FocusNode();
  final senderFocus = FocusNode();
  late final sender = TextEditingController(text: scenario.owner['senderKana']);
  DateTime? scheduled;
  bool fromHistory = false;
  _Step step = _Step.history;
  bool reversing = false;
  Json? bank, branch, recipient;
  String type = 'ordinary';
  String? error;
  bool accepted = false, waiting = false;
  int get value => int.tryParse(amount.text) ?? 0;
  bool get valid =>
      value > 0 &&
      value <= scenario.balance &&
      value <= scenario.home['transferLimit'] &&
      sender.text.trim().isNotEmpty;

  @override
  void dispose() {
    lookup.dispose();
    number.dispose();
    amountFocus.dispose();
    senderFocus.dispose();
    amount.dispose();
    sender.dispose();
    super.dispose();
  }

  void clearName() {
    accepted = false;
    recipient = null;
    error = null;
    amount.clear();
  }

  void go(_Step to) {
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      if (to.index <= _Step.branches.index) {
        lookup.clear();
        number.clear();
        clearName();
        type = 'ordinary';
        fromHistory = false;
        scheduled = null;
        sender.text = scenario.owner['senderKana'];
      }
      reversing = to.index < step.index;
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
        go(fromHistory ? _Step.history : _Step.account);
    }
  }

  void editHistory() => EditorPage.open(context, historyOnly: true);

  void useRecent(Json item) {
    fromHistory = true;
    bank = scenario.personBank(item);
    branch = scenario.branch(item);
    number.text = item['accountNumber'];
    type = item['accountType'];
    // A history row is already a complete recipient in the local scenario.
    // Only a new destination needs the separate name lookup and review.
    recipient = item;
    accepted = true;
    go(_Step.amount);
  }

  void help() {
    final p = fromHistory ? recipient! : scenario.target;
    final instruction = fromHistory
        ? '履歴の振込先を確認し、金額を入力してください。'
        : '口座番号を入力し、「受取人名確認」を押してください。名前を確認したら「次へ」を押して金額の入力に進みます。';
    showGuide(
      context,
      '振り込みの練習',
      "${scenario.personBank(p)['name']}\n${scenario.branch(p)['name']}（${p['branchCode']}）\n${accountKind(p['accountType'])}　${p['accountNumber']}\n${p['nameKana']} 様\n${yen(scenario.exercise['suggestedYen'])}円\n\n$instruction"
          '実際の送金はありません。',
    );
  }

  void shortcut(String title) {
    if (title == '振込明細') {
      Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => const StatementPage()),
      );
      return;
    }
    if (title == '振込限度額') {
      showLimit(context, 'transferLimit');
      return;
    }
    if (title == '振込先の削除') {
      editHistory();
      return;
    }
    showGuide(context, title, '予約中の振り込みはありません。');
  }

  Future<void> chooseDay() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final first = scenario.businessDay;
    final date = await transferDay(
      context,
      first,
      scheduled,
      scenario.exercise['dateLabel'],
    );
    if (date != null && mounted) {
      setState(() => scheduled = date == first ? null : date);
    }
  }

  Future<void> findName() async {
    if (waiting) return;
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
    if (!await showProgress(500) || !mounted) return;
    accepted = false;
    recipient = match;
    go(_Step.confirmName);
  }

  Future<bool> showProgress(int milliseconds) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final delay = motion(context, milliseconds);
    if (delay == Duration.zero) return true;
    setState(() => waiting = true);
    await Future<void>.delayed(delay);
    if (!mounted) return false;
    setState(() => waiting = false);
    return ModalRoute.of(context)?.isCurrent == true;
  }

  Future<void> finish() async {
    if (waiting || !valid || !accepted) return;
    if (!await showProgress(fromHistory ? 1000 : 460) || !mounted) return;
    go(_Step.history);
    final exercise = scenario.exercise;
    await showGeneralDialog<void>(
      context: context,
      barrierColor: Colors.transparent,
      transitionDuration: motion(context, 320),
      transitionBuilder: (context, animation, _, child) {
        final progress = animation.drive(
          CurveTween(curve: Curves.easeOutCubic),
        );
        return Padding(
          padding: EdgeInsets.only(top: flowContentTop(context)),
          child: ClipRect(
            child: Stack(
              fit: StackFit.expand,
              children: [
                FadeTransition(
                  opacity: progress,
                  child: const ColoredBox(
                    key: Key('restriction-backdrop'),
                    color: Color(0xa4000000),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0, 1),
                      end: Offset.zero,
                    ).animate(progress),
                    child: child,
                  ),
                ),
              ],
            ),
          ),
        );
      },
      pageBuilder: (sheet, _, _) => Material(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          top: false,
          child: SizedBox(
            width: double.infinity,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(27, 17, 27, 23),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Art('warning', 54),
                  const SizedBox(height: 30),
                  Text(
                    exercise['errorTitle'],
                    textAlign: TextAlign.center,
                    style: jp(16.5, weight: 650),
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
                    child: Text('閉じる', style: jp(15, weight: 600, color: blue)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    scenario = context.watch<ScenarioCubit>().state;
    return PopScope(
      canPop: step == _Step.history && !waiting,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && !waiting) back();
      },
      child: AbsorbPointer(
        absorbing: waiting,
        child: FlowScaffold(
          help: help,
          background: step == _Step.account || step == _Step.confirmName
              ? panel
              : Colors.white,
          body: SafeArea(
            top: false,
            child: Stack(
              children: [
                Column(
                  children: [
                    Expanded(
                      child: TweenAnimationBuilder<double>(
                        key: ValueKey(step),
                        tween: Tween(begin: 0, end: 1),
                        curve: Curves.easeOutCubic,
                        duration: motion(
                          context,
                          step == _Step.history ? 0 : 260,
                        ),
                        builder: (context, t, body) => Opacity(
                          opacity: t,
                          child: Transform.translate(
                            offset: Offset((reversing ? -22 : 22) * (1 - t), 0),
                            child: body,
                          ),
                        ),
                        child: ListView(
                          padding: EdgeInsets.zero,
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          children: [
                            if (step == _Step.branches &&
                                MediaQuery.viewInsetsOf(context).bottom > 0)
                              const ColoredBox(
                                color: panel,
                                child: SizedBox(height: 6),
                              )
                            else
                              Container(
                                color: panel,
                                alignment: Alignment.center,
                                constraints: BoxConstraints(
                                  minHeight: step == _Step.banks
                                      ? 67
                                      : step == _Step.amount ||
                                            MediaQuery.sizeOf(context).height <
                                                740
                                      ? 65
                                      : 69,
                                ),
                                child: Text(
                                  step == _Step.confirmName
                                      ? '受取人名の確認'
                                      : '振り込み',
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
                    ),
                    if (MediaQuery.viewInsetsOf(context).bottom > 0)
                      keyboardBar()
                    else if (step != _Step.confirmName)
                      footer(),
                  ],
                ),
                if (waiting)
                  const Positioned.fill(
                    child: ColoredBox(
                      key: Key('transfer-wait'),
                      color: Color(0xc4ffffff),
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

  // Attach the toolbar above the platform IME. Keep the same layout on
  // one-field pages, with unavailable directions visibly disabled.
  Widget keyboardBar() => DecoratedBox(
    decoration: const BoxDecoration(
      color: Color(0xffebebed),
      border: Border(top: BorderSide(color: Color(0xffc6c6c8), width: .5)),
    ),
    child: ListenableBuilder(
      listenable: Listenable.merge([amountFocus, senderFocus]),
      builder: (context, _) => Row(
        children: [
          const SizedBox(width: 5),
          IconButton(
            tooltip: '前の項目',
            icon: const Icon(CupertinoIcons.chevron_up, size: 20),
            color: blue,
            disabledColor: const Color(0xffb0b0b4),
            onPressed: step == _Step.amount && senderFocus.hasFocus
                ? () => amountFocus.requestFocus()
                : null,
          ),
          IconButton(
            tooltip: '次の項目',
            icon: const Icon(CupertinoIcons.chevron_down, size: 20),
            color: blue,
            disabledColor: const Color(0xffb0b0b4),
            onPressed: step == _Step.amount && amountFocus.hasFocus
                ? () => senderFocus.requestFocus()
                : null,
          ),
          const Spacer(),
          Flexible(
            child: Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => FocusScope.of(context).unfocus(),
                child: Text('完了', style: jp(16, weight: 600, color: linkBlue)),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget footer() {
    final compact = MediaQuery.sizeOf(context).height < 740;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: compact
            ? 16
            : step == _Step.history
            ? 17
            : 24,
        vertical: step == _Step.banks || step == _Step.branches
            ? 22
            : compact && step.index > _Step.branches.index
            ? 12
            : 23,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x11000000),
            blurRadius: 24,
            offset: Offset(0, -7),
          ),
        ],
      ),
      child: switch (step) {
        _Step.history => ActionButton('新しい振込先', () => go(_Step.banks)),
        _Step.banks || _Step.branches => TextButton(
          onPressed: back,
          child: Text('戻る', style: jp(14, weight: 700, color: blue)),
        ),
        _ => Row(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 76),
              child: ActionButton('戻る', back, outline: true),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: step == _Step.account
                  ? ActionButton('次へ', accepted ? () => go(_Step.amount) : null)
                  : ActionButton('確認へ進む', valid && !waiting ? finish : null),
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
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.only(top: 13, bottom: 12),
              child: Row(
                children: [
                  for (final item in const [
                    ("recent", '振込明細'),
                    ("limit", '振込限度額'),
                    ("cancel", '予約取消'),
                    ("trash", '振込先の削除'),
                  ])
                    Expanded(
                      child: PressScale(
                        onTap: () => shortcut(item.$2),
                        child: Column(
                          children: [
                            Art(item.$1, 32),
                            const SizedBox(height: 8),
                            Text(
                              item.$2,
                              textAlign: TextAlign.center,
                              style: jp(11, weight: 700, color: muted),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (scenario.banks.first['name'] == referenceBanks.first)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xffe5f1ff),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Art('megaphone', 20),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text.rich(
                        TextSpan(
                          text: 'PayPay銀行宛の振り込みは',
                          style: jp(12, weight: 700),
                          children: const [
                            TextSpan(
                              text: '何度でも無料',
                              style: TextStyle(color: blue),
                            ),
                            TextSpan(text: 'です'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              notice('練習用の振り込みです。手数料はかかりません。'),
          ],
        ),
      ),
      Row(
        children: [
          Expanded(
            child: Container(
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: blue, width: 2)),
              ),
              padding: const EdgeInsets.symmetric(vertical: 13),
              child: Text('履歴', style: jp(14, weight: 600, color: blue)),
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                key: const Key('edit-history'),
                onPressed: editHistory,
                child: Text('追加・編集', style: jp(14, color: linkBlue)),
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      for (final id in scenario.recent) ...[
        recent(scenario.recipient(id)),
        const Divider(indent: 12, endIndent: 12, height: 1, color: line),
      ],
    ],
  );

  Widget recent(Json item) => ListTile(
    key: Key('history-${item["id"]}'),
    contentPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 9),
    title: Text(item['nameKana'], style: jp(15, weight: 620)),
    subtitle: Text(
      "${scenario.personBank(item)['name']}\n${scenario.branch(item)['name']}\n${accountKind(item['accountType'])}${item['accountNumber']}",
      style: jp(14.5).copyWith(height: 1.5),
    ),
    trailing: const Icon(CupertinoIcons.chevron_right, size: 14, color: muted),
    onTap: () => useRecent(item),
  );

  Widget notice(String text, {bool info = false}) => Container(
    padding: EdgeInsets.symmetric(
      horizontal: info ? 16 : 12,
      vertical: info ? 13 : 8,
    ),
    decoration: BoxDecoration(
      color: info ? const Color(0xffe1f0fe) : const Color(0xffe0eefd),
      borderRadius: BorderRadius.circular(info ? 8 : 5),
    ),
    child: Row(
      crossAxisAlignment: info
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        info ? const Art('info', 17) : const Art('megaphone', 18),
        const SizedBox(width: 7),
        Expanded(
          child: Text(text, style: info ? jp(13.5) : jp(12, weight: 525)),
        ),
      ],
    ),
  );

  Widget search(String hint) => CupertinoSearchTextField(
    key: const Key('directory'),
    controller: lookup,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8.5),
    backgroundColor: panel,
    autocorrect: false,
    style: jp(15),
    placeholder: hint,
    prefixIcon: const Icon(CupertinoIcons.search, size: 20, color: muted),
    placeholderStyle: jp(15, color: const Color(0xff909090), weight: 425),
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
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          search('金融機関名で検索'),
          const SizedBox(height: 24),
          Text('主な金融機関', style: jp(16, weight: 600)),
          const SizedBox(height: 18),
          if (filtered.isEmpty) const Text('該当なし'),
          LayoutBuilder(
            builder: (context, c) {
              final label = MediaQuery.textScalerOf(context).scale(11);
              final columns = ((c.maxWidth + 8) / (label * 6 + 16))
                  .floor()
                  .clamp(1, 3);
              return Column(
                children: [
                  for (
                    var first = 0;
                    first < filtered.length;
                    first += columns
                  ) ...[
                    if (first > 0) const SizedBox(height: 16),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var col = 0; col < columns; col++) ...[
                            if (col > 0) const SizedBox(width: 8),
                            Expanded(
                              child: first + col < filtered.length
                                  ? bankTile(filtered[first + col])
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget bankTile(Json b) {
    final name = b['name'] as String;
    // The directory uses two lines for the two long wordmarks. Keep the
    // unbroken name in the selected bank, search index and accessibility label.
    final label = switch (name) {
      'GMOあおぞらネット銀行' => 'GMOあおぞら\nネット銀行',
      'ドコモSMTBネット銀行' => 'ドコモSMTB\nネット銀行',
      _ => name,
    };
    return PressScale(
      key: Key('bank-tile-${b["id"]}'),
      onTap: () {
        bank = b;
        go(_Step.branches);
      },
      child: Container(
        constraints: const BoxConstraints(minHeight: 109),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xffdfdfdf)),
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.fromLTRB(4, 22, 4, 15),
        child: Column(
          children: [
            BankMark.named[name] ?? BankMark(scenario.banks.indexOf(b)),
            const SizedBox(height: 11),
            Text(
              label,
              semanticsLabel: name,
              textAlign: TextAlign.center,
              style: jp(10.25, weight: 650).copyWith(height: 1.46),
            ),
          ],
        ),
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
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        summary(showBranch: false),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 30, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('支店名または支店番号で検索', style: jp(12, color: muted, weight: 500)),
              TextField(
                key: const Key('directory'),
                controller: lookup,
                autofocus: MediaQuery.sizeOf(context).height >= 740,
                textInputAction: TextInputAction.go,
                onSubmitted: (_) =>
                    FocusManager.instance.primaryFocus?.unfocus(),
                style: jp(17),
                cursorColor: blue,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: blue, width: 2),
                  ),
                  suffixIconConstraints: const BoxConstraints(
                    minHeight: 42,
                    minWidth: 24,
                  ),
                  suffixIcon: lookup.text.isEmpty
                      ? MediaQuery.viewInsetsOf(context).bottom > 0
                            ? null
                            : const Icon(
                                CupertinoIcons.xmark_circle_fill,
                                size: 18,
                                color: Color(0xffbbbbbb),
                              )
                      : IconButton(
                          tooltip: 'クリア',
                          onPressed: () => setState(lookup.clear),
                          icon: const Icon(
                            CupertinoIcons.xmark_circle_fill,
                            size: 18,
                            color: Color(0xffaaaaaa),
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
        if (q.isNotEmpty && results.isEmpty)
          const Padding(padding: EdgeInsets.all(24), child: Text('該当なし')),
        if (q.isNotEmpty)
          for (final location in results)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 17),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: line)),
              ),
              child: ListTile(
                contentPadding: const EdgeInsetsDirectional.only(end: 10),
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
            ),
      ],
    );
  }

  Widget pair(String label, String value) => Padding(
    padding: EdgeInsets.symmetric(vertical: step == _Step.confirmName ? 7 : 5),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final confirming = step == _Step.confirmName;
        final title = Text(
          label,
          style: jp(
            confirming ? 12.5 : 13.6,
            color: confirming && label == "受取人名" ? navy : muted,
          ),
        );
        final content = Text(
          value,
          textAlign: TextAlign.right,
          style: jp(
            14.5,
            color: confirming && label == '受取人名' ? navy : ink,
            weight: label == "普通預金残高" ? 425 : 580,
          ),
        );
        // Reserve enough width for the longest field label. At larger font
        // scales the value gets its own line, including the full account type.
        if (constraints.maxWidth <
            MediaQuery.textScalerOf(context).scale(13.6) * 18.5) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [title, const SizedBox(height: 3), content],
          );
        }
        return Row(
          children: [
            // Give the bank name the space left by its short, fixed label.
            if (label == '金融機関名') title else Expanded(flex: 9, child: title),
            const SizedBox(width: 5),
            Expanded(flex: 11, child: content),
          ],
        );
      },
    ),
  );

  Widget summary({bool showBranch = true, bool full = false}) => Container(
    color: panel,
    padding: step == _Step.confirmName
        ? const EdgeInsets.fromLTRB(25, 0, 25, 25)
        : step == _Step.branches
        ? const EdgeInsets.fromLTRB(16, 0, 16, 17)
        : const EdgeInsets.fromLTRB(17, 0, 17, 17),
    child: Container(
      padding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: step == _Step.confirmName || step == _Step.branches
            ? 11.5
            : 13,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: step == _Step.confirmName
            ? const [
                BoxShadow(
                  color: Color(0x16000000),
                  blurRadius: 6,
                  offset: Offset(0, 1),
                ),
              ]
            : null,
      ),
      child: Column(
        children: [
          pair('金融機関名', recipient?['bankName'] ?? bank!['name']),
          if (showBranch)
            pair('支店名', recipient?['branchName'] ?? branch!['name']),
          if (full) ...[
            pair('預金科目・口座番号', '${accountKind(type)}　${number.text}'),
            pair(
              '受取人名',
              step == _Step.confirmName
                  ? recipient!['nameKana']
                  : "${recipient!['nameKana']} 様",
            ),
          ],
        ],
      ),
    ),
  );

  Widget accountForm() => ColoredBox(
    color: Colors.white,
    child: Column(
      children: [
        summary(),
        Padding(
          padding: const EdgeInsets.fromLTRB(17, 32, 17, 31),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('預金科目', style: jp(13, color: muted)),
              Wrap(
                spacing: 8,
                children: [
                  for (final item in ['ordinary', 'current', 'savings'])
                    ChoiceChip(
                      side: BorderSide(
                        color: type == item ? blue : const Color(0xffbcbcbc),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      showCheckmark: false,
                      shape: const StadiumBorder(),
                      label: Text(
                        accountKind(item),
                        style: jp(
                          13,
                          color: item == type ? Colors.white : muted,
                        ),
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
              const SizedBox(height: 16),
              Text('口座番号', style: jp(13, color: muted)),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('account-number'),
                      controller: number,
                      scrollPadding: const EdgeInsets.only(bottom: 100),
                      style: jp(17),
                      decoration: const InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 10),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Color(0xffbdbdbd)),
                        ),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: blue, width: 2),
                        ),
                      ),
                      keyboardType: TextInputType.number,
                      enableSuggestions: false,
                      autocorrect: false,
                      inputFormatters: [
                        japaneseDigits,
                        LengthLimitingTextInputFormatter(7),
                      ],
                      onChanged: (_) => setState(clearName),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: MediaQuery.sizeOf(context).width >= 360
                          ? 123
                          : 100,
                      maxWidth: MediaQuery.sizeOf(context).width * .47,
                    ),
                    child: ActionButton(
                      '受取人名確認',
                      number.text.isEmpty ? null : findName,
                      outline: true,
                    ),
                  ),
                ],
              ),
              if (error != null) Text(error!, style: jp(13, color: Colors.red)),
              if (number.text.isNotEmpty && !accepted)
                const SizedBox(height: 17),
              if (number.text.isNotEmpty && !accepted)
                notice('練習用の口座番号を入力してください。実際の情報は使用しないでください。', info: true),
              const SizedBox(height: 22),
              Text('受取人名', style: jp(13, color: muted)),
              const SizedBox(height: 13),
              Text(accepted ? recipient!['nameKana'] : '', style: jp(16)),
              Divider(height: 11, color: accepted ? blue : line),
            ],
          ),
        ),
      ],
    ),
  );
  Widget confirm() => ColoredBox(
    color: Colors.white,
    child: Column(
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
        const SizedBox(height: 26),
      ],
    ),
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
              focusNode: amountFocus,
              // Keep the balance and date visible above the number pad.
              scrollPadding: const EdgeInsets.fromLTRB(16, 16, 16, 185),
              textAlign: TextAlign.right,
              keyboardType: TextInputType.number,
              style: jp(21),
              inputFormatters: [
                japaneseDigits,
                LengthLimitingTextInputFormatter(9),
              ],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                prefixIcon: Align(
                  widthFactor: 1,
                  alignment: Alignment.centerLeft,
                  child: Text('振込金額', style: jp(13, color: muted)),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: blue, width: 1.5),
                ),
                suffixIconConstraints: const BoxConstraints(minWidth: 20),
                suffixIcon: Align(
                  alignment: Alignment.centerRight,
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text('円', style: jp(15, weight: 600)),
                ),
                hintText: '0',
                hintStyle: jp(21, color: line),
                errorText: value > scenario.balance
                    ? '残高が不足しています'
                    : value > scenario.home['transferLimit']
                    ? '振込限度額を超えています'
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: line),
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              child: pair('普通預金残高', '${yen(scenario.balance)}円'),
            ),
            const SizedBox(height: 26),
            Text('振込指定日', style: jp(13, color: muted)),
            const SizedBox(height: 8),
            InkWell(
              key: const Key('select-day'),
              onTap: chooseDay,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        scheduled == null
                            ? scenario.exercise['dateLabel']
                            : "${scheduled!.year}年${scheduled!.month}月${scheduled!.day}日",
                        style: jp(15),
                      ),
                    ),
                    if (scheduled != null)
                      IconButton(
                        tooltip: '指定日を戻す',
                        onPressed: () => setState(() => scheduled = null),
                        icon: const Icon(Icons.close, size: 16),
                      ),
                    const Icon(
                      CupertinoIcons.chevron_down,
                      size: 14,
                      color: muted,
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            const SizedBox(height: 7),
            Text(
              "※ 練習の目安は${yen(scenario.exercise['suggestedYen'])}円です。\n実際の送金はありません。",
              style: jp(12, color: muted),
            ),
            const SizedBox(height: 23),
            Text('振込人名', style: jp(13, color: muted)),
            const SizedBox(height: 10),
            TextField(
              key: const Key('transfer-sender'),
              controller: sender,
              focusNode: senderFocus,
              style: jp(15),
              textInputAction: TextInputAction.done,
              maxLength: 40,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                isDense: true,
                counterText: '',
                errorText: sender.text.trim().isEmpty ? '振込人名を入力してください' : null,
                enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: blue),
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
