import 'package:flutter/material.dart';
import '../../core/art.dart';
import '../../core/ui.dart';

/// Stable identities for the local training directory, even after filtering.
class BankMark extends StatelessWidget {
  const BankMark(this.index, {super.key});
  static const named = <String, Widget>{
    'PayPay銀行': SizedBox(
      width: 80,
      height: 44,
      child: Center(child: Art('training', 40)),
    ),
    '三井住友銀行': Art.wordmark('smbc'),
    '三菱UFJ銀行': Art.wordmark('mufg'),
    'ゆうちょ銀行': Art.wordmark('jp'),
    'みずほ銀行': Art.wordmark('mizuho'),
    '楽天銀行': Art.wordmark('rakuten'),
    'GMOあおぞらネット銀行': Art.wordmark('gmo'),
    'ドコモSMTBネット銀行': Art.wordmark('docomo'),
    'りそな銀行': Art.wordmark('resona'),
  };
  final int index;
  static const emblems = [
    ('training', Color(0xffe30638)),
    ('mori', Color(0xff00513a)),
    ('shio', Color(0xff303134)),
    ('midori', Color(0xff128132)),
    ('sakura', Color(0xff21165c)),
    ('hoshi', Color(0xffa30017)),
    ('yuki', Color(0xff12649f)),
    ('sora', Color(0xff2977a3)),
    ('tsuki', Color(0xff0b7540)),
  ];

  @override
  Widget build(BuildContext context) {
    if (index == 0) return const Art('training', 44);
    final (name, color) = emblems[index];
    final horizontal = const {1, 2, 4, 6, 7}.contains(index);
    final logo = Art('bank_$name', horizontal ? 19 : 24);
    final title = Text(
      name.toUpperCase(),
      style: jp(
        horizontal ? 14 : 12,
        color: index == 1 ? Colors.white : color,
        weight: 765,
      ).copyWith(height: 1.16, letterSpacing: .45),
    );
    return ExcludeSemantics(
      child: SizedBox(
        height: 44,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: horizontal
              ? Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 3,
                    vertical: 2,
                  ),
                  color: index == 1 ? color : null,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [logo, const SizedBox(width: 2), title],
                  ),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [logo, const SizedBox(height: 2), title],
                ),
        ),
      ),
    );
  }
}
