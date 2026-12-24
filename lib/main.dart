import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/localization.dart';
import 'core/ui.dart';
import 'data/scenario.dart';
import 'features/launcher/launcher.dart';
import 'features/practice/bank_home.dart';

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

class TrainingApp extends StatelessWidget {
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
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => ScenarioCubit(store, initial)),
      BlocProvider(create: (_) => HideTraceCubit()),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      title: trainingAppName,
      supportedLocales: const [Locale('ja', 'JP'), Locale('vi'), Locale('en')],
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
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: Colors.transparent,
        ),
        child: child!,
      ),
      home: Platform.isIOS
          ? BankHome(needsRecovery: needsRecovery)
          : Launcher(needsRecovery: needsRecovery),
    ),
  );
}
