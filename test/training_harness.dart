import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:jp_bank_training/data/scenario.dart';
import 'package:jp_bank_training/features/launcher/artwork.dart';
import 'package:jp_bank_training/main.dart';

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

void initTrainingTests() {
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
}
