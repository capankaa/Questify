import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup_karier/models/user_profile.dart';
import 'package:levelup_karier/screens/auth_screen.dart';
import 'package:levelup_karier/screens/home_screen.dart';
import 'package:levelup_karier/screens/onboarding_screen.dart';
import 'package:levelup_karier/screens/splash_screen.dart';
import 'package:levelup_karier/services/storage_service.dart';
import 'package:levelup_karier/widgets/typing_speech_bubble.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('a returning user sees a personalized welcome before home', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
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

    expect(find.text('PLAY'), findsOneWidget);
    await tester.tap(find.text('PLAY'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(AuthScreen), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, '123456');
    await tester.tap(find.text('MASUK & MAIN!'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(
      tester.widget<TypingSpeechBubble>(find.byType(TypingSpeechBubble)).text,
      'Selamat datang, Petualang! Yuk mulai petualanganmu!',
    );
    expect(find.byType(HomeScreen), findsNothing);

    await tester.tap(find.text('AYO MULAI!').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);
  });

  testWidgets('a new account continues from registration to onboarding', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(home: AuthScreen()));

    await tester.tap(find.text('Daftar Baru'));
    await tester.pump();
    await tester.enterText(
      find.byType(TextField).first,
      'new-player@example.com',
    );
    await tester.enterText(find.byType(TextField).last, '123456');
    await tester.tap(find.text('LANJUT PILIH HERO!').first);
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
