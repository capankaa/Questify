import '../models/mission.dart';
import 'mission_expansion.dart';
import '../models/postmortem_item.dart';
import '../models/user_profile.dart';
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
    CharacterOption(id: 4, name: 'Cleric', trait: 'Penjaga Tim', price: 160),
    CharacterOption(id: 7, name: 'Rogue', trait: 'Pengintai Bug', price: 200),
    CharacterOption(
      id: 5,
      name: 'Captain',
      trait: 'Kapten Peluang',
      price: 240,
    ),
    CharacterOption(id: 6, name: 'Witch', trait: 'Penyihir Kreatif', price: 280),
    CharacterOption(id: 1, name: 'Wizard', trait: 'Penyihir Ide', price: 320),
    CharacterOption(id: 2, name: 'Ninja', trait: 'Ninja Strategi', price: 360),
    CharacterOption(
      id: 8,
      name: 'Valkyrie',
      trait: 'Penakluk Karier',
      price: 420,
    ),
  ];

  static const List<String> postmortemStages = [
    'Semua',
    'CV & Portofolio',
    'Tes Teknis',
    'Wawancara HR',
    'Wawancara User',
  ];

  static LevelInfo getLevelInfo(int completedStages) {
    if (completedStages < 3) {
      return const LevelInfo(
        level: 1,
        title: 'Maba Bingung',
        subtitle: 'Baru mulai eksplorasi jalur karier',
      );
    } else if (completedStages < 6) {
      return const LevelInfo(
        level: 2,
        title: 'Perintis Portofolio',
        subtitle: 'Mulai mengumpulkan karya nyata',
      );
    } else if (completedStages < 9) {
      return const LevelInfo(
        level: 3,
        title: 'Pejuang Magang',
        subtitle: 'Terbiasa dengan proses terstruktur',
      );
    } else if (completedStages < 12) {
      return const LevelInfo(
        level: 4,
        title: 'Kandidat Unggulan',
        subtitle: 'Siap bersaing di seleksi industri',
      );
    } else {
      return const LevelInfo(
        level: 5,
        title: 'Siap Kerja',
        subtitle: 'Portofolio matang & teruji',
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

  static List<Mission> getInitialMissions() => buildUiUxMissions();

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
