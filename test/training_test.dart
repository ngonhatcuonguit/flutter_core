import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart' show CupertinoSwitch;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:jp_bank_training/core/art.dart' show Art;
import 'package:jp_bank_training/core/ui.dart' show Dots, Money;
import 'package:jp_bank_training/data/scenario.dart';
import 'package:jp_bank_training/features/editor/inputs.dart';
import 'package:jp_bank_training/features/launcher/artwork.dart';
import 'package:jp_bank_training/features/launcher/layout.dart';
import 'package:jp_bank_training/features/overview/overview.dart' show services;
import 'package:jp_bank_training/features/transfer/bank_mark.dart';
import 'package:jp_bank_training/main.dart';
import 'package:vector_graphics/vector_graphics.dart' show vg, AssetBytesLoader;

final sample = Scenario.decode(
  File('assets/demo/scenario.v1.json').readAsStringSync(),
);

class TestStore extends ScenarioStore {
  Scenario current = sample;
  bool fail = false;
  @override
  Future<Scenario> load() async => current;
  @override
  Future<void> save(Scenario data) async {
    if (fail) throw StateError('Unable to write');
    current = Scenario.decode(data.encode());
  }
}

Finder byKey(String key) => find.byKey(Key(key));
const boundaryKey = Key('screen');

// Map the 390 x 844 reference profile to the source video's 384 x 848 frame.
// Test geometry separately from glyph rendering and the editable scenario.
void referenceY(String name, double y, double expected, {double delta = 3}) {
  final value = y * 848 / 844;
  if (const bool.fromEnvironment('WRITE_PREVIEWS')) {
    debugPrint('anchor $name: ${value.toStringAsFixed(1)}');
  }
  expect(value, closeTo(expected, delta), reason: name);
}

// Synthetic portrait profiles, including compact layouts and enlarged call/status
// areas. The product reads actual insets from the OS, never a list of models.
FakeViewPadding safeInsets(Size size) => switch (size.height) {
  780 || 844 => const FakeViewPadding(top: 47, bottom: 34),
  812 || 896 || 926 => const FakeViewPadding(top: 44, bottom: 34),
  852 || 932 => const FakeViewPadding(top: 59, bottom: 34),
  874 || 956 => const FakeViewPadding(top: 62, bottom: 34),
  _ => const FakeViewPadding(top: 20),
};

Future<void> mount(
  WidgetTester tester,
  TestStore store,
  Size size, {
  double dpr = 1,
  Locale locale = const Locale('ja', 'JP'),
}) async {
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  rootBundle.clear();
  final view = tester.view;
  view.devicePixelRatio = dpr;
  view.physicalSize = size * dpr;
  final logical = safeInsets(size);
  final safe = FakeViewPadding(
    top: logical.top * dpr,
    bottom: logical.bottom * dpr,
  );
  view.padding = safe;
  view.viewPadding = safe;
  addTearDown(view.reset);
  // A virtual frame may finish before the platform PNG codec. Decode with the
  // real engine and verify every referenced file before capturing the launcher.
  if (const bool.fromEnvironment('WRITE_PREVIEWS')) {
    await tester.pumpWidget(const SizedBox.shrink(key: Key('asset-warmup')));
    final context = tester.element(byKey('asset-warmup'));
    await tester.runAsync(() async {
      await Future.wait([
        for (final file in Directory(
          'assets/benefits',
        ).listSync().whereType<File>().where((f) => f.path.endsWith('.png')))
          precacheImage(
            AssetImage(file.path),
            context,
            onError: (error, _) => fail('Failed to load ${file.path}: $error'),
          ),
        for (final file in Directory(
          'assets/store',
        ).listSync().whereType<File>().where((f) => f.path.endsWith('.png')))
          precacheImage(AssetImage(file.path), context),
        for (final app in LauncherApp.values)
          if (!app.vector)
            precacheImage(
              AssetImage(app.path),
              context,
              onError: (error, _) => fail('Failed to load ${app.path}: $error'),
            ),
      ]);
    });
  }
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
  bool aboveKeyboard = false,
}) async {
  if (!const bool.fromEnvironment('WRITE_PREVIEWS')) return;
  if (settle) await tester.pumpAndSettle();
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(boundaryKey),
  );
  await tester.runAsync(() async {
    final image = aboveKeyboard
        ? await (boundary.debugLayer! as OffsetLayer).toImage(
            Rect.fromLTWH(
              0,
              0,
              boundary.size.width,
              boundary.size.height -
                  tester.view.viewInsets.bottom / tester.view.devicePixelRatio,
            ),
            pixelRatio: 1.5,
          )
        : await boundary.toImage(pixelRatio: 1.5);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final base = const String.fromEnvironment(
      'PREVIEW_DIR',
      defaultValue: 'docs/jp-bank-demo/previews',
    );
    final file = File('$base/$name.png');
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
    if (tester.view.physicalSize.width / tester.view.devicePixelRatio == 390) {
      await preview(tester, '14-splash', settle: false);
    }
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

// Flutter normally flattens shadows in widget tests. Render actual blur when
// exporting the comparison gallery so depth and edge treatments can be judged.
class PreviewBinding extends AutomatedTestWidgetsFlutterBinding {
  @override
  bool get disableShadows => false;
}

void main() {
  if (const bool.fromEnvironment('WRITE_PREVIEWS')) {
    PreviewBinding();
  } else {
    TestWidgetsFlutterBinding.ensureInitialized();
  }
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
    expect(sample.matches('ｷﾞﾝｺｳ'), isTrue);
    expect(normalize('ｻﾝﾌﾟﾙ'), normalize('さんぷる'));
    expect(
      japaneseDigits
          .formatEditUpdate(
            TextEditingValue.empty,
            const TextEditingValue(text: '1.5'),
          )
          .text,
      isEmpty,
    );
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
    Size(375, 812),
    Size(390, 844),
    Size(393, 852),
    Size(402, 874),
    Size(414, 736),
    Size(414, 896),
    Size(428, 926),
    Size(430, 932),
    Size(440, 956),
  ]) {
    testWidgets('direct launch, practice, tabs and statement at $size', (
      tester,
    ) async {
      await mount(tester, TestStore(), size);
      final capture = size.width == 390;
      final comparison = size.height == 667 || size.height == 932;
      final safe = safeInsets(size);
      final tiles = find.byType(TileArt);
      final apps = homeApps;
      expect(tiles, findsNWidgets(apps.length + dockApps.length));
      expect(tester.widget<TileArt>(tiles.first).app, apps.first);
      expect(tester.widget<TileArt>(tiles.at(18)).app, LauncherApp.exercise);
      expect(tester.getTopLeft(tiles.first).dy, greaterThanOrEqualTo(safe.top));
      expect(
        tester.getCenter(tiles.last).dy + 22,
        lessThanOrEqualTo(size.height - safe.bottom),
        reason: 'The central 44pt dock target must clear the home indicator.',
      );
      final search = tester.getRect(byKey('open-search'));
      expect(search.height, greaterThanOrEqualTo(44));
      for (var i = 0; i < apps.length + dockApps.length; i++) {
        expect(
          search.overlaps(tester.getRect(tiles.at(i))),
          isFalse,
          reason: 'Search overlaps tile $i at $size',
        );
      }
      expect(
        search.bottom,
        lessThan(tester.getTopLeft(tiles.at(apps.length)).dy),
      );
      expect(byKey('demo-badge'), findsNothing);
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).title,
        sample.launcher['displayName'],
      );
      if (capture) await preview(tester, '01-launcher');
      if (comparison) {
        await preview(tester, 'iphone/${size.height.toInt()}-launcher');
      }
      await launch(tester);
      if (capture) await preview(tester, '03-practice');
      await skip(tester);
      if (capture) await preview(tester, '04-overview');
      if (comparison) {
        await preview(tester, 'iphone/${size.height.toInt()}-overview');
      }
      expect(
        tester.getTopLeft(byKey('toggle-balance')).dy,
        greaterThanOrEqualTo(safe.top),
      );
      expect(
        tester.getBottomLeft(byKey('tab-4')).dy,
        lessThanOrEqualTo(size.height - (safe.bottom == 0 ? 8 : safe.bottom)),
      );
      await press(tester, byKey('tab-4'));
      if (capture) await preview(tester, '05-account');
      expect(find.text('研修 太郎 様'), findsOneWidget);
      await press(tester, byKey('tab-1'));
      if (capture) await preview(tester, '06-services');
      await press(tester, byKey('all-2'));
      expect(find.text('普通預金取引明細照会'), findsOneWidget);
      if (capture) await preview(tester, '07-statement');
      expect(
        tester.getTopLeft(byKey('close-flow')).dy,
        greaterThanOrEqualTo(safe.top),
      );
      expect(
        tester.getBottomLeft(find.byType(AppBar)).dy,
        closeTo(switch (safe.top) {
          44 => 97,
          47 => 98,
          _ => safe.top + 45,
        }, .1),
      );
      await press(tester, byKey('close-flow'));
      expect(byKey('all-2'), findsOneWidget);
      await press(tester, byKey('tab-0'));
      await press(tester, byKey('home-0'));
      if (capture) await preview(tester, '08-transfer');
      if (comparison) {
        await preview(tester, 'iphone/${size.height.toInt()}-transfer');
      }
      expect(
        tester.getBottomLeft(find.text('新しい振込先')).dy,
        lessThan(size.height - safe.bottom),
      );
      await press(tester, find.text('新しい振込先'));
      if (capture) await preview(tester, '09-banks');
      expect(find.text('みずほ銀行'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets(
    'iPhone 14 Pro Max at 3x respects live changes to top and bottom insets and opens settings',
    (tester) async {
      const size = Size(430, 932);
      final store = TestStore();
      await mount(tester, store, size, dpr: 3);
      await press(tester, byKey('open-search'));
      await tester.enterText(byKey('launcher-query'), '銀行');
      tester.view.viewInsets = const FakeViewPadding(bottom: 363 * 3);
      tester.view.padding = const FakeViewPadding(top: 59 * 3);
      await tester.pumpAndSettle();
      expect(
        tester.getBottomLeft(byKey('launcher-query')).dy,
        lessThan(size.height - 363),
      );
      expect(byKey('result-icon').hitTestable(), findsOneWidget);
      tester.view.resetViewInsets();
      tester.view.padding = tester.view.viewPadding;
      await tester.pumpAndSettle();
      await launch(tester, viaSearch: true);
      await skip(tester);
      expect(find.text('デモ・送金されません'), findsNothing);
      await press(tester, byKey('home-2'));
      expect(tester.getTopLeft(byKey('close-flow')).dy, closeTo(59, .1));
      tester.view.padding = tester.view.viewPadding = const FakeViewPadding(
        top: 75 * 3,
        bottom: 21 * 3,
      );
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(byKey('flow-help')).dy, closeTo(75, .1));
      await press(tester, byKey('close-flow'));
      expect(tester.getBottomLeft(byKey('tab-4')).dy, closeTo(932 - 21, .1));
      await tester.longPress(byKey('tab-4'));
      await tester.pumpAndSettle();
      expect(find.text('デモ設定'), findsOneWidget);
      await tester.enterText(byKey('displayName'), 'あおば 太郎');
      await press(tester, byKey('save-settings'));
      expect(store.current.owner['displayName'], 'あおば 太郎');
      expect(byKey('launch-icon'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'compact iPhone, large text and kana keyboard keep search and bank choices accessible',
    (tester) async {
      final platform = tester.platformDispatcher;
      platform.textScaleFactorTestValue = 2;
      addTearDown(platform.clearTextScaleFactorTestValue);
      await mount(tester, TestStore(), const Size(320, 568));
      await press(tester, byKey('open-search'));
      await tester.enterText(byKey('launcher-query'), 'ぎんこう');
      tester.view.viewInsets = const FakeViewPadding(bottom: 285);
      await tester.pumpAndSettle();
      expect(
        tester.getBottomLeft(byKey('launcher-query')).dy,
        lessThan(568 - 285),
      );
      expect(byKey('result-icon').hitTestable(), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(byKey('launcher-query'), findsNothing);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      await launch(tester);
      await skip(tester);
      expect(
        tester.getTopLeft(find.text('0000101')).dy,
        greaterThan(
          tester
              .getTopLeft(find.text(sample.bankAndBranch, findRichText: true))
              .dy,
        ),
      );
      expect(
        tester.getTopLeft(byKey('home-2')).dy,
        greaterThan(tester.getTopLeft(byKey('home-0')).dy),
      );
      await press(tester, byKey('tab-1'));
      await press(tester, byKey('all-2'));
      await press(tester, byKey('close-flow'));
      await press(tester, byKey('tab-0'));
      await press(tester, byKey('home-0'));
      await press(tester, find.text('新しい振込先'));
      final bank = find.text('みずほ銀行');
      await tester.ensureVisible(bank);
      await tester.pumpAndSettle();
      expect(bank.hitTestable(), findsOneWidget);
      await press(tester, bank);
      expect(byKey('directory'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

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

  testWidgets(
    'Spotlight matches the suggestion card, keyboard and first home grid',
    (tester) async {
      await mount(tester, TestStore(), const Size(430, 932), dpr: 3);
      expect(find.text('検索'), findsOneWidget);
      // Normalize the visible display in the supplied Home image, excluding
      // the silver frame and the enlarged paging illustration.
      final home = find.byType(TileArt);
      expect(tester.getCenter(home.first).dy, closeTo(130, 2));
      expect(tester.getCenter(home.at(12)).dy, closeTo(452, 2));
      expect(tester.getSize(home.first).width, closeTo(68, 1));
      expect(tester.getTopLeft(byKey('home-dock')).dy, closeTo(806, 2));
      expect(tester.getCenter(home.at(22)).dx, closeTo(72, 2));
      expect(tester.getCenter(find.text('検索')).dy, closeTo(771, 3));
      expect(find.text('FaceTime'), findsOneWidget);
      expect(find.text('カレンダー'), findsOneWidget);
      expect(find.text('設定'), findsOneWidget);
      await press(tester, byKey('open-search'));
      expect(find.text('キャンセル'), findsNothing);
      expect(find.text('Siriからの提案'), findsOneWidget);
      expect(find.text('さらに表示'), findsOneWidget);
      expect(tester.testTextInput.isVisible, isTrue);
      final panel = byKey('suggestion-panel');
      final tiles = find.descendant(of: panel, matching: find.byType(TileArt));
      expect(tiles, findsNWidgets(4));
      await preview(tester, 'iphone/932-search');
      tester.view.viewInsets = const FakeViewPadding(bottom: 320 * 3);
      tester.view.padding = const FakeViewPadding(top: 59 * 3);
      await tester.pumpAndSettle();
      final box = tester.getRect(panel);
      final field = tester.getRect(byKey('search-capsule'));
      // Reference image is 944 x 2046, almost exactly 430 x 932 points.
      expect(box.left, closeTo(20, 1));
      expect(box.top, closeTo(97, 2));
      expect(box.height, closeTo(126, 2));
      expect(tester.getSize(tiles.first).width, closeTo(68, 1));
      expect(tester.getTopLeft(tiles.first).dx, closeTo(40, 1));
      expect(tester.getTopLeft(tiles.first).dy, closeTo(117, 2));
      expect(field.left, closeTo(8, 1));
      expect(field.top, closeTo(556, 2));
      expect(field.bottom, closeTo(604, 1));
      expect(field.height, closeTo(48, 1));
      await preview(tester, 'iphone/932-search-ime', aboveKeyboard: true);
      expect(
        tester.testTextInput.setClientArgs?['keyboardAppearance'],
        'Brightness.dark',
      );
      await press(tester, byKey('toggle-suggestions'));
      expect(tiles, findsNWidgets(8));
      await press(tester, byKey('toggle-suggestions'));
      expect(tiles, findsNWidgets(4));
      await tester.enterText(byKey('launcher-query'), 'Facebook');
      await tester.pumpAndSettle();
      expect(panel, findsNothing);
      expect(byKey('result-icon'), findsNothing);
      await tester.enterText(byKey('launcher-query'), 'ふりこみ');
      await tester.pumpAndSettle();
      expect(byKey('result-icon'), findsOneWidget);
      await tester.enterText(byKey('launcher-query'), '');
      await tester.pumpAndSettle();
      expect(tiles, findsNWidgets(4));
      await tester.flingFrom(
        const Offset(200, 430),
        const Offset(0, -144),
        750,
      );
      await tester.pumpAndSettle();
      expect(byKey('launcher-query'), findsNothing);
    },
  );

  testWidgets(
    'a partial pull can be cancelled and a full upward drag clears the query',
    (tester) async {
      await mount(tester, TestStore(), const Size(390, 844));
      final finger = await tester.startGesture(const Offset(174, 332));
      await finger.moveBy(const Offset(0, 24));
      await tester.pump();
      await finger.moveBy(const Offset(0, 22));
      await tester.pump();
      expect(byKey('search-backdrop'), findsOneWidget);
      expect(tester.testTextInput.isVisible, isFalse);
      await finger.cancel();
      await tester.pumpAndSettle();
      expect(byKey('search-backdrop'), findsNothing);
      await press(tester, byKey('open-search'));
      await tester.enterText(byKey('launcher-query'), '銀行');
      await tester.pumpAndSettle();
      await tester.flingFrom(
        const Offset(185, 540),
        const Offset(0, -260),
        1000,
      );
      await tester.pumpAndSettle();
      expect(byKey('launcher-query'), findsNothing);
      await press(tester, byKey('open-search'));
      expect(byKey('suggestion-panel'), findsOneWidget);
      expect(byKey('result-icon'), findsNothing);
      await tester.enterText(byKey('launcher-query'), 'ぎんこう');
      await tester.pumpAndSettle();
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(byKey('practice-grid'), findsOneWidget);
    },
  );

  test(
    'launcher icons are unique local vectors or high-resolution PNGs',
    () async {
      expect(homeApps[18], LauncherApp.exercise);
      expect(BankMark.named.keys, unorderedEquals(referenceBanks));
      expect({
        ...homeApps,
        ...secondApps,
        ...libraryGroups.values.expand((apps) => apps),
        ...dockApps,
        ...suggestedApps,
      }, LauncherApp.values.toSet());
      expect(
        LauncherApp.values.map((app) => app.path).toSet(),
        hasLength(LauncherApp.values.length),
      );
      for (final app in LauncherApp.values) {
        final asset = await rootBundle.load(app.path);
        if (app.vector) continue;
        final codec = await ui.instantiateImageCodec(
          asset.buffer.asUint8List(asset.offsetInBytes, asset.lengthInBytes),
        );
        final frame = await codec.getNextFrame();
        expect(frame.image.width, 384, reason: app.path);
        expect(frame.image.height, 384, reason: app.path);
        frame.image.dispose();
        codec.dispose();
      }
    },
  );

  for (final (size, dpr) in [
    (const Size(375, 667), 2.0),
    (const Size(430, 932), 3.0),
  ]) {
    testWidgets('bank icon and service menu stay vector at ${dpr}x', (
      tester,
    ) async {
      await mount(tester, TestStore(), size, dpr: dpr);
      final appArt = find.descendant(
        of: byKey('launch-icon'),
        matching: find.byType(Art),
      );
      expect(tester.widget<Art>(appArt).name, 'app_training');
      if (dpr == 2) {
        final rect = tester.getRect(appArt);
        expect(rect.width * dpr, closeTo(120, 1));
        expect(rect.top * dpr, closeTo(747, 2));
        expect(rect.left * dpr, closeTo(402, 2));
      }
      await launch(tester);
      await skip(tester);
      for (var i = 0; i < 14; i++) {
        final icon = find
            .descendant(of: byKey('home-$i'), matching: find.byType(Art))
            .first;
        expect(tester.widget<Art>(icon).name, services[i].$1);
        expect(tester.getSize(icon), const Size.square(32));
      }
      await press(tester, byKey('tab-1'));
      final checked = <int>{};
      for (var step = 0; step < 9; step++) {
        for (var i = 0; i < services.length; i++) {
          final icon = find.descendant(
            of: byKey('all-$i'),
            matching: find.byType(Art),
          );
          if (icon.evaluate().isEmpty) continue;
          expect(tester.widget<Art>(icon.first).name, services[i].$1);
          checked.add(i);
        }
        if (checked.length == services.length) break;
        await tester.drag(byKey('catalog-scroll'), const Offset(0, -350));
        await tester.pumpAndSettle();
      }
      expect(checked, hasLength(services.length));
    });
  }

  testWidgets('search the local catalog and enter with a practice gesture', (
    tester,
  ) async {
    await mount(tester, TestStore(), const Size(390, 844));
    await press(tester, byKey('open-search'));
    await preview(tester, '30-suggestions');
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
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 750));
    expect(byKey('overview-wait'), findsOneWidget);
    expect(tester.widget<Money>(find.byType(Money)).amount, '0');
    expect(find.text(sample.owner['accountNumber']), findsNothing);
    expect(find.text(sample.home['banner']), findsNothing);
    expect(byKey('home-0').hitTestable(), findsNothing);
    await preview(tester, '21-practice-wait', settle: false);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Money>(find.byKey(const ValueKey(false))).amount,
      '371',
    );
    expect(find.text(sample.owner['accountNumber']), findsOneWidget);
    expect(find.text(sample.home['banner']), findsOneWidget);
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
    await tester.tapAt(const Offset(186, 374));
    await tester.pumpAndSettle();
    expect(byKey('launcher-query'), findsNothing);
    await tester.longPress(byKey('launch-icon'));
    await tester.pumpAndSettle();
    await tester.tap(byKey('demo-settings'));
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
    await tester.longPress(byKey('launch-icon'));
    await tester.pumpAndSettle();
    await tester.tap(byKey('demo-settings'));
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
      await press(tester, find.text('みずほ銀行'));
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
      await press(tester, find.text('みずほ銀行'));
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
      await press(tester, find.text('みずほ銀行'));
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
      await tester.tap(find.text('受取人名確認'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 230));
      expect(byKey('transfer-wait'), findsOneWidget);
      expect(byKey('close-flow').hitTestable(), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('受取人名の確認'), findsOneWidget);
      expect(tester.getSize(find.text('預金科目・口座番号')).height, lessThan(20));
      referenceY(
        'confirm next',
        tester.getTopLeft(find.widgetWithText(FilledButton, '次へ')).dy,
        403,
      );
      referenceY('confirm first', tester.getCenter(find.text('金融機関名')).dy, 196);
      referenceY('confirm last', tester.getCenter(find.text('受取人名')).dy, 300);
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
      bool focused(String key) =>
          tester.widget<TextField>(byKey(key)).focusNode!.hasFocus;
      expect(focused('amount'), isTrue);
      await tester.tap(find.byTooltip('次の項目'));
      await tester.pumpAndSettle();
      expect(focused('transfer-sender'), isTrue);
      await tester.tap(find.byTooltip('前の項目'));
      await tester.pumpAndSettle();
      expect(focused('amount'), isTrue);
      await tester.tap(find.text('完了'));
      await tester.pumpAndSettle();
      expect(focused('amount'), isFalse);
      tester.view.resetViewInsets();
      await tester.enterText(byKey('amount'), '１００');
      await tester.pumpAndSettle();
      await preview(tester, '12-amount');
      await tester.tap(find.text('確認へ進む'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 35));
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

  test('Japanese calendar, money, rates, and kana search are lossless', () {
    expect(
      calendarValue('２０２６年１２月１４日　１８時４５分０１秒', withTime: true),
      '2026-12-14T18:45:01+09:00',
    );
    expect(calendarValue('２０２６／２／２９', withTime: false), isNull);
    expect(
      calendarValue('2024/2/29 09:05', withTime: true),
      '2024-02-29T09:05:00+09:00',
    );
    expect(calendarValue('2026/12/1　25時00分', withTime: true), isNull);
    expect(splitAliases('銀行、ぎんこう，ギンコウ\n銀行'), ['銀行', 'ぎんこう', 'ギンコウ']);
    expect(japaneseInteger('１，２３４円'), 1234);
    expect(japaneseInteger('４，５'), isNull);
    expect(japaneseInteger('０．１'), isNull);
    expect(percentBps('０．４０％'), 40);
    expect(percentBps('100.01'), isNull);
    expect(sample.matches('ギンコウ'), isTrue);
    final ja =
        jsonDecode(File('assets/l10n/ja.json').readAsStringSync()) as Json;
    final vi =
        jsonDecode(File('assets/l10n/vi.json').readAsStringSync()) as Json;
    expect(ja.keys.toSet(), vi.keys.toSet());
  });

  test(
    'validates references, duplicate recipients, memo, and history limits',
    () {
      for (final corrupt in <void Function(Json)>[
        (d) => d['banks'][0]['branches'][0]['code'] = '098',
        (d) => d['recipients'][0]['id'] = 'r2',
        (d) => d['recipients'][0]['accountType'] = 'unsupported',
        (d) => d['statement']['entries'][0]['memo'] = 9,
        (d) => d['recentIds'] = ['r1', 'r1'],
        (d) => d['home']['domesticRateBps'] = 10001,
        (d) => d['exercise']['recipientId'] = 'missing',
      ]) {
        final draft = sample.draft();
        corrupt(draft);
        expect(() => Scenario.decode(jsonEncode(draft)), throwsFormatException);
      }
    },
  );

  Future<void> settings(
    WidgetTester tester,
    TestStore store, {
    Size size = const Size(390, 844),
  }) async {
    await mount(tester, store, size);
    await tester.longPress(byKey('launch-icon'));
    await tester.pumpAndSettle();
    await tester.tap(byKey('demo-settings'));
    await tester.pumpAndSettle();
  }

  Future<void> fill(WidgetTester tester, String field, String text) async {
    await tester.ensureVisible(byKey(field));
    await tester.pumpAndSettle();
    await tester.enterText(byKey(field), text);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'IME composition, aliases, percentage and JST survive preview, save and restart',
    (tester) async {
      final store = TestStore();
      await settings(tester, store);
      await tester.showKeyboard(byKey('displayName'));
      const composing = TextEditingValue(
        text: 'けんしゅう',
        selection: TextSelection.collapsed(offset: 5),
        composing: TextRange(start: 0, end: 5),
      );
      tester.testTextInput.updateEditingValue(composing);
      await tester.pump();
      expect(
        tester.widget<TextFormField>(byKey('displayName')).controller!.value,
        composing,
      );
      await fill(tester, 'displayName', '研修　花子');
      await fill(tester, 'accountNumber', '００００９８７');
      await fill(tester, 'lastLogin', '２０２６年１２月１４日　８時０７分０５秒');
      await press(tester, byKey('edit-home'));
      await fill(tester, 'launcher-title', '研修アプリ');
      await fill(tester, 'aliases', 'まなび、練習，学び');
      await fill(tester, 'banner', '銀行の練習\nはじめましょう');
      await fill(tester, 'domesticRateBps', '０．３５％');
      await fill(tester, 'points', '１，０２３');
      await press(tester, byKey('preview-settings'));
      await preview(tester, '29-preview');
      expect(store.current.encode(), sample.encode());
      expect(byKey('preview-balance'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await press(tester, byKey('save-settings'));
      expect(store.current.owner['accountNumber'], '0000987');
      expect(store.current.owner['lastLogin'], '2026-12-14T08:07:05+09:00');
      expect(store.current.home['banner'], '銀行の練習\nはじめましょう');
      expect(store.current.home['domesticRateBps'], 35);
      expect(store.current.home['points'], 1023);
      expect(store.current.matches('マナビ'), isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
      await mount(tester, store, const Size(390, 844));
      expect(find.text('研修アプリ'), findsOneWidget);
      await launch(tester);
      await skip(tester);
      expect(find.text('0000987'), findsOneWidget);
      await press(tester, byKey('tab-4'));
      expect(find.textContaining('研修　花子'), findsOneWidget);
      expect(find.textContaining('0000987'), findsOneWidget);
    },
  );

  testWidgets(
    'transactions can be added, moved, cancelled, deleted and read in the statement',
    (tester) async {
      final store = TestStore();
      await settings(tester, store);
      await press(tester, byKey('lock-opening'));
      await press(tester, byKey('edit-statement'));
      await press(tester, byKey('add-entry'));
      await fill(tester, 'record-at', '２０２６年１２月１２日 １０時００分');
      await fill(tester, 'record-label', '練習の支払い');
      await fill(tester, 'record-amountYen', '２１円');
      await fill(tester, 'record-memo', '説明用のメモ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await preview(tester, '26-entry');
      await press(tester, byKey('apply-record'));
      await press(tester, byKey('entry-3'));
      await fill(tester, 'record-label', '取消される内容');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await press(tester, find.text('変更を破棄'));
      expect(find.text('練習の支払い'), findsOneWidget);
      await press(tester, byKey('entry-menu-2'));
      await press(tester, find.text('同じ日時の明細と入れ替え'));
      await press(tester, byKey('add-entry'));
      await fill(tester, 'record-label', '削除対象');
      await press(tester, byKey('apply-record'));
      await press(tester, byKey('entry-menu-4'));
      await press(tester, find.text('削除'));
      await press(tester, find.text('削除'));
      await press(tester, byKey('save-settings'));
      expect(store.current.ledger.length, 4);
      expect(store.current.ledger[1].fields['kind'], 'fee');
      expect(store.current.balance, 350);
      await launch(tester);
      await skip(tester);
      await press(tester, byKey('home-2'));
      expect(find.text('説明用のメモ'), findsOneWidget);
      await press(tester, find.text('メモ').first);
      expect(find.textContaining('残高：350円\n\nメモ'), findsOneWidget);
      await press(tester, find.text('閉じる'));
      await press(tester, find.text('表示順'));
      expect(
        tester.getTopLeft(find.text('振込手数料')).dy,
        lessThan(tester.getTopLeft(find.text('練習の支払い')).dy),
      );
      await press(tester, find.text('期間選択'));
      await press(tester, byKey('period-calendar'));
      expect(find.byType(DateRangePickerDialog), findsOneWidget);
      await press(tester, find.text('表示'));
      expect(find.text('全期間'), findsOneWidget);
      await press(tester, find.text('全期間'));
      expect(find.text('全期間'), findsNothing);
    },
  );

  testWidgets(
    'bank and recipient drafts keep references in sync and history can be reused',
    (tester) async {
      final store = TestStore();
      await settings(tester, store);
      await press(tester, byKey('edit-banks'));
      await press(tester, byKey('directory-0'));
      await fill(tester, 'branch-code-0', '００９');
      await press(tester, byKey('apply-record'));
      await press(tester, byKey('directory-4'));
      await fill(tester, 'record-name', 'さくら研修銀行');
      await fill(tester, 'record-aliases', 'さくら、桜');
      await fill(tester, 'branch-code-0', '０３４');
      await press(tester, byKey('add-branch'));
      await fill(tester, 'branch-name-1', '練習支店');
      await fill(tester, 'branch-code-1', '０３５');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await preview(tester, '27-bank');
      await press(tester, byKey('apply-record'));
      await press(tester, byKey('edit-recipients'));
      await press(tester, byKey('person-1'));
      await fill(tester, 'record-nameKana', 'サンプル　ユキ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await preview(tester, '28-recipient');
      await press(tester, byKey('apply-record'));
      await press(tester, byKey('recent-1'));
      await press(tester, byKey('recent-up-1'));
      await press(tester, byKey('add-person'));
      await fill(tester, 'record-nameKana', '研修　アキ');
      await fill(tester, 'record-accountNumber', '０００００４２');
      await press(tester, byKey('apply-record'));
      await fill(tester, 'suggestedYen', '１５０');
      await press(tester, byKey('save-settings'));
      final s = store.current;
      expect(s.owner['branchCode'], '009');
      expect(s.recipients.last['branchCode'], '009');
      expect(s.target['branchCode'], '034');
      expect(s.bank('b5')['branches'], hasLength(2));
      expect(s.bank('b5')['branches'][0].containsKey('oldCode'), isFalse);
      expect(s.recent, ['r2', 'r1']);
      await launch(tester);
      await skip(tester);
      await press(tester, byKey('home-0'));
      await press(tester, byKey('flow-help'));
      expect(find.textContaining('150円'), findsOneWidget);
      await press(tester, find.text('閉じる'));
      await press(tester, byKey('history-r2'));
      expect(
        tester.widget<TextField>(byKey('account-number')).controller!.text,
        '0000123',
      );
      await press(tester, find.text('受取人名確認'));
      expect(find.text('サンプル　ユキ'), findsOneWidget);
      await press(tester, find.text('次へ'));
      await press(tester, find.text('次へ'));
      expect(find.text('サンプル　ユキ 様'), findsOneWidget);
      await fill(tester, 'transfer-sender', 'カナ　メイ');
      await press(tester, byKey('select-day'));
      expect(byKey('transfer-dates'), findsOneWidget);
      await preview(tester, 'ref/39-transfer-dates');
      await press(tester, byKey('transfer-date-1'));
      expect(find.text('2026年12月15日'), findsOneWidget);
      await press(tester, byKey('select-day'));
      await tester.scrollUntilVisible(
        find.text('カレンダーから選択'),
        300,
        scrollable: find.descendant(
          of: byKey('transfer-dates'),
          matching: find.byType(Scrollable),
        ),
      );
      await press(tester, find.text('カレンダーから選択'));
      expect(find.byType(DatePickerDialog), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await press(tester, find.text('戻る'));
      await press(tester, find.text('戻る'));
      expect(byKey('history-r2'), findsOneWidget);
      expect(store.current.owner['senderKana'], sample.owner['senderKana']);
    },
  );

  testWidgets(
    'account, services and statement keep navigation visible when scrolled',
    (tester) async {
      await mount(tester, TestStore(), const Size(390, 844));
      await launch(tester);
      await skip(tester);
      for (final tab in [4, 1]) {
        await press(tester, byKey('tab-$tab'));
        final account = tab == 4;
        await tester.drag(
          byKey(account ? 'account-scroll' : 'catalog-scroll'),
          const Offset(0, -820),
        );
        await tester.pumpAndSettle();
        expect(find.text(account ? 'バージョン' : '関連アプリ'), findsOneWidget);
        await preview(
          tester,
          account ? '22-account-scroll' : '23-services-scroll',
        );
      }
      await press(tester, byKey('tab-0'));
      await tester.tap(byKey('home-2'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 800));
      expect(byKey('close-flow'), findsOneWidget);
      expect(find.text('普通預金取引明細照会'), findsNothing);
      await preview(tester, '24-opening', settle: false);
      await tester.pumpAndSettle();
      await tester.drag(byKey('statement-scroll'), const Offset(0, -220));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('表示順')).dy, lessThan(180));
      await preview(tester, '25-statement-scroll');
      await press(tester, byKey('close-flow'));
      expect(byKey('home-2'), findsOneWidget);
    },
  );

  testWidgets(
    'invalid collapsed field reopens and a failed write preserves the draft',
    (tester) async {
      final store = TestStore();
      await settings(tester, store);
      await press(tester, byKey('edit-home'));
      await fill(tester, 'domesticRateBps', '１００．０１');
      await press(tester, find.text('ホーム画面'));
      expect(byKey('domesticRateBps'), findsNothing);
      await press(tester, byKey('save-settings'));
      expect(byKey('domesticRateBps').hitTestable(), findsOneWidget);
      await fill(tester, 'domesticRateBps', '０．７５');
      store.fail = true;
      await press(tester, byKey('save-settings'));
      expect(find.textContaining('保存できませんでした'), findsOneWidget);
      expect(store.current.home['domesticRateBps'], 40);
      store.fail = false;
      await press(tester, byKey('save-settings'));
      expect(store.current.home['domesticRateBps'], 75);
      expect(byKey('launch-icon'), findsOneWidget);
    },
  );

  testWidgets(
    'small iPhone settings work with keyboard, large text and calendar',
    (tester) async {
      final platform = tester.platformDispatcher;
      platform.textScaleFactorTestValue = 1.4;
      addTearDown(platform.clearTextScaleFactorTestValue);
      final store = TestStore();
      await settings(tester, store, size: const Size(320, 568));
      await fill(tester, 'balance', '８７１');
      tester.view.viewInsets = const FakeViewPadding(bottom: 280);
      await tester.pumpAndSettle();
      await press(tester, byKey('dismiss-keyboard'));
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      await press(tester, find.byTooltip('カレンダーから選択'));
      expect(find.byType(DatePickerDialog), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await press(tester, byKey('edit-recipients'));
      await press(tester, byKey('person-0'));
      await fill(tester, 'record-nameKana', 'カタカナ　研修');
      await press(tester, byKey('apply-record'));
      await press(tester, byKey('save-settings'));
      expect(store.current.balance, 871);
      expect(store.current.recipients.first['nameKana'], 'カタカナ　研修');
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'recipient selection, removal from history and restoring the bundled sample',
    (tester) async {
      final store = TestStore();
      await settings(tester, store);
      await press(tester, byKey('edit-recipients'));
      await press(tester, byKey('target-r2'));
      await press(tester, find.textContaining('デモショウテン  0000102').last);
      await press(tester, find.byTooltip('削除'));
      await press(tester, find.text('削除'));
      await press(tester, byKey('recent-0'));
      await fill(tester, 'errorTitle', '研修中のお知らせ');
      await fill(tester, 'errorMessage', 'この練習では送金できません。');
      await press(tester, byKey('save-settings'));
      expect(store.current.target['id'], 'r1');
      expect(store.current.recipients, hasLength(1));
      expect(store.current.recent, isEmpty);
      expect(store.current.exercise['errorTitle'], '研修中のお知らせ');
      await tester.longPress(byKey('launch-icon'));
      await tester.pumpAndSettle();
      await tester.tap(byKey('demo-settings'));
      await tester.pumpAndSettle();
      await press(tester, find.text('初期データに戻す'));
      await press(tester, find.text('初期化'));
      expect(store.current.encode(), sample.encode());
    },
  );

  testWidgets('filter retains the prior transactions in running balances', (
    tester,
  ) async {
    final store = TestStore();
    final draft = sample.draft();
    draft['statement']['from'] = '2026-12-01';
    draft['statement']['entries'][2]['at'] = '2026-12-12T10:00:00+09:00';
    store.current = Scenario.decode(jsonEncode(draft));
    await mount(tester, store, const Size(390, 844));
    await launch(tester);
    await skip(tester);
    await press(tester, byKey('home-2'));
    await press(tester, find.text('期間選択'));
    await press(tester, byKey('period-calendar'));
    await press(
      tester,
      find
          .descendant(
            of: find.byType(DateRangePickerDialog),
            matching: find.text('12'),
          )
          .first,
    );
    await press(
      tester,
      find
          .descendant(
            of: find.byType(DateRangePickerDialog),
            matching: find.text('13'),
          )
          .first,
    );
    await press(tester, find.text('表示'));
    expect(find.text('振込　デモ入金'), findsNothing);
    expect(find.text('振込手数料'), findsOneWidget);
    expect(find.textContaining('残高：371円'), findsOneWidget);
    await press(tester, find.text('全期間'));
    expect(find.text('振込　デモ入金'), findsOneWidget);
  });

  testWidgets(
    'every local vector decodes with its viewBox and has a matching source',
    (tester) async {
      final sources = Directory(
        'assets/icons',
      ).listSync().whereType<File>().where((f) => f.path.endsWith('.svg'));
      final compiled = Directory(
        'assets/compiled_icons',
      ).listSync().whereType<File>().where((f) => f.path.endsWith('.vec'));
      expect(sources.length, compiled.length);
      for (final source in sources) {
        final name = source.uri.pathSegments.last.replaceFirst('.svg', '');
        final contents = source.readAsStringSync();
        expect(contents, isNot(contains('<image')), reason: name);
        final info = await vg.loadPicture(
          AssetBytesLoader('assets/compiled_icons/$name.vec'),
          null,
        );
        expect(
          info.size,
          name.startsWith('wordmark_')
              ? const Size(80, 44)
              : Size.square(
                  name.startsWith('app_') || name == 'training' ? 64 : 32,
                ),
          reason: name,
        );
        info.picture.dispose();
      }
    },
  );
  testWidgets(
    'opening starts at the app icon, and a cancelled press has no effect',
    (tester) async {
      await mount(tester, TestStore(), const Size(390, 844));
      final launcher = byKey('launch-icon');
      final icon = find.descendant(
        of: launcher,
        matching: find.byType(TileArt),
      );
      final rect = tester.getRect(icon);
      expect(rect.width, closeTo(66, 1));
      expect(rect.center.dx, closeTo(240, 3));
      final finger = await tester.startGesture(rect.center);
      await tester.pump(const Duration(milliseconds: 140));
      await tester.pump(const Duration(milliseconds: 72));
      await finger.cancel();
      await tester.pumpAndSettle();
      expect(tester.getRect(icon), rect);
      await tester.tap(launcher);
      await tester.pump();
      // ModalRoute lays out its first frame offstage at t=0.
      await tester.pump(const Duration(microseconds: 100));
      final clip = find.byKey(const Key('launch-window'));
      expect(tester.getRect(clip).center.dx, closeTo(rect.center.dx, 1));
      expect(tester.getRect(clip).center.dy, closeTo(rect.center.dy, 1));
      await tester.pump(const Duration(milliseconds: 100));
      final opening = tester.getRect(clip);
      expect(opening.width, greaterThan(rect.width));
      expect(opening.width, lessThan(390));
      await tester.pumpAndSettle();
      expect(byKey('practice-grid'), findsOneWidget);
    },
  );
  testWidgets(
    'the five loading dots peak 300 ms apart and repeat after 1.5 s',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: Center(child: Dots())));
      await tester.pump();
      double diameter(int i) => tester.getSize(byKey('loading-dot-$i')).width;
      for (var i = 0; i < 5; i++) {
        expect(diameter(i), closeTo(16, .01));
        expect(diameter((i + 1) % 5), closeTo(8, .01));
        expect(diameter((i + 2) % 5), closeTo(6, .01));
        await tester.pump(const Duration(milliseconds: 300));
      }
      expect(diameter(0), closeTo(16, .01));
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'reference layout keeps the transfer action, header and statement rows aligned',
    (tester) async {
      await mount(tester, TestStore(), const Size(390, 844));
      referenceY(
        'first icon',
        tester.getCenter(find.byType(TileArt).first).dy,
        101,
      );
      referenceY(
        'target icon',
        tester
            .getCenter(
              find.descendant(
                of: byKey('launch-icon'),
                matching: find.byType(TileArt),
              ),
            )
            .dy,
        499,
      );
      referenceY('search', tester.getCenter(find.text('検索')).dy, 714);
      referenceY('dock', tester.getTopLeft(byKey('home-dock')).dy, 742);
      await launch(tester);
      final grid = tester.getRect(byKey('practice-grid'));
      referenceY('first dot', grid.top + grid.height / 6, 231);
      referenceY('middle dot', grid.center.dy, 338);
      referenceY('last dot', grid.bottom - grid.height / 6, 445);
      await skip(tester);
      referenceY(
        'balance eye',
        tester.getCenter(byKey('toggle-balance')).dy,
        86,
      );
      referenceY('services', tester.getTopLeft(byKey('home-0')).dy + 17.5, 228);
      expect(tester.getCenter(byKey('home-0')).dx, closeTo(59, 2));
      expect(tester.getCenter(byKey('home-3')).dx, closeTo(331, 2));
      await press(tester, byKey('home-2'));
      expect(tester.getBottomLeft(find.byType(AppBar)).dy, closeTo(98, .1));
      final rows = find.text('メモ');
      for (int i = 1; i < 3; i++) {
        final pitch =
            tester.getTopLeft(rows.at(i)).dy -
            tester.getTopLeft(rows.at(i - 1)).dy;
        expect(pitch, closeTo(141, 3));
      }
      await press(tester, byKey('close-flow'));
      await press(tester, byKey('home-0'));
      final action = tester.getRect(
        find.widgetWithText(FilledButton, '新しい振込先'),
      );
      referenceY('new recipient', action.top, 743);
      expect(action.height, closeTo(46, 2));
      expect(action.left, closeTo(17, 1));
      expect(action.bottom, lessThan(844 - 34));
    },
  );

  test(
    'extended scenario settings migrate, sort dates stably and reject invalid values',
    () {
      final original = sample.draft()..remove('news');
      original['home']['earnedYen'] = 310;
      original['home'].remove('atmLimit');
      final data = Scenario.decode(jsonEncode(original));
      expect(data.home['earnedYen'], 310);
      expect(data.home['atmLimit'], homeAmounts['atmLimit']);
      expect(data.newestNews[2], data.news[2]);
      expect(Scenario.decode(data.encode()).encode(), data.encode());
      for (final change in <void Function(Json)>[
        (d) => d['home']['campaignRateBps'] = 10001,
        (d) => d['home']['loanYen'] = -1,
        (d) => d['home']['depositOffer'] = '',
        (d) => d['news'][0]['day'] = '2026-02-29',
        (d) => d['news'][0]['title'] = ' ',
        (d) => d['statement']['entries'][1]['recipientId'] = 'missing',
      ]) {
        final draft = data.draft();
        change(draft);
        expect(() => Scenario.decode(jsonEncode(draft)), throwsFormatException);
      }
    },
  );

  const compact = Size(375, 667);

  Future<void> openWithLoading(
    WidgetTester tester,
    String key,
    String name,
  ) async {
    await tester.ensureVisible(byKey(key));
    await tester.pumpAndSettle();
    await tester.tap(byKey(key));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 910));
    expect(find.byType(Dots), findsOneWidget);
    await preview(tester, 'ref/$name', settle: false);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'reference preset changes only the draft, then opens all nine banks and branches',
    (tester) async {
      final store = TestStore();
      await settings(tester, store, size: compact);
      await press(tester, byKey('empty-preset'));
      await press(tester, find.text('反映'));
      expect(store.current.balance, 371);
      await press(tester, byKey('save-settings'));
      final changed = store.current;
      expect(changed.balance, 0);
      expect(changed.recent, isEmpty);
      expect(changed.banks.map((b) => b['name']), referenceBanks);
      expect(changed.recipients, sample.recipients);
      await tester.tap(byKey('launch-icon'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(byKey('splash-logo'), findsOneWidget);
      expect(find.byType(Dots), findsNothing);
      await tester.pump(const Duration(milliseconds: 380));
      expect(tester.getCenter(find.byType(Dots)).dx, closeTo(187.5, .5));
      expect(tester.getCenter(find.byType(Dots)).dy, closeTo(342.5, .5));
      await preview(tester, 'ref/02-splash', settle: false);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(find.text('登録したパターンを描いてください'), findsOneWidget);
      expect(find.text('パターン再登録').hitTestable(), findsOneWidget);
      final grid = tester.getRect(byKey('practice-grid'));
      expect(grid.center.dy, closeTo(292.5, 1));
      expect(grid.width / 3, closeTo(101.7, .1));
      expect(
        tester.getTopLeft(find.textContaining('実際のパターン')).dy,
        greaterThan(grid.bottom),
      );
      await preview(tester, 'ref/03-login');
      await tester.tap(byKey('skip-practice'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 610));
      await tester.pump(const Duration(milliseconds: 510));
      expect(byKey('overview-wait'), findsOneWidget);
      await preview(tester, 'ref/04-home-loading', settle: false);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(byKey('home-0')).dy + 17.5, closeTo(188, 4));
      expect(tester.getCenter(byKey('toggle-services')).dy, closeTo(492, 5));
      expect(tester.getSize(byKey('campaign-jump')), const Size(152, 30));
      expect(find.text('設定する'), findsOneWidget);
      await preview(tester, 'ref/05-home');
      expect(find.text('直近３ヶ月以内のお取引はありません'), findsOneWidget);
      await tester.drag(
        find.byKey(const PageStorageKey('dashboard')),
        const Offset(0, -446),
      );
      await tester.pumpAndSettle();
      await preview(tester, 'ref/06-home-scroll');
      await press(tester, byKey('benefits-toggle'));
      expect(find.text('ATM入金'), findsNothing);
      await press(tester, byKey('benefits-toggle'));
      await openWithLoading(tester, 'home-0', '23-transfer-loading');
      await preview(tester, 'ref/24-empty-transfer');
      expect(byKey('history-r1'), findsNothing);
      await press(tester, find.text('新しい振込先'));
      await preview(tester, 'ref/25-banks');
      await tester.drag(find.text(referenceBanks[1]), const Offset(0, -200));
      await tester.pumpAndSettle();
      await preview(tester, 'ref/26-banks-scroll');
      expect(tester.getSize(byKey('bank-tile-b1')).height, closeTo(109, 1));
      expect(tester.getSize(byKey('bank-tile-b7')).height, closeTo(124, 1));
      expect(tester.getSize(byKey('bank-tile-b9')).height, closeTo(124, 1));
      expect(find.text('ドコモSMTB\nネット銀行'), findsOneWidget);
      await press(tester, find.text('GMOあおぞら\nネット銀行'));
      final bankName = find.text(referenceBanks[6]);
      expect(
        tester.getSize(bankName).height,
        lessThan(26),
        reason: 'The bank name should fit a single line at 375pt.',
      );
      await preview(tester, 'ref/27-branches');
      await tester.tap(byKey('directory'));
      tester.view.viewInsets = const FakeViewPadding(bottom: 302);
      await tester.pumpAndSettle();
      expect(tester.getSize(bankName).height, lessThan(26));
      await preview(tester, 'ref/28-branches-keyboard', aboveKeyboard: true);
      expect(byKey('directory').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'points setup stays available with an existing balance and opens savings',
    (tester) async {
      final store = TestStore();
      await mount(tester, store, const Size(430, 932));
      await launch(tester);
      await skip(tester);
      expect(find.text('120 pt'), findsNothing);
      expect(find.text('設定する').hitTestable(), findsOneWidget);
      await press(tester, find.text('設定する'));
      await press(tester, find.text('獲得履歴'));
      expect(find.textContaining('120 pt'), findsOneWidget);
      expect(store.current.home['points'], 120);
    },
  );

  testWidgets(
    'reference dashboard scrolls to offers, opens news and filters the statement',
    (tester) async {
      await mount(tester, TestStore(), compact);
      await launch(tester);
      await skip(tester);
      await press(tester, byKey('campaign-jump'));
      expect(byKey('offer-deposit').hitTestable(), findsOneWidget);
      await preview(tester, 'ref/07-campaign');
      await tester.drag(
        find.byKey(const PageStorageKey('dashboard')),
        const Offset(0, -130),
      );
      await tester.pumpAndSettle();
      await preview(tester, 'ref/08-feed');
      await press(tester, byKey('more-news'));
      expect(find.text('お知らせ一覧'), findsOneWidget);
      await preview(tester, 'ref/29-news');
      await press(tester, find.text(sample.newestNews.first['title']));
      expect(find.text(sample.newestNews.first['body']), findsOneWidget);
      await press(tester, byKey('back-service'));
      await press(tester, byKey('close-flow'));
      await press(tester, byKey('more-statement'));
      await press(tester, find.text('期間選択'));
      await preview(tester, 'ref/30-dates');
      await press(tester, find.text('本日'));
      await press(tester, find.text('照会'));
      expect(find.text('振込　デモ入金'), findsNothing);
      await press(tester, find.text('全期間'));
      expect(find.text('振込　デモ入金'), findsOneWidget);
    },
  );

  testWidgets(
    'reference tabs, notices, limits and procedures open and return',
    (tester) async {
      await mount(tester, TestStore(), compact);
      await launch(tester);
      await skip(tester);
      await press(tester, byKey('tab-1'));
      await preview(tester, 'ref/09-all');
      await tester.drag(byKey('catalog-scroll'), const Offset(0, -480));
      await tester.pumpAndSettle();
      await preview(tester, 'ref/10-all-middle');
      await tester.drag(byKey('catalog-scroll'), const Offset(0, -560));
      await tester.pumpAndSettle();
      await preview(tester, 'ref/11-all-end');
      await press(tester, byKey('tab-4'));
      await preview(tester, 'ref/12-account');
      await press(tester, byKey('account-bell'));
      expect(find.text('145円'), findsOneWidget);
      await press(tester, byKey('back-service'));
      await press(tester, find.text('限度額変更'));
      await preview(tester, 'ref/22-limits');
      await press(tester, find.text('振込限度額変更'));
      expect(find.text('デモ設定を開く'), findsOneWidget);
      await press(tester, find.text('閉じる'));
      await press(tester, byKey('back-service'));
      await press(tester, find.text('お手続き'));
      await preview(tester, 'ref/20-procedures');
      await tester.drag(byKey('procedures-list'), const Offset(0, -390));
      await tester.pumpAndSettle();
      await preview(tester, 'ref/21-procedures-end');
      expect(find.text('口座解約').hitTestable(), findsOneWidget);
      await press(tester, byKey('back-service'));
      final accountList = find
          .descendant(
            of: byKey('account-scroll'),
            matching: find.byType(Scrollable),
          )
          .first;
      tester.state<ScrollableState>(accountList).position.jumpTo(500);
      await tester.pumpAndSettle();
      await preview(tester, 'ref/13-account-scroll');
      await tester.drag(byKey('account-scroll'), const Offset(0, -500));
      await tester.pumpAndSettle();
      await preview(tester, 'ref/14-account-end');
      await press(tester, byKey('tab-0'));
      await press(tester, byKey('balances'));
      await preview(tester, 'ref/31-balances');
      await press(tester, find.text('ローン'));
      expect(find.text('住宅ローン'), findsOneWidget);
      await preview(tester, 'ref/32-loans');
      await press(tester, byKey('back-service'));
      expect(tester.takeException(), isNull);
    },
  );

  for (final size in [compact, const Size(320, 568), const Size(430, 932)]) {
    testWidgets('reference savings tiers, calculator and schedule at $size', (
      tester,
    ) async {
      if (size.width == 320) {
        tester.platformDispatcher.textScaleFactorTestValue = 1.55;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      }
      final draft = sample.draft();
      draft['home']['points'] = 0;
      if (size == compact) {
        draft['statement']['entries'] = [];
        draft['statement']['openingYen'] = 0;
      }
      if (size.width == 320) {
        for (final key in homeAmounts.keys) {
          draft['home'][key] = 999999999;
        }
      }
      final store = TestStore()..current = Scenario.decode(jsonEncode(draft));
      await mount(tester, store, size, dpr: size.width == 430 ? 3 : 2);
      await launch(tester);
      await skip(tester);
      if (size.width == 430) await preview(tester, 'ref/33-home-large');
      await openWithLoading(
        tester,
        'tab-3',
        size == compact
            ? '15-savings-loading'
            : 'loading-${size.width.toInt()}',
      );
      if (size == compact) await preview(tester, 'ref/16-savings');
      if (size.width == 430) await preview(tester, 'ref/34-savings-large');
      await tester.tap(find.text('利息シミュレーター'));
      await tester.pumpAndSettle();
      await fill(tester, 'simulator-yen', '１０００００');
      expect(find.textContaining('年0.6%'), findsOneWidget);
      expect(
        tester
            .widgetList<Money>(find.byType(Money))
            .any((m) => m.amount == '600'),
        isTrue,
      );
      await press(tester, find.text('閉じる'));
      if (size == compact) await preview(tester, 'ref/17-savings-return');
      await tester.drag(byKey('savings-scroll'), const Offset(0, -516));
      await tester.pumpAndSettle();
      if (size == compact) {
        expect(
          find.byWidgetPredicate((w) => w is Art && w.name == 'foreign_flags'),
          findsOneWidget,
        );
        expect(
          tester.widget<Text>(find.text('外貨預金口座を開設')).style!.color,
          const Color(0xff606060),
        );
        expect(
          tester.widget<Text>(find.text('米ドルを預け入れ')).style!.color,
          const Color(0xffbababa),
        );
      }
      if (size == compact) await preview(tester, 'ref/18-savings-middle');
      await tester.drag(byKey('savings-scroll'), const Offset(0, -2600));
      await tester.pumpAndSettle();
      if (size == compact) await preview(tester, 'ref/19-savings-end');
      expect(find.text('今月・来月の付与スケジュール'), findsOneWidget);
      Rect? previous;
      for (final day in [1, 8, 15, 20]) {
        final cell = tester.getRect(byKey('interest-day-$day'));
        if (size == compact) expect(cell.size, const Size(72, 82));
        expect(cell.height, greaterThanOrEqualTo(cell.width * 82 / 72 - .01));
        if (previous != null) {
          expect(cell.left - previous.right, closeTo(10, .01));
          expect(cell.top, previous.top);
        }
        previous = cell;
      }
      await press(tester, byKey('close-flow'));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'reference benefits, notices and limits survive Japanese and Vietnamese settings',
    (tester) async {
      final store = TestStore();
      await settings(tester, store);
      await press(tester, byKey('edit-benefits'));
      await preview(tester, 'ref/36-benefits-editor');
      await fill(tester, 'earnedYen', '９９９');
      await fill(tester, 'pointRateBps', '０．２５');
      await fill(tester, 'depositOffer', '新しいキャンペーン');
      await press(tester, byKey('edit-balances'));
      await preview(tester, 'ref/37-limits-editor');
      await fill(tester, 'termYen', '２３０００');
      await fill(tester, 'transferLimit', '６０');
      await press(tester, byKey('edit-news'));
      await press(tester, byKey('add-news'));
      await fill(tester, 'record-day', '2027/01/01');
      await fill(tester, 'record-title', '新年のお知らせ');
      await fill(tester, 'record-body', 'お知らせの本文');
      await preview(tester, 'ref/38-news-editor');
      await press(tester, byKey('apply-record'));
      await press(tester, byKey('edit-statement'));
      await press(tester, byKey('entry-1'));
      await press(tester, byKey('notice-recipient-'));
      await press(tester, find.textContaining('デモショウテン').last);
      await press(tester, byKey('apply-record'));
      await press(tester, byKey('editor-language'));
      await press(tester, byKey('save-settings'));
      final data = store.current;
      expect(data.home['earnedYen'], 999);
      expect(data.home['pointRateBps'], 25);
      expect(data.home['termYen'], 23000);
      expect(data.home['transferLimit'], 60);
      expect(data.newestNews.first['title'], '新年のお知らせ');
      expect(data.ledger[1].fields['recipientId'], 'r1');
      await launch(tester);
      await skip(tester);
      expect(find.text('新しいキャンペーン'), findsOneWidget);
      await press(tester, byKey('tab-4'));
      await press(tester, byKey('account-bell'));
      expect(find.text('デモショウテン'), findsOneWidget);
      await preview(tester, 'ref/35-notice');
    },
  );

  testWidgets(
    'reference bulletin edits persist and deleting the last one keeps the feed empty',
    (tester) async {
      final draft = sample.draft();
      draft['news'] = [sample.news.first];
      final store = TestStore()..current = Scenario.decode(jsonEncode(draft));
      await settings(tester, store);
      await press(tester, byKey('edit-news'));
      await press(tester, byKey('news-item-0'));
      await fill(tester, 'record-title', '編集したニュース');
      await press(tester, byKey('apply-record'));
      await press(tester, byKey('save-settings'));
      expect(store.current.news.single['title'], '編集したニュース');
      await settings(tester, store);
      await press(tester, byKey('edit-news'));
      await press(
        tester,
        find.descendant(
          of: byKey('news-item-0'),
          matching: find.byIcon(Icons.delete_outline),
        ),
      );
      await press(tester, find.text('削除'));
      await press(tester, byKey('save-settings'));
      expect(store.current.news, isEmpty);
      await launch(tester);
      await skip(tester);
      await press(tester, byKey('more-news'));
      expect(find.text('お知らせはありません'), findsOneWidget);
    },
  );

  testWidgets(
    'reference daily limit and zero balance guard the transfer action',
    (tester) async {
      for (final empty in [false, true]) {
        final draft = sample.draft();
        draft['home']['transferLimit'] = 60;
        draft['recentIds'] = ['r2'];
        if (empty) {
          draft['statement']['entries'] = [];
          draft['statement']['openingYen'] = 0;
        }
        final store = TestStore()..current = Scenario.decode(jsonEncode(draft));
        await mount(tester, store, compact);
        await launch(tester);
        await skip(tester);
        await press(tester, byKey('home-0'));
        await press(tester, byKey('history-r2'));
        await press(tester, find.text('受取人名確認'));
        await press(tester, find.text('次へ'));
        await press(tester, find.text('次へ'));
        await fill(tester, 'amount', '６１');
        expect(
          find.text(empty ? '残高が不足しています' : '振込限度額を超えています'),
          findsOneWidget,
        );
        final next = find.widgetWithText(FilledButton, '確認へ進む');
        expect(tester.widget<FilledButton>(next).onPressed, isNull);
        await fill(tester, 'amount', '60');
        expect(
          tester.widget<FilledButton>(next).onPressed,
          empty ? isNull : isNotNull,
        );
        await press(tester, byKey('close-flow'));
        await tester.pumpWidget(const SizedBox.shrink());
      }
    },
  );

  testWidgets(
    'long Japanese data, three-column grid and filters on a very small device',
    (tester) async {
      final platform = tester.platformDispatcher;
      platform.textScaleFactorTestValue = 1.55;
      addTearDown(platform.clearTextScaleFactorTestValue);
      final draft = sample.draft();
      draft['owner']['displayName'] = 'とても長い表示名を使った研修用サンプル';
      draft['home']['versionLabel'] = '研修用バージョン１２３４５６７８';
      draft['banks'][0]['branches'][0]['name'] = 'ながい支店名の表示を確認するためのデモ支店';
      draft['statement']['openingYen'] = 900000000;
      final store = TestStore()..current = Scenario.decode(jsonEncode(draft));
      await mount(tester, store, const Size(320, 568));
      await launch(tester);
      await skip(tester);
      expect(
        tester.getTopLeft(byKey('home-3')).dy,
        greaterThan(tester.getTopLeft(byKey('home-0')).dy),
      );
      await press(tester, byKey('toggle-services'));
      await press(tester, byKey('tab-4'));
      await tester.drag(byKey('account-scroll'), const Offset(0, -1400));
      await tester.pumpAndSettle();
      expect(find.text(draft['home']['versionLabel']), findsOneWidget);
      expect(
        tester.getTopLeft(find.text(draft['home']['versionLabel'])).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(find.text('バージョン')).dy),
      );
      await press(tester, byKey('tab-0'));
      await press(tester, byKey('home-2'));
      await press(tester, find.text('期間選択'));
      await press(tester, find.text('照会'));
      expect(find.text('全期間'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  group('Home simulator', () {
    const size = Size(390, 844);
    Future<void> swipe(WidgetTester tester, {bool back = false}) async {
      await tester.dragFrom(
        const Offset(194, 370),
        Offset(back ? 330 : -330, 0),
      );
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 1050));
      await tester.pumpAndSettle();
    }

    Future<void> menu(WidgetTester tester, String key) async {
      await tester.longPress(byKey(key));
      await tester.pumpAndSettle();
      expect(byKey('quick-edit'), findsOneWidget);
    }

    test('the installed label matches the bundled exercise name', () {
      expect(sample.launcher['displayName'], trainingAppName);
      final ios = File('ios/Runner/Info.plist').readAsStringSync();
      final android = File(
        'android/app/src/main/AndroidManifest.xml',
      ).readAsStringSync();
      expect(
        ios,
        matches(
          RegExp(
            '<key>CFBundleDisplayName</key>\\s*<string>$trainingAppName</string>',
          ),
        ),
      );
      expect(android, contains('android:label="$trainingAppName"'));
    });

    for (final lang in ['vi', 'ja']) {
      testWidgets('anchored menu, Store shortcut and tabs in $lang', (
        tester,
      ) async {
        final vi = lang == 'vi';
        await mount(tester, TestStore(), size, locale: Locale(lang));
        final storeIcon = find.descendant(
          of: byKey('tile-store'),
          matching: find.byType(TileArt),
        );
        final start = tester.getRect(storeIcon);
        await menu(tester, 'tile-store');
        expect(
          tester.getCenter(byKey('quick-preview')).dx,
          closeTo(start.center.dx, 1),
        );
        final panel = tester.getRect(byKey('quick-panel'));
        expect(panel.top, greaterThan(start.bottom));
        expect(panel.right, lessThanOrEqualTo(size.width - 12));
        expect(
          find.text(vi ? 'Sửa Màn hình chính' : 'ホーム画面を編集'),
          findsOneWidget,
        );
        expect(byKey('quick-share'), findsNothing);
        expect(byKey('quick-games'), findsOneWidget);
        final menuText = tester.widget<Text>(
          find.descendant(of: byKey('quick-edit'), matching: find.byType(Text)),
        );
        expect(menuText.style?.fontWeight, FontWeight.w400);
        expect(menuText.style?.fontSize, 17);
        await preview(tester, 'sim/menu-store-$lang');
        await press(tester, byKey('quick-search'));
        expect(tester.testTextInput.isVisible, isTrue);
        await tester.enterText(byKey('store-query'), 'PayPay');
        await tester.pumpAndSettle();
        await press(tester, byKey('store-cancel'));
        expect(tester.testTextInput.isVisible, isFalse);
        final title = tester.widget<Text>(
          find.text(vi ? 'Tìm kiếm' : '検索').first,
        );
        expect(title.style?.fontWeight, FontWeight.w700);
        final result = tester.widget<Text>(find.text(trainingAppName));
        expect(result.style?.fontWeight, FontWeight.w400);
        for (var i = 0; i < 5; i++) {
          final rect = tester.getRect(byKey('store-tab-$i'));
          expect(
            tester.getRect(byKey('store-tabs')).contains(rect.center),
            isTrue,
          );
        }
        await preview(tester, 'sim/results-$lang');
        await press(tester, byKey('store-row-exercise'));
        if (vi) {
          await tester.dragFrom(const Offset(2, 345), const Offset(340, 0));
        } else {
          await tester.binding.handlePopRoute();
        }
        await tester.pumpAndSettle();
        expect(find.text('PayPay'), findsOneWidget);
        expect(byKey('store-open'), findsOneWidget);
        await press(tester, byKey('store-close'));
        await menu(tester, 'tile-store');
        await press(tester, byKey('quick-games'));
        expect(
          tester.getCenter(byKey('store-selection')).dx,
          closeTo(tester.getCenter(byKey('store-tab-1')).dx, .5),
        );
      });
    }

    testWidgets(
      'Store expands from its icon and the active tab slides into place',
      (tester) async {
        await mount(tester, TestStore(), size);
        final tile = byKey('tile-store');
        final icon = tester.getRect(
          find.descendant(of: tile, matching: find.byType(TileArt)),
        );
        await tester.tap(tile);
        await tester.pump();
        await tester.pump(const Duration(microseconds: 100));
        final frame = tester.getRect(byKey('launch-window'));
        expect(frame.center.dx, closeTo(icon.center.dx, 1));
        expect(frame.center.dy, closeTo(icon.center.dy, 1));
        expect(frame.width, closeTo(icon.width, 1));
        await tester.pumpAndSettle();
        final highlight = byKey('store-selection');
        final start = tester.getCenter(highlight).dx;
        await tester.tap(byKey('store-tab-3'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 55));
        final moving = tester.getCenter(highlight).dx;
        await tester.pumpAndSettle();
        final end = tester.getCenter(byKey('store-tab-3')).dx;
        expect(moving, greaterThan(start));
        expect(moving, lessThan(end));
        expect(tester.getCenter(highlight).dx, closeTo(end, .5));
      },
    );

    testWidgets(
      'compact dock menu opens above the icon and dismisses on background tap',
      (tester) async {
        await mount(
          tester,
          TestStore(),
          const Size(320, 568),
          locale: const Locale('vi'),
        );
        final icon = byKey('tile-phone');
        await menu(tester, 'tile-phone');
        final bounds = tester.getRect(byKey('quick-panel'));
        expect(bounds.bottom, lessThan(tester.getCenter(icon).dy));
        expect(bounds.left, greaterThanOrEqualTo(12));
        expect(byKey('quick-search'), findsNothing);
        await tester.tapAt(const Offset(150, 65));
        await tester.pumpAndSettle();
        expect(byKey('quick-panel'), findsNothing);
        expect(icon, findsOneWidget);
      },
    );

    test(
      'layout keeps distinct IDs, holes, dock and removals across saves',
      () {
        expect(sample.banks.map((b) => b['name']), referenceBanks);
        final layout = HomeLayout.initial();
        expect(
          libraryGroups.values.expand((items) => items),
          unorderedEquals(LauncherApp.values),
        );
        final changed = layout
            .move(18, 24)
            .move(24, 49)
            .remove(LauncherApp.line, delete: true)
            .remove(LauncherApp.photos, delete: false);
        final draft = sample.draft();
        draft['launcher']['layout'] = changed.toJson();
        final restored = HomeLayout.read(Scenario.decode(jsonEncode(draft)));
        expect(restored.slots[49], LauncherApp.exercise);
        expect(restored.slots[24], LauncherApp.safari);
        expect(restored.installed, contains(LauncherApp.photos));
        expect(restored.installed, isNot(contains(LauncherApp.line)));
        expect(restored.add(LauncherApp.line, 2)!.slots[36], LauncherApp.line);
        draft['launcher']['layout']['slots'][2] = 'exercise';
        expect(
          HomeLayout.read(Scenario.decode(jsonEncode(draft))).slots,
          layout.slots,
        );
        var full = layout;
        for (final app
            in layout.installed
                .where((app) => !layout.slots.contains(app))
                .take(4)) {
          full = full.add(app, 1)!;
        }
        expect(full.add(LauncherApp.garageBand, 1), isNull);
      },
    );
    testWidgets('sharing requests a sheet with only a public demo label', (
      tester,
    ) async {
      const share = MethodChannel('training/share');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      MethodCall? request;
      messenger.setMockMethodCallHandler(share, (call) async {
        request = call;
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(share, null));
      final draft = sample.draft();
      draft['launcher']['displayName'] = 'Private edit';
      await mount(
        tester,
        TestStore()..current = Scenario.decode(jsonEncode(draft)),
        size,
      );
      await menu(tester, 'launch-icon');
      expect(request, isNull);
      await press(tester, byKey('quick-share'));
      expect(request?.method, 'present');
      expect(request?.arguments, 'PayPay銀行 デモ · DEMO');
    });

    testWidgets('failed writes leave Home and scenario in sync', (
      tester,
    ) async {
      final store = TestStore()..fail = true;
      await mount(tester, store, size);
      await menu(tester, 'tile-photos');
      await press(tester, byKey('quick-remove'));
      await press(tester, byKey('hide-app'));
      expect(byKey('tile-photos'), findsOneWidget);
      expect(find.text('配置を保存できませんでした。'), findsOneWidget);
      expect(store.current.encode(), sample.encode());
    });

    testWidgets(
      'App Store still opens a hidden bank in a compact viewport with the IME',
      (tester) async {
        final draft = sample.draft();
        draft['launcher']['layout'] = HomeLayout.initial()
            .remove(LauncherApp.exercise, delete: false)
            .toJson();
        await mount(
          tester,
          TestStore()..current = Scenario.decode(jsonEncode(draft)),
          const Size(320, 568),
        );
        expect(byKey('launch-icon'), findsNothing);
        await tester.tap(byKey('tile-store'));
        await tester.pumpAndSettle();
        await press(tester, byKey('store-tab-4'));
        tester.view.viewInsets = const FakeViewPadding(bottom: 262);
        await tester.enterText(byKey('store-query'), 'ぺいぺいぎんこう');
        await tester.pumpAndSettle();
        expect(byKey('store-open').hitTestable(), findsOneWidget);
        await tester.tap(byKey('store-open'));
        tester.view.resetViewInsets();
        await tester.pumpAndSettle();
        expect(byKey('practice-grid'), findsOneWidget);
      },
    );

    testWidgets('two grids, stable dock, library search and Today', (
      tester,
    ) async {
      await mount(tester, TestStore(), const Size(430, 932), dpr: 3);
      await preview(tester, 'sim/home');
      final dock = tester.getRect(byKey('home-dock'));
      await swipe(tester);
      expect(byKey('tile-line'), findsOneWidget);
      expect(tester.getRect(byKey('home-dock')), dock);
      await preview(tester, 'sim/page2');
      await swipe(tester);
      expect(byKey('library-query'), findsOneWidget);
      expect(byKey('home-dock').hitTestable(), findsNothing);
      await preview(tester, 'sim/library');
      final suggestions = find.descendant(
        of: byKey('group-suggestions'),
        matching: find.byType(TileArt),
      );
      expect(suggestions, findsNWidgets(4));
      expect(
        tester.getCenter(suggestions.at(1)).dy,
        tester.getCenter(suggestions.first).dy,
      );
      expect(
        tester
            .getRect(byKey('group-suggestions'))
            .contains(tester.getCenter(suggestions.last)),
        isTrue,
      );
      await tester.enterText(byKey('library-query'), 'ﾍﾟｲﾍﾟｲ');
      await tester.pumpAndSettle();
      expect(byKey('library-exercise'), findsOneWidget);
      await press(tester, find.text('キャンセル'));
      await swipe(tester, back: true);
      await swipe(tester, back: true);
      await swipe(tester, back: true);
      expect(byKey('today-view'), findsOneWidget);
      await preview(tester, 'sim/today');
      await swipe(tester);
      expect(byKey('launch-icon').hitTestable(), findsOneWidget);
    });

    testWidgets(
      'hiding retains Spotlight and library, add from library, delete and restore',
      (tester) async {
        final store = TestStore();
        await mount(tester, store, size);
        await menu(tester, 'launch-icon');
        await preview(tester, 'sim/menu');
        await press(tester, byKey('quick-remove'));
        await preview(tester, 'sim/remove');
        await press(tester, byKey('hide-app'));
        expect(byKey('launch-icon'), findsNothing);
        await press(tester, byKey('open-search'));
        await tester.enterText(byKey('launcher-query'), 'PayPay');
        await tester.pumpAndSettle();
        expect(byKey('result-icon'), findsOneWidget);
        await tester.tapAt(const Offset(80, 420));
        await tester.pumpAndSettle();
        await swipe(tester);
        await swipe(tester);
        await tester.enterText(byKey('library-query'), '銀行');
        await tester.pumpAndSettle();
        await menu(tester, 'library-exercise');
        await press(tester, byKey('quick-add'));
        expect(byKey('launch-icon').hitTestable(), findsOneWidget);
        await menu(tester, 'launch-icon');
        await press(tester, byKey('quick-remove'));
        await press(tester, byKey('delete-app'));
        await press(tester, byKey('confirm-delete'));
        expect(
          HomeLayout.read(store.current).installed,
          isNot(contains(LauncherApp.exercise)),
        );
        await menu(tester, 'tile-line');
        await tester.tap(byKey('quick-edit'));
        await tester.pumpAndSettleWhileEditing();
        await tester.tap(byKey('add-app'));
        await tester.pumpAndSettleWhileEditing();
        await tester.tap(byKey('add-exercise'));
        await tester.pumpAndSettleWhileEditing();
        await tester.tap(byKey('finish-edit'));
        await tester.pumpAndSettle();
        expect(byKey('launch-icon').hitTestable(), findsOneWidget);
        expect(store.current.owner, sample.owner);
      },
    );
    testWidgets('drag, cross-page edge turn, and dock survive reopening', (
      tester,
    ) async {
      final store = TestStore();
      await mount(tester, store, size);
      await menu(tester, 'tile-calendar');
      await tester.tap(byKey('quick-edit'));
      await tester.pumpAndSettleWhileEditing();
      await preview(tester, 'sim/edit', settle: false);
      Future<void> move(int from, int to) async {
        final start = tester.getCenter(byKey('slot-$from'));
        await tester.dragFrom(
          start,
          tester.getCenter(byKey('slot-$to')) - start,
        );
        await tester.pumpAndSettleWhileEditing();
      }

      await move(1, 3);
      expect(HomeLayout.read(store.current).slots[3], LauncherApp.calendar);
      await move(3, 48);
      expect(HomeLayout.read(store.current).slots[48], LauncherApp.calendar);
      final touch = await tester.startGesture(
        tester.getCenter(byKey('slot-18')),
      );
      await touch.moveBy(const Offset(30, 0));
      await touch.moveTo(const Offset(384, 360));
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pumpAndSettleWhileEditing();
      await touch.moveTo(tester.getCenter(byKey('slot-46')));
      await touch.up();
      await tester.pumpAndSettleWhileEditing();
      await tester.tap(byKey('finish-edit'));
      await tester.pumpAndSettle();
      expect(HomeLayout.read(store.current).slots[46], LauncherApp.exercise);
      await tester.pumpWidget(const SizedBox.shrink());
      await mount(tester, store, size);
      await swipe(tester);
      expect(byKey('launch-icon').hitTestable(), findsOneWidget);
    });

    testWidgets(
      'App Store search opens only the local practice with a splash',
      (tester) async {
        await mount(tester, TestStore(), size);
        await tester.tap(byKey('tile-store'));
        await tester.pumpAndSettle();
        await preview(tester, 'sim/store');
        for (final tab in [1, 2, 3, 4]) {
          await press(tester, byKey('store-tab-$tab'));
        }
        expect(tester.testTextInput.isVisible, isTrue);
        await tester.enterText(byKey('store-query'), 'ＰａｙＰａｙ　Ｂａｎｋ');
        await tester.pumpAndSettle();
        expect(find.text('開く'), findsOneWidget);
        await tester.enterText(byKey('store-query'), 'PayPay銀行');
        await tester.pumpAndSettle();
        await preview(tester, 'sim/store-search');
        await press(tester, byKey('store-row-exercise'));
        expect(find.text('ファイナンス'), findsOneWidget);
        await preview(tester, 'sim/store-detail');
        await tester.tap(byKey('store-open'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 460));
        expect(byKey('splash-logo'), findsOneWidget);
        await preview(tester, 'sim/logo', settle: false);
        await tester.pump(const Duration(milliseconds: 620));
        expect(find.byType(Dots), findsOneWidget);
        expect(byKey('splash-logo'), findsNothing);
        await tester.pumpAndSettle();
        expect(byKey('practice-grid'), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await press(tester, byKey('store-close'));
        expect(byKey('tile-store'), findsOneWidget);
      },
    );

    for (final pair in [('vi', 'Lịch'), ('en', 'Calendar'), ('fr', 'カレンダー')]) {
      testWidgets(
        'system locale ${pair.$1} and Japanese practice on compact screen',
        (tester) async {
          await mount(
            tester,
            TestStore(),
            const Size(320, 568),
            locale: Locale(pair.$1),
          );
          expect(find.text(pair.$2), findsOneWidget);
          await press(tester, byKey('open-search'));
          await tester.enterText(byKey('launcher-query'), 'app store');
          await tester.pumpAndSettle();
          await press(tester, byKey('suggestion-store'));
          await press(tester, byKey('store-tab-4'));
          await tester.enterText(byKey('store-query'), 'paypay');
          await tester.pumpAndSettle();
          await press(tester, byKey('store-open'));
          expect(find.text('登録したパターンを描いてください'), findsOneWidget);
        },
      );
    }
  });
}

extension on WidgetTester {
  // Edit mode wiggles until Done. Let the menu and page transitions finish.
  Future<void> pumpAndSettleWhileEditing() async {
    await pump();
    await pump(const Duration(milliseconds: 500));
    await pump();
  }
}
