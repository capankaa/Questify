import 'package:flutter/material.dart';

import '../data/arena_themes.dart';
import '../models/mission.dart';
import '../models/user_profile.dart';
import '../theme/app_colors.dart';
import '../widgets/illustrated_character.dart';

class MissionArenaScreen extends StatefulWidget {
  final CareerProfession profession;
  final Mission mission;
  final int characterId;
  final int currentLevel;

  const MissionArenaScreen({
    super.key,
    this.profession = CareerProfession.uiux,
    required this.mission,
    required this.characterId,
    required this.currentLevel,
  });

  @override
  State<MissionArenaScreen> createState() => _MissionArenaScreenState();
}

class _MissionArenaScreenState extends State<MissionArenaScreen> {
  // 0 = Materi, 1..N = Pertanyaan ke-i, N+1 = Hasil Gagal (jika ada salah)
  int _stage = 0;
  int? _selectedOption;
  bool _checked = false;
  int _correctCount = 0;
  int _wrongCount = 0;

  List<QuizQuestion> get _questions => widget.mission.quizQuestions;
  ArenaTheme get _arena =>
      ArenaThemes.forProfession(widget.profession, widget.mission.arenaIndex);

  void _startQuiz() {
    if (_questions.isEmpty) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _stage = 1;
      _selectedOption = null;
      _checked = false;
      _correctCount = 0;
      _wrongCount = 0;
    });
  }

  void _checkAnswer() {
    if (_selectedOption == null || _checked) return;
    final q = _questions[_stage - 1];
    final isRight = _selectedOption == q.correctIndex;
    setState(() {
      _checked = true;
      if (isRight) {
        _correctCount += 1;
      } else {
        _wrongCount += 1;
      }
    });
  }

  void _nextAfterCheck() {
    if (_stage < _questions.length) {
      setState(() {
        _stage += 1;
        _selectedOption = null;
        _checked = false;
      });
      return;
    }

    // End of quiz: strict rule — wrong answers block advancement!
    if (_wrongCount == 0) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _stage = _questions.length + 1;
      });
    }
  }

  Future<void> _confirmExitQuiz() async {
    if (_stage == 0 || _stage > _questions.length) {
      Navigator.of(context).pop(false);
      return;
    }
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(
          'Keluar dari Pertarungan?',
          style: AppTheme.displayHeading(fontSize: 19),
        ),
        content: const Text(
          'Progres kuis di tahap ini belum tersimpan jika kamu keluar sekarang.',
          style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Lanjut Kuis'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.redText),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (leave == true && mounted) {
      Navigator.of(context).pop(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFailedScreen = _stage == _questions.length + 1;
    final totalSteps = 1 + _questions.length;
    final progress = isFailedScreen
        ? 1.0
        : ((_stage + 1) / totalSteps).clamp(0.0, 1.0);

    return PopScope(
      canPop: _stage == 0 || isFailedScreen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExitQuiz();
      },
      child: Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_stage > 0) ...[
            Image.asset(
              _arena.imageAsset,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(color: _arena.groundColor),
            ),
            Container(
              color: Colors.white.withValues(alpha: 0.72),
            ),
          ],
          SafeArea(
            child: Column(
              children: [
                // Full-screen Arena Top Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 16, 8),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: _confirmExitQuiz,
                        icon: const Icon(Icons.close_rounded, size: 26),
                        tooltip: 'Keluar',
                      ),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 12,
                            backgroundColor: Colors.black.withValues(
                              alpha: 0.12,
                            ),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _wrongCount > 0 && isFailedScreen
                                  ? AppColors.redText
                                  : _arena.accentColor,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: _wrongCount > 0
                                ? AppColors.redText
                                : _arena.accentColor,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _wrongCount > 0
                                  ? Icons.heart_broken_rounded
                                  : Icons.favorite_rounded,
                              size: 16,
                              color: AppColors.redText,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _wrongCount > 0
                                  ? 'Salah $_wrongCount'
                                  : 'Sempurna',
                              style: AppTheme.spaceGrotesk(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: _wrongCount > 0
                                    ? AppColors.redText
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Body Content
                Expanded(
                  child: _stage == 0
                      ? _buildMaterialSection()
                      : isFailedScreen
                      ? _buildFailedSection()
                      : _buildQuestionSection(_questions[_stage - 1]),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    );
  }

  Widget _buildMaterialSection() {
    final points = widget.mission.learningMaterial;
    final isCompleted = widget.mission.status == MissionStatus.completed;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            children: [
              // Arena Badge Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _arena.accentColor,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: _arena.hillDarkColor,
                      offset: const Offset(0, 5),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    IllustratedCharacter(
                      characterId: widget.characterId,
                      level: widget.currentLevel,
                      size: 68,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_arena.subtitle.toUpperCase()} • ${widget.mission.groupOrder}.${widget.mission.partOrder}',
                            style: AppTheme.spaceGrotesk(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            widget.mission.title,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Arena: ${_arena.name} • +${widget.mission.xpReward} XP',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Icon(
                    Icons.menu_book_rounded,
                    size: 18,
                    color: AppColors.indigo,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Materi Mendalam (${points.length} Poin)',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Pahami seluruh materi ini baik-baik. Untuk lanjut, semua pertanyaan kuis wajib dijawab benar!',
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              ...List.generate(points.length, (idx) {
                final parts = points[idx].split('|');
                final heading = parts.length > 1
                    ? parts[0].trim()
                    : 'Poin Materi ${idx + 1}';
                final body = parts.length > 1
                    ? parts.sublist(1).join('|').trim()
                    : points[idx];

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border, width: 1.5),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0xFFCBD5E1),
                        offset: Offset(0, 3.5),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 26,
                            height: 26,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _arena.accentColor.withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${idx + 1}',
                              style: AppTheme.spaceGrotesk(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: _arena.accentColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              heading,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        body,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        // Bottom sticky action button
        Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          decoration: const BoxDecoration(
            color: AppColors.card,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: SizedBox(
            width: double.infinity,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: _arena.hillDarkColor,
                    offset: const Offset(0, 4),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: FilledButton.icon(
                onPressed: _startQuiz,
                icon: const Icon(Icons.bolt_rounded),
                label: Text(
                  isCompleted
                      ? 'Ulangi Pertarungan Kuis'
                      : 'Mulai Pertarungan Kuis (${_questions.length} Soal)',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14.5,
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: _arena.accentColor,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionSection(QuizQuestion q) {
    final isSelectedCorrect =
        _selectedOption != null && _selectedOption == q.correctIndex;
    final isLastQuestion = _stage == _questions.length;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            children: [
              // Mascot + Speech Bubble
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  IllustratedCharacter(
                    characterId: widget.characterId,
                    level: widget.currentLevel,
                    size: 74,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: _checked
                              ? (isSelectedCorrect
                                    ? AppColors.greenText
                                    : AppColors.redText)
                              : _arena.accentColor,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PERTANYAAN $_stage/${_questions.length} • ${_arena.name.toUpperCase()}',
                            style: AppTheme.spaceGrotesk(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: _arena.accentColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _checked
                                ? (isSelectedCorrect
                                      ? 'Hebat! Jawabanmu tepat!'
                                      : 'Yah, jawabanmu salah & terkunci!')
                                : 'Pilih jawaban paling tepat ya!',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: _checked
                                  ? (isSelectedCorrect
                                        ? AppColors.greenText
                                        : AppColors.redText)
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Question Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border, width: 1.5),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0xFFCBD5E1),
                      offset: Offset(0, 4),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Text(
                  q.question,
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Options
              ...List.generate(q.options.length, (idx) {
                final isSelected = _selectedOption == idx;
                final isCorrectOption = idx == q.correctIndex;

                Color bgColor = Colors.white;
                Color borderColor = const Color(0xFFCBD5E1);
                Color lipColor = const Color(0xFF94A3B8);
                Color textColor = AppColors.textPrimary;

                if (_checked) {
                  if (isSelected && isCorrectOption) {
                    bgColor = AppColors.greenSoft;
                    borderColor = AppColors.greenText;
                    lipColor = const Color(0xFF15803D);
                    textColor = AppColors.greenText;
                  } else if (isSelected && !isCorrectOption) {
                    bgColor = AppColors.redSoft;
                    borderColor = AppColors.redText;
                    lipColor = const Color(0xFFB91C1C);
                    textColor = AppColors.redText;
                  }
                } else if (isSelected) {
                  bgColor = AppColors.indigoSoft;
                  borderColor = AppColors.indigo;
                  lipColor = const Color(0xFF3730A3);
                  textColor = AppColors.indigo;
                }

                final optionLabel = String.fromCharCode(65 + idx); // A, B, C

                return GestureDetector(
                  onTap: _checked
                      ? null
                      : () => setState(() => _selectedOption = idx),
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: borderColor,
                        width: isSelected ? 2 : 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: lipColor,
                          offset: const Offset(0, 4),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? borderColor
                                : const Color(0xFFF1F5F9),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            optionLabel,
                            style: AppTheme.spaceGrotesk(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            q.options[idx],
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: textColor,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),

        // Bottom Feedback / Action Bar
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
          decoration: BoxDecoration(
            color: !_checked
                ? Colors.white
                : (isSelectedCorrect ? AppColors.greenSoft : AppColors.redSoft),
            border: Border(
              top: BorderSide(
                color: !_checked
                    ? AppColors.border
                    : (isSelectedCorrect
                          ? AppColors.greenText
                          : AppColors.redText),
                width: 1.5,
              ),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_checked) ...[
                Row(
                  children: [
                    Icon(
                      isSelectedCorrect
                          ? Icons.check_circle_rounded
                          : Icons.cancel_rounded,
                      color: isSelectedCorrect
                          ? AppColors.greenText
                          : AppColors.redText,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isSelectedCorrect ? 'Jawaban Benar!' : 'Jawaban Salah!',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: isSelectedCorrect
                            ? AppColors.greenText
                            : AppColors.redText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  q.explanation,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: isSelectedCorrect
                        ? const Color(0xFF166534)
                        : const Color(0xFF991B1B),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _selectedOption == null
                      ? null
                      : (_checked ? _nextAfterCheck : _checkAnswer),
                  style: FilledButton.styleFrom(
                    backgroundColor: !_checked
                        ? _arena.accentColor
                        : (isSelectedCorrect
                              ? AppColors.greenText
                              : AppColors.redText),
                    disabledBackgroundColor: AppColors.border,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    !_checked
                        ? 'Periksa Jawaban'
                        : (isLastQuestion ? 'Lihat Hasil Misi' : 'Lanjutkan'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFailedSection() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IllustratedCharacter(
            characterId: widget.characterId,
            level: widget.currentLevel,
            size: 112,
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.redSoft,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'MISI BELUM LULUS',
              style: AppTheme.spaceGrotesk(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.redText,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Benar $_correctCount • Salah $_wrongCount',
            style: AppTheme.spaceGrotesk(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Jawaban yang salah tetap dihitung salah. Untuk membuka misi berikutnya, kamu harus menjawab SEMUA pertanyaan dengan benar!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 26),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () {
                setState(() {
                  _stage = 0;
                  _selectedOption = null;
                  _checked = false;
                  _correctCount = 0;
                  _wrongCount = 0;
                });
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text(
                'Baca Ulang Materi & Coba Lagi',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.indigo,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(false),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: const BorderSide(color: AppColors.border, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Kembali ke Peta',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
