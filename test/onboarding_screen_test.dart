import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup_karier/data/initial_data.dart';
import 'package:levelup_karier/models/user_profile.dart';
import 'package:levelup_karier/screens/missions_tab.dart';
import 'package:levelup_karier/screens/onboarding_screen.dart';
import 'package:levelup_karier/widgets/game_ui.dart';
import 'package:levelup_karier/widgets/illustrated_character.dart';

void main() {
  testWidgets('nickname step keeps the character and removes bonus details', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));

    await tester.tap(find.text('LANJUT PILIH HERO!'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Nama panggilan'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).textAlign,
      TextAlign.center,
    );
    expect(find.byType(IllustratedCharacter), findsOneWidget);
    expect(find.textContaining('Bonus Awal'), findsNothing);
    expect(find.textContaining('(Gratis)'), findsNothing);
    expect(find.text('NAMA & HERO AWAL'), findsNothing);
  });

  testWidgets('mission side button retains its tap action', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: GameSideButton(
              label: 'MAP',
              semanticLabel: 'Buka peta dunia',
              icon: const Icon(Icons.map_rounded),
              onTap: () => tapped = true,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(GameSideButton));
    await tester.pump();

    expect(tapped, isTrue);
  });

  testWidgets(
    'mission map actions remain labeled and open their destinations',
    (tester) async {
      tester.view.physicalSize = const Size(360, 760);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var careerChanges = 0;
      var challengeOpens = 0;
      var rewardOpens = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: MissionsTab(
            profile: const UserProfile(
              name: 'Tester',
              profession: CareerProfession.webDev,
            ),
            missions: InitialData.getMissionsForProfession(
              CareerProfession.webDev,
            ),
            pendingChallengesCount: 0,
            claimableRewardsCount: 0,
            onCompleteLearningMission: (_, _, _) async {},
            onResetProgress: () async {},
            onEditProfile: () {},
            onSwitchCareer: () => careerChanges++,
            onOpenStore: () {},
            onOpenLeaderboard: () {},
            onOpenChallenges: () => challengeOpens++,
            onOpenRewards: () => rewardOpens++,
            onLogout: () {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      for (final label in [
        'MAP',
        'WEB',
        'LV.1',
        'SETELAN',
        'TIPS',
        'KASUS',
        'REWARD',
      ]) {
        expect(find.text(label), findsOneWidget);
      }

      await tester.tap(find.text('MAP'));
      await tester.pump(const Duration(milliseconds: 500));
      const mapTitle = 'PETA PETUALANGAN (5 LEVEL)';
      expect(find.text(mapTitle), findsWidgets);
      Navigator.of(tester.element(find.text(mapTitle).first)).pop();
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.text('WEB'));
      expect(careerChanges, 1);
      await tester.tap(find.text('LV.1'));
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.text('SETELAN'));
      await tester.pump(const Duration(milliseconds: 500));
      const settingsTitle = 'PENGATURAN';
      expect(find.text(settingsTitle), findsWidgets);
      Navigator.of(tester.element(find.text(settingsTitle).first)).pop();
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.text('TIPS'));
      await tester.pump(const Duration(milliseconds: 500));
      const tipsTitle = 'TIPS PETUALANGAN!';
      expect(find.text(tipsTitle), findsWidgets);
      Navigator.of(tester.element(find.text(tipsTitle).first)).pop();
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.text('KASUS'));
      expect(challengeOpens, 1);
      await tester.tap(find.text('REWARD'));
      expect(rewardOpens, 1);
    },
  );
}
