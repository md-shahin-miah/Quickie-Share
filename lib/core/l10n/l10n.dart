import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

import '../../l10n/app_localizations.dart';

export '../../l10n/app_localizations.dart';

/// The app's strings in the language picked in Settings.
///
/// Screens, repositories and formatters all read [tr], so text made outside
/// the widget tree (errors, history summaries, the transfer notification)
/// follows the language too. The app replaces it whenever the language
/// changes and rebuilds every screen; tests get English.
AppLocalizations get tr => _tr;
AppLocalizations _tr = lookupAppLocalizations(const Locale('en'));

void setStrings(AppLocalizations strings) => _tr = strings;

/// Delegates for every language: the app's strings plus Material's and
/// Cupertino's own (dialog buttons, date pickers, text selection menus).
/// The app uses the material_ui and cupertino_ui packages, so their
/// delegates are the ones its widgets look up, not flutter_localizations'.
const appLocalizationsDelegates = <LocalizationsDelegate<Object?>>[
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
];

/// Languages the app ships, as (code, name in that language).
const kLanguages = <(String, String)>[
  ('en', 'English'),
  ('bn', 'বাংলা'),
  ('hi', 'हिन्दी'),
  ('id', 'Bahasa Indonesia'),
  ('ur', 'اردو'),
  ('pt', 'Português'),
];

/// [sentence] as spans, with the first [name] in it drawn with [style]: the
/// name sits wherever each language puts it.
List<InlineSpan> spansWithName(String sentence, String name, TextStyle style) {
  final i = name.isEmpty ? -1 : sentence.indexOf(name);
  if (i < 0) return [TextSpan(text: sentence)];
  return [
    if (i > 0) TextSpan(text: sentence.substring(0, i)),
    TextSpan(text: name, style: style),
    if (i + name.length < sentence.length) TextSpan(text: sentence.substring(i + name.length)),
  ];
}
