import 'dart:convert';
import 'package:flutter/material.dart';
import '../../core/localization.dart';
import '../../core/ui.dart';
import '../../data/scenario.dart';
import 'inputs.dart';

enum RecordKind { entry, recipient, bank, news }

/// Records have a second draft so cancelling a subform cannot change the parent.
Future<Json?> editRecord(
  BuildContext context,
  RecordKind kind,
  Json item,
  Json draft,
) {
  final locale = Localizations.localeOf(context);
  return Navigator.of(context).push<Json>(
    MaterialPageRoute(
      builder: (context) => Localizations.override(
        context: context,
        locale: locale,
        child: _RecordPage(kind, item, draft),
      ),
    ),
  );
}

class _RecordPage extends StatefulWidget {
  const _RecordPage(this.kind, this.item, this.draft);
  final RecordKind kind;
  final Json item, draft;
  @override
  State<_RecordPage> createState() => _RecordPageState();
}

class _RecordPageState extends State<_RecordPage> {
  final form = GlobalKey<FormState>();
  late final Json record = jsonDecode(jsonEncode(widget.item));
  late final banks = (widget.draft['banks'] as List).cast<Json>();
  List<Json> get branches => (record['branches'] as List).cast<Json>();
  List<Json> get people => [
    widget.draft['owner'],
    ...(widget.draft['recipients'] as List).cast<Json>(),
  ];
  bool dirty = false;
  String t(String key) => context.tr('edit.$key');
  void modify(VoidCallback action) => setState(() {
    dirty = true;
    action();
  });

  @override
  void initState() {
    super.initState();
    if (widget.kind == RecordKind.bank) {
      for (final b in branches) {
        b['oldCode'] = b['code'];
      }
    }
  }

  void warn(String key) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(t(key))));
  }

  void apply() {
    final errors = form.currentState!.validateGranularly();
    if (errors.isNotEmpty) {
      Scrollable.ensureVisible(errors.first.context, alignment: .3);
      return;
    }
    switch (widget.kind) {
      case RecordKind.news:
        break;
      case RecordKind.entry:
        if (record['kind'] != 'debit' || record['recipientId'] == '') {
          record.remove('recipientId');
        }
        final period = widget.draft['statement'];
        final day = (record['at'] as String).substring(0, 10);
        if (day.compareTo(period['from']) < 0 ||
            day.compareTo(period['to']) > 0) {
          warn('invalidOrder');
          return;
        }
      case RecordKind.recipient:
        final other = (widget.draft['recipients'] as List).cast<Json>();
        if (other.any(
          (r) =>
              r['id'] != record['id'] &&
              [
                'bankId',
                'branchCode',
                'accountType',
                'accountNumber',
              ].every((k) => r[k] == record[k]),
        )) {
          warn('duplicate');
          return;
        }
      case RecordKind.bank:
        if (banks.any(
          (b) => b['id'] != record['id'] && b['code'] == record['code'],
        )) {
          warn('invalidBanks');
          return;
        }
        if (branches.map((b) => b['code']).toSet().length != branches.length) {
          warn('invalidBranch');
          return;
        }
    }
    if (mounted) Navigator.pop(context, record);
  }

  Widget input(
    String key,
    String label, {
    InputKind kind = InputKind.text,
    int limit = 40,
    bool optional = false,
    bool multiline = false,
  }) => EditInput(
    record,
    key,
    t(label),
    name: 'record-$key',
    kind: kind,
    limit: limit,
    optional: optional,
    multiline: multiline,
    check: key == 'amountYen'
        ? () => record[key] > 0 ? null : t('positive')
        : null,
  );

  List<Widget> entryFields() => [
    choice('kind', t('kind'), record['kind'], {
      for (final k in ['credit', 'debit', 'fee']) k: t(k),
    }, (v) => modify(() => record['kind'] = v)),
    input('at', 'dateTime', kind: InputKind.timestamp),
    input('label', 'description', limit: 45),
    input('amountYen', 'amount', kind: InputKind.amount),
    input('ref', 'ref', limit: 18),
    if (record['kind'] == 'debit')
      choice(
        'notice-recipient',
        t('noticeRecipient'),
        record['recipientId'] ?? '',
        {
          '': t('noRecipient'),
          for (final person in widget.draft['recipients'])
            person['id']: "${person['nameKana']}　${person['accountNumber']}",
        },
        (v) => modify(() => record['recipientId'] = v),
      ),
    input('memo', 'memo', optional: true, multiline: true, limit: 80),
    const SizedBox(height: 12),
    Text(
      "${widget.draft['statement']['from']} 〜 ${widget.draft['statement']['to']}  ·  JST",
      style: jp(13, color: muted),
    ),
  ];

  List<Widget> recipientFields() {
    final bank = banks.firstWhere((b) => b['id'] == record['bankId']);
    return [
      input('nameKana', 'recipient'),
      choice(
        'bank',
        t('bankCode'),
        record['bankId'],
        {for (final b in banks) b['id']: '${b["name"]}  (${b["code"]})'},
        (v) => modify(() {
          if (v == record['bankId']) return;
          record.remove('bankName');
          record.remove('branchName');
          record['bankId'] = v;
          record['branchCode'] = banks.firstWhere(
            (b) => b['id'] == v,
          )['branches'][0]['code'];
        }),
        selectedLabels: {for (final b in banks) b['id']: b['code']},
      ),
      EditInput(
        record,
        'bankName',
        t('bank'),
        name: 'record-bankName',
        key: ValueKey(bank['id']),
        defaultName: bank['name'],
      ),
      ...branchFields(
        person: record,
        bank: bank,
        prefix: 'record',
        label: t,
        modify: modify,
      ),
      choice(
        'account-type',
        t('deposit'),
        record['accountType'],
        {
          for (final kind in ['ordinary', 'current', 'savings'])
            kind: accountKind(kind),
        },
        (v) => modify(() => record['accountType'] = v),
      ),
      input('accountNumber', 'targetAccount', kind: InputKind.code, limit: 7),
    ];
  }

  bool inUse(Json b) => people.any(
    (p) => p['bankId'] == record['id'] && p['branchCode'] == b['oldCode'],
  );

  List<Widget> bankFields() => [
    input('name', 'bank', limit: 28),
    input('code', 'bankCode', kind: InputKind.code, limit: 4),
    input('aliases', 'keywords', kind: InputKind.aliases, multiline: true),
    for (final (index, b) in branches.indexed)
      Container(
        key: ObjectKey(b),
        margin: const EdgeInsets.only(top: 14),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: panel,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${t("branch")} ${index + 1}',
                    style: jp(14, weight: 650),
                  ),
                ),
                if (inUse(b))
                  Text(t('inUse'), style: jp(12, color: navy))
                else if (branches.length > 1)
                  IconButton(
                    tooltip: t('delete'),
                    onPressed: () => modify(() => branches.remove(b)),
                    icon: const Icon(Icons.delete_outline),
                  ),
              ],
            ),
            EditInput(
              b,
              'name',
              t('branchName'),
              name: 'branch-name-$index',
              limit: 28,
            ),
            EditInput(
              b,
              'code',
              t('branchCode'),
              name: 'branch-code-$index',
              kind: InputKind.code,
              limit: 3,
            ),
          ],
        ),
      ),
    if (branches.length < 100)
      TextButton.icon(
        key: const Key('add-branch'),
        onPressed: () => modify(() => branches.add({'name': '', 'code': ''})),
        icon: const Icon(Icons.add),
        label: Text(t('addBranch')),
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final title = switch (widget.kind) {
      RecordKind.entry => 'statementGroup',
      RecordKind.recipient => 'recipient',
      RecordKind.bank => 'bank',
      RecordKind.news => 'news',
    };
    return PopScope(
      canPop: !dirty,
      onPopInvokedWithResult: (popped, _) async {
        if (!popped &&
            await confirmChange(context, t('confirmDiscard'), t('discard')) &&
            context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(t(title), style: jp(18, weight: 650)),
          actions: [
            if (MediaQuery.viewInsetsOf(context).bottom > 0)
              keyboardDismiss(context),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 6, 18, 18),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Form(
                    key: form,
                    onChanged: () {
                      if (!dirty) setState(() => dirty = true);
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(t('draftHint'), style: jp(13, color: muted)),
                        ...switch (widget.kind) {
                          RecordKind.entry => entryFields(),
                          RecordKind.recipient => recipientFields(),
                          RecordKind.bank => bankFields(),
                          RecordKind.news => [
                            input('day', 'newsDay', kind: InputKind.day),
                            input(
                              'title',
                              'newsTitle',
                              multiline: true,
                              limit: 100,
                            ),
                            input(
                              'body',
                              'newsBody',
                              multiline: true,
                              limit: 800,
                            ),
                          ],
                        },
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ActionButton(
                    t('apply'),
                    apply,
                    key: const Key('apply-record'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
