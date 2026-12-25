import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jp_bank_training/core/ui.dart';
import 'package:jp_bank_training/data/scenario.dart';
import 'training_harness.dart';

void main() {
  initTrainingTests();

  for (final size in const [
    Size(320, 568),
    Size(375, 667),
    Size(390, 844),
    Size(414, 896),
    Size(430, 932),
  ]) {
    testWidgets(
      'statement uses consistent type and alignment on ${size.width}pt iPhone',
      (tester) async {
        final scale = size.width < 375 ? 1.0 : size.width / 375;
        await mount(tester, TestStore(), size, dpr: size.width < 390 ? 2 : 3);
        await launch(tester);
        await skip(tester);
        await press(tester, byKey('home-2'));

        final number = tester.widget<Money>(find.byType(Money).first);
        expect(number.numberFont, 'Helvetica Neue');
        expect(number.size, closeTo(28 * scale, .01));
        expect(number.amount, '145');

        for (final money in find.byType(Money).evaluate()) {
          final box = money.renderObject! as RenderBox;
          final end = box.localToGlobal(box.size.centerRight(Offset.zero));
          expect(end.dx, closeTo(size.width - 16 * scale, .1));
        }
        final date = japanTime(sample.ledger.last.fields['at']);
        for (final (label, points) in [
          ('普通預金取引明細照会', 18),
          ('2026/9/14〜2026/12/14', 14),
          (date, 14),
          ('メモ', 13),
          ('振込手数料', 14),
          ('取引番号：00002　 残高：371円', 12),
        ]) {
          final style = tester.widget<Text>(find.text(label).first).style!;
          expect(style.fontSize, closeTo(points * scale, .01), reason: label);
          expect(
            style.letterSpacing,
            label.startsWith('取引番号') ? .25 * scale : 0,
            reason: label,
          );
        }
        final rows = find.byType(CircleAvatar);
        expect(tester.getSize(rows.first).width, closeTo(40 * scale, .1));
        // Desktop widget tests use square fallback digits. The timestamp may
        // occupy a second line, which must push the following rows down.
        final labelsHeight =
            tester.getSize(find.text(date).first).height +
            tester.getSize(find.text('振込手数料')).height;
        final extra = math.max(0.0, labelsHeight - 40 * scale);
        expect(
          tester.getTopLeft(rows.at(1)).dy - tester.getTopLeft(rows.first).dy,
          closeTo(135 * scale + extra, 1.5),
        );
        await tester.tap(find.text('表示順'));
        await tester.pumpAndSettle();
        expect(tester.widget<Money>(find.byType(Money).first).amount, '50,000');
        expect(tester.takeException(), isNull);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  }

  testWidgets(
    'long amounts fit on a compact iPhone with enlarged text',
    (tester) async {
      final draft = sample.draft();
      draft['statement']['openingYen'] = 0;
      draft['statement']['entries'][0]['amountYen'] = 999999999;
      draft['statement']['entries'][2]['memo'] = '練習用のメモ';
      final store = TestStore()..current = Scenario.decode(jsonEncode(draft));
      await mount(tester, store, const Size(320, 568), dpr: 2);
      await launch(tester);
      await skip(tester);
      await press(tester, byKey('home-2'));
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      await tester.tap(find.text('表示順'));
      await tester.pumpAndSettle();
      final first = find.byType(Money).first;
      expect(tester.widget<Money>(first).amount, '999,999,999');
      expect(tester.getRect(first).left, greaterThanOrEqualTo(16));
      expect(tester.getRect(first).right, closeTo(304, .1));
      await tester.drag(byKey('statement-scroll'), const Offset(0, -250));
      await tester.pumpAndSettle();
      expect(find.text('期間選択').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
