import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/scenario.dart';
import '../../core/ui.dart';
import '../../core/localization.dart';

class EditorPage extends StatefulWidget {
  const EditorPage({super.key});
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
      onSwitch: () => setState(() => vietnamese = !vietnamese),
    ),
  );
}

class _EditorForm extends StatefulWidget {
  const _EditorForm({required this.onSwitch});
  final VoidCallback onSwitch;
  @override
  State<_EditorForm> createState() => _EditorFormState();
}

class _EditorFormState extends State<_EditorForm> {
  String tr(String key) => context.tr(key);
  final form = GlobalKey<FormState>();
  late final cubit = context.read<ScenarioCubit>();
  late final draft = cubit.state.draft();
  late final fields = <String, dynamic>{
    'balance': cubit.state.balance,
    'aliases': (draft['launcher']['aliases'] as List).join(', '),
  };
  bool writing = false;
  bool edited = false;
  List<Json> get recipients => (draft['recipients'] as List).cast<Json>();
  Json bank(Json p) =>
      (draft['banks'] as List).firstWhere((b) => b['id'] == p['bankId']);
  Json branch(Json p) => (bank(p)['branches'] as List).firstWhere(
    (b) => b['code'] == p['branchCode'],
  );

  Future<bool> confirm(String prompt, String action) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(prompt),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(tr('edit.dismiss')),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> save({bool reset = false}) async {
    if (writing) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (reset) {
      if (!await confirm(tr('edit.confirmReset'), tr('edit.restore')) ||
          !mounted) {
        return;
      }
    } else if (!form.currentState!.validate()) {
      warn(tr('edit.checkFields'));
      return;
    }
    setState(() => writing = true);
    try {
      if (reset) {
        await cubit.save((await cubit.store.seed()).draft());
      } else {
        final aliases = (fields['aliases'] as String)
            .split(',')
            .map((item) => item.trim())
            .where((item) => item.isNotEmpty)
            .toSet()
            .toList();
        if (aliases.length > 12 || aliases.any((key) => key.length > 30)) {
          throw const FormatException('edit.aliasLimit');
        }
        draft['launcher']['aliases'] = aliases;
        final statement = draft['statement'] as Json;
        final delta = (statement['entries'] as List).cast<Json>().fold<int>(
          0,
          (total, e) => total + Scenario.change(e),
        );
        statement['openingYen'] = (fields['balance'] as int) - delta;
        await cubit.save(draft);
      }
      if (!mounted) return;
      setState(() {
        edited = false;
        writing = false;
      });
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('edit.saved')),
          duration: const Duration(seconds: 1),
        ),
      );
    } on FormatException catch (e) {
      if (mounted) warn(tr(e.message));
    } catch (_) {
      if (!mounted) return;
      warn(tr('edit.writeFailed'));
    } finally {
      if (mounted && writing) setState(() => writing = false);
    }
  }

  void warn(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Widget field(
    Json group,
    String key,
    String title, {
    int? digits,
    int limit = 40,
    String? id,
    void Function(String previous, String value)? changed,
  }) {
    final number = group[key] is int;
    final numeric = number || digits != null;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: TextFormField(
        key: ValueKey(id ?? key),
        initialValue: group[key].toString(),
        autocorrect: false,
        enableSuggestions: false,
        keyboardType: numeric ? TextInputType.number : TextInputType.text,
        inputFormatters: [
          if (numeric) japaneseDigits,
          if (numeric) FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(digits ?? (number ? 9 : limit)),
        ],
        decoration: InputDecoration(
          labelText: title,
          border: const OutlineInputBorder(),
          isDense: true,
        ),
        validator: (input) {
          final value = input?.trim() ?? '';
          if (value.isEmpty && key != 'aliases') return tr('edit.required');
          if ((key == 'from' || key == 'to') && !validDate(value)) {
            return tr('edit.dateFormat');
          }
          if (digits != null && value.length != digits) {
            return tr('edit.digits').replaceAll('{count}', digits.toString());
          }
          if (key.endsWith('Bps') && int.parse(value) > 10000) {
            return tr('edit.rateLimit');
          }
          if (key == 'lastLogin' || key == 'at') {
            if (!RegExp(
                  r'^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d\+09:00$',
                ).hasMatch(value) ||
                !validJst(value)) {
              return '2026-04-10T10:05:00+09:00';
            }
          }
          return null;
        },
        onChanged: (value) {
          if (!edited) setState(() => edited = true);
          final old = group[key].toString();
          group[key] = number ? int.tryParse(value) ?? 0 : value.trim();
          changed?.call(old, value.trim());
        },
      ),
    );
  }

  Widget group(String title, List<Widget> fields, {bool open = false}) => Card(
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 10),
    color: Colors.white,
    clipBehavior: Clip.antiAlias,
    child: ExpansionTile(
      maintainState: true,
      initiallyExpanded: open,
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
      children: fields,
    ),
  );

  Widget branchField(Json person, String prefix) {
    final location = branch(person);
    return field(
      location,
      'code',
      tr('edit.branchCode'),
      id: '$prefix-branch',
      digits: 3,
      changed: (old, next) {
        for (final item in [draft['owner'], ...recipients]) {
          if (item['bankId'] == person['bankId'] && item['branchCode'] == old) {
            item['branchCode'] = next;
          }
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final owner = draft['owner'] as Json;
    final home = draft['home'] as Json;
    final exercise = draft['exercise'] as Json;
    final target = recipients.firstWhere(
      (r) => r['id'] == exercise['recipientId'],
    );
    final entries = (draft['statement']['entries'] as List).cast<Json>();
    final oldRecipients = recipients.where(
      (r) => draft['recentIds'].contains(r['id']),
    );
    final others = (draft['banks'] as List).cast<Json>().where(
      (b) =>
          b['id'] != target['bankId'] &&
          !oldRecipients.any((r) => r['bankId'] == b['id']),
    );
    return PopScope(
      canPop: !edited && !writing,
      onPopInvokedWithResult: (popped, _) async {
        if (popped || writing) return;
        if (await confirm(tr('edit.confirmDiscard'), tr('edit.discard')) &&
            context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        backgroundColor: panel,
        appBar: AppBar(
          actions: [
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
          title: Text(
            tr('edit.settings'),
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
          ),
        ),
        bottomNavigationBar: Material(
          color: Colors.white,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: ActionButton(
                writing ? tr('edit.saving') : tr('edit.save'),
                writing ? null : () => save(),
                key: const Key('save-settings'),
              ),
            ),
          ),
        ),
        body: AbsorbPointer(
          absorbing: writing,
          child: Form(
            key: form,
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(tr('edit.notice'), style: jp(14, color: navy)),
                  const SizedBox(height: 14),
                  group(tr('edit.balanceGroup'), [
                    field(owner, 'displayName', tr('edit.ownerName')),
                    field(owner, 'senderKana', tr('edit.sender')),
                    field(
                      owner,
                      'accountNumber',
                      tr('edit.accountNumber'),
                      digits: 7,
                    ),
                    field(fields, 'balance', tr('edit.balance')),
                    const SizedBox(height: 8),
                    Text(tr('edit.openingHint'), style: jp(12, color: muted)),
                    field(bank(owner), 'code', tr('edit.bankCode'), digits: 4),
                    field(
                      branch(owner),
                      'name',
                      tr('edit.branchName'),
                      id: 'owner-branch-name',
                      limit: 28,
                    ),
                    branchField(owner, 'owner'),
                    field(owner, 'lastLogin', tr('edit.lastLogin')),
                  ], open: true),
                  group(tr('edit.homeGroup'), [
                    field(
                      draft['launcher'],
                      'displayName',
                      tr('edit.appTitle'),
                      id: 'launcher-name',
                      limit: 18,
                    ),
                    field(fields, 'aliases', tr('edit.keywords'), limit: 380),
                    field(home, 'banner', tr('edit.banner'), limit: 80),
                    field(home, 'versionLabel', tr('edit.version'), limit: 20),
                    field(
                      owner,
                      'accountLabel',
                      tr('edit.accountType'),
                      limit: 16,
                    ),
                    field(home, 'domesticRateBps', tr('edit.domesticRate')),
                    field(home, 'foreignRateBps', tr('edit.foreignRate')),
                    field(home, 'points', tr('edit.points')),
                  ]),
                  group(tr('edit.statementGroup'), [
                    field(
                      draft['statement'],
                      'from',
                      tr('edit.from'),
                      limit: 10,
                    ),
                    field(draft['statement'], 'to', tr('edit.to'), limit: 10),
                    for (final (i, row) in entries.indexed) ...[
                      const SizedBox(height: 12),
                      Text(
                        {
                          'credit': tr('edit.credit'),
                          'debit': tr('edit.debit'),
                          'fee': tr('edit.fee'),
                        }[row['kind']]!,
                      ),
                      field(
                        row,
                        'label',
                        tr('edit.description'),
                        id: 'label-$i',
                        limit: 45,
                      ),
                      field(
                        row,
                        'amountYen',
                        tr('edit.amount'),
                        id: 'amount-$i',
                      ),
                      field(row, 'at', tr('edit.dateTime'), id: 'time-$i'),
                      field(
                        row,
                        'ref',
                        tr('edit.ref'),
                        id: 'ref-$i',
                        limit: 18,
                      ),
                    ],
                  ]),
                  group(tr('edit.recipientGroup'), [
                    field(
                      bank(target),
                      'name',
                      tr('edit.bankName'),
                      limit: 28,
                      id: 'recipient-bank',
                    ),
                    field(
                      branch(target),
                      'name',
                      tr('edit.branch'),
                      limit: 28,
                      id: 'recipient-branch-name',
                    ),
                    branchField(target, 'recipient'),
                    field(
                      target,
                      'accountNumber',
                      tr('edit.targetAccount'),
                      digits: 7,
                      id: 'recipient-account',
                    ),
                    field(target, 'nameKana', tr('edit.recipient')),
                    field(exercise, 'suggestedYen', tr('edit.suggestedAmount')),
                    field(
                      exercise,
                      'dateLabel',
                      tr('edit.transferDate'),
                      limit: 20,
                    ),
                    field(
                      exercise,
                      'errorTitle',
                      tr('edit.errorTitle'),
                      limit: 50,
                    ),
                    field(
                      exercise,
                      'errorMessage',
                      tr('edit.errorMessage'),
                      limit: 180,
                    ),
                  ]),
                  for (final r in oldRecipients)
                    group(tr('edit.recentGroup'), [
                      field(
                        r,
                        'nameKana',
                        tr('edit.recentRecipient'),
                        id: 'old-name',
                      ),
                      field(
                        bank(r),
                        'name',
                        tr('edit.bank'),
                        id: 'old-bank',
                        limit: 28,
                      ),
                      field(
                        branch(r),
                        'name',
                        tr('edit.branch'),
                        id: 'old-branch-name',
                        limit: 28,
                      ),
                      branchField(r, 'old'),
                      field(
                        r,
                        'accountNumber',
                        tr('edit.accountNumber'),
                        id: 'old-number',
                        digits: 7,
                      ),
                    ]),
                  group(tr('edit.others'), [
                    for (final b in others) ...[
                      field(
                        b,
                        'name',
                        tr('edit.bankId').replaceAll('{id}', b['id']),
                        id: 'bank-${b["id"]}',
                        limit: 28,
                      ),
                      for (final location in b['branches'])
                        field(
                          location,
                          'name',
                          tr('edit.branchName'),
                          id: 'branch-${b["id"]}-${location["code"]}',
                          limit: 28,
                        ),
                    ],
                  ]),
                  TextButton(
                    onPressed: () => save(reset: true),
                    child: Text(tr('edit.resetData')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
