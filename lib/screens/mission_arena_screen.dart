import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/arena_themes.dart';
import '../models/mission.dart';
import '../models/user_profile.dart';
import '../widgets/game_ui.dart';
import '../widgets/illustrated_character.dart';

class MissionQuizResult {
  final bool passed;
  final int stars;
  final int correctCount;
  final int totalQuestions;

  const MissionQuizResult({
    required this.passed,
    required this.stars,
    required this.correctCount,
    required this.totalQuestions,
  });
}

class MissionArenaScreen extends StatefulWidget {
  final CareerProfession profession;
  final Mission mission;
  final int characterId;
  final int currentLevel;

  const MissionArenaScreen({
    super.key,
    this.profession = CareerProfession.webDev,
    required this.mission,
    required this.characterId,
    required this.currentLevel,
  });

  @override
  State<MissionArenaScreen> createState() => _MissionArenaScreenState();
}

class _MissionArenaScreenState extends State<MissionArenaScreen> {
  // 0 = Materi Cards, 1..N = Quiz Question i, N+1 = Result Celebration
  int _stage = 0;
  int _materialIndex = 0;
  int? _selectedOption;
  bool _checked = false;
  int _correctCount = 0;
  int _streak = 0;
  int _bestStreak = 0;

  List<QuizQuestion> get _questions => widget.mission.quizQuestions;
  List<String> get _materials => widget.mission.learningMaterial;
  ArenaTheme get _arena =>
      ArenaThemes.forProfession(widget.profession, widget.mission.arenaIndex);

  void _startQuiz() {
    if (_questions.isEmpty) {
      Navigator.of(context).pop(
        const MissionQuizResult(
          passed: true,
          stars: 3,
          correctCount: 0,
          totalQuestions: 0,
        ),
      );
      return;
    }
    setState(() {
      _stage = 1;
      _selectedOption = null;
      _checked = false;
      _correctCount = 0;
      _streak = 0;
      _bestStreak = 0;
    });
  }

  Future<void> _checkAnswer() async {
    if (_selectedOption == null || _checked) return;
    final specialQ = (_stage == _questions.length)
        ? _visualQuestionFor(widget.profession, widget.mission.missionNumber)
        : null;
    final q = specialQ ?? _questions[_stage - 1];
    final isRight = _selectedOption == q.correctIndex;
    setState(() {
      _checked = true;
      if (isRight) {
        _correctCount++;
        _streak++;
        if (_streak > _bestStreak) _bestStreak = _streak;
      } else {
        _streak = 0;
      }
    });

    var closed = false;
    Future<void>.delayed(const Duration(milliseconds: 1150), () {
      if (!mounted || closed) return;
      closed = true;
      Navigator.of(context, rootNavigator: true).pop();
    });

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 42),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFDF9),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(
              color: isRight
                  ? const Color(0xFF22C55E)
                  : GamePalette.coralFace,
              width: 3.5,
            ),
            boxShadow: [
              BoxShadow(
                color: isRight
                    ? const Color(0xFF15803D)
                    : GamePalette.coralLip,
                offset: const Offset(0, 6),
                blurRadius: 0,
              ),
              const BoxShadow(
                color: Color(0x55000000),
                offset: Offset(0, 14),
                blurRadius: 24,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: isRight
                        ? const [Color(0xFF4ADE80), Color(0xFF16A34A)]
                        : const [GamePalette.coralTop, GamePalette.coralFace],
                  ),
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: Icon(
                  isRight ? Icons.check_rounded : Icons.close_rounded,
                  color: Colors.white,
                  size: 42,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                isRight ? 'JAWABAN BENAR!' : 'JAWABAN SALAH!',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: isRight
                      ? const Color(0xFF14532D)
                      : const Color(0xFF881337),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isRight
                    ? 'Mantap! Lanjut ke soal berikutnya...'
                    : 'Belum tepat, lanjut ke soal berikutnya...',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF475569),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    closed = true;
    if (mounted) {
      _nextQuestion();
    }
  }

  void _nextQuestion() {
    if (_stage < _questions.length) {
      setState(() {
        _stage++;
        _selectedOption = null;
        _checked = false;
      });
    } else {
      setState(() {
        _stage = _questions.length + 1;
      });
    }
  }

  int _computeStars() {
    if (_questions.isEmpty) return 3;
    final ratio = _correctCount / _questions.length;
    if (ratio >= 0.9) return 3;
    if (ratio >= 0.7) return 2;
    if (ratio >= 0.5) return 1;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final isMaterial = _stage == 0;
    final isResult = _stage > _questions.length;
    final progress = isMaterial
        ? (_materials.isEmpty ? 0.5 : (_materialIndex + 1) / _materials.length)
        : isResult
        ? 1.0
        : _stage / _questions.length;

    return Scaffold(
      body: Stack(
        children: [
          // Career-themed adventure background under game UI
          Positioned.fill(
            child: Image.asset(
              CareerMapStyle.forProfession(
                widget.profession,
              ).levelAssets[widget.mission.arenaIndex.clamp(0, 4)],
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(color: _arena.groundColor),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.45),
                    const Color(0xFF0A1426).withValues(alpha: 0.62),
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Top Playful Game Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: GamePalette.navyPill,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 2,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: GamePalette.navyOutline,
                                offset: Offset(0, 3),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    'MISI ${widget.mission.missionNumber}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: GamePalette.goldBright,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                if (!isMaterial && !isResult && _streak >= 2)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          GamePalette.newOrangeTop,
                                          GamePalette.newOrangeBot,
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 1.4,
                                      ),
                                    ),
                                    child: Text(
                                      '🔥 x$_streak',
                                      style: GoogleFonts.poppins(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    height: 16,
                                    padding: const EdgeInsets.all(1.4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF281759)
                                          .withValues(alpha: 0.88),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 1.6,
                                      ),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(999),
                                      child: FractionallySizedBox(
                                        alignment: Alignment.centerLeft,
                                        widthFactor: progress.clamp(0.06, 1.0),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              stops: [0.0, 0.48, 1.0],
                                              colors: [
                                                Color(0xFF6941E2),
                                                Color(0xFF366BE5),
                                                Color(0xFF04D6D3),
                                              ],
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  isMaterial
                                      ? '${_materialIndex + 1}/${_materials.isEmpty ? 1 : _materials.length}'
                                      : isResult
                                      ? '${_questions.length}/${_questions.length}'
                                      : '$_stage/${_questions.length}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    shadows: const [
                                      Shadow(
                                        color: Colors.black54,
                                        offset: Offset(0, 1.5),
                                        blurRadius: 2,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Main Content Area
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: isMaterial
                        ? _buildMaterialView()
                        : isResult
                        ? _buildResultView()
                        : _buildQuizView(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMaterialView() {
    final total = _materials.isEmpty ? 1 : _materials.length;
    final raw = _materials.isEmpty
        ? 'Materi|${widget.mission.description}'
        : _materials[_materialIndex];
    final parts = raw.split('|');
    final heading = parts.first.trim();
    final body = parts.length > 1 ? parts.sublist(1).join(' ').trim() : heading;

    return Padding(
      key: ValueKey('mat_$_materialIndex'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
      child: Column(
        children: [
          // Mascot guide banner
          Row(
            children: [
              IllustratedCharacter(
                characterId: widget.characterId,
                level: widget.currentLevel,
                size: 62,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: GamePalette.skyPlusFace,
                      width: 2.2,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: GamePalette.skyPlusLip,
                        offset: Offset(0, 3),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Text(
                    'Baca kartu materi ${_materialIndex + 1}/$total dulu sebelum 10 soal kuis ya!',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: GamePalette.navyDeep,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Big Glossy Material Card
          Expanded(
            child: GameChunkyCard(
              color: const Color(0xFFFFFDF7),
              borderColor: GamePalette.tealTop,
              lipColor: GamePalette.tealLip,
              borderWidth: 3,
              radius: 26,
              padding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [GamePalette.tealTop, GamePalette.tealFace],
                        ),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: Colors.white, width: 1.8),
                      ),
                      child: Text(
                        'KARTU MATERI ${_materialIndex + 1}/$total',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      widget.mission.title,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: GamePalette.tealLip,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      heading,
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: GamePalette.navyDeep,
                        height: 1.18,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      body,
                      textAlign: TextAlign.justify,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF334155),
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8DC),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: GamePalette.goldFace,
                          width: 1.6,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.tips_and_updates_rounded,
                            color: Color(0xFFB45309),
                            size: 22,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Materi ini juga akan muncul di tantangan Skenario & Temukan Kesalahan!',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF78350F),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Navigation buttons
          Row(
            children: [
              if (_materialIndex > 0) ...[
                Expanded(
                  flex: 4,
                  child: GameGlossyButton.purple(
                    label: 'Kembali',
                    onPressed: () => setState(() => _materialIndex--),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                flex: 6,
                child: _materialIndex < total - 1
                    ? GameGlossyButton.gold(
                        label: 'Berikutnya',
                        onPressed: () => setState(() => _materialIndex++),
                      )
                    : GameGlossyButton(
                        label: 'Mulai (${_questions.length} Soal)',
                        icon: Icons.play_arrow_rounded,
                        fontSize: 16,
                        onPressed: _startQuiz,
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Real visual-analysis questions shown ONLY ONCE on higher missions (15–45).
  /// Early missions (1–14) stay pure text with zero repeated images.
  QuizQuestion? _visualQuestionFor(CareerProfession p, int missionNumber) {
    if (p == CareerProfession.gameDev) {
      switch (missionNumber) {
        case 15:
          return const QuizQuestion(
            question:
                'Amati gambar di atas! Panah melingkar yang mengitari stopwatch dan gear melambangkan konsep...',
            options: [
              'Game Loop (siklus berulang tiap frame)',
              'Layar splash statis tanpa update',
              'Backup database ke penyimpanan awan',
            ],
            correctIndex: 0,
            explanation: 'Siklus berulang Input → Update → Render.',
            imageAsset: 'assets/images/quiz/quiz_game_dev_2.jpg',
          );
        case 20:
          return const QuizQuestion(
            question:
                'Amati gambar di atas! Percikan emas saat kubus transparan menyentuh bola menunjukkan proses...',
            options: [
              'Collision Detection (tabrakan antar hitbox)',
              'Kompresi audio latar belakang',
              'Penggantian bahasa antarmuka',
            ],
            correctIndex: 0,
            explanation: 'Kubus transparan adalah hitbox yang memicu event.',
            imageAsset: 'assets/images/quiz/quiz_game_dev_3.jpg',
          );
        case 25:
          return const QuizQuestion(
            question:
                'Amati gambar di atas! Bola cahaya pada bahu, siku, dan lutut boneka kayu berfungsi sebagai...',
            options: [
              'Joint/sendi pada sistem Rigging animasi',
              'Ikon notifikasi chat pemain',
              'Penanda lokasi toko di peta dunia',
            ],
            correctIndex: 0,
            explanation: 'Joint menghubungkan tulang skeleton.',
            imageAsset: 'assets/images/quiz/quiz_game_dev_4.jpg',
          );
        case 30:
          return const QuizQuestion(
            question:
                'Amati gambar di atas! Mengapa keempat bola memantulkan cahaya berbeda dari lampu yang sama?',
            options: [
              'Setiap bola memakai Material & Shader berbeda',
              'Ukuran layar pemain sedang diperkecil',
              'Koneksi internet sedang terputus',
            ],
            correctIndex: 0,
            explanation: 'Material mengatur kilau, transparansi, dan tekstur.',
            imageAsset: 'assets/images/quiz/quiz_game_dev_5.jpg',
          );
        case 35:
          return const QuizQuestion(
            question:
                'Amati gambar di atas! Pada arena platformer ini, bantalan pegas merah-kuning berfungsi untuk...',
            options: [
              'Memberi dorongan lompatan lebih tinggi',
              'Menghapus akun pemain secara permanen',
              'Menyimpan kata sandi ke server',
            ],
            correctIndex: 0,
            explanation: 'Spring pad memberi boost vertikal saat diinjak.',
            imageAsset: 'assets/images/quiz/quiz_game_dev.jpg',
          );
        case 40:
          return const QuizQuestion(
            question:
                'Amati gambar di atas! Dari 4 kartu item RPG tersebut, item mana yang memulihkan HP?',
            options: [
              'Botol ramuan merah (Potion)',
              'Kunci emas',
              'Perisai kayu',
            ],
            correctIndex: 0,
            explanation: 'Potion merah adalah item pemulih HP.',
            imageAsset: 'assets/images/quiz/quiz_game_dev_8.jpg',
          );
        case 45:
          return const QuizQuestion(
            question:
                'Amati gambar di atas! Kaca pembesar, serangga mekanik, dan kunci pas menggambarkan tahap...',
            options: [
              'Debugging & QA (melacak lalu memperbaiki bug)',
              'Membuat desain poster promosi',
              'Mengatur harga koin di toko',
            ],
            correctIndex: 0,
            explanation: 'Simbol klasik proses melacak dan memperbaiki bug.',
            imageAsset: 'assets/images/quiz/quiz_game_dev_10.jpg',
          );
      }
    }
    if (missionNumber == 35) {
      return switch (p) {
        CareerProfession.webDev => const QuizQuestion(
          question:
              'Amati gambar di atas! Panah bercahaya antara laptop, cloud server, dan database menunjukkan alur...',
          options: [
            'Client → REST API Server → Database',
            'Kamera → Galeri → Bluetooth',
            'Speaker → Mikrofon → Layar',
          ],
          correctIndex: 0,
          explanation: 'Alur komunikasi standar aplikasi web.',
          imageAsset: 'assets/images/quiz/quiz_web_dev.jpg',
        ),
        CareerProfession.mobileDev => const QuizQuestion(
          question:
              'Amati gambar di atas! Blok puzzle warna-warni di sekitar smartphone menggambarkan konsep Flutter bahwa...',
          options: [
            'Tampilan dibangun dari Widget modular yang disusun',
            'Aplikasi hanya boleh punya 1 gambar statis',
            'Layout wajib ditulis langsung di database SQL',
          ],
          correctIndex: 0,
          explanation: 'Everything is a Widget di Flutter.',
          imageAsset: 'assets/images/quiz/quiz_mobile_dev.jpg',
        ),
        CareerProfession.dataAnalyst => const QuizQuestion(
          question:
              'Amati gambar di atas! Grafik batang menanjak dan panah naik pada dashboard tersebut paling tepat menunjukkan...',
          options: [
            'Tren pertumbuhan performa yang meningkat',
            'Data seluruhnya kosong / error',
            'Aplikasi sedang dalam mode offline',
          ],
          correctIndex: 0,
          explanation: 'Bar chart naik + trend arrow berarti pertumbuhan positif.',
          imageAsset: 'assets/images/quiz/quiz_data_analyst.jpg',
        ),
        CareerProfession.uiux => const QuizQuestion(
          question:
              'Amati gambar di atas! Kartu wireframe, palet warna bulat, dan tombol emas disusun untuk membantu...',
          options: [
            'Menjaga konsistensi visual & hierarki tombol UI',
            'Mengatur kecepatan CPU perangkat',
            'Membuat query database SQL',
          ],
          correctIndex: 0,
          explanation: 'Design system menyatukan wireframe, warna, dan tombol.',
          imageAsset: 'assets/images/quiz/quiz_uiux.jpg',
        ),
        CareerProfession.gameDev => null,
      };
    }
    return null;
  }

  Widget _buildQuizView() {
    final specialQ = (_stage == _questions.length)
        ? _visualQuestionFor(widget.profession, widget.mission.missionNumber)
        : null;
    final q = specialQ ?? _questions[_stage - 1];
    final effectiveImage = specialQ?.imageAsset;

    return Padding(
      key: ValueKey('quiz_$_stage'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Column(
        children: [
          // Question Counter Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: GamePalette.navyPill,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: GamePalette.navyRim, width: 1.8),
            ),
            child: Text(
              'SOAL $_stage / ${_questions.length}  •  BENAR: $_correctCount',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Question Card + Options
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  GameChunkyCard(
                    color: Colors.white,
                    borderColor: GamePalette.navyRim,
                    lipColor: const Color(0xFF28588A),
                    borderWidth: 2.6,
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        if (effectiveImage != null) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Stack(
                              children: [
                                Image.asset(
                                  effectiveImage,
                                  height: 152,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) =>
                                      const SizedBox.shrink(),
                                ),
                                Positioned(
                                  top: 8,
                                  left: 8,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xCC0A1426),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: GamePalette.goldBright,
                                        width: 1.4,
                                      ),
                                    ),
                                    child: Text(
                                      '🔍 AMATI GAMBAR',
                                      style: GoogleFonts.poppins(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w700,
                                        color: GamePalette.goldBright,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        Text(
                          q.question,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 17.5,
                            fontWeight: FontWeight.w700,
                            color: GamePalette.navyDeep,
                            height: 1.32,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  ...List.generate(q.options.length, (idx) {
                    final isSelected = _selectedOption == idx;
                    final isAnswer = idx == q.correctIndex;
                    Color bg = Colors.white;
                    Color border = const Color(0xFF93C5FD);
                    Color lip = const Color(0xFF60A5FA);
                    Color textColor = GamePalette.navyDeep;

                    if (_checked) {
                      if (isSelected && isAnswer) {
                        bg = const Color(0xFFDCFCE7);
                        border = const Color(0xFF22C55E);
                        lip = const Color(0xFF15803D);
                        textColor = const Color(0xFF14532D);
                      } else if (isSelected && !isAnswer) {
                        bg = const Color(0xFFFFE4E6);
                        border = GamePalette.coralFace;
                        lip = GamePalette.coralLip;
                        textColor = const Color(0xFF881337);
                      }
                    } else if (isSelected) {
                      bg = const Color(0xFFE0F2FE);
                      border = GamePalette.skyPlusFace;
                      lip = GamePalette.skyPlusLip;
                    }

                    final optionLetter = String.fromCharCode(65 + idx);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GestureDetector(
                        onTap: _checked
                            ? null
                            : () => setState(() => _selectedOption = idx),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: border, width: 2.4),
                            boxShadow: [
                              BoxShadow(
                                color: lip,
                                offset: const Offset(0, 4),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: _checked && isSelected && isAnswer
                                      ? const Color(0xFF22C55E)
                                      : _checked && isSelected && !isAnswer
                                      ? GamePalette.coralFace
                                      : isSelected
                                      ? GamePalette.skyPlusFace
                                      : const Color(0xFF1E3A5F),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 1.8,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    optionLetter,
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  q.options[idx],
                                  style: GoogleFonts.poppins(
                                    fontSize: 13.8,
                                    fontWeight: FontWeight.w600,
                                    color: textColor,
                                    height: 1.32,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),

                ],
              ),
            ),
          ),

          const SizedBox(height: 10),
          GameGlossyButton.gold(
            label: 'CEK JAWABAN',
            icon: Icons.check_circle_rounded,
            onPressed: (_selectedOption == null || _checked)
                ? null
                : _checkAnswer,
          ),
        ],
      ),
    );
  }

  Widget _buildResultView() {
    final stars = _computeStars();
    final passed = stars >= 1;

    return Center(
      key: const ValueKey('result_view'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: GameChunkyCard(
          color: const Color(0xFFFFFDF7),
          borderColor: passed ? GamePalette.goldFace : GamePalette.coralFace,
          lipColor: passed ? GamePalette.goldLip : GamePalette.coralLip,
          borderWidth: 3.2,
          radius: 28,
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GameStrokeText(
                passed ? 'MISI SELESAI!' : 'YUK COBA LAGI!',
                fontSize: 25,
                fillColor: passed
                    ? GamePalette.goldBright
                    : GamePalette.coralTop,
                strokeColor: GamePalette.navyDeep,
                strokeWidth: 4,
              ),
              const SizedBox(height: 12),
              GameNodeStars(stars: stars, starSize: 34),
              const SizedBox(height: 12),
              IllustratedCharacter(
                characterId: widget.characterId,
                level: widget.currentLevel,
                size: 98,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF0E1D3B),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: GamePalette.navyRim, width: 2),
                ),
                child: Text(
                  'Skor: $_correctCount / ${_questions.length} Benar  •  Combo Terbaik: x$_bestStreak',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (passed)
                Text(
                  '+${widget.mission.xpReward} Koin • +${stars * 2} Permata\nMisi berikutnya di peta sudah terbuka!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF15803D),
                  ),
                )
              else
                Text(
                  'Jawab benar minimal 5 dari 10 soal untuk meraih bintang dan membuka misi berikutnya!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF881337),
                  ),
                ),
              const SizedBox(height: 18),
              if (passed)
                GameGlossyButton(
                  label: 'KLAIM & LANJUT KE PETA!',
                  icon: Icons.star_rounded,
                  onPressed: () => Navigator.of(context).pop(
                    MissionQuizResult(
                      passed: true,
                      stars: stars,
                      correctCount: _correctCount,
                      totalQuestions: _questions.length,
                    ),
                  ),
                )
              else ...[
                GameGlossyButton.gold(
                  label: 'ULANGI ${_questions.length} SOAL',
                  icon: Icons.refresh_rounded,
                  onPressed: _startQuiz,
                ),
                const SizedBox(height: 8),
                GameGlossyButton.purple(
                  label: 'KEMBALI KE PETA (-1 ENERGI)',
                  icon: Icons.arrow_back_rounded,
                  onPressed: () => Navigator.of(context).pop(
                    MissionQuizResult(
                      passed: false,
                      stars: 0,
                      correctCount: _correctCount,
                      totalQuestions: _questions.length,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
