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
    title: 'Data Analyze',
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

  static const List<CareerProfession> availableProfessions = values;

  static CareerProfession fromId(String? id) {
    switch (id) {
      case 'web_dev':
      case 'programmer':
        return CareerProfession.webDev;
      case 'mobile_dev':
      case 'cybersecurity':
        return CareerProfession.mobileDev;
      case 'game_dev':
      case 'qa_engineer':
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
  newbie(
    id: 'newbie',
    title: 'Pemula Banget',
    subtitle: 'Baru pertama kali kenalan dengan bidang ini',
  ),
  beginner(
    id: 'beginner',
    title: 'Tahu Dasar-dasarnya',
    subtitle: 'Sudah paham beberapa istilah & konsep umum',
  ),
  intermediate(
    id: 'intermediate',
    title: 'Menengah',
    subtitle: 'Pernah mengerjakan tugas atau proyek kecil',
  ),
  jobReady(
    id: 'job_ready',
    title: 'Siap Kerja',
    subtitle: 'Fokus mempertajam portofolio & wawancara',
  );

  final String id;
  final String title;
  final String subtitle;

  const ExperienceLevel({
    required this.id,
    required this.title,
    required this.subtitle,
  });

  static ExperienceLevel fromId(String? id) {
    return ExperienceLevel.values.firstWhere(
      (l) => l.id == id,
      orElse: () => ExperienceLevel.beginner,
    );
  }
}

enum DailyStudyGoal {
  casual(
    id: 'casual',
    durationLabel: '5 menit / hari',
    paceLabel: 'Santai',
    minutesPerDay: 5,
  ),
  regular(
    id: 'regular',
    durationLabel: '10 menit / hari',
    paceLabel: 'Rutin',
    minutesPerDay: 10,
  ),
  serious(
    id: 'serious',
    durationLabel: '15 menit / hari',
    paceLabel: 'Serius',
    minutesPerDay: 15,
  ),
  intense(
    id: 'intense',
    durationLabel: '20 menit / hari',
    paceLabel: 'Intens',
    minutesPerDay: 20,
  );

  final String id;
  final String durationLabel;
  final String paceLabel;
  final int minutesPerDay;

  const DailyStudyGoal({
    required this.id,
    required this.durationLabel,
    required this.paceLabel,
    required this.minutesPerDay,
  });

  static DailyStudyGoal fromId(String? id) {
    return DailyStudyGoal.values.firstWhere(
      (g) => g.id == id,
      orElse: () => DailyStudyGoal.regular,
    );
  }
}

class UserProfile {
  static const int starterCharacterId = 3; // Elf — karakter awal gratis
  static const int starterCoins = 50;
  static const int maxEnergy = 5;

  final String email;
  final String password;
  final String name;
  final CareerProfession profession;
  final ExperienceLevel experienceLevel;
  final DailyStudyGoal dailyGoal;
  final int characterId; // 0..8
  final int coins;
  final int gems;
  final int energy;
  final int leaderboardPoints;
  final List<int> unlockedCharacterIds;
  final List<String> completedChallengeIds;
  final List<String> failedChallengeIds;
  final List<String> claimedAchievementIds;

  const UserProfile({
    this.email = '',
    this.password = '',
    required this.name,
    required this.profession,
    this.experienceLevel = ExperienceLevel.beginner,
    this.dailyGoal = DailyStudyGoal.regular,
    this.characterId = starterCharacterId,
    this.coins = starterCoins,
    this.gems = 0,
    this.energy = maxEnergy,
    this.leaderboardPoints = 0,
    this.unlockedCharacterIds = const [starterCharacterId],
    this.completedChallengeIds = const [],
    this.failedChallengeIds = const [],
    this.claimedAchievementIds = const [],
  });

  bool isCharacterUnlocked(int id) => unlockedCharacterIds.contains(id);

  bool isChallengeCompleted(String id) => completedChallengeIds.contains(id);

  bool isChallengeFailed(String id) => failedChallengeIds.contains(id);

  bool isAchievementClaimed(String id) => claimedAchievementIds.contains(id);

  UserProfile copyWith({
    String? email,
    String? password,
    String? name,
    CareerProfession? profession,
    ExperienceLevel? experienceLevel,
    DailyStudyGoal? dailyGoal,
    int? characterId,
    int? coins,
    int? gems,
    int? energy,
    int? leaderboardPoints,
    List<int>? unlockedCharacterIds,
    List<String>? completedChallengeIds,
    List<String>? failedChallengeIds,
    List<String>? claimedAchievementIds,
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
      completedChallengeIds:
          completedChallengeIds ?? this.completedChallengeIds,
      failedChallengeIds: failedChallengeIds ?? this.failedChallengeIds,
      claimedAchievementIds:
          claimedAchievementIds ?? this.claimedAchievementIds,
    );
  }

  Map<String, dynamic> toJson() => {
    'email': email,
    'password': password,
    'name': name,
    'professionId': profession.id,
    'experienceLevelId': experienceLevel.id,
    'dailyGoalId': dailyGoal.id,
    'characterId': characterId,
    'coins': coins,
    'gems': gems,
    'energy': energy,
    'leaderboardPoints': leaderboardPoints,
    'unlockedCharacterIds': unlockedCharacterIds,
    'completedChallengeIds': completedChallengeIds,
    'failedChallengeIds': failedChallengeIds,
    'claimedAchievementIds': claimedAchievementIds,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final rawUnlocked = json['unlockedCharacterIds'];
    final unlocked = rawUnlocked is List
        ? rawUnlocked
              .whereType<int>()
              .where((id) => id >= 0 && id <= 8)
              .toSet()
              .toList()
        : <int>[starterCharacterId];
    if (!unlocked.contains(starterCharacterId)) {
      unlocked.add(starterCharacterId);
    }

    final rawSavedChar = json['characterId'] as int? ?? starterCharacterId;
    final savedChar = (rawSavedChar >= 0 && rawSavedChar <= 8)
        ? rawSavedChar
        : starterCharacterId;
    if (!unlocked.contains(savedChar)) {
      unlocked.add(savedChar);
    }

    final rawChallenges = json['completedChallengeIds'];
    final completedChallenges = rawChallenges is List
        ? rawChallenges.whereType<String>().toSet().toList()
        : <String>[];

    final rawFailedChallenges = json['failedChallengeIds'];
    final failedChallenges = rawFailedChallenges is List
        ? rawFailedChallenges.whereType<String>().toSet().toList()
        : <String>[];

    final rawAchievements = json['claimedAchievementIds'];
    final claimedAchievements = rawAchievements is List
        ? rawAchievements.whereType<String>().toSet().toList()
        : <String>[];

    return UserProfile(
      email: json['email'] as String? ?? '',
      password: json['password'] as String? ?? '',
      name: json['name'] as String? ?? 'Mahasiswa Pejuang',
      profession: CareerProfession.fromId(json['professionId'] as String?),
      experienceLevel: ExperienceLevel.fromId(
        json['experienceLevelId'] as String?,
      ),
      dailyGoal: DailyStudyGoal.fromId(json['dailyGoalId'] as String?),
      characterId: savedChar,
      coins: json['coins'] as int? ?? starterCoins,
      gems: json['gems'] as int? ?? 0,
      energy: json['energy'] as int? ?? maxEnergy,
      leaderboardPoints: json['leaderboardPoints'] as int? ?? 0,
      unlockedCharacterIds: unlocked,
      completedChallengeIds: completedChallenges,
      failedChallengeIds: failedChallenges,
      claimedAchievementIds: claimedAchievements,
    );
  }
}
