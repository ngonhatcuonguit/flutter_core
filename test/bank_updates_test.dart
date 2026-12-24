import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jp_bank_training/data/scenario.dart';
import 'training_harness.dart';

Future<void> enter(WidgetTester tester, String key, String value) async {
  await tester.ensureVisible(byKey(key));
  await tester.pumpAndSettle();
  await tester.enterText(byKey(key), value);
  await tester.pumpAndSettle();
}

Future<void> dashboard(WidgetTester tester, TestStore store) async {
  await mount(tester, store, const Size(375, 667), dpr: 2);
  await launch(tester);
  await skip(tester);
}

void main() {
  initTrainingTests();

  testWidgets(
    'owner branch override survives restart and leaves directory intact',
    (tester) async {
      final store = TestStore();
      await dashboard(tester, store);
      await tester.longPress(byKey('tab-4'));
      await tester.pumpAndSettle();
      await enter(tester, 'owner-branchName', 'あおぞら自由支店');
      await press(tester, byKey('save-settings'));
      expect(store.current.bankAndBranch, 'あおぞら自由支店 (001)');
      expect(store.current.bank('b1')['branches'][0]['name'], 'ひかり支店');
      await tester.pumpWidget(const SizedBox.shrink());
      await dashboard(tester, store);
      expect(find.textContaining('あおぞら自由支店', findRichText: true), findsWidgets);
      await press(tester, byKey('tab-4'));
      expect(find.text('あおぞら自由支店 (001)'), findsOneWidget);
      await tester.longPress(byKey('tab-4'));
      await tester.pumpAndSettle();
      await enter(tester, 'owner-branchName', 'ひかり支店');
      await press(tester, byKey('save-settings'));
      expect(store.current.owner.containsKey('branchName'), isFalse);
    },
  );

  testWidgets(
    'history adds three recipients, edits in place and opens the selected record',
    (tester) async {
      final store = TestStore();
      await dashboard(tester, store);
      await press(tester, byKey('home-0'));
      await press(tester, byKey('edit-history'));
      expect(byKey('edit-owner'), findsNothing);
      for (final i in [1, 2, 3]) {
        await press(tester, byKey('add-person'));
        await enter(tester, 'record-nameKana', 'テスト $i');
        await enter(tester, 'record-accountNumber', '000020$i');
        await press(tester, byKey('apply-record'));
      }
      await press(tester, byKey('save-settings'));
      expect(store.current.recent, ['r1', 'r3', 'r4', 'r5']);
      await press(tester, byKey('edit-history'));
      await press(tester, byKey('person-3'));
      await enter(tester, 'record-nameKana', 'テスト 修正');
      await enter(tester, 'record-bankName', '練習用銀行');
      await enter(tester, 'record-branchName', '練習用支店');
      await enter(tester, 'record-accountNumber', '００００２２２');
      await press(tester, byKey('account-type-ordinary'));
      await press(tester, find.text(accountKind('current')).last);
      await press(tester, byKey('apply-record'));
      await press(tester, byKey('save-settings'));
      expect(store.current.statement, sample.statement);
      expect(store.current.target, sample.target);
      expect(store.current.owner, sample.owner);
      expect(store.current.recipient('r3').containsKey('bankName'), isFalse);
      await press(tester, byKey('history-r4'));
      expect(find.text('練習用銀行'), findsOneWidget);
      expect(find.text('練習用支店'), findsOneWidget);
      expect(find.text('${accountKind('current')}　0000222'), findsOneWidget);
      expect(find.text('テスト 修正 様'), findsOneWidget);
      await press(tester, find.text('戻る'));
      await press(tester, byKey('history-r5'));
      expect(find.text('テスト 3 様'), findsOneWidget);
      expect(find.text('練習用銀行'), findsNothing);
    },
  );

  testWidgets(
    'link cards shimmer only on account entry and preserve surrounding layout',
    (tester) async {
      await dashboard(tester, TestStore());
      for (var i = 0; i < 2; i++) {
        await tester.tap(byKey('tab-4'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(byKey('links-shimmer'), findsOneWidget);
        expect(find.text('連携する').hitTestable(), findsNothing);
        final number = tester.getTopLeft(find.text('口座番号'));
        final login = tester.getTopLeft(find.text('前回ログイン日時'));
        await tester.pump(const Duration(milliseconds: 360));
        expect(byKey('links-shimmer'), findsNothing);
        expect(find.text('連携する').hitTestable(), findsNWidgets(2));
        expect(tester.getTopLeft(find.text('前回ログイン日時')), login);
        expect(tester.getTopLeft(find.text('口座番号')), number);
        await press(tester, byKey('tab-0'));
      }
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pump();
      await tester.tap(byKey('tab-4'));
      await tester.pump();
      expect(byKey('links-shimmer'), findsNothing);
      expect(find.text('連携する').hitTestable(), findsNWidgets(2));
    },
  );

  testWidgets(
    'SE statement, dismissible update, recommendation order and news',
    (tester) async {
      await dashboard(tester, TestStore());
      expect(find.text(updateNotice), findsOneWidget);
      await press(tester, byKey('dismiss-banner'));
      expect(find.text(updateNotice), findsNothing);
      await press(tester, byKey('home-2'));
      expect(tester.getCenter(find.text('普通預金取引明細照会')).dy, closeTo(97, .5));
      final dots = find.byType(CircleAvatar);
      expect(tester.getRect(dots.first), const Rect.fromLTWH(16, 218, 40, 40));
      expect(tester.getTopLeft(dots.at(1)).dy, closeTo(353, 1));
      await press(tester, byKey('close-flow'));
      await tester.drag(
        find.byKey(const PageStorageKey('dashboard')),
        const Offset(0, 400),
      );
      await tester.pumpAndSettle();
      await press(tester, byKey('campaign-jump'));
      expect(
        tester.getTopLeft(byKey('offer-lottery')).dx,
        lessThan(tester.getTopLeft(byKey('offer-deposit')).dx),
      );
      expect(find.text('あと3日'), findsOneWidget);
      expect(find.text(sample.newestNews.first['title']), findsOneWidget);
    },
  );

  testWidgets(
    'empty history can be repopulated without changing the exercise',
    (tester) async {
      final store = TestStore()
        ..current = Scenario.decode(
          jsonEncode(sample.draft()..['recentIds'] = []),
        );
      await dashboard(tester, store);
      await press(tester, byKey('home-0'));
      await press(tester, byKey('edit-history'));
      await press(tester, byKey('recent-1'));
      store.fail = true;
      await press(tester, byKey('save-settings'));
      expect(store.current.recent, isEmpty);
      expect(tester.widget<CheckboxListTile>(byKey('recent-1')).value, isTrue);
      store.fail = false;
      await press(tester, byKey('save-settings'));
      expect(store.current.recent, ['r2']);
      expect(byKey('history-r2'), findsOneWidget);
      expect(store.current.exercise, sample.exercise);
    },
  );

  test(
    'stored branch names are validated and legacy defaults are upgraded',
    () {
      final draft = sample.draft();
      draft['home']['banner'] = '振込の練習を始めましょう';
      draft['home']['pointUntil'] = '12月27日（日）まで';
      final data = Scenario.decode(jsonEncode(draft));
      expect(data.home['banner'], updateNotice);
      expect(data.home['pointUntil'], 'あと3日');
      for (final input in ['', 42, 'あ' * 41]) {
        draft['owner']['branchName'] = input;
        expect(() => Scenario.decode(jsonEncode(draft)), throwsFormatException);
      }
    },
  );

  test('previous versions keep user-edited text', () {
    final draft = sample.draft();
    draft['home']['banner'] = '新しいお知らせ';
    draft['home']['pointUntil'] = '自由入力';
    draft['news'][0]['title'] = '練習用';
    final data = Scenario.decode(jsonEncode(draft));
    expect(data.home['banner'], '新しいお知らせ');
    expect(data.home['pointUntil'], '自由入力');
    expect(data.news.first['title'], '練習用');
  });
}
