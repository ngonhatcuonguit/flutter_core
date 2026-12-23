import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/localization.dart';
import '../../core/ui.dart';
import '../../data/scenario.dart';
import 'appearance.dart';
import 'artwork.dart';
import 'layout.dart';

void launcherMessage(BuildContext context, [String key = 'outside']) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(
          context.tr(key),
          style: systemText(15, color: Colors.white),
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
}

enum QuickAction {
  search('search', SystemSymbol.search),
  games('store.games', SystemSymbol.games),
  settings('home.settings', SystemSymbol.settings),
  add('home.add', SystemSymbol.add),
  edit('home.edit', SystemSymbol.edit),
  share('home.share', SystemSymbol.share),
  remove('home.remove', SystemSymbol.remove);

  const QuickAction(this.label, this.symbol);
  final String label;
  final SystemSymbol symbol;
}

Future<QuickAction?> quickMenu(
  BuildContext context,
  Rect origin,
  LauncherApp app,
  bool visible,
) {
  final actions = [
    if (app == LauncherApp.store) ...[QuickAction.search, QuickAction.games],
    if (app == LauncherApp.exercise) QuickAction.settings,
    if (!visible) QuickAction.add,
    QuickAction.edit,
    if (!const {
      LauncherApp.store,
      LauncherApp.settings,
      LauncherApp.camera,
      LauncherApp.phone,
      LauncherApp.clock,
      LauncherApp.faceTime,
    }.contains(app))
      QuickAction.share,
    QuickAction.remove,
  ];
  // Allow for the actual glyph widths of the current language and text size.
  final text = TextPainter(
    textDirection: Directionality.of(context),
    locale: Localizations.localeOf(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  );
  double preferredWidth = 250;
  for (final action in actions) {
    text.text = TextSpan(text: context.tr(action.label), style: systemText(17));
    text.layout();
    preferredWidth = math.max(preferredWidth, text.width.ceilToDouble() + 94);
  }
  text.dispose();
  HapticFeedback.mediumImpact();
  return showGeneralDialog<QuickAction>(
    context: context,
    barrierDismissible: true,
    barrierLabel: context.tr('cancel'),
    barrierColor: const Color(0x33000812),
    transitionDuration: motion(context, 295),
    pageBuilder: (ctx, _, _) => _QuickMenu(actions: actions),
    transitionBuilder: (ctx, animation, _, menu) {
      final screen = MediaQuery.sizeOf(ctx);
      final inset = MediaQuery.viewPaddingOf(ctx);
      final space = screen.height - inset.bottom;
      final width = math.min(preferredWidth, screen.width - 24);
      final radius = origin.width * .575;
      final center = Offset(
        origin.center.dx.clamp(radius + 4, screen.width - radius - 4),
        origin.center.dy.clamp(inset.top + radius, space - radius),
      );
      final above = center.dy - inset.top > space - center.dy;
      final right = center.dx > screen.width / 2;
      final left = (right ? center.dx + radius - width : center.dx - radius)
          .clamp(12.0, screen.width - width - 12);
      final gap = radius + 8;
      final anchor = Alignment(
        (center.dx - left) * 2 / width - 1,
        above ? 1 : -1,
      );
      final t = animation.value;
      final lift = animation.status == AnimationStatus.reverse
          ? Curves.easeOutCubic.transform(t)
          : const Cubic(.23, 1.25, .36, 1).transform(t);
      final fade = const Interval(0, .55, curve: Curves.easeOut).transform(t);
      return Stack(
        children: [
          Positioned.fromRect(
            rect: Rect.fromCenter(
              center: Offset.lerp(origin.center, center, lift)!,
              width: origin.width,
              height: origin.height,
            ),
            child: IgnorePointer(
              child: Transform.scale(
                key: const Key('quick-preview'),
                scale: lerpDouble(.935, 1.15, lift),
                child: TileArt(app, size: origin.width),
              ),
            ),
          ),
          Positioned(
            left: left,
            width: width,
            top: above ? null : center.dy + gap,
            bottom: above ? screen.height - center.dy + gap : null,
            child: Transform.translate(
              offset: Offset(0, (above ? 1 : -1) * 22 * (1 - lift)),
              child: Transform.scale(
                alignment: anchor,
                scale: lerpDouble(.68, 1, lift),
                child: Opacity(
                  opacity: fade,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight:
                          (above ? center.dy - inset.top : space - center.dy) -
                          gap -
                          8,
                    ),
                    child: menu,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

class _QuickMenu extends StatelessWidget {
  const _QuickMenu({required this.actions});
  final List<QuickAction> actions;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(34);
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 25,
            offset: Offset(0, 9),
          ),
        ],
      ),
      child: ClipRSuperellipse(
        key: const Key('quick-panel'),
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            decoration: ShapeDecoration(
              color: dark ? const Color(0xb0222226) : const Color(0xaffcfcff),
              shape: RoundedSuperellipseBorder(
                borderRadius: radius,
                side: BorderSide(
                  color: dark ? Colors.white24 : Colors.white70,
                  width: .8,
                ),
              ),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final action in actions) item(context, action, dark),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget item(BuildContext context, QuickAction action, bool dark) {
    final color = action == QuickAction.remove
        ? (dark ? const Color(0xffff453a) : const Color(0xffff3026))
        : (dark ? Colors.white : Colors.black);
    return InkWell(
      key: Key(
        action == QuickAction.settings
            ? 'demo-settings'
            : 'quick-${action.name}',
      ),
      borderRadius: BorderRadius.circular(26),
      highlightColor: dark ? Colors.white12 : Colors.black12,
      onTap: () => Navigator.pop(context, action),
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 19, vertical: 7),
        child: Row(
          children: [
            action.symbol.icon(size: 21, color: color),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                context.tr(action.label),
                style: systemText(17, color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<bool?> confirmRemoval(
  BuildContext context,
  String name,
  bool visible,
) async {
  if (visible) {
    final choice = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(name),
        content: Text(ctx.tr('home.hidden')),
        actions: [
          CupertinoDialogAction(
            key: const Key('delete-app'),
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.tr('home.delete')),
          ),
          CupertinoDialogAction(
            key: const Key('hide-app'),
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.tr('home.hide')),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(ctx),
            child: Text(ctx.tr('cancel')),
          ),
        ],
      ),
    );
    if (choice != true || !context.mounted) return choice;
  }
  return showCupertinoDialog<bool>(
    context: context,
    builder: (ctx) => CupertinoAlertDialog(
      title: Text(name),
      content: Text(ctx.tr('home.deleted')),
      actions: [
        CupertinoDialogAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(ctx),
          child: Text(ctx.tr('cancel')),
        ),
        CupertinoDialogAction(
          key: const Key('confirm-delete'),
          isDestructiveAction: true,
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(ctx.tr('home.confirm')),
        ),
      ],
    ),
  );
}

Future<LauncherApp?> addPicker(
  BuildContext context,
  HomeLayout layout,
  Scenario data,
) {
  final apps =
      LauncherApp.values.where((app) => !layout.slots.contains(app)).toList()
        ..sort(
          (a, b) => (layout.removed.contains(a) ? 0 : 1).compareTo(
            layout.removed.contains(b) ? 0 : 1,
          ),
        );
  return showModalBottomSheet<LauncherApp>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => FractionallySizedBox(
      heightFactor: .8,
      child: Column(
        children: [
          Text(
            ctx.tr('home.addApps'),
            style: systemText(19, weight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              itemCount: apps.length,
              itemBuilder: (_, i) {
                final app = apps[i];
                return ListTile(
                  key: Key('add-${app.name}'),
                  leading: TileArt(app, size: 42),
                  title: Text(app.title(ctx, data), style: systemText(17)),
                  subtitle: layout.removed.contains(app)
                      ? Text(
                          ctx.tr('home.restore'),
                          style: systemText(
                            13,
                            color: CupertinoColors.systemGrey,
                          ),
                        )
                      : null,
                  trailing: const Icon(
                    CupertinoIcons.plus_circle_fill,
                    color: CupertinoColors.activeBlue,
                  ),
                  onTap: () => Navigator.pop(ctx, app),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}

/// Only public catalog names are offered to the platform sheet. Never pass
/// editable scenario fields (which might include personal data) to the OS.
Future<void> shareDemo(
  BuildContext context,
  LauncherApp app,
  Scenario data,
) async {
  final label = app == LauncherApp.exercise
      ? trainingAppName
      : app.title(context, data);
  final text = '$label · DEMO';
  try {
    await const MethodChannel(
      'training/share',
    ).invokeMethod<void>('present', text);
  } on PlatformException {
    if (context.mounted) await _copySheet(context, text);
  } on MissingPluginException {
    if (context.mounted) await _copySheet(context, text);
  }
}

Future<void> _copySheet(BuildContext context, String text) =>
    showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text(text),
        message: Text(ctx.tr('home.shareNote')),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: text));
              Navigator.pop(ctx);
            },
            child: Text(ctx.tr('home.copy')),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(ctx),
          child: Text(ctx.tr('cancel')),
        ),
      ),
    );
