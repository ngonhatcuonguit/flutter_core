import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/localization.dart';
import '../../core/ui.dart';
import '../../data/scenario.dart';
import 'artwork.dart';
import 'layout.dart';

enum QuickAction { edit, share, remove, settings, add }

Future<QuickAction?> quickMenu(
  BuildContext context,
  Rect origin,
  LauncherApp app,
  bool visible,
) {
  final screen = MediaQuery.sizeOf(context);
  final x = (origin.center.dx / screen.width * 2 - 1).clamp(-1.0, 1.0);
  final above = origin.center.dy > screen.height * .5;
  return showGeneralDialog<QuickAction>(
    context: context,
    barrierDismissible: true,
    barrierLabel: context.tr('cancel'),
    barrierColor: const Color(0x4d001226),
    transitionDuration: motion(context, 215),
    transitionBuilder: (_, animation, _, child) => FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        alignment: Alignment(x, above ? .6 : -.6),
        scale: Tween(begin: .86, end: 1.0).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        ),
        child: child,
      ),
    ),
    pageBuilder: (ctx, _, _) {
      Widget item(
        QuickAction action,
        String key,
        IconData icon, {
        bool destructive = false,
      }) => ListTile(
        key: Key(
          action == QuickAction.settings
              ? 'demo-settings'
              : 'quick-${action.name}',
        ),
        onTap: () => Navigator.pop(ctx, action),
        textColor: destructive ? CupertinoColors.destructiveRed : Colors.black,
        iconColor: destructive ? CupertinoColors.destructiveRed : Colors.black,
        title: Text(
          ctx.tr('home.$key'),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        trailing: Icon(icon, size: 21),
      );
      final menu = ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Material(
            color: const Color(0xeaf7f8fb),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (app == LauncherApp.exercise)
                  item(QuickAction.settings, 'settings', CupertinoIcons.gear),
                if (!visible)
                  item(QuickAction.add, 'add', CupertinoIcons.plus_square),
                item(QuickAction.edit, 'edit', CupertinoIcons.square_grid_2x2),
                item(QuickAction.share, 'share', CupertinoIcons.share),
                const Divider(height: 1, indent: 16, endIndent: 16),
                item(
                  QuickAction.remove,
                  'remove',
                  CupertinoIcons.minus_circle,
                  destructive: true,
                ),
              ],
            ),
          ),
        ),
      );
      final inset = MediaQuery.paddingOf(ctx);
      final width = (screen.width - 32).clamp(0.0, 278.0);
      final left = (origin.center.dx - width / 2).clamp(
        16.0,
        screen.width - 16 - width,
      );
      final anchor = origin.center.dy.clamp(
        inset.top + 44,
        screen.height - inset.bottom - 44,
      );
      return Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: const ColoredBox(color: Colors.transparent),
              ),
            ),
          ),
          Positioned(
            left: left,
            width: width,
            top: above ? null : anchor + 46,
            bottom: above ? screen.height - anchor + 46 : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: above
                    ? anchor - inset.top - 60
                    : screen.height - inset.bottom - anchor - 60,
              ),
              child: SingleChildScrollView(child: menu),
            ),
          ),
          Positioned(
            left: (origin.center.dx - 34).clamp(10, screen.width - 78),
            top: anchor - 34,
            child: IgnorePointer(child: TileArt(app, size: 68)),
          ),
        ],
      );
    },
  );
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
          Text(ctx.tr('home.addApps'), style: jp(19, weight: 700)),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              itemCount: apps.length,
              itemBuilder: (_, i) {
                final app = apps[i];
                return ListTile(
                  key: Key('add-${app.name}'),
                  leading: TileArt(app, size: 42),
                  title: Text(app.title(ctx, data)),
                  subtitle: layout.removed.contains(app)
                      ? Text(ctx.tr('home.restore'))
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
      ? 'PayPay銀行 デモ'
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
