import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:levelup_karier/models/user_profile.dart';
import 'package:levelup_karier/screens/home_screen.dart';
import 'package:levelup_karier/widgets/daily_login_dialog.dart';
import 'package:levelup_karier/widgets/game_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('daily login modal matches leaderboard typography and colors', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var claimCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (_) => DailyLoginDialog(
                      currentDay: 1,
                      canClaimToday: true,
                      onClaim: () => claimCount++,
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(
      tester
          .getSize(find.byKey(const ValueKey('daily_login_dialog_frame')))
          .width,
      lessThanOrEqualTo(304),
    );

    final titleText = tester.widget<GameStrokeText>(
      find.descendant(
        of: find.byKey(const ValueKey('daily_login_title')),
        matching: find.byType(GameStrokeText),
      ),
    );
    expect(titleText.fontSize, 22);
    expect(titleText.fillColor, Colors.white);
    expect(titleText.strokeColor, const Color(0xFF30239A));
    expect(titleText.strokeWidth, 4);

    final titleDecoration =
        tester
                .widget<Container>(
                  find.byKey(const ValueKey('daily_login_title')),
                )
                .decoration!
            as BoxDecoration;
    expect((titleDecoration.gradient! as LinearGradient).colors, const [
      Color(0xFF7A67F7),
      Color(0xFF5140C9),
    ]);

    final closeDecoration =
        tester
                .widget<Container>(
                  find.byKey(const ValueKey('daily_login_close_button')),
                )
                .decoration!
            as BoxDecoration;
    expect((closeDecoration.gradient! as LinearGradient).colors, const [
      Color(0xFF6D82C7),
      Color(0xFF334A82),
    ]);
    expect(closeDecoration.boxShadow!.single.color, const Color(0xFF1F355E));

    final claimDecoration =
        tester
                .widget<Container>(
                  find.byKey(const ValueKey('daily_login_claim_button')),
                )
                .decoration!
            as BoxDecoration;
    expect((claimDecoration.gradient! as LinearGradient).colors, const [
      Color(0xFF7A67F7),
      Color(0xFF5B4ADB),
    ]);
    expect(claimDecoration.boxShadow!.single.color, const Color(0xFF30239A));
    final claimText = tester.widget<GameStrokeText>(
      find.descendant(
        of: find.byKey(const ValueKey('daily_login_claim_button')),
        matching: find.byType(GameStrokeText),
      ),
    );
    expect(claimText.text, 'KLAIM');
    expect(claimText.fontSize, 18);
    expect(claimText.fillColor, Colors.white);
    expect(claimText.strokeColor, const Color(0xFF30239A));
    expect(claimText.strokeWidth, 3.5);
    final footerText = tester.widget<Text>(
      find.text('Hadiah login direset setiap hari Senin'),
    );
    expect(
      footerText.style!.fontFamily,
      GoogleFonts.poppins(fontWeight: FontWeight.w600).fontFamily,
    );

    await tester.tap(find.byKey(const ValueKey('daily_login_claim_button')));
    await tester.pumpAndSettle();

    expect(claimCount, 1);
    expect(find.byKey(const ValueKey('daily_login_title')), findsNothing);
  });

  testWidgets('claiming daily login opens its reward confirmation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      const MaterialApp(
        home: HomeScreen(
          initialProfile: UserProfile(
            name: 'Tester',
            profession: CareerProfession.webDev,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(const ValueKey('daily_login_title')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('daily_login_claim_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byKey(const ValueKey('daily_login_title')), findsNothing);
    expect(
      find.byKey(const ValueKey('daily_login_claimed_title')),
      findsOneWidget,
    );
    final rewardText = tester.widget<GameStrokeText>(
      find.descendant(
        of: find.byKey(const ValueKey('daily_login_claimed_dialog_frame')),
        matching: find.byType(GameStrokeText),
      ),
    );
    expect(rewardText.text, '+20 KOIN');
    expect(rewardText.fillColor, const Color(0xFFFDE047));
    expect(rewardText.strokeColor, const Color(0xFFD97706));
    expect(find.text('Hadiah login harian berhasil diklaim.'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);

    final continueButton = tester.widget<GameGlossyButton>(
      find.byKey(const ValueKey('daily_login_claimed_continue_button')),
    );
    expect(continueButton.gradientColors, const [
      Color(0xFF7A67F7),
      Color(0xFF5B4ADB),
    ]);
    expect(continueButton.lipColor, const Color(0xFF30239A));
    expect(continueButton.borderColor, Colors.transparent);

    await tester.tap(
      find.byKey(const ValueKey('daily_login_claimed_continue_button')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.byKey(const ValueKey('daily_login_claimed_title')),
      findsNothing,
    );

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
