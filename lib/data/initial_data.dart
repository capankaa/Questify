import '../models/mission.dart';
import '../models/postmortem_item.dart';
import '../models/user_profile.dart';
import 'mission_expansion.dart';
import 'professions/cybersecurity_missions.dart';
import 'professions/data_analyst_missions.dart';
import 'professions/programmer_missions.dart';
import 'professions/qa_engineer_missions.dart';
import 'professions/uiux_missions.dart';

class LevelInfo {
  final int level;
  final String title;
  final String subtitle;

  const LevelInfo({
    required this.level,
    required this.title,
    required this.subtitle,
  });
}

class CharacterOption {
  final int id;
  final String name;
  final String trait;
  final int price;
  final bool isStarter;

  const CharacterOption({
    required this.id,
    required this.name,
    required this.trait,
    this.price = 0,
    this.isStarter = false,
  });
}

class InitialData {
  static const String defaultUserName = 'Mahasiswa Pejuang';
  static const String careerPath = 'UI/UX Designer';

  static const List<CharacterOption> characterOptions = [
    CharacterOption(
      id: 3,
      name: 'Elf',
      trait: 'Petualang Awal',
      price: 0,
      isStarter: true,
    ),
    CharacterOption(id: 0, name: 'Knight', trait: 'Ksatria Kode', price: 120),
    CharacterOption(
      id: 4,
      name: 'Paladin',
      trait: 'Ksatria Tangguh',
      price: 180,
    ),
    CharacterOption(
      id: 5,
      name: 'Captain',
      trait: 'Kapten Peluang',
      price: 240,
    ),
    CharacterOption(id: 1, name: 'Wizard', trait: 'Penyihir Ide', price: 300),
    CharacterOption(id: 2, name: 'Ninja', trait: 'Ninja Strategi', price: 360),
  ];

  static const List<String> postmortemStages = [
    'Semua',
    'CV & Portofolio',
    'Tes Teknis',
    'Wawancara HR',
    'Wawancara User',
  ];

  static LevelInfo getLevelInfo(int completedStages) {
    // 5 Level in 1 Arena: Lv1 (5 misi), Lv2 (7 misi), Lv3 (9 misi), Lv4 (11 misi), Lv5 (13 misi)
    if (completedStages < 5) {
      return const LevelInfo(
        level: 1,
        title: 'Lembah Pemula',
        subtitle: '5 misi • Pondasi petualangan',
      );
    } else if (completedStages < 12) {
      return const LevelInfo(
        level: 2,
        title: 'Hutan Strategi',
        subtitle: '7 misi • Alur & strategi',
      );
    } else if (completedStages < 21) {
      return const LevelInfo(
        level: 3,
        title: 'Ngarai Tantangan',
        subtitle: '9 misi • Eksekusi & kasus nyata',
      );
    } else if (completedStages < 32) {
      return const LevelInfo(
        level: 4,
        title: 'Puncak Salju',
        subtitle: '11 misi • Pengujian & validasi',
      );
    } else {
      return const LevelInfo(
        level: 5,
        title: 'Benteng Puncak',
        subtitle: '13 misi • Juara petualangan',
      );
    }
  }

  static List<Mission> getMissionsForProfession(CareerProfession profession) {
    final seed = switch (profession) {
      CareerProfession.webDev => buildProgrammerMissions(),
      CareerProfession.mobileDev => buildQaEngineerMissions(),
      CareerProfession.gameDev => buildCybersecurityMissions(),
      CareerProfession.dataAnalyst => buildDataAnalystMissions(),
      CareerProfession.uiux => buildUiUxMissions(),
      _ => buildProgrammerMissions(),
    };
    return MissionExpansion.buildFullArena(
      profession: profession,
      seedMissions: seed,
    );
  }

  static List<Mission> getInitialMissions() =>
      getMissionsForProfession(CareerProfession.uiux);

  static List<PostmortemItem> getInitialPostmortems() {
    return [
      PostmortemItem(
        id: 'pm_1',
        authorName: 'Raka Pratama',
        isAnonymous: false,
        roleApplied: 'UI/UX Designer Intern',
        stage: 'CV & Portofolio',
        failureReason:
            'Portofolio di Google Drive lupa diatur akses publiknya (masih Restricted), dan di CV hanya mencantumkan daftar tools tanpa menjelaskan kontribusi di proyek.',
        solution:
            'Ubah seluruh tautan portofolio menjadi "Anyone with the link can view", lalu perbaiki poin pengalaman di CV dengan format: Aksi + Tools + Dampak terukur.',
        upvotes: 24,
        createdAt: DateTime(2026, 11, 20),
      ),
      PostmortemItem(
        id: 'pm_2',
        authorName: 'Mahasiswa Anonim',
        isAnonymous: true,
        roleApplied: 'Product Designer Junior',
        stage: 'Tes Teknis',
        failureReason:
            'Terlalu fokus mempercantik tampilan visual (UI) saat take-home test 48 jam, sehingga lupa menjelaskan alasan di balik alur pengguna dan edge case seperti empty state.',
        solution:
            'Alokasikan 30% waktu di awal untuk merancang user flow dan problem statement, lengkapi state kosong/error, lalu sisipkan catatan singkat rasionalisasi desain.',
        upvotes: 31,
        createdAt: DateTime(2026, 11, 28),
      ),
      PostmortemItem(
        id: 'pm_3',
        authorName: 'Nadia Putri',
        isAnonymous: false,
        roleApplied: 'UX Researcher Intern',
        stage: 'Wawancara HR',
        failureReason:
            'Menjawab pertanyaan "Ceritakan kegagalanmu" dengan jawaban klise ("terlalu perfeksionis") dan terlihat gugup saat ditanya kesiapan kerja tim lintas divisi.',
        solution:
            'Latih metode STAR (Situation, Task, Action, Result) untuk 5 pertanyaan umum HR, dan ceritakan kegagalan nyata di proyek kampus beserta pelajaran yang diambil.',
        upvotes: 18,
        createdAt: DateTime(2026, 12, 3),
      ),
      PostmortemItem(
        id: 'pm_4',
        authorName: 'Mahasiswa Anonim',
        isAnonymous: true,
        roleApplied: 'UI/UX Designer Magang',
        stage: 'Wawancara User',
        failureReason:
            'Tidak bisa menjawab saat Lead Designer bertanya kenapa memilih komponen bottom sheet dibanding dialog modal, karena hanya meniru referensi Dribbble.',
        solution:
            'Sebelum presentasi studi kasus, siapkan alasan fungsional untuk setiap keputusan komponen (ergonomi jempol, konteks tugas, dan konsistensi sistem).',
        upvotes: 42,
        createdAt: DateTime(2026, 12, 8),
      ),
    ];
  }
}
