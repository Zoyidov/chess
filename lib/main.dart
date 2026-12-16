import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/state/app_settings.dart';
import 'core/theme/app_theme.dart';
import 'features/onboarding/splash_screen.dart';

void main() {
  runApp(const StrategicChessApp());
}

class StrategicChessApp extends StatefulWidget {
  const StrategicChessApp({super.key, this.controller});

  final AppSettingsController? controller;

  @override
  State<StrategicChessApp> createState() => _StrategicChessAppState();
}

class _StrategicChessAppState extends State<StrategicChessApp> {
  late final AppSettingsController _controller =
      widget.controller ?? AppSettingsController();
  late final bool _ownsController = widget.controller == null;

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppSettingsScope(
      controller: _controller,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return MaterialApp(
            title: 'Strategic Chess',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: _controller.themeMode,
            locale: _controller.locale.toLocale(),
            supportedLocales: const <Locale>[
              Locale('uz'),
              Locale('ru'),
              Locale('en'),
            ],
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
