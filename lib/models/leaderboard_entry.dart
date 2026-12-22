import 'user_profile.dart';

class LeaderboardEntry {
  final String id;
  final String name;
  final int characterId;
  final CareerProfession profession;
  final int points;
  final bool isBot;

  const LeaderboardEntry({
    required this.id,
    required this.name,
    required this.characterId,
    required this.profession,
    required this.points,
    this.isBot = true,
  });

  LeaderboardEntry copyWith({int? points}) {
    return LeaderboardEntry(
      id: id,
      name: name,
      characterId: characterId,
      profession: profession,
      points: points ?? this.points,
      isBot: isBot,
    );
  }
}

class LeaderboardBots {
  static List<LeaderboardEntry> createInitialBots() => const [
        LeaderboardEntry(
          id: 'bot_1',
          name: 'Raka Pratama',
          characterId: 0,
          profession: CareerProfession.programmer,
          points: 420,
        ),
        LeaderboardEntry(
          id: 'bot_2',
          name: 'Nadia Putri',
          characterId: 3,
          profession: CareerProfession.uiux,
          points: 380,
        ),
        LeaderboardEntry(
          id: 'bot_3',
          name: 'Dimas Wijaya',
          characterId: 1,
          profession: CareerProfession.cybersecurity,
          points: 340,
        ),
        LeaderboardEntry(
          id: 'bot_4',
          name: 'Salsaabila',
          characterId: 2,
          profession: CareerProfession.dataAnalyst,
          points: 295,
        ),
        LeaderboardEntry(
          id: 'bot_5',
          name: 'Fajar Nugroho',
          characterId: 4,
          profession: CareerProfession.qaEngineer,
          points: 260,
        ),
        LeaderboardEntry(
          id: 'bot_6',
          name: 'Aulia Rahman',
          characterId: 5,
          profession: CareerProfession.programmer,
          points: 225,
        ),
        LeaderboardEntry(
          id: 'bot_7',
          name: 'Kezia Tan',
          characterId: 3,
          profession: CareerProfession.uiux,
          points: 190,
        ),
        LeaderboardEntry(
          id: 'bot_8',
          name: 'Bagas Saputra',
          characterId: 0,
          profession: CareerProfession.dataAnalyst,
          points: 155,
        ),
        LeaderboardEntry(
          id: 'bot_9',
          name: 'Vina Maharani',
          characterId: 2,
          profession: CareerProfession.qaEngineer,
          points: 120,
        ),
        LeaderboardEntry(
          id: 'bot_10',
          name: 'Gilang Ramadhan',
          characterId: 1,
          profession: CareerProfession.cybersecurity,
          points: 90,
        ),
        LeaderboardEntry(
          id: 'bot_11',
          name: 'Citra Lestari',
          characterId: 4,
          profession: CareerProfession.uiux,
          points: 60,
        ),
        LeaderboardEntry(
          id: 'bot_12',
          name: 'Hendra Kusuma',
          characterId: 5,
          profession: CareerProfession.programmer,
          points: 35,
        ),
      ];
}
