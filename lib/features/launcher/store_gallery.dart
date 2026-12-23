import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/art.dart';
import '../../core/localization.dart';
import '../../core/ui.dart';
import 'appearance.dart';

const _shots = [
  ('check', '04-overview'),
  ('practice', '08-transfer'),
  ('history', '07-statement'),
];
const _ratio = 585 / 1266;

Widget _image(BuildContext context, int index) => Image.asset(
  'assets/store/${_shots[index].$2}.png',
  semanticLabel: context.tr('store.${_shots[index].$1}'),
  fit: BoxFit.contain,
  filterQuality: FilterQuality.medium,
);

class StoreGallery extends StatelessWidget {
  const StoreGallery({super.key, required this.detail, required this.dark});
  final bool detail;
  final bool dark;

  void _show(BuildContext context, int index) {
    FocusScope.of(context).unfocus();
    showGeneralDialog<void>(
      context: context,
      transitionDuration: motion(context, 220),
      pageBuilder: (_, _, _) => _PreviewViewer(index, dark),
    );
  }

  Widget _card(BuildContext context, int index, double width) {
    final radius = BorderRadius.circular(width * .13);
    return PressScale(
      key: Key('store-preview-$index'),
      onTap: () => _show(context, index),
      child: Semantics(
        button: true,
        child: SizedBox(
          width: width,
          height: width / _ratio,
          child: ClipRSuperellipse(
            borderRadius: radius,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: ShapeDecoration(
                shape: RoundedSuperellipseBorder(
                  borderRadius: radius,
                  side: const BorderSide(width: .6, color: Color(0x29000000)),
                ),
              ),
              child: _image(context, index),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      if (detail) {
        final cardWidth = width * .58;
        return SizedBox(
          height: cardWidth / _ratio,
          child: ListView.separated(
            key: const PageStorageKey('store-gallery'),
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemBuilder: (ctx, i) => _card(ctx, i, cardWidth),
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemCount: _shots.length,
          ),
        );
      }
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < _shots.length; i++)
              _card(context, i, (width - 12) / _shots.length),
          ],
        ),
      );
    },
  );
}

class _PreviewViewer extends StatefulWidget {
  const _PreviewViewer(this.initialIndex, this.dark);
  final int initialIndex;
  final bool dark;

  @override
  State<_PreviewViewer> createState() => _PreviewViewerState();
}

class _PreviewViewerState extends State<_PreviewViewer> {
  late final pages = PageController(initialPage: widget.initialIndex);
  late int selected = widget.initialIndex;

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.dark ? Colors.white : Colors.black;
    return Scaffold(
      backgroundColor: widget.dark ? Colors.black : Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      context.tr('store.preview'),
                      style: systemText(
                        17,
                        weight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ),
                  CupertinoButton(
                    key: const Key('store-preview-close'),
                    padding: EdgeInsets.zero,
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      context.tr('home.done'),
                      style: systemText(17, color: CupertinoColors.activeBlue),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                key: const Key('store-viewer'),
                controller: pages,
                onPageChanged: (i) => setState(() => selected = i),
                itemCount: _shots.length,
                itemBuilder: (ctx, i) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _image(ctx, i),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              child: Text(
                '${selected + 1} / ${_shots.length}    ${context.tr('store.${_shots[selected].$1}')}',
                style: systemText(15, color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
