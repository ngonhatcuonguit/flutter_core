import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart' show CupertinoSwitch;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:jp_bank_training/data/scenario.dart';
import 'package:jp_bank_training/main.dart';

final sample = Scenario.decode(
  File('assets/demo/scenario.v1.json').readAsStringSync(),
);

class TestStore extends ScenarioStore {
  Scenario current = sample;
  @override
  Future<Scenario> load() async => current;
  @override
  Future<void> save(Scenario data) async {
    current = Scenario.decode(data.encode());
  }
}

Finder byKey(String key) => find.byKey(Key(key));
const boundaryKey = Key('screen');
Future<void> mount(WidgetTester tester, TestStore store, Size size) async {
  rootBundle.clear();
  final view = tester.view;
  view.devicePixelRatio = 1;
  view.physicalSize = size;
  final safe = FakeViewPadding(
    top: size.height >= 852
        ? 59
        : size.height > 800
        ? 47
        : 20,
    bottom: size.height > 800 ? 34 : 0,
  );
  view.padding = safe;
  view.viewPadding = safe;
  addTearDown(view.reset);
  await tester.pumpWidget(
    RepaintBoundary(
      key: boundaryKey,
      child: TrainingApp(initial: await store.load(), store: store),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> preview(
  WidgetTester tester,
  String name, {
  bool settle = true,
}) async {
  if (!const bool.fromEnvironment('WRITE_PREVIEWS')) return;
  if (settle) await tester.pumpAndSettle();
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(boundaryKey),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1.5);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('docs/jp-bank-demo/previews/$name.png');
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

Future<void> press(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> launch(WidgetTester tester, {bool viaSearch = false}) async {
  await tester.tap(byKey(viaSearch ? 'result-icon' : 'launch-icon'));
  await tester.pump();
  if (viaSearch) {
    await tester.pump(const Duration(milliseconds: 530));
    await preview(tester, '14-splash', settle: false);
  }
  await tester.pump(const Duration(milliseconds: 1050));
  await tester.pumpAndSettle();
  expect(find.text('ログイン'), findsOneWidget);
}

Future<void> skip(WidgetTester tester) async {
  await tester.tap(byKey('skip-practice'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 750));
  await tester.pumpAndSettle();
  expect(byKey('home-0'), findsOneWidget);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await initializeDateFormatting('ja_JP');
    for (final item in {
      'Noto Sans JP': 'assets/fonts/NotoSansJP.ttf',
      'MaterialIcons': 'fonts/MaterialIcons-Regular.otf',
      'packages/cupertino_icons/CupertinoIcons':
          'packages/cupertino_icons/assets/CupertinoIcons.ttf',
    }.entries) {
      final loader = FontLoader(item.key)..addFont(rootBundle.load(item.value));
      await loader.load();
    }
  });

  test('balance, reversal order, and matching remain deterministic', () {
    expect(sample.ledger.map((e) => e.balance), [50016, 516, 371]);
    expect(sample.matches('  ＢＡＮＫ '), isTrue);
    expect(sample.matches('銀行'), isTrue);
    expect(sample.matches('ギンコウ'), isTrue);
    expect(sample.matches('フリコミ'), isTrue);
    expect(sample.matches('JP'), isTrue);
    expect(sample.matches(' '), isFalse);
    expect(sample.matches('calendar'), isFalse);
    expect(sample.balance, 371);
    expect(sample.target['accountNumber'], '0000123');
    expect(
      () => Scenario.decode(
        sample.encode().replaceFirst('"schemaVersion":1', '"schemaVersion":42'),
      ),
      throwsFormatException,
    );
  });
  test(
    'platform store seeds on first run, verifies saved bytes, detects read failure',
    () async {
      const channel = MethodChannel('training/scenario');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      String? saved;
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'read') return saved;
        if (call.method == 'write') saved = call.arguments as String;
        return null;
      });
      const store = ScenarioStore();
      expect((await store.load()).balance, 371);
      await store.save(sample);
      expect(saved, sample.encode());
      expect((await store.load()).encode(), sample.encode());
      messenger.setMockMethodCallHandler(channel, (_) async => null);
      await expectLater(store.save(sample), throwsStateError);
    },
  );

  for (final size in const [
    Size(320, 568),
    Size(360, 780),
    Size(375, 667),
    Size(390, 844),
    Size(393, 852),
    Size(430, 932),
  ]) {
    testWidgets('direct launch, practice, tabs and statement at $size', (
      tester,
    ) async {
      await mount(tester, TestStore(), size);
      final capture = size.width == 390;
      if (capture) await preview(tester, '01-launcher');
      await launch(tester);
      if (capture) await preview(tester, '03-practice');
      await skip(tester);
      if (capture) await preview(tester, '04-overview');
      await press(tester, byKey('tab-4'));
      if (capture) await preview(tester, '05-account');
      expect(find.text('研修 太郎 様'), findsOneWidget);
      await press(tester, byKey('tab-1'));
      if (capture) await preview(tester, '06-services');
      await press(tester, byKey('all-2'));
      expect(find.text('普通預金取引明細照会'), findsOneWidget);
      if (capture) await preview(tester, '07-statement');
      await press(tester, byKey('close-flow'));
      expect(byKey('all-2'), findsOneWidget);
      await press(tester, byKey('tab-0'));
      await press(tester, byKey('home-0'));
      if (capture) await preview(tester, '08-transfer');
      await press(tester, find.text('新しい振込先'));
      if (capture) await preview(tester, '09-banks');
      expect(find.text('さくらデモ銀行'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('privacy is a session preference and only changes the drawing', (
    tester,
  ) async {
    final store = TestStore();
    await mount(tester, store, const Size(390, 844));
    await launch(tester);
    await skip(tester);
    await press(tester, byKey('tab-4'));
    await press(tester, byKey('hide-trace'));
    expect(tester.widget<CupertinoSwitch>(byKey('hide-trace')).value, isTrue);
    await tester.drag(find.text('プライバシー設定'), const Offset(0, 540));
    await tester.pumpAndSettle();
    await press(tester, find.text('ログアウト'));
    await launch(tester);
    await skip(tester);
    await press(tester, byKey('tab-4'));
    expect(tester.widget<CupertinoSwitch>(byKey('hide-trace')).value, isTrue);
    expect(store.current.encode(), sample.encode());
  });

  testWidgets('search only the demo and enter with a practice gesture', (
    tester,
  ) async {
    await mount(tester, TestStore(), const Size(390, 844));
    await press(tester, byKey('open-search'));
    expect(byKey('result-icon'), findsNothing);
    await tester.enterText(byKey('launcher-query'), 'hello');
    await tester.pumpAndSettle();
    expect(byKey('result-icon'), findsNothing);
    await tester.enterText(byKey('launcher-query'), 'ＢＡＮＫ');
    await tester.pumpAndSettle();
    expect(byKey('result-icon'), findsOneWidget);
    await preview(tester, '02-search');
    tester.view.viewInsets = const FakeViewPadding(bottom: 322);
    await tester.pumpAndSettle();
    expect(
      tester.getBottomLeft(byKey('launcher-query')).dy,
      lessThan(844 - 322),
    );
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    await launch(tester, viaSearch: true);
    final box = tester.getRect(byKey('practice-grid'));
    Offset center(int x, int y) =>
        box.topLeft +
        Offset((x + .5) * box.width / 3, (y + .5) * box.height / 3);
    final drag = await tester.startGesture(center(0, 0));
    await drag.moveTo(center(1, 0));
    await drag.moveTo(center(2, 0));
    await drag.moveTo(center(2, 1));
    await drag.moveTo(center(2, 2));
    await drag.up();
    await tester.pump(const Duration(milliseconds: 260));
    await preview(tester, '21-practice-wait', settle: false);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(byKey('home-0'), findsOneWidget);
  });

  testWidgets('swiping down, cancelling search and discarding settings', (
    tester,
  ) async {
    final store = TestStore();
    await mount(tester, store, const Size(375, 667));
    await tester.fling(byKey('launch-icon'), const Offset(0, 120), 800);
    await tester.pumpAndSettle();
    expect(byKey('launcher-query'), findsOneWidget);
    await press(tester, find.text('キャンセル'));
    expect(byKey('launcher-query'), findsNothing);
    await tester.longPress(byKey('demo-badge'));
    await tester.pumpAndSettle();
    expect(find.text('デモ設定'), findsOneWidget);
    await tester.enterText(byKey('balance'), '10');
    await press(tester, byKey('editor-language'));
    expect(tester.widget<TextFormField>(byKey('balance')).initialValue, '10');
    await tester.tap(byKey('save-settings'));
    await tester.pumpAndSettle();
    expect(find.text('Cấu hình demo'), findsOneWidget);
    expect(store.current.balance, 371);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await press(tester, find.text('Bỏ thay đổi'));
    expect(byKey('launch-icon'), findsOneWidget);
  });

  test(
    'date validation rejects normalized timestamps and corrupt references',
    () {
      expect(validDate('2026-02-30'), isFalse);
      expect(validJst('2026-04-08T25:00:00+09:00'), isFalse);
      expect(
        () => Scenario.decode(
          sample.encode().replaceFirst(
            sample.owner['lastLogin'] as String,
            '2026-02-30T10:05:00+09:00',
          ),
        ),
        throwsFormatException,
      );
      expect(
        () => Scenario.decode(sample.encode().replaceFirst('0000123', '123')),
        throwsFormatException,
      );
    },
  );

  testWidgets('long press edits local scenario and survives restart', (
    tester,
  ) async {
    final store = TestStore();
    await mount(tester, store, const Size(390, 844));
    await tester.longPress(byKey('demo-badge'));
    await tester.pumpAndSettle();
    await preview(tester, '10-editor');
    expect(find.text('デモ設定'), findsOneWidget);
    await tester.enterText(byKey('displayName'), 'テスト 太郎');
    await tester.enterText(byKey('balance'), '871');
    await tester.tap(byKey('save-settings'));
    await tester.pumpAndSettle();
    expect(store.current.balance, 871);
    expect(store.current.statement['openingYen'], 516);
    await tester.pumpWidget(const SizedBox.shrink());
    await mount(tester, store, const Size(390, 844));
    await launch(tester);
    await skip(tester);
    await press(tester, byKey('tab-4'));
    expect(find.text('テスト 太郎 様'), findsOneWidget);
  });
  testWidgets(
    'iPhone text scaling, smaller displays and reduced motion',
    (tester) async {
      final platform = tester.platformDispatcher;
      platform.textScaleFactorTestValue = 1.45;
      platform.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(platform.clearTextScaleFactorTestValue);
      addTearDown(platform.clearAccessibilityFeaturesTestValue);
      await mount(tester, TestStore(), const Size(375, 667));
      expect(
        MediaQuery.textScalerOf(tester.element(byKey('launch-icon'))).scale(10),
        14.5,
      );
      await launch(tester);
      await skip(tester);
      await press(tester, byKey('toggle-balance'));
      expect(find.textContaining('•••••', findRichText: true), findsOneWidget);
      await press(tester, byKey('toggle-balance'));
      await press(tester, byKey('toggle-services'));
      expect(byKey('home-6'), findsNothing);
      await press(tester, byKey('tab-4'));
      await press(tester, byKey('tab-1'));
      await press(tester, byKey('all-2'));
      await press(tester, byKey('close-flow'));
      await press(tester, byKey('tab-0'));
      await press(tester, byKey('home-0'));
      await press(tester, find.text('新しい振込先'));
      await press(tester, find.text('さくらデモ銀行'));
      await tester.enterText(byKey('directory'), 'あおば');
      await tester.pumpAndSettle();
      await press(tester, find.text('あおば支店 (012)'));
      await tester.enterText(byKey('account-number'), '0000123');
      await tester.pumpAndSettle();
      await press(tester, find.text('受取人名確認'));
      await press(tester, find.text('次へ'));
      await press(tester, find.text('次へ'));
      expect(byKey('amount'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Japanese input retains composition and clears the branch field',
    (tester) async {
      await mount(tester, TestStore(), const Size(390, 844));
      await launch(tester);
      await skip(tester);
      await press(tester, byKey('home-0'));
      await press(tester, find.text('新しい振込先'));
      await press(tester, find.text('さくらデモ銀行'));
      const composing = TextEditingValue(
        text: 'あおば',
        selection: TextSelection.collapsed(offset: 3),
        composing: TextRange(start: 0, end: 3),
      );
      tester.testTextInput.updateEditingValue(composing);
      tester.view.viewInsets = const FakeViewPadding(bottom: 340);
      await tester.pumpAndSettle();
      final input = tester.widget<TextField>(byKey('directory'));
      expect(input.controller!.value, composing);
      expect(find.text('あおば支店 (012)'), findsOneWidget);
      expect(find.text('完了'), findsOneWidget);
      await press(tester, find.byTooltip('クリア'));
      expect(input.controller!.text, isEmpty);
      await tester.enterText(byKey('directory'), '０１２');
      await tester.pumpAndSettle();
      await press(tester, find.text('あおば支店 (012)'));
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(byKey('account-number')).keyboardType,
        TextInputType.number,
      );
    },
  );

  testWidgets(
    'two-step name confirmation ends in a restriction without changing the ledger',
    (tester) async {
      final store = TestStore();
      await mount(tester, store, const Size(390, 844));
      await launch(tester);
      await skip(tester);
      await press(tester, byKey('home-0'));
      await press(tester, find.text('新しい振込先'));
      await press(tester, find.text('さくらデモ銀行'));
      await tester.enterText(byKey('directory'), '０１２');
      await tester.pumpAndSettle();
      await preview(tester, '15-branch');
      await press(tester, find.text('あおば支店 (012)'));
      await preview(tester, '16-form');
      await tester.enterText(byKey('account-number'), '000');
      await tester.pumpAndSettle();
      await press(tester, find.text('受取人名確認'));
      expect(find.text('7桁で入力してください'), findsOneWidget);
      await tester.enterText(byKey('account-number'), '００００１２３');
      await tester.pumpAndSettle();
      await preview(tester, '17-number');
      await press(tester, find.text('受取人名確認'));
      expect(find.text('受取人名の確認'), findsOneWidget);
      await preview(tester, '18-confirm');
      await press(tester, find.text('次へ'));
      expect(find.text('サンプル　ハナコ'), findsOneWidget);
      await preview(tester, '11-recipient');
      await press(tester, find.text('次へ'));
      expect(find.textContaining('練習の目安は100円'), findsOneWidget);
      await preview(tester, '19-amount-start');
      await tester.enterText(byKey('amount'), '999');
      await tester.pumpAndSettle();
      expect(find.text('残高が不足しています'), findsOneWidget);
      tester.view.viewInsets = const FakeViewPadding(bottom: 302);
      await tester.pumpAndSettle();
      expect(find.text('完了'), findsOneWidget);
      expect(find.text('確認へ進む'), findsNothing);
      tester.view.resetViewInsets();
      await tester.enterText(byKey('amount'), '１００');
      await tester.pumpAndSettle();
      await preview(tester, '12-amount');
      await tester.tap(find.text('確認へ進む'));
      await tester.pump(const Duration(milliseconds: 260));
      await preview(tester, '20-loading', settle: false);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('エラーが発生しました。'), findsOneWidget);
      expect(
        tester.getTopLeft(byKey('restriction-backdrop')).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(find.byType(AppBar)).dy),
      );
      await preview(tester, '13-restriction');
      await press(tester, find.text('閉じる'));
      expect(find.text('新しい振込先'), findsOneWidget);
      expect(store.current.encode(), sample.encode());
      expect(store.current.balance, 371);
    },
  );
}
