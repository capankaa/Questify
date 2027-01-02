import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup_karier/data/challenge_data.dart';
import 'package:levelup_karier/models/user_profile.dart';
import 'package:levelup_karier/screens/case_studies_tab.dart';

Widget _buildChallengeScreen({
  required Future<void> Function(String challengeId, int coins, int gems)
  onCompleteChallenge,
  Future<void> Function(String challengeId)? onFailChallenge,
  UserProfile? profile,
}) {
  return MaterialApp(
    home: CaseStudiesTab(
      profile:
          profile ??
          const UserProfile(
            name: 'Tester',
            profession: CareerProfession.webDev,
          ),
      missions: const [],
      onCompleteChallenge: onCompleteChallenge,
      onFailChallenge: onFailChallenge ?? (_) async {},
    ),
  );
}

void main() {
  test('failed challenge ids persist and older profiles default to none', () {
    const profile = UserProfile(
      name: 'Tester',
      profession: CareerProfession.webDev,
      failedChallengeIds: ['dev_scenario_1'],
    );

    final restored = UserProfile.fromJson(profile.toJson());
    expect(restored.failedChallengeIds, ['dev_scenario_1']);
    expect(restored.isChallengeFailed('dev_scenario_1'), isTrue);

    final olderProfileJson = Map<String, dynamic>.from(profile.toJson())
      ..remove('failedChallengeIds');
    final olderProfile = UserProfile.fromJson(olderProfileJson);
    expect(olderProfile.failedChallengeIds, isEmpty);
  });

  testWidgets('essay result requires a separate reward claim', (tester) async {
    var completions = 0;
    final challenge = ChallengeData.scenariosFor(CareerProfession.webDev).first;
    await tester.pumpWidget(
      _buildChallengeScreen(
        onCompleteChallenge: (_, _, _) async {
          completions++;
        },
      ),
    );

    await tester.tap(find.text('MULAI TANTANGAN!'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(TextField), findsOneWidget);
    await tester.enterText(find.byType(TextField), challenge.sampleAnswer);
    await tester.tap(find.text('KIRIM JAWABAN'));
    await tester.pump();

    expect(find.text('BENAR!'), findsOneWidget);
    expect(find.textContaining('KLAIM +'), findsOneWidget);
    expect(completions, 0);

    await tester.tap(find.textContaining('KLAIM +'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(completions, 1);
    expect(
      find.byKey(const ValueKey('challenge_reward_dialog_title')),
      findsOneWidget,
    );
    expect(find.text('Hadiah tantangan berhasil diklaim.'), findsOneWidget);
    expect(find.text('+${challenge.rewardCoins} KOIN'), findsWidgets);
    expect(find.text('+${challenge.rewardGems} XP'), findsWidgets);
    expect(find.text('LANJUTKAN'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('challenge_reward_dialog_continue_button')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('incorrect essay result returns without claiming a reward', (
    tester,
  ) async {
    var completions = 0;
    final challenge = ChallengeData.scenariosFor(CareerProfession.webDev).first;
    final failedChallengeIds = <String>[];
    await tester.pumpWidget(
      _buildChallengeScreen(
        onCompleteChallenge: (_, _, _) async {
          completions++;
        },
        onFailChallenge: (challengeId) async {
          failedChallengeIds.add(challengeId);
        },
      ),
    );

    await tester.tap(find.text('MULAI TANTANGAN!'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(TextField), findsOneWidget);
    await tester.enterText(
      find.byType(TextField),
      'Ini jawaban yang tidak tepat',
    );
    await tester.tap(find.text('KIRIM JAWABAN'));
    await tester.pump();

    expect(find.text('SALAH!'), findsOneWidget);
    expect(find.text('KEMBALI'), findsOneWidget);
    expect(completions, 0);
    expect(failedChallengeIds, [challenge.id]);

    await tester.tap(find.text('KEMBALI'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('ESAI • LEVEL 1'), findsOneWidget);
    await tester.pumpWidget(
      _buildChallengeScreen(
        profile: UserProfile(
          name: 'Tester',
          profession: CareerProfession.webDev,
          failedChallengeIds: failedChallengeIds,
        ),
        onCompleteChallenge: (_, _, _) async {
          completions++;
        },
      ),
    );
    await tester.tap(find.text('MULAI TANTANGAN!'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.enterText(find.byType(TextField), challenge.sampleAnswer);
    await tester.tap(find.text('KIRIM JAWABAN'));
    await tester.pump();

    expect(find.text('BENAR!'), findsOneWidget);
    expect(find.text('KEMBALI'), findsOneWidget);
    expect(find.textContaining('KLAIM +'), findsNothing);
    expect(completions, 0);
  });

  testWidgets('find-mistake mode switches to its level cards', (tester) async {
    await tester.pumpWidget(
      _buildChallengeScreen(onCompleteChallenge: (_, _, _) async {}),
    );

    await tester.tap(find.text('Temukan Masalah'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('TEMUKAN MASALAH • LEVEL 1'), findsOneWidget);
  });

  testWidgets('incorrect find-mistake answer gives no reward', (tester) async {
    var completions = 0;
    final challenge = ChallengeData.findMistakesFor(CareerProfession.webDev)
        .first;
    final failedChallengeIds = <String>[];
    await tester.pumpWidget(
      _buildChallengeScreen(
        onCompleteChallenge: (_, _, _) async {
          completions++;
        },
        onFailChallenge: (challengeId) async {
          failedChallengeIds.add(challengeId);
        },
      ),
    );

    await tester.tap(find.text('Temukan Masalah'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('MULAI TANTANGAN!'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final incorrectLine = find.text(challenge.lines.first.content);
    await tester.ensureVisible(incorrectLine);
    await tester.pump();
    await tester.tap(
      find.ancestor(of: incorrectLine, matching: find.byType(InkWell)),
    );
    await tester.pump();
    await tester.tap(find.text('CEK KESALAHAN!'));
    await tester.pump();

    expect(find.text('Belum Tepat! Ini Kesalahan Sebenarnya:'), findsOneWidget);
    expect(find.text('KEMBALI'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('challenge_reward_dialog_title')),
      findsNothing,
    );
    expect(completions, 0);
    expect(failedChallengeIds, [challenge.id]);

    await tester.tap(find.text('KEMBALI'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('TEMUKAN MASALAH • LEVEL 1'), findsOneWidget);
    await tester.pumpWidget(
      _buildChallengeScreen(
        profile: UserProfile(
          name: 'Tester',
          profession: CareerProfession.webDev,
          failedChallengeIds: failedChallengeIds,
        ),
        onCompleteChallenge: (_, _, _) async {
          completions++;
        },
      ),
    );
    await tester.tap(find.text('Temukan Masalah'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('MULAI TANTANGAN!'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final correctLine = find.text(
      challenge.lines[challenge.mistakeIndex].content,
    );
    await tester.ensureVisible(correctLine);
    await tester.pump();
    await tester.tap(
      find.ancestor(of: correctLine, matching: find.byType(InkWell)),
    );
    await tester.pump();
    await tester.tap(find.text('CEK KESALAHAN!'));
    await tester.pump();

    expect(find.text('Ketemu! Mata Detektifmu Tajam! 🕵️‍♂️'), findsOneWidget);
    expect(find.text('KEMBALI'), findsOneWidget);
    expect(find.text('TUTUP & AMBIL HADIAH'), findsNothing);
    expect(completions, 0);
  });

  testWidgets('find-mistake reward popup appears after claiming', (
    tester,
  ) async {
    var completions = 0;
    final challenge = ChallengeData.findMistakesFor(CareerProfession.webDev)
        .first;
    await tester.pumpWidget(
      _buildChallengeScreen(
        onCompleteChallenge: (_, _, _) async {
          completions++;
        },
      ),
    );

    await tester.tap(find.text('Temukan Masalah'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('MULAI TANTANGAN!'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final mistakeLine = find.text(
      challenge.lines[challenge.mistakeIndex].content,
    );
    await tester.ensureVisible(mistakeLine);
    await tester.pump();
    await tester.tap(
      find.ancestor(of: mistakeLine, matching: find.byType(InkWell)),
    );
    await tester.pump();
    await tester.tap(find.text('CEK KESALAHAN!'));
    await tester.pump();

    expect(completions, 0);
    expect(find.text('TUTUP & AMBIL HADIAH'), findsOneWidget);

    await tester.tap(find.text('TUTUP & AMBIL HADIAH'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(completions, 1);
    expect(
      find.byKey(const ValueKey('challenge_reward_dialog_title')),
      findsOneWidget,
    );
    expect(find.text('Hadiah tantangan berhasil diklaim.'), findsOneWidget);
    expect(find.text('+50 KOIN'), findsWidgets);
    expect(find.text('+4 XP'), findsWidgets);
    expect(find.text('LANJUTKAN'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('challenge_reward_dialog_continue_button')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('TEMUKAN MASALAH • LEVEL 1'), findsOneWidget);
  });
}
