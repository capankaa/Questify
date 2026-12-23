enum CareerProfession {
  webDev(
    id: 'web_dev',
    title: 'Web Developer',
    tagline: 'Bangun website modern, responsif, dan super cepat',
    badgeLabel: 'WEB',
  ),
  mobileDev(
    id: 'mobile_dev',
    title: 'Mobile App Developer',
    tagline: 'Rakit aplikasi Android & iOS yang mulus dan seru',
    badgeLabel: 'MOBILE',
  ),
  gameDev(
    id: 'game_dev',
    title: 'Game Developer',
    tagline: 'Ciptakan dunia, karakter, dan mekanika game impian',
    badgeLabel: 'GAME',
  ),
  dataAnalyst(
    id: 'data_analyst',
    title: 'Data Analyst',
    tagline: 'Olah data mentah menjadi insight & keputusan bisnis',
    badgeLabel: 'DATA',
  ),
  uiux(
    id: 'uiux',
    title: 'UI/UX Designer',
    tagline: 'Rancang pengalaman & antarmuka produk digital',
    badgeLabel: 'UI/UX',
  );

  final String id;
  final String title;
  final String tagline;
  final String badgeLabel;

  const CareerProfession({
    required this.id,
    required this.title,
    required this.tagline,
    required this.badgeLabel,
  });

  static CareerProfession fromId(String? id) {
    switch (id) {
      case 'web_dev':
      case 'programmer':
        return CareerProfession.webDev;
      case 'mobile_dev':
      case 'qa_engineer':
        return CareerProfession.mobileDev;
      case 'game_dev':
      case 'cybersecurity':
        return CareerProfession.gameDev;
      case 'data_analyst':
        return CareerProfession.dataAnalyst;
      case 'uiux':
        return CareerProfession.uiux;
      default:
        return CareerProfession.webDev;
    }
  }
}

class UserProfile {
  static const int starterCharacterId = 3; // Elf — karakter awal gratis
  static const int starterCoins = 150;
  static const int maxEnergy = 5;
  static const int starterGems = 30;

  final String email;
  final String password;
  final String name;
  final CareerProfession profession;
  final int characterId; // 0..5
  final int coins;
  final int gems;
  final int energy;
  final List<int> unlockedCharacterIds;
  final List<String> claimedAchievementIds;
  final List<String> completedChallengeIds;

  const UserProfile({
    this.email = '',
    this.password = '',
    required this.name,
    required this.profession,
    this.characterId = starterCharacterId,
    this.coins = starterCoins,
    this.gems = starterGems,
    this.energy = maxEnergy,
    this.unlockedCharacterIds = const [starterCharacterId],
    this.claimedAchievementIds = const [],
    this.completedChallengeIds = const [],
  });

  bool isCharacterUnlocked(int id) => unlockedCharacterIds.contains(id);
  bool isAchievementClaimed(String id) => claimedAchievementIds.contains(id);
  bool isChallengeCompleted(String id) => completedChallengeIds.contains(id);

  UserProfile copyWith({
    String? email,
    String? password,
    String? name,
    CareerProfession? profession,
    int? characterId,
    int? coins,
    int? gems,
    int? energy,
    List<int>? unlockedCharacterIds,
    List<String>? claimedAchievementIds,
    List<String>? completedChallengeIds,
  }) {
    return UserProfile(
      email: email ?? this.email,
      password: password ?? this.password,
      name: name ?? this.name,
      profession: profession ?? this.profession,
      characterId: characterId ?? this.characterId,
      coins: coins ?? this.coins,
      gems: gems ?? this.gems,
      energy: energy ?? this.energy,
      unlockedCharacterIds: unlockedCharacterIds ?? this.unlockedCharacterIds,
      claimedAchievementIds:
          claimedAchievementIds ?? this.claimedAchievementIds,
      completedChallengeIds:
          completedChallengeIds ?? this.completedChallengeIds,
    );
  }

  Map<String, dynamic> toJson() => {
    'email': email,
    'password': password,
    'name': name,
    'professionId': profession.id,
    'characterId': characterId,
    'coins': coins,
    'gems': gems,
    'energy': energy,
    'unlockedCharacterIds': unlockedCharacterIds,
    'claimedAchievementIds': claimedAchievementIds,
    'completedChallengeIds': completedChallengeIds,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final rawUnlocked = json['unlockedCharacterIds'];
    final unlocked = rawUnlocked is List
        ? rawUnlocked.whereType<int>().toSet().toList()
        : <int>[starterCharacterId];
    if (!unlocked.contains(starterCharacterId)) {
      unlocked.add(starterCharacterId);
    }

    final savedChar = json['characterId'] as int? ?? starterCharacterId;
    if (!unlocked.contains(savedChar)) {
      unlocked.add(savedChar);
    }

    final rawClaimed = json['claimedAchievementIds'];
    final claimed = rawClaimed is List
        ? rawClaimed.whereType<String>().toSet().toList()
        : <String>[];

    final rawChallenges = json['completedChallengeIds'];
    final completedChallenges = rawChallenges is List
        ? rawChallenges.whereType<String>().toSet().toList()
        : <String>[];

    return UserProfile(
      email: json['email'] as String? ?? '',
      password: json['password'] as String? ?? '',
      name: json['name'] as String? ?? 'Mahasiswa Pejuang',
      profession: CareerProfession.fromId(json['professionId'] as String?),
      characterId: savedChar,
      coins: json['coins'] as int? ?? starterCoins,
      gems: json['gems'] as int? ?? starterGems,
      energy: (json['energy'] as int? ?? maxEnergy).clamp(0, maxEnergy),
      unlockedCharacterIds: unlocked,
      claimedAchievementIds: claimed,
      completedChallengeIds: completedChallenges,
    );
  }
}
