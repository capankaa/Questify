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

  testWidgets('world map close button has no tooltip and remains accessible', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();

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
          onSwitchCareer: () {},
          onOpenStore: () {},
          onOpenLeaderboard: () {},
          onOpenChallenges: () {},
          onOpenRewards: () {},
          onOpenDailyLogin: () {},
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.bySemanticsLabel('Buka peta dunia'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(Tooltip), findsNothing);
    expect(find.bySemanticsLabel('Tutup peta pertualangan'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('world_map_close_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const ValueKey('world_map_popup_title')), findsNothing);
    semantics.dispose();
  });

  testWidgets('world map modal no longer offers career switching', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(397, 585);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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
          onSwitchCareer: () {},
          onOpenStore: () {},
          onOpenLeaderboard: () {},
          onOpenChallenges: () {},
          onOpenRewards: () {},
          onOpenDailyLogin: () {},
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.bySemanticsLabel('Buka peta dunia'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    const mapTitle = 'PETA PERTUALANGAN';
    final titleFinder = find.descendant(
      of: find.byKey(const ValueKey('world_map_popup_title')),
      matching: find.byType(GameStrokeText),
    );
    expect(find.text(mapTitle), findsWidgets);
    expect(tester.widget<GameStrokeText>(titleFinder).fontSize, 22);
    expect(find.textContaining('GANTI / MAMPIR KARIER'), findsNothing);
    expect(find.text('1 Arena • 45 Misi • 10 Soal/Misi'), findsNothing);
    expect(find.textContaining('Level 1 •'), findsOneWidget);
    expect(find.byType(Tooltip), findsNothing);
    final panelTop = tester
        .getTopLeft(find.byKey(const ValueKey('world_map_content_panel')))
        .dy;
    final titleRect = tester.getRect(
      find.byKey(const ValueKey('world_map_popup_title')),
    );
    final closeButtonRect = tester.getRect(
      find.byKey(const ValueKey('world_map_close_button')),
    );
    final currentLevelCardRect = tester.getRect(
      find.byKey(const ValueKey('current_world_map_level')),
    );
    final headerBottom = titleRect.bottom > closeButtonRect.bottom
        ? titleRect.bottom
        : closeButtonRect.bottom;
    final closeButton = tester.widget<Container>(
      find.byKey(const ValueKey('world_map_close_button')),
    );
    final closeButtonDecoration = closeButton.decoration! as BoxDecoration;
    expect((closeButtonDecoration.gradient! as LinearGradient).colors, const [
      Color(0xFF6D82C7),
      Color(0xFF334A82),
    ]);
    expect(
      closeButtonDecoration.boxShadow!.single.color,
      const Color(0xFF1F355E),
    );
    final viewportHeight =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    expect(
      tester.getSize(find.byKey(const ValueKey('world_map_popup_size'))).height,
      closeTo(viewportHeight * 0.9, 0.01),
    );
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('world_map_popup_stack'))).dy,
      closeTo(viewportHeight * 0.1 + 56, 0.01),
    );
    expect(titleRect.top, lessThan(panelTop + 38));
    expect(closeButtonRect.top, lessThan(panelTop + 38));
    expect(currentLevelCardRect.top - headerBottom, greaterThanOrEqualTo(12));
    expect(titleRect.overlaps(closeButtonRect), isFalse);
    final currentLevelCard = tester.widget<Container>(
      find.byKey(const ValueKey('current_world_map_level')),
    );
    final currentLevelDecoration =
        currentLevelCard.decoration! as BoxDecoration;
    expect((currentLevelDecoration.gradient! as LinearGradient).colors, const [
      Color(0xFF6252D3),
      Color(0xFF5140C9),
    ]);

    await tester.tap(find.byKey(const ValueKey('world_map_close_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const ValueKey('world_map_popup_title')), findsNothing);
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
            onOpenDailyLogin: () {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      for (final semantic in [
        'Buka peta dunia',
        'Ganti profesi',
        'Buka papan peringkat',
        'Buka toko hero',
        'Buka login harian',
      ]) {
        expect(find.bySemanticsLabel(semantic), findsOneWidget);
      }

      await tester.tap(find.bySemanticsLabel('Buka peta dunia'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      const mapTitle = 'PETA PERTUALANGAN';
      expect(find.text(mapTitle), findsWidgets);
      expect(find.textContaining('GANTI / MAMPIR KARIER'), findsNothing);
      expect(find.textContaining('Level 1 •'), findsOneWidget);
      Navigator.of(tester.element(find.text(mapTitle).first)).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.bySemanticsLabel('Ganti profesi'));
      expect(careerChanges, 1);
    },
  );
}
