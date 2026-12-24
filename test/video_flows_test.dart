import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jp_bank_training/core/ui.dart' show Dots, Money;
import 'package:jp_bank_training/data/scenario.dart';

import 'training_harness.dart';

// Same ledger shape and ending balance as the recordings, using only local
// practice data. A debit and its fee deliberately share a reference and time.
Scenario _recordingScenario() {
  final draft = sample.draft();
  final statement = draft['statement'] as Json;
  statement['openingYen'] = 0;
  final entries = statement['entries'] as List;
  entries[1]['amountYen'] = 48000;
  entries.add({
    'at': '2026-12-11T10:30:00+09:00',
    'ref': '00003',
    'kind': 'debit',
    'amountYen': 1500,
    'label': 'デモカード決済',
    'memo': '',
  });
  return Scenario.decode(jsonEncode(draft));
}

class _ReadOnlyStore extends TestStore {
  _ReadOnlyStore() {
    current = _recordingScenario();
  }

  @override
  Future<void> save(Scenario data) async =>
      throw StateError('The rehearsal must not save a transaction');
}

void _checkHome(WidgetTester tester) {
  expect(byKey('home-0').hitTestable(), findsOneWidget);
  expect(tester.widget<Money>(find.byKey(const ValueKey(false))).amount, '355');
}

Future<void> _enterPractice(WidgetTester tester) async {
  // Use an unrelated practice gesture, never the pattern from a recording.
  final rect = tester.getRect(byKey('practice-grid'));
  Offset dot(int x, int y) =>
      rect.topLeft +
      Offset((x + .5) * rect.width / 3, (y + .5) * rect.height / 3);
  final drag = await tester.startGesture(dot(0, 0));
  await drag.moveTo(dot(0, 1));
  await drag.moveTo(dot(1, 1));
  await drag.moveTo(dot(1, 2));
  await drag.up();
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(milliseconds: 300));
  expect(byKey('overview-wait'), findsOneWidget);
  expect(byKey('home-0').hitTestable(), findsNothing);
  await tester.pumpAndSettle();
}

Future<void> _open(WidgetTester tester, String key) async {
  await tester.tap(byKey(key));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 850));
  expect(byKey('close-flow'), findsOneWidget);
  expect(find.byType(Dots), findsOneWidget);
  await tester.pumpAndSettle();
}

Future<void> _closeToHome(WidgetTester tester) async {
  await tester.tap(byKey('close-flow'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 130));
  expect(tester.getTopLeft(byKey('close-flow')).dy, greaterThan(70));
  await tester.pump(const Duration(milliseconds: 320));
  expect(byKey('close-flow').hitTestable(), findsNothing);
  expect(find.byType(Dots), findsNothing);
  await tester.pump(const Duration(milliseconds: 550));
  expect(find.byType(Dots), findsOneWidget);
  expect(byKey('home-0').hitTestable(), findsNothing);
  await tester.pumpAndSettle();
  _checkHome(tester);
}

// First recording 00:06–00:18, second recording 00:13–00:26.
Future<void> _restrictedTransfer(WidgetTester tester, Scenario scenario) async {
  _checkHome(tester);
  await _open(tester, 'home-0');
  final recent = byKey('history-r1');
  expect(find.text('履歴'), findsOneWidget);
  await press(tester, recent);
  expect(
    byKey('amount'),
    findsOneWidget,
    reason: 'A saved recipient goes directly to the amount',
  );
  expect(byKey('account-number'), findsNothing);
  expect(find.text('受取人名確認'), findsNothing);
  expect(find.text('デモショウテン 様'), findsOneWidget);
  expect(find.text('普通　0000102'), findsOneWidget);
  expect(find.text('355円'), findsOneWidget);
  expect(find.text('最短日'), findsOneWidget);
  expect(
    tester.widget<TextField>(byKey('transfer-sender')).controller!.text,
    scenario.owner['senderKana'],
  );
  final confirm = find.widgetWithText(FilledButton, '確認へ進む');
  expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
  expect(
    find
        .descendant(of: byKey('amount'), matching: find.text('円'))
        .hitTestable(),
    findsOneWidget,
  );
  await preview(tester, 'videos/amount');

  await tester.tap(byKey('amount'));
  tester.view.viewInsets = const FakeViewPadding(bottom: 216);
  await tester.pumpAndSettle();
  expect(find.text('完了').hitTestable(), findsOneWidget);
  expect(confirm, findsNothing);
  for (final input in ['1', '10', '100']) {
    await tester.enterText(byKey('amount'), input);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(byKey('amount')).controller!.text, input);
  }
  expect(find.text('355円').hitTestable(), findsOneWidget);
  await preview(tester, 'videos/keyboard', aboveKeyboard: true);
  expect(
    tester.getBottomLeft(find.text('最短日')).dy,
    lessThan(tester.getTopLeft(find.text('完了')).dy),
  );
  await tester.tap(find.text('完了'));
  tester.view.resetViewInsets();
  await tester.pumpAndSettle();
  expect(
    tester.widget<TextField>(byKey('amount')).focusNode!.hasFocus,
    isFalse,
  );
  expect(tester.widget<FilledButton>(confirm).onPressed, isNotNull);
  await preview(tester, 'videos/ready');
  expect(byKey('transfer-sender').hitTestable(), findsOneWidget);
  await tester.tap(confirm);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
  expect(byKey('transfer-wait'), findsOneWidget);
  expect(byKey('close-flow').hitTestable(), findsNothing);
  expect(confirm.hitTestable(), findsNothing);
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
  expect(find.text(scenario.exercise['errorTitle']), findsOneWidget);
  expect(find.textContaining('取引制限エラー'), findsOneWidget);
  expect(recent, findsOneWidget);
  expect(byKey('amount'), findsNothing);
  expect(
    tester.getTopLeft(byKey('restriction-backdrop')).dy,
    greaterThanOrEqualTo(tester.getBottomLeft(find.byType(AppBar)).dy),
  );
  await preview(tester, 'videos/restricted');
  await press(tester, find.text('閉じる'));
  expect(recent.hitTestable(), findsOneWidget);
  expect(find.text('新しい振込先'), findsOneWidget);
  await _closeToHome(tester);
}

Future<void> _statement(WidgetTester tester) async {
  await _open(tester, 'home-2');
  final scroll = byKey('statement-scroll');
  final period = find.text('2026/9/14〜2026/12/14');
  expect(find.text('普通預金取引明細照会'), findsOneWidget);
  expect(period, findsOneWidget);
  expect(find.text('メモ'), findsNWidgets(4));
  expect(find.text('出金'), findsNWidgets(3));
  expect(find.text('入金'), findsOneWidget);
  final amounts = tester.widgetList<Money>(find.byType(Money)).toList();
  expect(amounts.map((m) => m.amount), ['1,500', '145', '48,000', '50,000']);
  expect(
    amounts.take(3).every((m) => m.color == const Color(0xfffd5c5c)),
    isTrue,
  );
  expect(amounts.last.color, const Color(0xff2455aa));
  expect(
    tester.getTopLeft(find.text('振込手数料')).dy,
    lessThan(tester.getTopLeft(find.text('振込　デモ商店')).dy),
  );
  expect(find.text('取引番号：00003　 残高：355円'), findsOneWidget);
  expect(find.text('取引番号：00002　 残高：1,855円'), findsOneWidget);
  expect(find.text('取引番号：00002　 残高：2,000円'), findsOneWidget);
  await preview(tester, 'videos/statement');
  final originalY = tester.getTopLeft(period).dy;
  await tester.drag(scroll, const Offset(0, -200));
  await tester.pumpAndSettle();
  final pinnedY = tester.getTopLeft(period).dy;
  expect(pinnedY, lessThan(originalY));
  await tester.drag(scroll, const Offset(0, -420));
  await tester.pumpAndSettle();
  expect(tester.getTopLeft(period).dy, closeTo(pinnedY, .5));
  expect(find.text('表示順').hitTestable(), findsOneWidget);
  expect(find.text('期間選択').hitTestable(), findsOneWidget);
  expect(find.text('取引番号：00001　 残高：50,000円').hitTestable(), findsOneWidget);
  await preview(tester, 'videos/statement-bottom');
  await tester.drag(scroll, const Offset(0, 920));
  await tester.pumpAndSettle();
  expect(tester.getTopLeft(period).dy, closeTo(originalY, .5));
  expect(find.text('デモカード決済').hitTestable(), findsOneWidget);
  await _closeToHome(tester);
}

void main() {
  initTrainingTests();

  testWidgets(
    'Video 1 - recent recipient, 100 yen, restricted, return and reset',
    (tester) async {
      final store = _ReadOnlyStore();
      final before = store.current.encode();
      await mount(tester, store, const Size(390, 844));
      await launch(tester);
      await skip(tester);
      await _restrictedTransfer(tester, store.current);
      await press(tester, byKey('home-0'));
      await press(tester, byKey('history-r1'));
      expect(
        tester.widget<TextField>(byKey('amount')).controller!.text,
        isEmpty,
      );
      await press(tester, find.text('戻る'));
      expect(byKey('history-r1'), findsOneWidget);
      expect(store.current.encode(), before);
    },
  );

  testWidgets(
    'Video 2 - practice, restricted, scroll statement both ways, return',
    (tester) async {
      final store = _ReadOnlyStore();
      final before = store.current.encode();
      await mount(tester, store, const Size(375, 667));
      await launch(tester);
      await _enterPractice(tester);
      await _restrictedTransfer(tester, store.current);
      await _statement(tester);
      expect(store.current.encode(), before);
    },
  );

  testWidgets(
    'Video 2 - statement pins its period and keeps same-time fees distinct',
    (tester) async {
      await mount(tester, _ReadOnlyStore(), const Size(375, 667));
      await launch(tester);
      await skip(tester);
      await _statement(tester);
    },
  );
}
