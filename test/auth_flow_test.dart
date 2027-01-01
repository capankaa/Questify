import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup_karier/models/user_profile.dart';
import 'package:levelup_karier/screens/home_screen.dart';
import 'package:levelup_karier/screens/missions_tab.dart';
import 'package:levelup_karier/screens/onboarding_screen.dart';
import 'package:levelup_karier/screens/splash_screen.dart';
import 'package:levelup_karier/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('a returning user opens the mission screen after splash', (
    tester,
  ) async {
    final now = DateTime.now();
    final today =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    SharedPreferences.setMockInitialValues({'daily_login_last_date': today});
    const profile = UserProfile(
      email: 'player@example.com',
      password: '123456',
      name: 'Petualang',
      profession: CareerProfession.webDev,
    );
    await StorageService().saveProfile(profile);

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: const SplashScreen(delay: Duration.zero),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('PLAY'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 1000));

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(MissionsTab), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);
  });

  testWidgets('a new user goes from splash straight to onboarding', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: const SplashScreen(delay: Duration.zero),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('PLAY'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
  });

  testWidgets('choosing a locked hero opens a designed warning dialog', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));

    for (var step = 0; step < 2; step++) {
      await tester.tap(find.text('LANJUT').first);
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(find.byKey(const ValueKey('step_profession')), findsOneWidget);

    await tester.tap(find.text('Web Developer').first);
    await tester.pump();
    await tester.tap(find.text('LANJUT').first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('step_level')), findsOneWidget);

    await tester.tap(find.text(ExperienceLevel.beginner.title).first);
    await tester.pump();
    await tester.tap(find.text('LANJUT').first);
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text(DailyStudyGoal.regular.durationLabel).first);
    await tester.pump();
    await tester.tap(find.text('AKU KOMITMEN!').first);
    await tester.pump(const Duration(milliseconds: 300));

    await tester.ensureVisible(find.text('Knight'));
    await tester.tap(find.text('Knight').first);
    await tester.pump();

    expect(find.text('HERO TERKUNCI!'), findsWidgets);
    expect(find.text('120 KOIN UNTUK MEMBUKA'), findsOneWidget);
    expect(find.text('PAKAI ELF GRATIS'), findsWidgets);

    await tester.tap(find.text('PAKAI ELF GRATIS').first);
    await tester.pump();
    expect(find.text('HERO TERKUNCI!'), findsNothing);
  });
}
