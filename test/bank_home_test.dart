import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:jp_bank_training/core/localization.dart';
import 'package:jp_bank_training/data/scenario.dart';
import 'package:jp_bank_training/features/editor/editor.dart';
import 'package:jp_bank_training/features/overview/overview.dart';
import 'package:jp_bank_training/features/practice/bank_home.dart';

import 'training_harness.dart';

const _shortcuts = MethodChannel('training/shortcuts');

Future<void> _start(WidgetTester tester, {bool edit = false}) async {
  rootBundle.clear();
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(430, 932);
  addTearDown(tester.view.reset);
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(_shortcuts, (call) async {
    expect(call.method, 'ready');
    return edit;
  });
  addTearDown(() => messenger.setMockMethodCallHandler(_shortcuts, null));
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ScenarioCubit(TestStore(), sample)),
        BlocProvider(create: (_) => HideTraceCubit()),
      ],
      child: const MaterialApp(
        locale: Locale('ja', 'JP'),
        supportedLocales: [Locale('ja', 'JP'), Locale('vi'), Locale('en')],
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: BankHome(),
      ),
    ),
  );
  // Asset localization and the practice splash use separate frames.
  final target = edit ? find.byType(EditorPage) : byKey('skip-practice');
  for (var frame = 0; frame < 50 && target.evaluate().isEmpty; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(target, findsOneWidget);
  await tester.pumpAndSettle();
}

Future<void> _edit(WidgetTester tester) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    _shortcuts.name,
    _shortcuts.codec.encodeMethodCall(const MethodCall('edit')),
    (_) {},
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => initializeDateFormatting('ja_JP'));

  testWidgets(
    'Cold edit opens one editor and repeated shortcuts preserve the draft',
    (tester) async {
      await _start(tester, edit: true);
      final editor = find.byType(EditorPage);
      final state = tester.state(editor);
      await _edit(tester);
      expect(tester.state(editor), same(state));
      Navigator.of(tester.element(editor)).pop();
      await tester.pumpAndSettle();
      expect(byKey('skip-practice'), findsOneWidget);
    },
  );

  testWidgets(
    'Opening settings during login does not leave the training grid busy',
    (tester) async {
      await _start(tester);
      await tester.tap(byKey('skip-practice'));
      await tester.pump(const Duration(milliseconds: 100));
      await _edit(tester);
      await tester.pump(const Duration(seconds: 1));
      Navigator.of(tester.element(find.byType(EditorPage))).pop();
      await tester.pumpAndSettle();
      await tester.tap(byKey('skip-practice'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.byType(Overview), findsOneWidget);
      await _edit(tester);
      expect(find.byType(EditorPage), findsOneWidget);
      expect(find.byType(Overview, skipOffstage: false), findsNothing);
    },
  );
}
