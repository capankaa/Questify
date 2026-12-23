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
  uiux(
    id: 'uiux',
    title: 'UI/UX',
    tagline: 'Rancang pengalaman & antarmuka produk digital',
    badgeLabel: 'UI/UX',
  ),
  programmer(
    id: 'programmer',
    title: 'Web Develop',
    tagline: 'Bangun website, frontend, dan backend modern',
    badgeLabel: 'WEB',
  ),
  dataAnalyst(
    id: 'data_analyst',
    title: 'Data Analyze',
    tagline: 'Olah data mentah menjadi insight & keputusan bisnis',
    badgeLabel: 'DATA',
  ),
  uiux(
    id: 'uiux',
    title: 'UI/UX Designer',
    tagline: 'Rancang pengalaman & antarmuka produk digital',
    badgeLabel: 'UI/UX',
  cybersecurity(
    id: 'cybersecurity',
    title: 'Mobile App',
    tagline: 'Kembangkan aplikasi Android & iOS yang responsif',
    badgeLabel: 'MOBILE',
  ),
  qaEngineer(
    id: 'qa_engineer',
    title: 'QA Engineer',
    tagline: 'Uji kualitas, buru bug & bangun automated testing',
    badgeLabel: 'QA',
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

  static List<CareerProfession> get availableProfessions => const [
    uiux,
    programmer,
    dataAnalyst,
    cybersecurity,
  ];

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

enum ExperienceLevel {
  beginner(
    id: 'pemula',
    title: 'Baru mulai dari nol',
    label: 'Pemula',
    bars: 1,
  ),
  basics(
    id: 'dasar',
    title: 'Tahu dasar-dasarnya',
    label: 'Pemula+',
    bars: 2,
  ),
  intermediate(
    id: 'menengah',
    title: 'Bisa bikin project sederhana',
    label: 'Menengah',
    bars: 3,
  ),
  proficient(
    id: 'lanjut',
    title: 'Sudah terbiasa & paham alur kerja',
    label: 'Lanjut',
    bars: 4,
  ),
  advanced(
    id: 'mahir',
    title: 'Siap hadapi studi kasus kompleks',
    label: 'Mahir',
    bars: 5,
  );

  final String id;
  final String title;
  final String label;
  final int bars;

  const ExperienceLevel({
    required this.id,
    required this.title,
    required this.label,
    required this.bars,
  });

  static ExperienceLevel fromId(String? id) {
    return ExperienceLevel.values.firstWhere(
      (l) => l.id == id,
      orElse: () => ExperienceLevel.beginner,
    );
  }
}

enum DailyGoal {
  casual(minutes: 5, title: '5 menit / hari', tag: 'Santai'),
  regular(minutes: 10, title: '10 menit / hari', tag: 'Rutin'),
  serious(minutes: 15, title: '15 menit / hari', tag: 'Serius'),
  intense(minutes: 20, title: '20 menit / hari', tag: 'Fokus');

  final int minutes;
  final String title;
  final String tag;

  const DailyGoal({
    required this.minutes,
    required this.title,
    required this.tag,
  });

  static DailyGoal fromMinutes(int? minutes) {
    return DailyGoal.values.firstWhere(
      (g) => g.minutes == minutes,
      orElse: () => DailyGoal.regular,
    );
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
  final ExperienceLevel experienceLevel;
  final DailyGoal dailyGoal;
  final int characterId; // 0..5
  final int coins;
  final int gems;
  final int energy;
  final int leaderboardPoints;
  final List<int> unlockedCharacterIds;
  final List<String> claimedAchievementIds;
  final List<String> completedChallengeIds;

  const UserProfile({
    this.email = '',
    this.password = '',
    required this.name,
    required this.profession,
    this.experienceLevel = ExperienceLevel.beginner,
    this.dailyGoal = DailyGoal.regular,
    this.characterId = starterCharacterId,
    this.coins = starterCoins,
    this.gems = starterGems,
    this.energy = maxEnergy,
    this.leaderboardPoints = 0,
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
    ExperienceLevel? experienceLevel,
    DailyGoal? dailyGoal,
    int? characterId,
    int? coins,
    int? gems,
    int? energy,
    int? leaderboardPoints,
    List<int>? unlockedCharacterIds,
    List<String>? claimedAchievementIds,
    List<String>? completedChallengeIds,
  }) {
    return UserProfile(
      email: email ?? this.email,
      password: password ?? this.password,
      name: name ?? this.name,
      profession: profession ?? this.profession,
      experienceLevel: experienceLevel ?? this.experienceLevel,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      characterId: characterId ?? this.characterId,
      coins: coins ?? this.coins,
      gems: gems ?? this.gems,
      energy: energy ?? this.energy,
      leaderboardPoints: leaderboardPoints ?? this.leaderboardPoints,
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
    'experienceLevelId': experienceLevel.id,
    'dailyGoalMinutes': dailyGoal.minutes,
    'characterId': characterId,
    'coins': coins,
    'gems': gems,
    'energy': energy,
    'leaderboardPoints': leaderboardPoints,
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
      experienceLevel: ExperienceLevel.fromId(
        json['experienceLevelId'] as String?,
      ),
      dailyGoal: DailyGoal.fromMinutes(json['dailyGoalMinutes'] as int?),
      characterId: savedChar,
      coins: json['coins'] as int? ?? starterCoins,
      gems: json['gems'] as int? ?? starterGems,
      energy: (json['energy'] as int? ?? maxEnergy).clamp(0, maxEnergy),
      leaderboardPoints: json['leaderboardPoints'] as int? ?? 0,
      unlockedCharacterIds: unlocked,
      claimedAchievementIds: claimed,
      completedChallengeIds: completedChallenges,
    );
  }
}
