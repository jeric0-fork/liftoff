import 'package:flutter/material.dart';
import 'package:keyboard_dismisser/keyboard_dismisser.dart';
import 'package:l10n_esperanto/l10n_esperanto.dart';

import 'app_link_handler.dart';
import 'l10n/l10n.dart';
import 'pages/home_page.dart';
import 'resources/app_theme.dart';
import 'resources/theme.dart';
import 'stores/config_store.dart';
import 'util/observer_consumers.dart';

final l10nDelegates = [
  ...L10n.localizationsDelegates,
  MaterialLocalizationsEo.delegate,
  CupertinoLocalizationsEo.delegate,
];

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return KeyboardDismisser(
      child: ChangeNotifierProvider(
        create: (context) => AppTheme(),
        child: Consumer<AppTheme>(
          builder: (context, state, child) {
            return ObserverBuilder<ConfigStore>(
                builder: (context, store) {
                  // Read synchronously so MobX subscribes to greyscaleMode changes.
                  final greyscaleMode = store.greyscaleMode;
                  return MaterialApp(
                    title: 'Liftoff',
                    supportedLocales: L10n.supportedLocales,
                    localizationsDelegates: l10nDelegates,
                    themeMode: state.theme,
                    theme: themeFactory(primaryColor: state.primaryColorLight),
                    darkTheme: themeFactory(
                        primaryColor: state.primaryColorDark,
                        amoled: state.useAmoled,
                        dark: true,
                        amoledTextSoftening: store.amoledTextSoftening),
                    locale: store.locale,
                    builder: (context, child) {
                      final content = child ?? const SizedBox.shrink();
                      if (!greyscaleMode) return content;
                      // Saturation matrix keeps true OLED blacks at zero while muting accents.
                      return ColorFiltered(
                        colorFilter: const ColorFilter.matrix(<double>[
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0.2126, 0.7152, 0.0722, 0, 0,
                          0,      0,      0,      1, 0,
                        ]),
                        child: content,
                      );
                    },
                    home: AppLinkHandler(const HomePage()));
                });
          },
        ),
      ),
    );
  }
}
