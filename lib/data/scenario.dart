import 'dart:convert';
import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

typedef Json = Map<String, dynamic>;

// Fold full/half-width kana only for comparison. Keep names in the typed script.
String normalize(String input) {
  const kana = 'ヲァィゥェォャュョッーアイウエオカキクケコサシスセソタチツテトナニヌネノハヒフヘホマミムメモヤユヨラリルレロワン';
  const plain = 'ウカキクケコサシスセソタチツテトハヒフヘホ';
  const voiced = 'ヴガギグゲゴザジズゼゾダヂヅデドバビブベボ';
  final expanded = input
      .replaceAllMapped(
        RegExp('[ｦ-ﾝ]'),
        (m) => kana[m[0]!.codeUnitAt(0) - 0xff66],
      )
      .replaceAllMapped(
        RegExp('([$plain])[ﾞ\u3099]'),
        (m) => voiced[plain.indexOf(m[1]!)],
      )
      .replaceAllMapped(
        RegExp('([ハヒフヘホ])[ﾟ\u309a]'),
        (m) => 'パピプペポ'['ハヒフヘホ'.indexOf(m[1]!)],
      );
  return String.fromCharCodes(
    expanded.runes.map((r) {
      // Compare kana in a shared script without modifying composed text.
      if (r >= 0x30a1 && r <= 0x30f6) return r - 0x60;
      if (r >= 0xff01 && r <= 0xff5e) return r - 0xfee0;
      return r;
    }),
  ).toLowerCase().replaceAll(RegExp(r'[\s　]+'), '');
}

// Japanese keyboards can emit full-width digits even in numeric fields.
// Preserve the selection and leading zeroes of account and branch codes.
final japaneseDigits = TextInputFormatter.withFunction((oldValue, next) {
  if (!next.composing.isCollapsed) return next;
  final converted = next.text.replaceAllMapped(
    RegExp('[０-９]'),
    (match) => String.fromCharCode(match[0]!.codeUnitAt(0) - 0xfee0),
  );
  if (!RegExp(r'^\d*$').hasMatch(converted)) return oldValue;
  return next.copyWith(text: converted);
});

bool validDate(String day) {
  final d = DateTime.tryParse(day);
  return d != null &&
      day.length == 10 &&
      d.toIso8601String().split('T').first == day;
}

bool validJst(String stamp) {
  final instant = DateTime.tryParse(stamp);
  if (instant == null || !stamp.endsWith('+09:00')) return false;
  final local = instant.toUtc().add(const Duration(hours: 9));
  return local.toIso8601String().split('.').first ==
      stamp.substring(0, stamp.length - 6);
}

String yen(int value) => NumberFormat('#,##0', 'ja_JP').format(value);
String rate(int bps) => (bps / 100).toStringAsFixed(bps % 10 == 0 ? 1 : 2);
String accountKind(String kind) =>
    const {'ordinary': '普通', 'current': '当座', 'savings': '貯蓄'}[kind]!;
String japanTime(String iso) => DateFormat(
  'yyyy/M/d HH:mm:ss',
  'ja_JP',
).format(DateTime.parse(iso).toUtc().add(const Duration(hours: 9)));

class AccountEntry {
  AccountEntry(this.fields, this.balance);
  final Json fields;
  final int balance;
  bool get credit => fields['kind'] == 'credit';
}

/// One presentation snapshot. Editors work on a deep copy from draft().
class Scenario {
  Scenario._(this._json);
  final Json _json;
  String encode() => jsonEncode(_json);
  Json draft() => jsonDecode(encode()) as Json;
  Json get launcher => _json['launcher'];
  Json get owner => _json['owner'];
  Json get home => _json['home'];
  Json get statement => _json['statement'];
  Json get exercise => _json['exercise'];
  List<Json> get banks => (_json['banks'] as List).cast<Json>();
  List<Json> get recipients => (_json['recipients'] as List).cast<Json>();
  List<String> get recent => (_json['recentIds'] as List).cast<String>();
  Json bank(String id) => banks.firstWhere((b) => b['id'] == id);
  Json branch(Json person) => (bank(person['bankId'])['branches'] as List)
      .cast<Json>()
      .firstWhere((b) => b['code'] == person['branchCode']);
  Json recipient(String id) => recipients.firstWhere((r) => r['id'] == id);
  Json get target => recipient(exercise['recipientId']);
  String get bankAndBranch =>
      "${branch(owner)['name']} (${owner['branchCode']})";
  bool matches(String query) {
    final q = normalize(query);
    return q.isNotEmpty &&
        <String>[
          launcher['displayName'],
          ...List<String>.from(launcher['aliases']),
        ].any((name) => normalize(name).contains(q));
  }

  static int change(Json row) =>
      (row['kind'] == 'credit' ? 1 : -1) * (row['amountYen'] as int);

  List<AccountEntry> get ledger {
    int value = statement['openingYen'];
    return [
      for (final row in (statement['entries'] as List).cast<Json>())
        AccountEntry(row, value += change(row)),
    ];
  }

  int get balance =>
      ledger.isEmpty ? statement['openingYen'] : ledger.last.balance;

  factory Scenario.decode(String data) {
    final value = jsonDecode(data) as Json;
    if (value['schemaVersion'] != 1) {
      throw const FormatException('edit.schemaVersion');
    }
    final s = Scenario._(value);
    void check(bool ok, String message) {
      if (!ok) throw FormatException(message);
    }

    void requiredStrings(Json map, List<String> fields) {
      for (final key in fields) {
        check(
          map[key] is String && (map[key] as String).trim().isNotEmpty,
          'edit.missingValue',
        );
      }
    }

    void checkAliases(Json m) {
      final items = List<String>.from(m['aliases']);
      check(
        items.length <= 12 &&
            items.toSet().length == items.length &&
            items.every(
              (v) => v.trim().isNotEmpty && v.characters.length <= 30,
            ),
        'edit.aliasLimit',
      );
    }

    requiredStrings(s.launcher, ['displayName']);
    checkAliases(s.launcher);
    requiredStrings(s.owner, [
      'displayName',
      'senderKana',
      'accountLabel',
      'lastLogin',
    ]);
    check(validJst(s.owner['lastLogin']), 'edit.invalidLogin');
    requiredStrings(s.home, ['banner', 'versionLabel']);
    for (final key in ['points', 'foreignRateBps', 'domesticRateBps']) {
      check(
        s.home[key] is int &&
            s.home[key] >= 0 &&
            s.home[key] <= (key == 'points' ? 999999999 : 10000),
        'edit.invalidValue',
      );
    }
    requiredStrings(s.exercise, ['errorTitle', 'errorMessage', 'dateLabel']);
    check(s.exercise['result'] == 'restricted', 'edit.invalidExercise');
    check(
      s.banks.length == 9 &&
          s.banks.map((b) => b['id']).toSet().length == 9 &&
          s.banks.map((b) => b['code']).toSet().length == 9,
      'edit.invalidBanks',
    );
    for (final bank in s.banks) {
      requiredStrings(bank, ['id', 'name', 'code']);
      checkAliases(bank);
      final branches = (bank['branches'] as List).cast<Json>();
      check(
        RegExp(r'^[0-9]{4}$').hasMatch(bank['code']) &&
            branches.isNotEmpty &&
            branches.length <= 100 &&
            branches.map((b) => b['code']).toSet().length == branches.length,
        'edit.invalidBranch',
      );
      for (final branch in branches) {
        requiredStrings(branch, ['name', 'code']);
        check(
          RegExp(r'^[0-9]{3}$').hasMatch(branch['code']),
          'edit.invalidBranchCode',
        );
      }
    }
    final recipientIds = s.recipients.map((r) => r['id']).toSet();
    check(
      s.recipients.isNotEmpty &&
          s.recipients.length <= 100 &&
          recipientIds.length == s.recipients.length,
      'edit.duplicate',
    );
    check(
      s.recent.length <= 20 && s.recent.toSet().length == s.recent.length,
      'edit.tooManyRecent',
    );
    for (final person in [s.owner, ...s.recipients]) {
      check(
        s.banks.any(
          (b) =>
              b['id'] == person['bankId'] &&
              (b['branches'] as List).any(
                (br) => br['code'] == person['branchCode'],
              ),
        ),
        'edit.invalidBranch',
      );
      check(
        RegExp(r'^[0-9]{7}$').hasMatch(person['accountNumber']),
        'edit.invalidNumber',
      );
    }
    final keys = <String>{};
    for (final r in s.recipients) {
      requiredStrings(r, ['id', 'nameKana', 'accountType']);
      check(
        const {'ordinary', 'current', 'savings'}.contains(r['accountType']),
        'edit.invalidExercise',
      );
      check(
        keys.add(
          "${r['bankId']}-${r['branchCode']}-${r['accountType']}-${r['accountNumber']}",
        ),
        'edit.duplicate',
      );
    }
    for (final id in [...s.recent, s.exercise['recipientId'] as String]) {
      check(recipientIds.contains(id), 'edit.invalidExercise');
    }
    final first = s.statement['from'] as String;
    final last = s.statement['to'] as String;
    check(
      validDate(first) && validDate(last) && first.compareTo(last) <= 0,
      'edit.invalidPeriod',
    );
    final entries = (s.statement['entries'] as List).cast<Json>();
    check(entries.length <= 100, 'edit.invalidOrder');
    for (final row in entries) {
      row.putIfAbsent('memo', () => '');
      check(
        row['amountYen'] is int &&
            row['memo'] is String &&
            (row['memo'] as String).characters.length <= 80,
        'edit.invalidValue',
      );
    }
    int opening = s.statement['openingYen'];
    check(opening >= 0 && opening <= 999999999, 'edit.invalidOpening');
    var prior = '';
    for (final entry in s.ledger) {
      final row = entry.fields;
      requiredStrings(row, ['at', 'label', 'ref']);
      final time = row['at'] as String;
      check(
        validJst(time) &&
            time.compareTo(prior) >= 0 &&
            time.substring(0, 10).compareTo(first) >= 0 &&
            time.substring(0, 10).compareTo(last) <= 0,
        'edit.invalidOrder',
      );
      prior = time;
      check(
        const {'debit', 'credit', 'fee'}.contains(row['kind']) &&
            row['amountYen'] > 0 &&
            row['amountYen'] <= 999999999 &&
            entry.balance >= 0 &&
            entry.balance <= 999999999,
        'edit.invalidBalance',
      );
    }
    check(
      s.exercise['suggestedYen'] is int &&
          s.exercise['suggestedYen'] > 0 &&
          s.exercise['suggestedYen'] <= s.balance,
      'edit.invalidSuggestion',
    );
    return s;
  }
}

class ScenarioStore {
  const ScenarioStore();
  static const _channel = MethodChannel('training/scenario');
  Future<Scenario> seed() async => Scenario.decode(
    await rootBundle.loadString('assets/demo/scenario.v1.json'),
  );
  Future<Scenario> load() async {
    final raw = await _channel.invokeMethod<String>('read');
    return raw == null ? seed() : Scenario.decode(raw);
  }

  Future<void> save(Scenario scenario) async {
    final raw = scenario.encode();
    await _channel.invokeMethod<void>('write', raw);
    if (await _channel.invokeMethod<String>('read') != raw) {
      throw StateError('Read-back verification failed');
    }
  }
}

// Only the switch state is held for the session, never the drawing.
class HideTraceCubit extends Cubit<bool> {
  HideTraceCubit() : super(false);
  void setHidden(bool hidden) => emit(hidden);
}

class ScenarioCubit extends Cubit<Scenario> {
  ScenarioCubit(this.store, super.initialState);
  final ScenarioStore store;
  Future<void> save(Json draft) async {
    final next = Scenario.decode(jsonEncode(draft));
    await store.save(next);
    emit(next);
  }
}
