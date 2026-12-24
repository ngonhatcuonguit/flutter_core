import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show mergeSort;
import 'package:flutter/material.dart';
import 'inputs.dart';
import 'record_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/scenario.dart';
import '../../core/ui.dart';
import '../../core/localization.dart';

class EditorPage extends StatefulWidget {
  // An iOS Home Screen shortcut must not discard an open editor's draft.
  static final _editing = Expando<bool>();

  static void open(BuildContext context, {bool historyOnly = false}) {
    final navigator = Navigator.of(context);
    if (_editing[navigator] == true) return;
    _editing[navigator] = true;
    FocusManager.instance.primaryFocus?.unfocus();
    ScaffoldMessenger.of(context).clearSnackBars();
    final route = MaterialPageRoute<void>(
      builder: (_) => EditorPage(historyOnly: historyOnly),
    );
    // Only the history editor can safely return to the list of recipients.
    // Full settings can remove accounts referenced by the current exercise.
    final closed = historyOnly
        ? navigator.push(route)
        : navigator.pushAndRemoveUntil(route, (route) => route.isFirst);
    closed.whenComplete(() => _editing[navigator] = false);
  }

  const EditorPage({super.key, this.historyOnly = false});
  final bool historyOnly;
  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  bool vietnamese = false;
  @override
  Widget build(BuildContext context) => Localizations.override(
    context: context,
    locale: vietnamese ? const Locale('vi') : const Locale('ja', 'JP'),
    child: _EditorForm(
      historyOnly: widget.historyOnly,
      onSwitch: () => setState(() => vietnamese = !vietnamese),
    ),
  );
}

class _EditorForm extends StatefulWidget {
  const _EditorForm({required this.onSwitch, required this.historyOnly});
  final bool historyOnly;
  final VoidCallback onSwitch;
  @override
  State<_EditorForm> createState() => _EditorFormState();
}

class _EditorFormState extends State<_EditorForm> {
  final form = GlobalKey<FormState>();
  late final cubit = context.read<ScenarioCubit>();
  late final draft = cubit.state.draft();
  late final fields = <String, dynamic>{'balance': cubit.state.balance};
  Json get owner => draft['owner'];
  Json get statement => draft['statement'];
  Json get exercise => draft['exercise'];
  List<Json> get news => (draft['news'] as List).cast<Json>();
  Json get benefits => draft['home'];
  List<Json> get entries => (statement['entries'] as List).cast<Json>();
  List<Json> get banks => (draft['banks'] as List).cast<Json>();
  List<Json> get recipients => (draft['recipients'] as List).cast<Json>();
  List<String> get recent => (draft['recentIds'] as List).cast<String>();
  Json bank(Json p) => banks.firstWhere((b) => b['id'] == p['bankId']);
  String t(String key) => context.tr('edit.$key');
  bool dirty = false, writing = false, fixedOpening = false;

  int get net => entries.fold<int>(0, (sum, row) => sum + Scenario.change(row));
  int get opening =>
      fixedOpening ? statement['openingYen'] : fields['balance'] - net;
  int get closing => fixedOpening ? opening + net : fields['balance'];

  void modify(VoidCallback action) => setState(() {
    dirty = true;
    action();
  });
  String? warning;
  void warn(String message) => setState(() => warning = message);

  Scenario? validate() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (warning != null) setState(() => warning = null);
    final errors = form.currentState!.validateGranularly();
    if (errors.isNotEmpty) {
      final field = errors.first;
      ExpansibleController.maybeOf(field.context)?.expand();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (field.mounted) {
          Scrollable.ensureVisible(field.context, alignment: .25);
        }
      });
      warn(t('checkFields'));
      return null;
    }
    if (!widget.historyOnly) statement['openingYen'] = opening;
    try {
      return Scenario.decode(jsonEncode(draft));
    } on FormatException catch (e) {
      warn(context.tr(e.message));
      return null;
    }
  }

  Future<void> save({bool reset = false}) async {
    if (writing) return;
    if (reset) {
      if (!await confirmChange(context, t('confirmReset'), t('restore')) ||
          !mounted) {
        return;
      }
    } else if (validate() == null) {
      return;
    }
    setState(() => writing = true);
    try {
      await cubit.save(reset ? (await cubit.store.seed()).draft() : draft);
      if (!mounted) return;
      setState(() {
        dirty = false;
        writing = false;
      });
      final message = t('saved');
      Navigator.pop(context);
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 1),
          ),
        );
    } catch (_) {
      if (mounted) warn(t('writeFailed'));
    } finally {
      if (mounted && writing) setState(() => writing = false);
    }
  }

  void preview() {
    final s = validate();
    if (s == null) return;
    final person = s.target;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: .78,
        maxChildSize: .95,
        builder: (_, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 36),
          children: [
            Text(t('preview'), style: jp(19, weight: 700)),
            Text(t('previewHint'), style: jp(13, color: muted)),
            const SizedBox(height: 16),
            Text(
              "${s.owner['displayName']}　${s.owner['accountLabel']}",
              style: jp(16, weight: 650),
            ),
            Text('${s.bankAndBranch}　${s.owner["accountNumber"]}'),
            Text(
              '${yen(s.balance)} 円',
              key: const Key('preview-balance'),
              style: jp(30, weight: 700, color: navy),
            ),
            Text('${t("opening")}　${yen(s.statement["openingYen"])}'),
            for (final entry in s.ledger)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(entry.fields['label']),
                subtitle: Text(
                  '${japanTime(entry.fields["at"])}\n${entry.credit ? "+" : "−"}${yen(entry.fields["amountYen"])} 円　→　${yen(entry.balance)} 円',
                ),
              ),
            const Divider(height: 30),
            Text(t('target'), style: jp(15, weight: 650)),
            Text("${person['nameKana']}　${yen(s.exercise['suggestedYen'])} 円"),
            Text("${s.personBank(person)['name']}　${s.branch(person)['name']}"),
            Text(
              "${accountKind(person['accountType'])}　${person['accountNumber']}",
            ),
            const SizedBox(height: 16),
            Text(s.exercise['errorTitle'], style: jp(15, weight: 600)),
            Text(s.exercise['errorMessage']),
            const Divider(height: 30),
            Text(t('benefits'), style: jp(15, weight: 650)),
            Text("${t('earnedYen')}　${yen(s.home['earnedYen'])}"),
            Text("${t('freeTransfers')}　${s.home['freeTransfers']}"),
            Text("${t('transferLimit')}　${yen(s.home['transferLimit'])}"),
            if (s.news.isNotEmpty)
              Text("${t('news')}　${s.newestNews.first['title']}"),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(t('backToDraft')),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> editEntry([int? index]) async {
    final value = await editRecord(
      context,
      RecordKind.entry,
      index == null
          ? {
              'at': entries.isEmpty
                  ? "${statement['to']}T09:00:00+09:00"
                  : entries.last['at'],
              'kind': 'debit',
              'label': '',
              'amountYen': 1,
              'ref': (entries.length + 1).toString().padLeft(5, '0'),
              'memo': '',
            }
          : entries[index],
      draft,
    );
    if (value == null || !mounted) return;
    modify(() {
      if (index == null) {
        entries.add(value);
      } else {
        entries[index] = value;
      }
      // Equal JST timestamps preserve the manually selected row order.
      mergeSort<Json>(
        entries,
        compare: (a, b) => (a['at'] as String).compareTo(b['at']),
      );
    });
  }

  Future<void> editPerson([int? index]) async {
    var id = recipients.length + 1;
    while (recipients.any((p) => p['id'] == 'r$id')) {
      id++;
    }
    final value = await editRecord(
      context,
      RecordKind.recipient,
      index == null
          ? {
              'id': 'r$id',
              'bankId': banks.first['id'],
              'branchCode': banks.first['branches'][0]['code'],
              'nameKana': '',
              'accountType': 'ordinary',
              'accountNumber': '',
            }
          : recipients[index],
      draft,
    );
    if (value == null || !mounted) return;
    modify(() {
      if (index == null) {
        recipients.add(value);
        if (widget.historyOnly) recent.add(value['id']);
      } else {
        recipients[index] = value;
      }
    });
  }

  Future<void> editBank(int index) async {
    final value = await editRecord(
      context,
      RecordKind.bank,
      banks[index],
      draft,
    );
    if (value == null || !mounted) return;
    final mapping = <String, String>{};
    for (final branch in (value['branches'] as List).cast<Json>()) {
      final previous = branch.remove('oldCode');
      if (previous != null) mapping[previous] = branch['code'];
    }
    modify(() {
      for (final p in [owner, ...recipients]) {
        if (p['bankId'] == value['id']) {
          p['branchCode'] = mapping[p['branchCode']]!;
        }
      }
      banks[index] = value;
    });
  }

  Future<void> remove(Json row, {required bool person}) async {
    if (!await confirmChange(context, t('confirmDelete'), t('delete')) ||
        !mounted) {
      return;
    }
    modify(() {
      if (person) {
        for (final item in entries.where(
          (e) => e['recipientId'] == row['id'],
        )) {
          item.remove('recipientId');
        }
        recent.remove(row['id']);
        recipients.remove(row);
      } else {
        entries.remove(row);
      }
    });
  }

  Widget group(
    String key,
    String title,
    IconData icon,
    List<Widget> children,
  ) => Card(
    clipBehavior: Clip.antiAlias,
    color: Colors.white,
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 10),
    child: ExpansionTile(
      key: Key('edit-$key'),
      maintainState: true,
      initiallyExpanded: key == 'owner' || widget.historyOnly,
      expansionAnimationStyle: AnimationStyle.noAnimation,
      leading: Icon(icon, color: navy, size: 22),
      title: Text(t(title), style: jp(16, weight: 650)),
      shape: const Border(),
      childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ],
    ),
  );

  Widget input(
    Json data,
    String key,
    String label, {
    InputKind kind = InputKind.text,
    int limit = 40,
    bool multiline = false,
    String? name,
  }) => EditInput(
    data,
    key,
    t(label),
    name: name ?? key,
    kind: kind,
    limit: limit,
    multiline: multiline,
  );

  Widget account() => group(
    'owner',
    'balanceGroup',
    Icons.account_balance_wallet_outlined,
    [
      input(owner, 'displayName', 'ownerName'),
      if (fixedOpening)
        EditInput(
          statement,
          'openingYen',
          t('opening'),
          name: 'openingYen',
          key: const Key('opening-input'),
          kind: InputKind.amount,
          onEdited: () => setState(() {}),
        )
      else
        EditInput(
          fields,
          'balance',
          t('balance'),
          name: 'balance',
          key: const Key('closing-input'),
          kind: InputKind.amount,
          onEdited: () => setState(() {}),
        ),
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          '${t(fixedOpening ? "balance" : "opening")}　${yen(fixedOpening ? closing : opening)}',
          style: jp(14, color: navy, weight: 600),
        ),
      ),
      SwitchListTile.adaptive(
        key: const Key('lock-opening'),
        contentPadding: EdgeInsets.zero,
        title: Text(t('lockOpening'), style: jp(14)),
        value: fixedOpening,
        onChanged: (value) => modify(() {
          fields['balance'] = closing;
          statement['openingYen'] = opening;
          fixedOpening = value;
        }),
      ),
      input(owner, 'senderKana', 'sender'),
      input(owner, 'accountLabel', 'accountType', limit: 16),
      choice(
        'owner-bank',
        t('bank'),
        owner['bankId'],
        {for (final b in banks) b['id']: b['name']},
        (id) => modify(() {
          if (owner['bankId'] == id) return;
          owner.remove('branchName');
          owner['bankId'] = id;
          owner['branchCode'] = bank(owner)['branches'][0]['code'];
        }),
      ),
      ...branchFields(
        person: owner,
        bank: bank(owner),
        prefix: 'owner',
        label: t,
        modify: modify,
      ),
      input(
        owner,
        'accountNumber',
        'accountNumber',
        kind: InputKind.code,
        limit: 7,
      ),
      input(owner, 'lastLogin', 'lastLogin', kind: InputKind.timestamp),
    ],
  );

  Widget home() => group('home', 'homeGroup', Icons.home_outlined, [
    // On iOS the icon name belongs to SpringBoard and search to DemoPBank.
    if (!Platform.isIOS) ...[
      input(
        draft['launcher'],
        'displayName',
        'appTitle',
        name: 'launcher-title',
        limit: 18,
      ),
      input(
        draft['launcher'],
        'aliases',
        'keywords',
        kind: InputKind.aliases,
        multiline: true,
      ),
    ],
    input(draft['home'], 'banner', 'banner', multiline: true, limit: 80),
    input(draft['home'], 'points', 'points', kind: InputKind.amount),
    input(
      draft['home'],
      'domesticRateBps',
      'domesticRate',
      kind: InputKind.percent,
    ),
    input(
      draft['home'],
      'foreignRateBps',
      'foreignRate',
      kind: InputKind.percent,
    ),
    input(draft['home'], 'versionLabel', 'version', limit: 20),
  ]);

  Widget benefitsGroup() =>
      group('benefits', 'benefits', Icons.savings_outlined, [
        for (final field in [
          'earnedYen',
          'averageYen',
          'nextDepositYen',
          'freeTransfers',
          'freeDeposits',
          'freeWithdrawals',
        ])
          input(benefits, field, field, kind: InputKind.amount),
        for (final field in homeRates.keys)
          input(benefits, field, field, kind: InputKind.percent),
        for (final field in homeOffers.keys)
          input(benefits, field, field, limit: 32),
      ]);

  Widget balancesGroup() =>
      group('balances', 'balances', Icons.account_balance_wallet_outlined, [
        for (final field in [
          'termYen',
          'foreignYen',
          'fxYen',
          'fundYen',
          'loanYen',
          'mortgageYen',
          'debitLimit',
          'transferLimit',
          'atmLimit',
        ])
          input(benefits, field, field, kind: InputKind.amount),
      ]);

  Future<void> editNews([int? index]) async {
    final item = await editRecord(
      context,
      RecordKind.news,
      index == null
          ? {'day': statement['to'], 'title': '', 'body': ''}
          : news[index],
      draft,
    );
    if (!mounted || item == null) return;
    modify(() {
      if (index == null) {
        news.insert(0, item);
      } else {
        news[index] = item;
      }
    });
  }

  Widget newsGroup() => group('news', 'news', Icons.notifications_outlined, [
    for (final (i, item) in news.indexed)
      ListTile(
        key: Key('news-item-$i'),
        contentPadding: EdgeInsets.zero,
        title: Text(item['title'], style: jp(14, weight: 600)),
        subtitle: Text(item['day']),
        onTap: () => editNews(i),
        trailing: IconButton(
          tooltip: t('delete'),
          onPressed: () async {
            if (await confirmChange(context, t('confirmDelete'), t('delete')) &&
                mounted) {
              modify(() => news.remove(item));
            }
          },
          icon: const Icon(Icons.delete_outline),
        ),
      ),
    if (news.length < 50)
      OutlinedButton.icon(
        key: const Key('add-news'),
        onPressed: editNews,
        icon: const Icon(Icons.add),
        label: Text(t('addNews')),
      ),
  ]);

  int presetRevision = 0;
  Future<void> useBankNames({bool emptyAccount = false}) async {
    if (!await confirmChange(
          context,
          t(emptyAccount ? 'emptyHint' : 'bankNamesHint'),
          t('apply'),
        ) ||
        !mounted) {
      return;
    }
    modify(() {
      for (final (index, bank) in banks.indexed) {
        bank['name'] = referenceBanks[index];
      }
      if (emptyAccount) {
        // Only the draft changes. Recreate input controllers with the new values.
        entries.clear();
        recent.clear();
        fields['balance'] = statement['openingYen'] = 0;
        benefits.addAll({
          ...homeAmounts,
          ...homeOffers,
          ...homeRates,
          'points': 0,
          'domesticRateBps': 40,
          'foreignRateBps': 200,
          'banner': updateNotice,
        });
        draft['news'] = initialNews(DateTime(2026, 12, 18));
        warning = null;
        presetRevision++;
      }
    });
  }

  Widget ledger() {
    var balance = opening;
    return group('statement', 'statementGroup', Icons.receipt_long_outlined, [
      input(statement, 'from', 'from', kind: InputKind.day),
      input(statement, 'to', 'to', kind: InputKind.day),
      const SizedBox(height: 14),
      Text(
        '${t("opening")}　${yen(opening)}',
        style: jp(14, weight: 600, color: navy),
      ),
      for (final (i, row) in entries.indexed) ...[
        const Divider(),
        ListTile(
          key: Key('entry-$i'),
          contentPadding: EdgeInsets.zero,
          onTap: () => editEntry(i),
          title: Text(row['label'], style: jp(15, weight: 600)),
          subtitle: Text(
            "${japanTime(row['at'])}\n${t(row['kind'])}　${yen(row['amountYen'])} 円\n${t('remaining')}　${yen(balance += Scenario.change(row))} 円",
            style: jp(13, color: muted),
          ),
          trailing: PopupMenuButton<String>(
            key: Key('entry-menu-$i'),
            onSelected: (action) {
              if (action == 'delete') {
                remove(row, person: false);
              } else {
                modify(() {
                  entries.insert(i - 1, entries.removeAt(i));
                });
              }
            },
            itemBuilder: (_) => [
              if (i > 0 && row['at'] == entries[i - 1]['at'])
                PopupMenuItem(value: 'up', child: Text(t('moveUp'))),
              PopupMenuItem(value: 'delete', child: Text(t('delete'))),
            ],
          ),
        ),
      ],
      if (entries.length < 100)
        OutlinedButton.icon(
          key: const Key('add-entry'),
          onPressed: editEntry,
          icon: const Icon(Icons.add),
          label: Text(t('addEntry')),
        ),
    ]);
  }

  Widget people() => group(
    'recipients',
    widget.historyOnly ? 'recentGroup' : 'recipientGroup',
    Icons.people_alt_outlined,
    [
      if (!widget.historyOnly)
        choice(
          'target',
          t('target'),
          exercise['recipientId'],
          {
            for (final p in recipients)
              p['id']: "${p['nameKana']}  ${p['accountNumber']}",
          },
          (v) => modify(() => exercise['recipientId'] = v),
        ),
      for (final (i, p) in recipients.indexed) ...[
        const Divider(height: 24),
        ListTile(
          key: Key('person-$i'),
          contentPadding: EdgeInsets.zero,
          title: Text(p['nameKana'], style: jp(15, weight: 600)),
          subtitle: Text(
            "${p['bankName'] ?? bank(p)['name']}  ${p['branchName'] ?? ''} ${p['branchCode']}\n${accountKind(p['accountType'])}  ${p['accountNumber']}",
          ),
          trailing: const Icon(Icons.edit_outlined, size: 20),
          onTap: () => editPerson(i),
        ),
        Row(
          children: [
            Expanded(
              child: CheckboxListTile(
                key: Key('recent-$i'),
                contentPadding: EdgeInsets.zero,
                dense: true,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  recent.contains(p['id'])
                      ? '${t("showRecent")}  (${recent.indexOf(p["id"]) + 1})'
                      : t('showRecent'),
                ),
                value: recent.contains(p['id']),
                onChanged: (v) {
                  if (v == true && recent.length >= 20) {
                    warn(t('tooManyRecent'));
                    return;
                  }
                  modify(() {
                    if (v == true) {
                      recent.add(p['id']);
                    } else {
                      recent.remove(p['id']);
                    }
                  });
                },
              ),
            ),
            if (recent.indexOf(p['id']) > 0)
              IconButton(
                key: Key('recent-up-$i'),
                tooltip: t('moveRecent'),
                icon: const Icon(Icons.vertical_align_top),
                onPressed: () => modify(() {
                  recent.remove(p['id']);
                  recent.insert(0, p['id']);
                }),
              ),
            if (!widget.historyOnly && p['id'] != exercise['recipientId'])
              IconButton(
                tooltip: t('delete'),
                onPressed: () => remove(p, person: true),
                icon: const Icon(Icons.delete_outline),
              ),
          ],
        ),
      ],
      if (recipients.length < 100)
        OutlinedButton.icon(
          key: const Key('add-person'),
          onPressed: () => widget.historyOnly && recent.length >= 20
              ? warn(t('tooManyRecent'))
              : editPerson(),
          icon: const Icon(Icons.person_add_alt),
          label: Text(t('addPerson')),
        ),
      if (!widget.historyOnly) ...[
        input(
          exercise,
          'suggestedYen',
          'suggestedAmount',
          kind: InputKind.amount,
        ),
        input(exercise, 'dateLabel', 'transferDate', limit: 20),
        input(exercise, 'errorTitle', 'errorTitle', limit: 50),
        input(
          exercise,
          'errorMessage',
          'errorMessage',
          multiline: true,
          limit: 180,
        ),
      ],
    ],
  );

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !dirty && !writing,
    onPopInvokedWithResult: (popped, _) async {
      if (!popped &&
          !writing &&
          await confirmChange(context, t('confirmDiscard'), t('discard')) &&
          context.mounted) {
        Navigator.pop(context);
      }
    },
    child: Scaffold(
      backgroundColor: panel,
      appBar: AppBar(
        title: Text(t('settings'), style: jp(18, weight: 650)),
        actions: [
          if (MediaQuery.viewInsetsOf(context).bottom > 0)
            keyboardDismiss(context)
          else
            TextButton(
              key: const Key('editor-language'),
              onPressed: writing ? null : widget.onSwitch,
              child: Text(
                Localizations.localeOf(context).languageCode == 'ja'
                    ? 'Tiếng Việt'
                    : '日本語',
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: AbsorbPointer(
          absorbing: writing,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Form(
                    key: form,
                    onChanged: () {
                      if (!dirty || warning != null) {
                        setState(() {
                          dirty = true;
                          warning = null;
                        });
                      }
                    },
                    child: Column(
                      key: ValueKey(presetRevision),
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(5, 0, 5, 12),
                          child: Text(t('notice'), style: jp(13, color: muted)),
                        ),
                        if (widget.historyOnly)
                          people()
                        else ...[
                          account(),
                          home(),
                          benefitsGroup(),
                          balancesGroup(),
                          newsGroup(),
                          ledger(),
                          people(),
                          group(
                            'banks',
                            'directory',
                            Icons.account_balance_outlined,
                            [
                              OutlinedButton.icon(
                                key: const Key('bank-names'),
                                onPressed: useBankNames,
                                icon: const Icon(Icons.grid_view),
                                label: Text(t('bankNames')),
                              ),
                              for (final (i, b) in banks.indexed)
                                ListTile(
                                  key: Key('directory-$i'),
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(b['name']),
                                  subtitle: Text(
                                    "${b['code']}　·　${t('branchCount').replaceFirst('{n}', b['branches'].length.toString())}",
                                  ),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: () => editBank(i),
                                ),
                            ],
                          ),
                          OutlinedButton.icon(
                            key: const Key('empty-preset'),
                            onPressed: () => useBankNames(emptyAccount: true),
                            icon: const Icon(
                              Icons.dashboard_customize_outlined,
                            ),
                            label: Text(t('emptyPreset')),
                          ),
                          TextButton(
                            onPressed: () => save(reset: true),
                            child: Text(t('resetData')),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              if (warning != null)
                Material(
                  color: const Color(0xfffff0ec),
                  child: Row(
                    children: [
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          warning!,
                          style: jp(13, color: const Color(0xff9a3723)),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        onPressed: () => setState(() => warning = null),
                        icon: const Icon(Icons.close, size: 18),
                      ),
                    ],
                  ),
                ),
              ColoredBox(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      if (!widget.historyOnly) ...[
                        Expanded(
                          child: ActionButton(
                            t('preview'),
                            preview,
                            outline: true,
                            key: const Key('preview-settings'),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        flex: 2,
                        child: ActionButton(
                          t(
                            writing
                                ? 'saving'
                                : widget.historyOnly
                                ? 'saveHistory'
                                : 'save',
                          ),
                          writing ? null : save,
                          key: const Key('save-settings'),
                        ),
                      ),
                    ],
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
