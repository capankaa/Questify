import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'screens/splash_screen.dart';
import 'theme/app_colors.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LevelUpKarierApp());
}

class LevelUpKarierApp extends StatelessWidget {
  const LevelUpKarierApp({super.key});

  @override
  Widget build(BuildContext context) {
    final app = MaterialApp(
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

    if (!kIsWeb) return app;

    // On Web/Desktop browser, automatically display inside a sleek phone frame
    return Directionality(
      textDirection: TextDirection.ltr,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth <= 500) return app;
          return Container(
            color: const Color(0xFF0F172A),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Container(
              width: 390,
              height: (constraints.maxHeight - 40).clamp(620.0, 820.0),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(42),
                border: Border.all(color: const Color(0xFF334155), width: 8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.45),
                    blurRadius: 32,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(34),
                child: app,
              ),
            ),
          );
        },
      ),
    );
  }
}
