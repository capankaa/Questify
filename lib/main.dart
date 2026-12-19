import 'package:device_preview/device_preview.dart';
import 'package:device_preview/presets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'screens/splash_screen.dart';
import 'theme/app_colors.dart';

void main() {
  DevicePreview.enable(
    enabled: kIsWeb && !kReleaseMode,
    padding: const EdgeInsets.all(16),
  );
  // Immediately show a real phone frame on startup (no need to open DevTools first).
  // You can still switch devices anytime from Flutter DevTools -> device_preview.
  DevicePreview.maybeController?.applyPreset(DevicePresets.iPhone16);
  runApp(const LevelUpKarierApp());
}

class LevelUpKarierApp extends StatelessWidget {
  const LevelUpKarierApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KarirQuest',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final clampedScale = mq.textScaler.clamp(
          minScaleFactor: 0.85,
          maxScaleFactor: 1.2,
        );
        return MediaQuery(
          data: mq.copyWith(textScaler: clampedScale),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const SplashScreen(),
    );
  }
}
