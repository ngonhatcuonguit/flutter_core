import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/localization.dart';
import 'core/ui.dart';
import 'data/scenario.dart';
import 'features/editor/editor.dart';
import 'features/launcher/launcher.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await initializeDateFormatting('ja_JP');
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Noto Sans JP',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  const store = ScenarioStore();
  try {
    final scenario = await store.load();
    runApp(TrainingApp(store: store, initial: scenario));
  } catch (_) {
    final sample = await store.seed();
    runApp(TrainingApp(store: store, initial: sample, needsRecovery: true));
  }
}

class TrainingApp extends StatefulWidget {
  const TrainingApp({
    super.key,
    required this.initial,
    required this.store,
    this.needsRecovery = false,
  });
  final Scenario initial;
  final ScenarioStore store;
  final bool needsRecovery;
  @override
  State<TrainingApp> createState() => _TrainingAppState();
}

class _TrainingAppState extends State<TrainingApp> {
  final nav = GlobalKey<NavigatorState>();
  bool editing = false;
  Future<void> openSettings() async {
    if (editing) return;
    editing = true;
    final navigator = nav.currentState!;
    navigator.popUntil((route) => route.isFirst);
    await navigator.push(
      MaterialPageRoute<void>(builder: (_) => const EditorPage()),
    );
    editing = false;
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => ScenarioCubit(widget.store, widget.initial)),
      BlocProvider(create: (_) => HideTraceCubit()),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      navigatorKey: nav,
      title: '振込デモ',
      locale: const Locale('ja', 'JP'),
      supportedLocales: const [Locale('ja', 'JP'), Locale('vi')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: uiFamily,
        textTheme: ThemeData.light().textTheme
            .apply(fontFamily: uiFamily)
            .copyWith(
              bodyLarge: jp(16),
              bodyMedium: jp(14),
              labelLarge: jp(14, weight: 550),
              titleMedium: jp(16, weight: 550),
            ),
        scaffoldBackgroundColor: Colors.white,
        dividerColor: line,
        colorScheme: ColorScheme.fromSeed(
          seedColor: blue,
        ).copyWith(primary: blue, surface: Colors.white),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
        ),
        splashFactory: NoSplash.splashFactory,
      ),
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final badgeHeight = mq.textScaler.scale(11) * 1.38 + 6;
        return Stack(
          children: [
            MediaQuery(
              data: mq.copyWith(
                padding: mq.padding.copyWith(
                  top: mq.padding.top + badgeHeight + 1,
                ),
              ),
              child: AnnotatedRegion<SystemUiOverlayStyle>(
                value: SystemUiOverlayStyle.dark.copyWith(
                  statusBarColor: Colors.transparent,
                  systemNavigationBarColor: Colors.transparent,
                ),
                child: child!,
              ),
            ),
            Positioned(
              top: mq.padding.top,
              left: 0,
              right: 0,
              child: Center(
                child: GestureDetector(
                  key: const Key('demo-badge'),
                  onLongPress: openSettings,
                  child: Container(
                    height: badgeHeight,
                    padding: const EdgeInsets.symmetric(horizontal: 11),
                    decoration: BoxDecoration(
                      color: const Color(0xf01b3655),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.school_outlined,
                          size: 14,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              context.tr('demo'),
                              style: jp(
                                11,
                                color: Colors.white,
                                weight: 650,
                              ).copyWith(decoration: TextDecoration.none),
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
        );
      },
      home: Launcher(needsRecovery: widget.needsRecovery),
    ),
  );
}
