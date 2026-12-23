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
  static const List<String> _firstNames = [
    'Raka', 'Nadia', 'Dimas', 'Salsa', 'Fajar', 'Aulia', 'Kezia', 'Bagas',
    'Vina', 'Gilang', 'Citra', 'Hendra', 'Tari', 'Reza', 'Putri', 'Alif',
    'Maya', 'Bayu', 'Dewi', 'Ilham', 'Nisa', 'Rizky', 'Sinta', 'Yoga',
    'Laras', 'Andi', 'Mira', 'Dika', 'zahra', 'Arif', 'Tiara', 'Fikri',
    'Intan', 'Bima', 'Naufal', 'Ayu', 'Galih', 'Rina', 'Farhan', 'Dina',
  ];

  static const List<String> _lastNames = [
    'Pratama', 'Putri', 'Wijaya', 'Nugroho', 'Rahman', 'Tan', 'Saputra',
    'Maharani', 'Ramadhan', 'Lestari', 'Kusuma', 'Santoso', 'Hidayat',
    'Permata', 'Setiawan', 'Utami', 'Kurniawan', 'Anggraini', 'Purnama',
    'Maulana', 'Wulandari', 'Hakim', 'Sari', 'Firmansyah', 'Oktavia',
  ];

  static List<LeaderboardEntry> createInitialBots({int count = 100}) {
    final professions = CareerProfession.values;
    return List<LeaderboardEntry>.generate(count, (i) {
      final first = _firstNames[i % _firstNames.length];
      final last = _lastNames[(i * 7 + i ~/ _firstNames.length) % _lastNames.length];
      final formattedFirst =
          '${first[0].toUpperCase()}${first.substring(1)}';
      // Spread points smoothly from ~980 down to ~15
      final points = (980 - (i * 9.6)).round().clamp(10, 1000);

      return LeaderboardEntry(
        id: 'bot_${i + 1}',
        name: '$formattedFirst $last',
        characterId: i % 6,
        profession: professions[i % professions.length],
        points: points,
      );
    });
  }
}
