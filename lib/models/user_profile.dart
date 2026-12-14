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
  digitalMarketer(
    id: 'digital_marketer',
    title: 'Digital Marketer',
    tagline: 'Rancang kampanye, copywriting, dan optimasi funnel',
    badgeLabel: 'MKT',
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
  final String email;
  final String password;
  final String name;
  final CareerProfession profession;
  final int characterId; // 0..3

  const UserProfile({
    this.email = '',
    this.password = '',
    required this.name,
    required this.profession,
    required this.characterId,
  });

  UserProfile copyWith({
    String? email,
    String? password,
    String? name,
    CareerProfession? profession,
    int? characterId,
  }) {
    return UserProfile(
      email: email ?? this.email,
      password: password ?? this.password,
      name: name ?? this.name,
      profession: profession ?? this.profession,
      characterId: characterId ?? this.characterId,
    );
  }

  Map<String, dynamic> toJson() => {
    'email': email,
    'password': password,
    'name': name,
    'professionId': profession.id,
    'characterId': characterId,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      email: json['email'] as String? ?? '',
      password: json['password'] as String? ?? '',
      name: json['name'] as String? ?? 'Mahasiswa Pejuang',
      profession: CareerProfession.fromId(json['professionId'] as String?),
      characterId: json['characterId'] as int? ?? 0,
    );
  }
}
