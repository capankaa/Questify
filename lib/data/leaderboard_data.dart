import '../models/user_profile.dart';

class LeaderboardEntry {
  final String name;
  final String professionLabel;
  final int characterId;
  final int missionsDone;
  final int stars;
  final int score;
  final bool isCurrentUser;
  final bool isFriend;

  const LeaderboardEntry({
    required this.name,
    required this.professionLabel,
    required this.characterId,
    required this.missionsDone,
    required this.stars,
    required this.score,
    this.isCurrentUser = false,
    this.isFriend = false,
  });
}

class LeaderboardData {
  static List<LeaderboardEntry> build({
    required UserProfile profile,
    required int userMissionsDone,
    required int userStars,
    required int userChallengesDone,
    bool friendsOnly = false,
    bool weeklyMode = false,
  }) {
    final userScore =
        (userMissionsDone * 120) +
        (userStars * 35) +
        (userChallengesDone * 180) +
        (profile.gems * 10);

    final seeded = <LeaderboardEntry>[
      LeaderboardEntry(
        name: 'Nadia Putri',
        professionLabel: 'UI/UX',
        characterId: 1,
        missionsDone: weeklyMode ? 12 : 34,
        stars: weeklyMode ? 33 : 96,
        score: weeklyMode ? 2890 : 7820,
        isFriend: true,
      ),
      LeaderboardEntry(
        name: 'Raka Pratama',
        professionLabel: 'DEV',
        characterId: 0,
        missionsDone: weeklyMode ? 10 : 29,
        stars: weeklyMode ? 27 : 80,
        score: weeklyMode ? 2420 : 6650,
        isFriend: true,
      ),
      LeaderboardEntry(
        name: 'Salsa Aulia',
        professionLabel: 'DATA',
        characterId: 5,
        missionsDone: weeklyMode ? 9 : 25,
        stars: weeklyMode ? 24 : 69,
        score: weeklyMode ? 2060 : 5480,
        isFriend: false,
      ),
      LeaderboardEntry(
        name: 'Dimas Arya',
        professionLabel: 'SEC',
        characterId: 2,
        missionsDone: weeklyMode ? 7 : 19,
        stars: weeklyMode ? 19 : 51,
        score: weeklyMode ? 1580 : 4190,
        isFriend: true,
      ),
      LeaderboardEntry(
        name: 'Bintang K.',
        professionLabel: 'QA',
        characterId: 4,
        missionsDone: weeklyMode ? 5 : 14,
        stars: weeklyMode ? 13 : 36,
        score: weeklyMode ? 1090 : 2940,
        isFriend: false,
      ),
      LeaderboardEntry(
        name: 'Cika Ramadhani',
        professionLabel: 'UI/UX',
        characterId: 3,
        missionsDone: weeklyMode ? 3 : 8,
        stars: weeklyMode ? 8 : 20,
        score: weeklyMode ? 690 : 1680,
        isFriend: true,
      ),
      LeaderboardEntry(
        name: 'Fajar Hidayat',
        professionLabel: 'DEV',
        characterId: 0,
        missionsDone: weeklyMode ? 2 : 5,
        stars: weeklyMode ? 5 : 12,
        score: weeklyMode ? 430 : 1020,
        isFriend: false,
      ),
    ];

    final filtered = friendsOnly
        ? seeded.where((e) => e.isFriend).toList()
        : List<LeaderboardEntry>.from(seeded);

    filtered.add(
      LeaderboardEntry(
        name: profile.name,
        professionLabel: profile.profession.badgeLabel,
        characterId: profile.characterId,
        missionsDone: userMissionsDone,
        stars: userStars,
        score: userScore,
        isCurrentUser: true,
        isFriend: true,
      ),
    );

    filtered.sort((a, b) => b.score.compareTo(a.score));
    return filtered;
  }
}
