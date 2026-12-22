import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/art.dart';
import '../../core/localization.dart';
import '../../core/ui.dart';
import '../../data/scenario.dart';
import '../practice/practice.dart';
import 'appearance.dart';
import 'artwork.dart';
import 'layout.dart';

const _accent = Color(0xff007aff);
const _secondary = Color(0xff85858b);
const _separator = Color(0x1a3c3c43);

class StorePage extends StatefulWidget {
  const StorePage({super.key, this.initialTab = 0}) : detail = false;
  const StorePage._details(this.initialTab) : detail = true;

  final int initialTab;
  final bool detail;

  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  static const icons = [
    SystemSymbol.today,
    SystemSymbol.games,
    SystemSymbol.apps,
    SystemSymbol.arcade,
    SystemSymbol.search,
  ];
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
    field.unfocus();
    Navigator.push(context, CupertinoPageRoute<void>(builder: practiceScreen));
  }

  Future<void> showDetails() async {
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
    return PopScope<Object?>(
      canPop: !typing,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) field.unfocus();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              Column(
                children: [
                  AnimatedSize(
                    alignment: Alignment.topCenter,
                    curve: Curves.easeOutCubic,
                    duration: motion(context, 235),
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
                      transitionBuilder: (child, animation) => FadeTransition(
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
                          20,
                          6,
                          20,
                          typing ? 28 : 94 + inset,
                        ),
                        children: [
                          if (detail)
                            ...details()
                          else if (searching)
                            ...searchContent()
                          else
                            ...browse(),
                          const SizedBox(height: 18),
                          Text(
                            context.tr('store.offline'),
                            textAlign: TextAlign.center,
                            style: systemText(12, color: muted),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Positioned(
                bottom: (inset - 12).clamp(8.0, 32.0),
                left: 20,
                right: 20,
                child: IgnorePointer(
                  ignoring: typing,
                  child: AnimatedSlide(
                    offset: typing ? const Offset(0, 1.8) : Offset.zero,
                    duration: motion(context, 220),
                    curve: Curves.easeOutCubic,
                    child: nav(labels),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget header(String title) => Padding(
    padding: EdgeInsets.fromLTRB(detail ? 8 : 20, detail ? 2 : 10, 10, 10),
    child: Row(
      children: [
        if (detail)
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: () => Navigator.pop(context),
            child: Icon(
              CupertinoIcons.chevron_back,
              color: Colors.black,
              semanticLabel: context.tr('store.back'),
            ),
          ),
        Expanded(
          child: AnimatedSwitcher(
            duration: motion(context, 150),
            layoutBuilder: (current, others) => Stack(
              alignment: detail ? Alignment.center : Alignment.centerLeft,
              children: [...others, ?current],
            ),
            child: Text(
              detail ? 'App Store' : title,
              key: ValueKey(title),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: systemText(
                detail ? 17 : 34,
                weight: detail ? FontWeight.w600 : FontWeight.w700,
              ),
            ),
          ),
        ),
        if (!detail)
          const CircleAvatar(
            radius: 16,
            backgroundColor: Color(0xffeff1f5),
            child: Icon(CupertinoIcons.person_fill, color: _accent, size: 21),
          ),
        CupertinoButton(
          key: const Key('store-close'),
          padding: EdgeInsets.zero,
          onPressed: () =>
              detail ? Navigator.pop(context, -1) : Navigator.pop(context),
          child: Icon(
            CupertinoIcons.xmark_circle_fill,
            color: Colors.black38,
            semanticLabel: context.tr('store.close'),
          ),
        ),
      ],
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
            placeholderStyle: systemText(17, color: _secondary),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            prefix: const Padding(
              padding: EdgeInsets.only(left: 13),
              child: Icon(CupertinoIcons.search, size: 19, color: muted),
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              color: const Color(0xffefeff0),
            ),
            style: systemText(17),
            onSubmitted: (_) => field.unfocus(),
          ),
        ),
        AnimatedSize(
          curve: Curves.easeOutCubic,
          duration: motion(context, 220),
          child: typing
              ? CupertinoButton(
                  key: const Key('store-cancel'),
                  padding: const EdgeInsets.only(left: 10),
                  onPressed: field.unfocus,
                  child: Text(
                    context.tr('cancel'),
                    style: systemText(17, color: _accent),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    ),
  );

  Widget nav(List<String> labels) {
    Widget item(int i) {
      final active = i == tab;
      final color = active ? _accent : Colors.black;
      return Semantics(
        button: true,
        selected: active,
        label: labels[i],
        excludeSemantics: true,
        onTap: () => select(i),
        child: PressScale(
          key: Key('store-tab-$i'),
          onTap: () => select(i),
          child: SizedBox(
            height: 54,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedScale(
                  duration: motion(context, 270),
                  curve: Curves.easeOutBack,
                  scale: active ? 1.06 : 1,
                  child: icons[i].icon(size: 24, color: color),
                ),
                const SizedBox(height: 2),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      labels[i],
                      maxLines: 1,
                      style: systemText(
                        11,
                        color: color,
                        weight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final radius = BorderRadius.circular(40);
    final items = List.generate(icons.length, item);
    // The active tab gains space as the highlight moves. Its neighbours
    // yield the same amount, keeping the ends of the bar stationary.
    const extra = .30;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(
            color: Color(0x1e000000),
            blurRadius: 18,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Container(
            key: const Key('store-tabs'),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xf5ffffff), Color(0xdff9f9fb)],
              ),
              border: Border.all(color: const Color(0x19707076), width: .65),
              borderRadius: radius,
            ),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: tab.toDouble()),
              curve: const Cubic(.25, 1.05, .45, 1),
              duration: motion(context, 295),
              builder: (_, position, _) {
                double proximity(int i) =>
                    (1 - (i - position).abs()).clamp(0.0, 1.0);
                return Stack(
                  children: [
                    Positioned.fill(
                      child: Align(
                        alignment: Alignment(
                          position * 2 / (items.length - 1) - 1,
                          0,
                        ),
                        child: FractionallySizedBox(
                          widthFactor: (1 + extra) / (items.length + extra),
                          heightFactor: 1,
                          child: DecoratedBox(
                            key: const Key('store-selection'),
                            decoration: BoxDecoration(
                              color: const Color(0x11000000),
                              borderRadius: radius,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        for (int i = 0; i < items.length; i++)
                          Expanded(
                            flex: (1000 * (1 + extra * proximity(i))).round(),
                            child: items[i],
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget heading(String key) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 10),
    child: Text(
      context.tr('store.$key'),
      style: systemText(22, weight: FontWeight.w700),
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
    final featured = [picks.first, picks[2], picks[1]];
    return [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gaming
                ? [const Color(0xff45228d), const Color(0xffec4878)]
                : [
                    const Color(0xff143872),
                    const Color(0xff3974ca),
                    const Color(0xff56c0cb),
                  ],
          ),
        ),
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
            Text(
              context.tr(gaming ? 'store.arcade' : 'store.feature'),
              style: systemText(
                28,
                color: Colors.white,
                weight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 30),
            Center(
              child: SizedBox(
                height: 172,
                width: 270,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    for (var i = 0; i < 3; i++)
                      Transform.translate(
                        offset: Offset((i - 1) * 73.0, i == 1 ? -16 : 12),
                        child: Transform.rotate(
                          angle: (i - 1) * .34,
                          child: TileArt(featured[i], size: i == 2 ? 112 : 86),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Text(
              picks[1].title(context, data),
              style: systemText(
                18,
                color: Colors.white,
                weight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      heading('recommended'),
      for (final app in picks) ...[
        if (app != picks.first)
          const Divider(height: 0, indent: 72, color: _separator),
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
                const Icon(CupertinoIcons.search, color: _secondary, size: 19),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    app.title(context, data),
                    style: systemText(17, color: _accent),
                  ),
                ),
              ],
            ),
          ),
        const Divider(color: _separator),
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
      heading('results'),
      if (matches.isEmpty)
        Padding(
          padding: const EdgeInsets.all(28),
          child: Center(
            child: Text(
              context.tr('empty'),
              style: systemText(17, color: muted),
            ),
          ),
        ),
      for (final app in matches) ...[
        row(app),
        if (app == LauncherApp.exercise) previews(),
      ],
    ];
  }

  Widget row(LauncherApp app) {
    final bank = app == LauncherApp.exercise;
    final installed = !layout.removed.contains(app);
    final size = detail ? 84.0 : 62.0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: CupertinoButton(
              key: Key('store-row-${app.name}'),
              padding: EdgeInsets.zero,
              onPressed: bank && !detail ? showDetails : null,
              child: Row(
                children: [
                  if (bank)
                    Hero(
                      tag: 'store-exercise',
                      transitionOnUserGestures: true,
                      child: TileArt(app, size: size),
                    )
                  else
                    TileArt(app, size: size),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          app.title(context, data),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: systemText(
                            detail ? 21 : 17,
                            weight: detail ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          bank
                              ? context.tr('store.subtitle')
                              : context.tr(
                                  'home.${libraryGroups.entries.firstWhere((group) => group.value.contains(app)).key}',
                                ),
                          style: systemText(13, color: _secondary),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 5),
          CupertinoButton(
            key: bank ? const Key('store-open') : null,
            padding: EdgeInsets.zero,
            onPressed: bank && installed ? open : () => outside(context),
            child: Container(
              constraints: const BoxConstraints(minWidth: 74, minHeight: 32),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: detail ? _accent : const Color(0xfff0f1f4),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text(
                context.tr(installed ? 'store.open' : 'store.get'),
                textAlign: TextAlign.center,
                style: systemText(
                  16,
                  color: detail ? Colors.white : _accent,
                  weight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> details() => [
    row(LauncherApp.exercise),
    const Divider(),
    Row(
      children: [
        for (final pair in [('category', 'finance'), ('language', 'japanese')])
          Expanded(
            child: Column(
              children: [
                Text(
                  context.tr('store.${pair.$1}'),
                  style: systemText(12, color: muted),
                ),
                Text(
                  context.tr('store.${pair.$2}'),
                  style: systemText(15, weight: FontWeight.w600),
                ),
              ],
            ),
          ),
      ],
    ),
    const Divider(),
    heading('details'),
    previews(),
  ];

  Widget previews() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      children: [
        for (final entry in [
          ('check', '04-overview'),
          ('practice', '08-transfer'),
          ('history', '07-statement'),
        ])
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: AspectRatio(
                aspectRatio: .53,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xff15396c), Color(0xff2377cc)],
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(6, 14, 6, 0),
                  child: Column(
                    children: [
                      Expanded(
                        flex: 2,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            context.tr('store.${entry.$1}'),
                            style: systemText(
                              14,
                              color: Colors.white,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 6,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(3, 8, 3, 0),
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(12),
                            ),
                            child: Image.asset(
                              'assets/store/${entry.$2}.png',
                              width: double.infinity,
                              fit: BoxFit.cover,
                              alignment: Alignment.topCenter,
                              excludeFromSemantics: true,
                              filterQuality: FilterQuality.high,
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
      ],
    ),
  );
}
