enum CareerProfession {
  uiux(
    id: 'uiux',
    title: 'UI/UX Designer',
    tagline: 'Rancang pengalaman & antarmuka produk digital',
    badgeLabel: 'UI/UX',
  ),
  programmer(
    id: 'programmer',
    title: 'Programmer',
    tagline: 'Bangun aplikasi, API, dan arsitektur kode bersih',
    badgeLabel: 'DEV',
  ),
  dataAnalyst(
    id: 'data_analyst',
    title: 'Data Analyst',
    tagline: 'Olah data mentah menjadi insight & keputusan bisnis',
    badgeLabel: 'DATA',
  ),
  cybersecurity(
    id: 'cybersecurity',
    title: 'Cybersecurity',
    tagline: 'Lindungi sistem, jaringan & data dari ancaman siber',
    badgeLabel: 'SEC',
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

  static CareerProfession fromId(String? id) {
    return CareerProfession.values.firstWhere(
      (p) => p.id == id,
      orElse: () => CareerProfession.uiux,
    );
  }
}

class UserProfile {
  static const int starterCharacterId = 3; // Elf — karakter awal gratis
  static const int starterCoins = 50;

  final String email;
  final String password;
  final String name;
  final CareerProfession profession;
  final int characterId; // 0..5
  final int coins;
  final int leaderboardPoints;
  final List<int> unlockedCharacterIds;

  const UserProfile({
    this.email = '',
    this.password = '',
    required this.name,
    required this.profession,
    this.characterId = starterCharacterId,
    this.coins = starterCoins,
    this.leaderboardPoints = 0,
    this.unlockedCharacterIds = const [starterCharacterId],
  });

  bool isCharacterUnlocked(int id) => unlockedCharacterIds.contains(id);

  UserProfile copyWith({
    String? email,
    String? password,
    String? name,
    CareerProfession? profession,
    int? characterId,
    int? coins,
    int? leaderboardPoints,
    List<int>? unlockedCharacterIds,
  }) {
    return UserProfile(
      email: email ?? this.email,
      password: password ?? this.password,
      name: name ?? this.name,
      profession: profession ?? this.profession,
      characterId: characterId ?? this.characterId,
      coins: coins ?? this.coins,
      leaderboardPoints: leaderboardPoints ?? this.leaderboardPoints,
      unlockedCharacterIds: unlockedCharacterIds ?? this.unlockedCharacterIds,
    );
  }

  Map<String, dynamic> toJson() => {
    'email': email,
    'password': password,
    'name': name,
    'professionId': profession.id,
    'characterId': characterId,
    'coins': coins,
    'leaderboardPoints': leaderboardPoints,
    'unlockedCharacterIds': unlockedCharacterIds,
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

    return UserProfile(
      email: json['email'] as String? ?? '',
      password: json['password'] as String? ?? '',
      name: json['name'] as String? ?? 'Mahasiswa Pejuang',
      profession: CareerProfession.fromId(json['professionId'] as String?),
      characterId: savedChar,
      coins: json['coins'] as int? ?? starterCoins,
      leaderboardPoints: json['leaderboardPoints'] as int? ?? 0,
      unlockedCharacterIds: unlocked,
    );
  }
}
