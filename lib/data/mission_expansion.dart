import '../models/mission.dart';
import '../models/user_profile.dart';
import 'arena_themes.dart';

/// Builds the exact 1-Arena, 5-Level progression requested:
/// - Level 1: 5 misi
/// - Level 2: 7 misi (+2)
/// - Level 3: 9 misi (+2)
/// - Level 4: 11 misi (+2)
/// - Level 5: 13 misi (+2)
/// Total: 45 misi, setiap misi memiliki tepat 10 soal.
class MissionExpansion {
  static const List<int> missionsPerLevel = [5, 7, 9, 11, 13];
  static const int totalMissions = 45;
  static const int questionsPerMission = 10;

  static List<Mission> buildFullArena({
    required CareerProfession profession,
    required List<Mission> seedMissions,
  }) {
    if (seedMissions.isEmpty) return const [];

    // Pool of all unique questions per arena & overall for building 10 rich questions per mission
    final allSeedQuestions = <QuizQuestion>[
      for (final m in seedMissions) ...m.quizQuestions,
    ];
    final allSeedMaterials = <String>[
      for (final m in seedMissions) ...m.learningMaterial,
    ];

    final result = <Mission>[];
    int globalOrder = 1;

    // Group seed missions by arenaIndex (0..4)
    final seedsByArena = <int, List<Mission>>{};
    for (final m in seedMissions) {
      seedsByArena.putIfAbsent(m.arenaIndex.clamp(0, 4), () => []).add(m);
    }

    for (var levelIdx = 0; levelIdx < missionsPerLevel.length; levelIdx++) {
      final countInLevel = missionsPerLevel[levelIdx];
      final arenaTheme = ArenaThemes.forProfession(profession, levelIdx);
      final arenaSeeds = seedsByArena[levelIdx] ?? seedMissions;
      final arenaQuestions = <QuizQuestion>[
        for (final m in arenaSeeds) ...m.quizQuestions,
      ];

      // Titles variation suffix when expanding beyond seed count in that level
      final stageLabels = _stageSubtitlesForLevel(levelIdx);

      for (var partIdx = 0; partIdx < countInLevel; partIdx++) {
        final seed = arenaSeeds[partIdx % arenaSeeds.length];
        final isOriginal = partIdx < arenaSeeds.length;
        final partNumber = partIdx + 1;

        final title = isOriginal
            ? seed.title
            : '${_shortenTitle(seed.title)} — ${stageLabels[partIdx % stageLabels.length]}';

        final materials = _buildMaterialsForMission(
          seed: seed,
          allMaterials: allSeedMaterials,
          partIdx: partIdx,
        );

        final questions = _buildTenQuestions(
          seed: seed,
          arenaQuestions: arenaQuestions,
          allQuestions: allSeedQuestions,
          materials: materials,
          missionOrder: globalOrder,
          levelTitle: arenaTheme.name,
          missionTitle: title,
          profession: profession,
        );

        final xp = 50 + (levelIdx * 20) + (partIdx * 5);

        result.add(
          Mission(
            id: '${profession.id}_l${levelIdx + 1}_m$partNumber',
            order: globalOrder,
            groupOrder: levelIdx + 1,
            partOrder: partNumber,
            arenaIndex: levelIdx,
            arenaName: arenaTheme.name,
            stars: 0,
            title: title,
            estimatedDuration: '10 Soal',
            xpReward: xp,
            description: isOriginal
                ? seed.description
                : 'Misi lanjutan Level ${levelIdx + 1} (${arenaTheme.name}): perdalam konsep "${_shortenTitle(seed.title)}" lewat 10 soal petualangan interaktif.',
            learningMaterial: materials,
            quizQuestions: questions,
            requirements: seed.requirements,
            checkedRequirements: List<bool>.filled(
              seed.requirements.length,
              false,
            ),
            status: globalOrder == 1
                ? MissionStatus.active
                : MissionStatus.locked,
          ),
        );

        globalOrder++;
      }
    }

    return result;
  }

  static List<String> _stageSubtitlesForLevel(int levelIdx) {
    switch (levelIdx) {
      case 0:
        return ['Dasar', 'Latihan', 'Eksplorasi', 'Mantap', 'Bos Mini'];
      case 1:
        return [
          'Rute Hutan',
          'Strategi',
          'Jejak Baru',
          'Analisis',
          'Combo',
          'Ujian',
          'Penjaga',
        ];
      case 2:
        return [
          'Ngarai I',
          'Oasis',
          'Tantangan',
          'Penerapan',
          'Kasus',
          'Optimasi',
          'Rintangan',
          'Duel',
          'Penjaga',
        ];
      case 3:
        return [
          'Kristal',
          'Validasi',
          'Presisi',
          'Gletser',
          'Uji Cepat',
          'Akurasi',
          'Studi',
          'Siasat',
          'Puncak',
          'Master',
          'Bos Es',
        ];
      default:
        return [
          'Gerbang',
          'Menara',
          'Kastil',
          'Strategi',
          'Eksekusi',
          'Review',
          'Kualitas',
          'Skenario',
          'Evaluasi',
          'Elit',
          'Juara',
          'Final',
          'Bos Akhir',
        ];
    }
  }

  static String _shortenTitle(String raw) {
    final words = raw.split(' ');
    if (words.length <= 3) return raw;
    return words.take(3).join(' ');
  }

  static List<String> _buildMaterialsForMission({
    required Mission seed,
    required List<String> allMaterials,
    required int partIdx,
  }) {
    if (seed.learningMaterial.length >= 3) {
      return seed.learningMaterial;
    }
    final list = List<String>.from(seed.learningMaterial);
    var cursor = partIdx;
    while (list.length < 3 && allMaterials.isNotEmpty) {
      final candidate = allMaterials[cursor % allMaterials.length];
      if (!list.contains(candidate)) {
        list.add(candidate);
      }
      cursor++;
      if (cursor > partIdx + allMaterials.length) break;
    }
    return list;
  }

  static List<QuizQuestion> _buildTenQuestions({
    required Mission seed,
    required List<QuizQuestion> arenaQuestions,
    required List<QuizQuestion> allQuestions,
    required List<String> materials,
    required int missionOrder,
    required String levelTitle,
    required String missionTitle,
    required CareerProfession profession,
  }) {
    final picked = <QuizQuestion>[];
    final usedTexts = <String>{};

    void addIfUnique(QuizQuestion q) {
      if (picked.length >= questionsPerMission) return;
      if (usedTexts.add(q.question)) {
        picked.add(q);
      }
    }

    // 1. Start with the mission's own questions
    for (final q in seed.quizQuestions) {
      addIfUnique(q);
    }

    // 2. Pull fresh material-based comprehension questions from this mission's materials
    for (var i = 0; i < materials.length && picked.length < questionsPerMission; i++) {
      final parts = materials[i].split('|');
      final concept = parts.first.trim();
      final body = parts.length > 1 ? parts.sublist(1).join(' ').trim() : concept;

      final otherConcepts = materials
          .where((m) => m != materials[i])
          .map((m) => m.split('|').first.trim())
          .toList();

      final distractor1 = otherConcepts.isNotEmpty
          ? 'Mengabaikan prinsip $concept dan hanya fokus pada ${otherConcepts.first} tanpa evaluasi'
          : 'Mengerjakan tanpa pedoman atau tanpa mengecek dampak ke pengguna';
      final distractor2 =
          'Menunda penerapan $concept sampai masalah besar terjadi di akhir proyek';
      final correctOpt =
          body.length > 110 ? '${body.substring(0, 107)}...' : body;

      final options = [distractor1, correctOpt, distractor2];
      // Rotate options deterministically based on missionOrder + i
      final shift = (missionOrder + i) % 3;
      final rotated = List<String>.generate(
        3,
        (idx) => options[(idx - shift + 3) % 3],
      );
      final newCorrectIdx = (1 + shift) % 3;

      addIfUnique(
        QuizQuestion(
          question:
              'Dalam misi "$missionTitle", penjelasan paling tepat mengenai konsep "$concept" adalah...',
          options: rotated,
          correctIndex: newCorrectIdx,
          explanation: '$concept: $body',
        ),
      );
    }

    // 3. Pull related unique questions from the same arena theme
    if (arenaQuestions.isNotEmpty) {
      final start = (missionOrder * 3) % arenaQuestions.length;
      for (var i = 0;
          i < arenaQuestions.length && picked.length < questionsPerMission;
          i++) {
        addIfUnique(arenaQuestions[(start + i) % arenaQuestions.length]);
      }
    }

    // 4. Fill remaining slots from the wider profession question pool
    if (allQuestions.isNotEmpty) {
      final start = (missionOrder * 5) % allQuestions.length;
      for (var i = 0;
          i < allQuestions.length && picked.length < questionsPerMission;
          i++) {
        addIfUnique(allQuestions[(start + i) % allQuestions.length]);
      }
    }

    // 5. Absolute fallback (never leave < 10)
    var extra = 1;
    while (picked.length < questionsPerMission) {
      picked.add(
        QuizQuestion(
          question:
              'Langkah terbaik saat menyelesaikan tantangan #$extra di $levelTitle sebagai ${profession.title} adalah...',
          options: const [
            'Mengerjakan asal cepat tanpa memeriksa hasil',
            'Memahami masalah, menerapkan materi yang dipelajari, lalu mengevaluasi hasilnya',
            'Melewati tahap analisis dan menebak solusi secara acak',
          ],
          correctIndex: 1,
          explanation:
              'Pendekatan terstruktur membuat hasil kerja lebih akurat, rapi, dan mudah dipertanggungjawabkan.',
        ),
      );
      extra++;
    }

    return picked.take(questionsPerMission).toList();
  }
}
