import 'package:flutter_test/flutter_test.dart';
import 'package:levelup_karier/data/arena_themes.dart';
import 'package:levelup_karier/data/initial_data.dart';
import 'package:levelup_karier/data/mission_expansion.dart';
import 'package:levelup_karier/models/user_profile.dart';

void main() {
  test('1 Arena has 5 levels with 5, 7, 9, 11, 13 missions (total 45) and 10 questions each', () {
    for (final profession in CareerProfession.values) {
      final missions = InitialData.getMissionsForProfession(profession);
      expect(missions.length, equals(MissionExpansion.totalMissions));
      expect(missions.length, equals(45));

      for (var lvl = 0; lvl < 5; lvl++) {
        final inLevel = missions.where((m) => m.arenaIndex == lvl).toList();
        expect(
          inLevel.length,
          equals(MissionExpansion.missionsPerLevel[lvl]),
          reason: 'Level ${lvl + 1} for ${profession.id} should match +2 rule',
        );
      }

      for (final m in missions) {
        expect(
          m.quizQuestions.length,
          equals(10),
          reason: 'Mission ${m.id} should have exactly 10 quiz questions',
        );
      }
    }
  });

  test('Every career has a distinct map visual style', () {
    final signatures = CareerProfession.values.map((prof) {
      final style = CareerMapStyle.forProfession(prof);
      return '${style.levelAssets.join(',')}|${style.nodeMidColor.toARGB32()}|${style.roadBaseColor.toARGB32()}';
    }).toSet();

    expect(signatures.length, equals(CareerProfession.values.length));
  });
}
