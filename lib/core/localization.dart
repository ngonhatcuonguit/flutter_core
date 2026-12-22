import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';

// Keep the core project's JSON loader, scoped to the training app's assets.
class AppLocalizations {
  const AppLocalizations(this.strings);
  final Map<String, String> strings;
  static const delegate = _AppDelegate();
}

class _AppDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppDelegate();
  @override
  bool isSupported(Locale locale) =>
      const {'ja', 'vi', 'en'}.contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    final raw = await rootBundle.loadString(
      'assets/l10n/${locale.languageCode}.json',
    );
    return AppLocalizations(Map<String, String>.from(jsonDecode(raw) as Map));
  }

  @override
  bool shouldReload(_AppDelegate old) => false;
}

extension AppLocalizationsExtension on BuildContext {
  String tr(String key) =>
      Localizations.of<AppLocalizations>(
        this,
        AppLocalizations,
      )!.strings[key] ??
      key;
}
