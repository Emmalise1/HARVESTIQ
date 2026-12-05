import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/l10n/strings.dart';
import 'core/theme/app_theme.dart';
import 'data/app_state.dart';
import 'screens/splash_screen.dart';

class HarvestIqApp extends StatelessWidget {
  const HarvestIqApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppState>.value(
      value: state,
      child: Consumer<AppState>(
        builder: (context, appState, child) {
          return LocalizationScope(
            languageCode: appState.settings.language,
            child: MaterialApp(
              title: 'HARVESTIQ',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light(),
              builder: (context, widget) {
                final media = MediaQuery.of(context);
                return LocalizationScope(
                  languageCode: appState.settings.language,
                  child: MediaQuery(
                    data: media.copyWith(
                      textScaler: TextScaler.linear(appState.settings.textScale),
                      padding: EdgeInsets.only(top: media.padding.top),
                    ),
                    child: widget ?? const SizedBox.shrink(),
                  ),
                );
              },
              home: const SplashScreen(),
            ),
          );
        },
      ),
    );
  }
}
