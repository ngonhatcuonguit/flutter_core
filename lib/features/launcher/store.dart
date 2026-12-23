import 'package:clock/clock.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../core/localization.dart';
import '../../core/ui.dart';
import '../../data/scenario.dart';
import '../practice/practice.dart';
import 'actions.dart';
import 'appearance.dart';
import 'artwork.dart';
import 'layout.dart';
import 'store_gallery.dart';
import 'store_tabs.dart';

class StorePage extends StatefulWidget {
  const StorePage({super.key, this.initialTab = 0}) : detail = false;
  const StorePage._details(this.initialTab) : detail = true;

  final int initialTab;
  final bool detail;

  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  bool get dark => MediaQuery.platformBrightnessOf(context) == Brightness.dark;
  Color get primary => dark ? Colors.white : Colors.black;
  Color get background => dark ? Colors.black : Colors.white;
  Color get accent => dark ? const Color(0xff0a84ff) : const Color(0xff0088ff);
  Color get secondary =>
      dark ? const Color(0xffababaf) : const Color(0xff85858b);
  Color get fill => dark ? const Color(0xff2c2c2e) : const Color(0xffefeff0);
  Color get separator => dark ? Colors.white24 : const Color(0x203c3c43);

  final query = TextEditingController();
  final field = FocusNode();
  late int tab = widget.initialTab;
  bool get detail => widget.detail;
  bool get searching => !detail && tab == 4;
  late Scenario data;
  late HomeLayout layout;

  @override
  void initState() {
    super.initState();
    query.addListener(refresh);
    field.addListener(refresh);
    if (searching) focusSearch();
  }

  void refresh() => setState(() {});

  @override
  void dispose() {
    query.dispose();
    field.dispose();
    super.dispose();
  }

  void focusSearch() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && searching) field.requestFocus();
    });
  }

  void select(int selected) {
    if (detail) {
      Navigator.pop(context, selected);
      return;
    }
    if (selected != 4) field.unfocus();
    setState(() => tab = selected);
    if (searching) focusSearch();
  }

  void open() {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    field.unfocus();
    Navigator.push(
      context,
      PageRouteBuilder<void>(
        transitionDuration: motion(context, 360),
        reverseTransitionDuration: motion(context, 260),
        pageBuilder: (ctx, _, _) => practiceScreen(ctx),
        transitionsBuilder: (_, animation, _, child) {
          final t = Curves.easeOutCubic.transform(animation.value);
          return Opacity(
            opacity: t,
            child: Transform.scale(
              scale: .88 + .12 * t,
              child: ClipRSuperellipse(
                borderRadius: BorderRadius.circular(42 * (1 - t)),
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> showDetails() async {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    field.unfocus();
    final page = StorePage._details(tab);
    final selected = await Navigator.push<int>(
      context,
      MediaQuery.disableAnimationsOf(context)
          ? PageRouteBuilder<int>(
              transitionDuration: Duration.zero,
              reverseTransitionDuration: Duration.zero,
              pageBuilder: (_, _, _) => page,
            )
          : CupertinoPageRoute<int>(builder: (_) => page),
    );
    if (!mounted || selected == null) return;
    if (selected == -1) {
      Navigator.pop(context);
    } else {
      select(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    data = context.watch<ScenarioCubit>().state;
    layout = HomeLayout.read(data);
    final labels = [
      context.tr('store.today'),
      context.tr('store.games'),
      context.tr('home.apps'),
      'Arcade',
      context.tr('search'),
    ];
    final typing = field.hasFocus && searching;
    final inset = MediaQuery.viewPaddingOf(context).bottom;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: CupertinoTheme(
        data: CupertinoThemeData(
          brightness: dark ? Brightness.dark : Brightness.light,
          primaryColor: accent,
        ),
        child: PopScope<Object?>(
          canPop: !typing,
          onPopInvokedWithResult: (popped, _) {
            if (!popped) field.unfocus();
          },
          child: Scaffold(
            backgroundColor: background,
            body: SafeArea(
              bottom: false,
              child: Stack(
                children: [
                  Column(
                    children: [
                      resizeTransition(
                        context,
                        milliseconds: 235,
                        alignment: Alignment.topCenter,
                        child: typing
                            ? const SizedBox(width: double.infinity)
                            : header(labels[tab]),
                      ),
                      if (searching) searchBar(typing),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: motion(context, 220),
                          reverseDuration: motion(context, 115),
                          switchInCurve: Curves.easeOutCubic,
                          transitionBuilder: (child, animation) =>
                              FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position: Tween(
                                    begin: const Offset(0, .024),
                                    end: Offset.zero,
                                  ).animate(animation),
                                  child: child,
                                ),
                              ),
                          child: ListView(
                            key: PageStorageKey(
                              detail
                                  ? 'store-detail'
                                  : 'store-page-$tab-${searching && query.text.isNotEmpty}',
                            ),
                            physics: const BouncingScrollPhysics(
                              parent: AlwaysScrollableScrollPhysics(),
                            ),
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            padding: EdgeInsets.fromLTRB(
                              detail ? 0 : 20,
                              detail ? 10 : 6,
                              detail ? 0 : 20,
                              typing ? 28 : 100 + inset,
                            ),
                            children: [
                              if (detail)
                                ...details()
                              else if (searching)
                                ...searchContent()
                              else
                                ...browse(),
                              const SizedBox(height: 18),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: detail ? 20 : 0,
                                ),
                                child: Text(
                                  context.tr('store.offline'),
                                  textAlign: TextAlign.center,
                                  style: systemText(13, color: secondary),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (!typing)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: IgnorePointer(
                        child: Container(
                          height: 96 + inset,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                background.withValues(alpha: 0),
                                background.withValues(alpha: .76),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    bottom: (inset - 14).clamp(8.0, 32.0),
                    left: 20,
                    right: 20,
                    child: IgnorePointer(
                      ignoring: typing,
                      child: AnimatedSlide(
                        offset: typing ? const Offset(0, 1.8) : Offset.zero,
                        duration: motion(context, 220),
                        curve: Curves.easeOutCubic,
                        child: StoreTabs(
                          labels: labels,
                          selected: tab,
                          onSelect: select,
                          accent: accent,
                          dark: dark,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget header(String title) {
    final close = CupertinoButton(
      key: const Key('store-close'),
      padding: EdgeInsets.zero,
      onPressed: () =>
          detail ? Navigator.pop(context, -1) : Navigator.pop(context),
      child: Icon(
        CupertinoIcons.xmark_circle_fill,
        color: secondary,
        semanticLabel: context.tr('store.close'),
      ),
    );
    if (detail) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 3, 16, 6),
        child: Row(
          children: [
            toolbarButton(
              'store-back',
              context.tr('store.back'),
              Icon(CupertinoIcons.chevron_back, color: primary, size: 23),
              () => Navigator.pop(context),
            ),
            const Spacer(),
            close,
            const SizedBox(width: 4),
            toolbarButton(
              'store-share',
              context.tr('home.share'),
              SystemSymbol.share.icon(size: 24, color: primary),
              () => shareDemo(context, LauncherApp.exercise, data),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 10, 9),
      child: Row(
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: motion(context, 150),
              layoutBuilder: (current, others) => Stack(
                alignment: Alignment.centerLeft,
                children: [...others, ?current],
              ),
              child: Row(
                key: ValueKey(title),
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Flexible(
                    flex: 2,
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: systemText(
                        34,
                        weight: FontWeight.w700,
                        color: primary,
                      ),
                    ),
                  ),
                  if (tab == 0 &&
                      MediaQuery.sizeOf(context).width >= 375 &&
                      MediaQuery.textScalerOf(context).scale(17) < 20) ...[
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        DateFormat.MMMd(
                          Localizations.localeOf(context).languageCode,
                        ).format(clock.now()),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: systemText(
                          17,
                          color: secondary,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: () => showCupertinoDialog<void>(
              context: context,
              builder: (ctx) => CupertinoAlertDialog(
                title: Text('App Store · ${ctx.tr('home.demo')}'),
                content: Text(ctx.tr('store.offline')),
                actions: [
                  CupertinoDialogAction(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(ctx.tr('home.done')),
                  ),
                ],
              ),
            ),
            child: CircleAvatar(
              radius: 17,
              backgroundColor: fill,
              child: Icon(
                CupertinoIcons.person_fill,
                color: accent,
                size: 22,
                semanticLabel: context.tr('home.demo'),
              ),
            ),
          ),
          close,
        ],
      ),
    );
  }

  Widget toolbarButton(
    String key,
    String label,
    Widget icon,
    VoidCallback onTap,
  ) => Semantics(
    label: label,
    button: true,
    child: CupertinoButton(
      key: Key(key),
      padding: EdgeInsets.zero,
      onPressed: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: dark ? fill : const Color(0xfffafafa),
          border: Border.all(color: separator, width: .6),
          boxShadow: const [
            BoxShadow(color: Color(0x0e000000), blurRadius: 10),
          ],
        ),
        alignment: Alignment.center,
        child: icon,
      ),
    ),
  );

  Widget searchBar(bool typing) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 6, 20, 4),
    child: Row(
      children: [
        Expanded(
          child: CupertinoTextField(
            key: const Key('store-query'),
            controller: query,
            focusNode: field,
            clearButtonMode: OverlayVisibilityMode.editing,
            autocorrect: false,
            textInputAction: TextInputAction.search,
            placeholder: context.tr('store.hint'),
            placeholderStyle: systemText(17, color: secondary),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            prefix: Padding(
              padding: const EdgeInsets.only(left: 13),
              child: SystemSymbol.search.icon(size: 21, color: secondary),
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              color: fill,
            ),
            style: systemText(17, color: primary),
            cursorColor: accent,
            keyboardAppearance: dark ? Brightness.dark : Brightness.light,
            onSubmitted: (_) => field.unfocus(),
          ),
        ),
        resizeTransition(
          context,
          milliseconds: 220,
          child: typing
              ? CupertinoButton(
                  key: const Key('store-cancel'),
                  padding: const EdgeInsets.only(left: 10),
                  onPressed: field.unfocus,
                  child: Text(
                    context.tr('cancel'),
                    style: systemText(17, color: accent),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    ),
  );

  Widget heading(String key) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 10),
    child: Text(
      context.tr('store.$key'),
      style: systemText(22, weight: FontWeight.w700, color: primary),
    ),
  );

  List<Widget> browse() {
    final gaming = tab == 1 || tab == 3;
    final picks = switch (tab) {
      0 => [
        LauncherApp.photos,
        LauncherApp.spotify,
        LauncherApp.line,
        LauncherApp.googleMaps,
        LauncherApp.youtube,
      ],
      1 => [LauncherApp.games, LauncherApp.youtube, LauncherApp.tiktok],
      2 => [
        LauncherApp.drive,
        LauncherApp.googlePhotos,
        LauncherApp.zoom,
        LauncherApp.googleMaps,
        LauncherApp.chrome,
      ],
      _ => [LauncherApp.games, LauncherApp.music, LauncherApp.tv],
    };
    final featured = picks[1];
    final recommended = picks.where((app) => app != featured);
    return [
      Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: dark ? fill : Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              color: Color(0x21000000),
              blurRadius: 23,
              offset: Offset(0, 7),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(.6, 1.3),
                  radius: 1.35,
                  colors: gaming
                      ? const [
                          Color(0xffffad65),
                          Color(0xffd54997),
                          Color(0xff43207e),
                        ]
                      : const [
                          Color(0xff79dfd0),
                          Color(0xff387ce9),
                          Color(0xff17286b),
                        ],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('store.story'),
                      style: systemText(
                        14,
                        color: Colors.white70,
                        weight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.tr(gaming ? 'store.arcade' : 'store.feature'),
                      style: systemText(
                        28,
                        color: Colors.white,
                        weight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    AspectRatio(
                      aspectRatio: 1.65,
                      child: FittedBox(
                        child: SizedBox(
                          width: 334,
                          height: 202,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              for (final index in [0, 2, 1])
                                Transform.translate(
                                  offset: Offset(
                                    (index - 1) * 98,
                                    index == 1 ? -7 : 12,
                                  ),
                                  child: Transform.rotate(
                                    angle: (index - 1) * .31,
                                    child: TileArt(
                                      picks[index],
                                      size: index == 1 ? 134 : 99,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: row(featured, featured: true),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      heading('recommended'),
      for (final app in recommended) ...[
        if (app != recommended.first)
          Divider(height: 0, thickness: .5, indent: 72, color: separator),
        row(app),
      ],
    ];
  }

  List<Widget> searchContent() {
    final empty = normalize(query.text).isEmpty;
    final matches = LauncherApp.values
        .where(
          (app) =>
              app != LauncherApp.store &&
              app.matches(context, data, query.text),
        )
        .toList();
    if (empty) {
      return [
        heading('discover'),
        for (final app in [
          LauncherApp.exercise,
          LauncherApp.line,
          LauncherApp.instagram,
          LauncherApp.youtube,
        ])
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: () {
              query.text = app.title(context, data);
              field.unfocus();
            },
            child: Row(
              children: [
                SystemSymbol.search.icon(size: 20, color: secondary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    app.title(context, data),
                    style: systemText(17, color: accent),
                  ),
                ),
              ],
            ),
          ),
        Divider(color: separator),
        heading('recommended'),
        for (final app in [
          LauncherApp.googleMaps,
          LauncherApp.chrome,
          LauncherApp.spotify,
        ])
          row(app),
      ];
    }
    return [
      if (matches.isEmpty) heading('results'),
      if (matches.isEmpty)
        Padding(
          padding: const EdgeInsets.all(28),
          child: Center(
            child: Text(
              context.tr('empty'),
              style: systemText(17, color: secondary),
            ),
          ),
        ),
      for (final app in matches) ...[
        row(app),
        if (app == LauncherApp.exercise)
          StoreGallery(detail: false, dark: dark),
      ],
    ];
  }

  Widget icon(LauncherApp app, double size) {
    final art = TileArt(app, size: size, inStore: true);
    return app == LauncherApp.exercise
        ? Hero(
            tag: 'store-exercise',
            transitionOnUserGestures: true,
            child: art,
          )
        : art;
  }

  Widget action(LauncherApp app) {
    final bank = app == LauncherApp.exercise;
    final installed = !layout.removed.contains(app);
    return CupertinoButton(
      key: bank ? const Key('store-open') : null,
      padding: EdgeInsets.zero,
      onPressed: bank && installed ? open : () => launcherMessage(context),
      child: Container(
        key: bank ? const Key('store-action-label') : null,
        constraints: const BoxConstraints(minWidth: 74, minHeight: 32),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        decoration: BoxDecoration(
          color: detail ? accent : fill,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          context.tr(installed ? 'store.open' : 'store.get'),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: systemText(
            16,
            color: detail ? Colors.white : accent,
            weight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget row(LauncherApp app, {bool featured = false}) {
    final bank = app == LauncherApp.exercise;
    final group = bank
        ? null
        : libraryGroups.entries
              .firstWhere((group) => group.value.contains(app))
              .key;
    final label = Row(
      children: [
        icon(app, featured ? 50 : 62),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                app.title(context, data),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: systemText(17, color: primary),
              ),
              const SizedBox(height: 2),
              Text(
                context.tr(bank ? 'store.subtitle' : 'home.$group'),
                style: systemText(13, color: secondary),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: bank
                ? CupertinoButton(
                    key: Key('store-row-${app.name}'),
                    padding: EdgeInsets.zero,
                    onPressed: showDetails,
                    child: label,
                  )
                : label,
          ),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * .33,
            ),
            child: action(app),
          ),
        ],
      ),
    );
  }

  List<Widget> details() {
    const app = LauncherApp.exercise;
    final size = (MediaQuery.sizeOf(context).width * .295).clamp(92.0, 134.0);
    final facts = [
      ('category', context.tr('store.finance'), CupertinoIcons.chart_pie_fill),
      ('language', context.tr('store.japanese'), CupertinoIcons.globe),
      ('compatibility', 'iPhone', CupertinoIcons.device_phone_portrait),
      ('mode', context.tr('store.local'), CupertinoIcons.checkmark_circle_fill),
    ];
    return [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            icon(app, size),
            const SizedBox(width: 16),
            Expanded(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: size + 6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          app.title(context, data),
                          style: systemText(
                            22,
                            color: primary,
                            weight: FontWeight.w600,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          context.tr('store.subtitle'),
                          style: systemText(15, color: secondary),
                        ),
                      ],
                    ),
                    action(app),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Divider(height: 1, thickness: .5, indent: 20, color: separator),
      SingleChildScrollView(
        key: const Key('store-facts'),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
        child: Row(
          children: [
            for (final (i, fact) in facts.indexed) ...[
              if (i != 0) Container(height: 42, width: .5, color: separator),
              Container(
                constraints: const BoxConstraints(minWidth: 115),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(
                  children: [
                    Text(
                      context.tr('store.${fact.$1}'),
                      style: systemText(12, color: secondary),
                    ),
                    const SizedBox(height: 7),
                    Icon(fact.$3, size: 24, color: secondary),
                    const SizedBox(height: 5),
                    Text(
                      fact.$2,
                      style: systemText(
                        13,
                        color: secondary,
                        weight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      StoreGallery(detail: true, dark: dark),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: heading('details'),
      ),
    ];
  }
}
