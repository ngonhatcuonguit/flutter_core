import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Scaffold;
import 'package:flutter_test/flutter_test.dart';
import 'package:jp_bank_training/data/scenario.dart';
import 'package:jp_bank_training/features/launcher/artwork.dart';

import 'training_harness.dart';

void main() {
  initTrainingTests();

  for (final locale in const [Locale('ja'), Locale('vi'), Locale('en')]) {
    testWidgets(
      'Home and Store use system fonts in ${locale.languageCode}',
      (tester) async {
        await mount(tester, TestStore(), const Size(430, 932), locale: locale);

        void verify(TextStyle? style, {bool display = false}) {
          expect(style?.inherit, isFalse);
          expect(
            style?.fontFamily,
            defaultTargetPlatform == TargetPlatform.iOS
                ? (display ? 'CupertinoSystemDisplay' : 'CupertinoSystemText')
                : isNull,
          );
          expect(style?.fontFamilyFallback, isNull);
          expect(style?.fontVariations, isNull);
        }

        void checkField(String key) {
          final field = tester.widget<CupertinoTextField>(byKey(key));
          verify(field.style);
          verify(field.placeholderStyle);
        }

        verify(tester.widget<Text>(find.text('App Store')).style);
        verify(tester.widget<Text>(find.text(trainingAppName)).style);
        await press(tester, byKey('open-search'));
        checkField('launcher-query');
        await tester.enterText(byKey('launcher-query'), 'app store');
        await tester.pumpAndSettle();
        await press(tester, byKey('suggestion-store'));
        final title = locale.languageCode == 'vi' ? 'Hôm nay' : 'Today';
        verify(
          tester.widget<Text>(find.text(title).first).style,
          display: true,
        );
        verify(tester.widget<Text>(find.text(title).last).style);
        await press(tester, byKey('store-tab-4'));
        checkField('store-query');
        await tester.enterText(byKey('store-query'), 'paypay');
        await tester.pumpAndSettle();
        verify(tester.widget<Text>(find.text(trainingAppName)).style);
        await press(tester, byKey('store-row-exercise'));
        verify(
          tester.widget<Text>(find.text(trainingAppName)).style,
          display: true,
        );
      },
      variant: TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.android,
      }),
    );
  }

  testWidgets(
    'Store detail has a large icon, bottom-aligned action and swipeable previews',
    (tester) async {
      await mount(tester, TestStore(), const Size(430, 932));
      await tester.tap(byKey('tile-store'));
      await tester.pumpAndSettle();
      await press(tester, byKey('store-tab-4'));
      await tester.enterText(byKey('store-query'), 'PayPay');
      await tester.pumpAndSettle();
      await press(tester, byKey('store-cancel'));
      expect(tester.getSize(byKey('store-preview-0')).width, closeTo(126, 1));
      await press(tester, byKey('store-row-exercise'));
      final icon = tester.getRect(find.byType(TileArt).first);
      final action = tester.getRect(byKey('store-action-label'));
      expect(icon.width, closeTo(127, 1));
      expect(
        action.left,
        closeTo(tester.getTopLeft(find.text(trainingAppName)).dx, 1),
      );
      expect(action.bottom, closeTo(icon.bottom, 1));
      expect(tester.getSize(byKey('store-preview-0')).width, closeTo(249, 1));
      await press(tester, byKey('store-preview-0'));
      expect(find.textContaining('1 / 3'), findsOneWidget);
      await tester.fling(byKey('store-viewer'), const Offset(-320, 0), 900);
      await tester.pumpAndSettle();
      expect(find.textContaining('2 / 3'), findsOneWidget);
      await press(tester, byKey('store-preview-close'));
      await press(tester, byKey('store-back'));
      expect(find.text('PayPay'), findsOneWidget);
      expect(byKey('store-open').hitTestable(), findsOneWidget);
    },
  );

  testWidgets('Dark mode, enlarged text and keyboard on a compact screen', (
    tester,
  ) async {
    final platform = tester.platformDispatcher;
    platform.platformBrightnessTestValue = Brightness.dark;
    platform.textScaleFactorTestValue = 1.6;
    platform.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(platform.clearPlatformBrightnessTestValue);
    addTearDown(platform.clearTextScaleFactorTestValue);
    addTearDown(platform.clearAccessibilityFeaturesTestValue);
    await mount(
      tester,
      TestStore(),
      const Size(320, 568),
      locale: const Locale('vi'),
    );
    await tester.tap(byKey('tile-store'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor,
      CupertinoColors.black,
    );
    await press(tester, byKey('store-tab-4'));
    tester.view.viewInsets = const FakeViewPadding(bottom: 268);
    await tester.enterText(byKey('store-query'), 'PayPay');
    await tester.pumpAndSettle();
    expect(
      tester.testTextInput.setClientArgs?['keyboardAppearance'],
      'Brightness.dark',
    );
    expect(byKey('store-open').hitTestable(), findsOneWidget);
    tester.view.resetViewInsets();
    await press(tester, byKey('store-row-exercise'));
    expect(byKey('store-back').hitTestable(), findsOneWidget);
    await press(tester, byKey('store-close'));
    expect(byKey('tile-store'), findsOneWidget);
  });
}
