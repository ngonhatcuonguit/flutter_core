import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/localization.dart';
import '../../core/ui.dart';
import '../../data/scenario.dart';
import '../practice/practice.dart';
import 'artwork.dart';
import 'layout.dart';

const _accent = Color(0xff007aff);

class StorePage extends StatefulWidget {
  const StorePage({super.key});
  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  static const icons = [
    CupertinoIcons.doc_text_fill,
    CupertinoIcons.game_controller_solid,
    CupertinoIcons.square_stack_3d_up_fill,
    CupertinoIcons.rocket_fill,
    CupertinoIcons.search,
  ];
  final query = TextEditingController();
  final field = FocusNode();
  int tab = 0;
  bool get searching => tab == 4;
  bool detail = false;
  late Scenario data;
  late HomeLayout layout;

  @override
  void initState() {
    super.initState();
    query.addListener(refresh);
    field.addListener(refresh);
  }

  void refresh() => setState(() {});

  @override
  void dispose() {
    query.dispose();
    field.dispose();
    super.dispose();
  }

  void select(int selected) {
    if (selected != 4) field.unfocus();
    setState(() {
      tab = selected;
      detail = false;
    });
    if (searching) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && searching && !detail) field.requestFocus();
      });
    }
  }

  void open() {
    field.unfocus();
    Navigator.push(context, CupertinoPageRoute<void>(builder: practiceScreen));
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
    return PopScope(
      canPop: !detail && !typing,
      onPopInvokedWithResult: (popped, _) {
        if (popped) return;
        if (detail) {
          setState(() => detail = false);
        } else {
          field.unfocus();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 16, 16, 6),
                    child: Row(
                      children: [
                        if (detail)
                          IconButton(
                            tooltip: context.tr('store.back'),
                            icon: const Icon(
                              CupertinoIcons.back,
                              color: _accent,
                            ),
                            onPressed: () => setState(() => detail = false),
                          ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: Text(
                              detail ? 'App Store' : labels[tab],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: jp(detail ? 20 : 33, weight: 750),
                            ),
                          ),
                        ),
                        const CircleAvatar(
                          radius: 16,
                          backgroundColor: Color(0xffeff1f5),
                          child: Icon(
                            CupertinoIcons.person_fill,
                            color: _accent,
                            size: 21,
                          ),
                        ),
                        const SizedBox(width: 10),
                        IconButton(
                          key: const Key('store-close'),
                          tooltip: context.tr('store.close'),
                          icon: const Icon(
                            CupertinoIcons.xmark_circle_fill,
                            color: Colors.black45,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: motion(context, 180),
                      child: ListView(
                        key: PageStorageKey(
                          detail ? 'store-detail' : 'store-page-$tab',
                        ),
                        physics: const BouncingScrollPhysics(
                          parent: AlwaysScrollableScrollPhysics(),
                        ),
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: const EdgeInsets.fromLTRB(18, 6, 18, 112),
                        children: [
                          if (detail)
                            ...details()
                          else if (searching)
                            ...searchContent()
                          else
                            ...browse(),
                          const SizedBox(height: 16),
                          Text(
                            context.tr('store.offline'),
                            textAlign: TextAlign.center,
                            style: jp(12, color: muted),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Positioned(
                bottom: 6,
                left: 12,
                right: 12,
                child: nav(labels, typing),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget glass(Widget child) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(40),
      boxShadow: const [
        BoxShadow(
          color: Color(0x20000000),
          blurRadius: 18,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(40),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xdaf6f6fa),
            border: Border.all(color: Colors.white70),
            borderRadius: BorderRadius.circular(40),
          ),
          child: child,
        ),
      ),
    ),
  );

  Widget nav(List<String> labels, bool typing) {
    Widget item(int i) => Semantics(
      button: true,
      selected: tab == i,
      label: labels[i],
      child: GestureDetector(
        key: Key('store-tab-$i'),
        onTap: () => select(i),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: motion(context, 180),
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(36),
            color: i == tab ? const Color(0x19000000) : Colors.transparent,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icons[i], size: 23, color: i == tab ? _accent : ink),
              FittedBox(
                child: Text(
                  labels[i],
                  style: jp(10.5, color: i == tab ? _accent : ink, weight: 600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (searching && !detail) {
      return Row(
        children: [
          if (!typing) ...[
            glass(
              IconButton(
                key: const Key('store-browse'),
                icon: const Icon(CupertinoIcons.square_grid_2x2_fill),
                onPressed: () => select(0),
              ),
            ),
            const SizedBox(width: 9),
          ],
          Expanded(
            key: const Key('store-field-container'),
            child: glass(
              CupertinoTextField(
                key: const Key('store-query'),
                controller: query,
                focusNode: field,
                clearButtonMode: OverlayVisibilityMode.always,
                autocorrect: false,
                textInputAction: TextInputAction.search,
                placeholder: context.tr('store.hint'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 12,
                ),
                prefix: const Padding(
                  padding: EdgeInsets.only(left: 10),
                  child: Icon(CupertinoIcons.search, color: muted),
                ),
                decoration: null,
                style: jp(16),
                onSubmitted: (_) => field.unfocus(),
              ),
            ),
          ),
          if (typing) ...[
            const SizedBox(width: 8),
            glass(
              IconButton(
                onPressed: field.unfocus,
                tooltip: context.tr('cancel'),
                icon: const Icon(CupertinoIcons.xmark),
              ),
            ),
          ],
        ],
      );
    }
    return Row(
      children: [
        Expanded(
          child: glass(
            Row(
              children: [for (int i = 0; i < 4; i++) Expanded(child: item(i))],
            ),
          ),
        ),
        const SizedBox(width: 10),
        glass(SizedBox(width: 52, child: item(4))),
      ],
    );
  }

  Widget heading(String key) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 10),
    child: Text(context.tr('store.$key'), style: jp(21, weight: 700)),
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
              style: jp(14, color: Colors.white70, weight: 650),
            ),
            Text(
              context.tr(gaming ? 'store.arcade' : 'store.feature'),
              style: jp(28, color: Colors.white, weight: 730),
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
              style: jp(18, color: Colors.white, weight: 600),
            ),
          ],
        ),
      ),
      heading('recommended'),
      for (final app in picks) row(app),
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
          ListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            leading: const Icon(
              CupertinoIcons.search,
              color: Colors.black45,
              size: 20,
            ),
            title: Text(
              app.title(context, data),
              style: jp(17, color: _accent),
            ),
            onTap: () {
              query.text = app.title(context, data);
              field.unfocus();
            },
          ),
        const Divider(),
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
            child: Text(context.tr('empty'), style: jp(17, color: muted)),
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
    final size = detail ? 82.0 : 60.0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              key: Key('store-row-${app.name}'),
              behavior: HitTestBehavior.opaque,
              onTap: bank && !detail
                  ? () {
                      field.unfocus();
                      setState(() => detail = true);
                    }
                  : null,
              child: Row(
                children: [
                  TileArt(app, size: size),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          app.title(context, data),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: jp(detail ? 19 : 16, weight: 600),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          bank
                              ? context.tr('store.subtitle')
                              : context.tr(
                                  'home.${libraryGroups.entries.firstWhere((group) => group.value.contains(app)).key}',
                                ),
                          style: jp(12.5, color: muted),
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: detail ? _accent : const Color(0xfff0f1f4),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text(
                context.tr(installed ? 'store.open' : 'store.get'),
                style: jp(
                  15,
                  color: detail ? Colors.white : _accent,
                  weight: 650,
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
                  style: jp(12, color: muted),
                ),
                Text(
                  context.tr('store.${pair.$2}'),
                  style: jp(15, weight: 600),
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
                            style: jp(14, color: Colors.white, weight: 700),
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
