import 'package:flutter/material.dart';

import '../models/mission.dart';
import '../theme/app_colors.dart';

class MissionLearningSheet extends StatefulWidget {
  final Mission mission;

  const MissionLearningSheet({super.key, required this.mission});

  @override
  State<MissionLearningSheet> createState() => _MissionLearningSheetState();
}

class _MissionLearningSheetState extends State<MissionLearningSheet> {
  // _stage: 0 = Materi, 1..N = Quiz question index + 1
  int _stage = 0;
  int? _selectedOption;
  bool _isCorrectAnswered = false;

  List<QuizQuestion> get _questions => widget.mission.quizQuestions;

  void _nextStep() {
    if (_stage == 0) {
      if (_questions.isEmpty) {
        Navigator.of(context).pop(true);
        return;
      }
      setState(() {
        _stage = 1;
        _selectedOption = null;
        _isCorrectAnswered = false;
      });
      return;
    }

    if (_stage < _questions.length) {
      setState(() {
        _stage += 1;
        _selectedOption = null;
        _isCorrectAnswered = false;
      });
    } else {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = widget.mission.status == MissionStatus.completed;
    final totalSteps = 1 + _questions.length;
    final progress = (_stage + 1) / totalSteps;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? AppColors.goldSoft
                        : const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _stage == 0
                        ? 'MATERI MISI ${widget.mission.order}'
                        : 'KUIS $_stage/${_questions.length}',
                    style: AppTheme.spaceGrotesk(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isCompleted
                          ? const Color(0xFFB45309)
                          : const Color(0xFF15803D),
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '+${widget.mission.xpReward} XP',
                  style: AppTheme.spaceGrotesk(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.gold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 7,
                backgroundColor: AppColors.border,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF22C55E),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              widget.mission.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 14),
            if (_stage == 0)
              _buildMaterialView(isCompleted)
            else
              _buildQuizView(_questions[_stage - 1]),
          ],
        ),
      ),
    );
  }

  Widget _buildMaterialView(bool isCompleted) {
    final points = widget.mission.learningMaterial;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Poin Materi Inti',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        ...List.generate(points.length, (idx) {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.indigoSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${idx + 1}',
                    style: AppTheme.spaceGrotesk(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.indigo,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    points[idx],
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppColors.textPrimary,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _nextStep,
            icon: Icon(
              _questions.isEmpty
                  ? Icons.check_circle_outline_rounded
                  : Icons.quiz_rounded,
            ),
            label: Text(
              _questions.isEmpty
                  ? 'Tutup Materi'
                  : (isCompleted
                        ? 'Ulangi Kuis Latihan'
                        : 'Lanjut ke Pertanyaan'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF16A34A),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuizView(QuizQuestion q) {
    final isLastQuestion = _stage == _questions.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          q.question,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 12),
        ...List.generate(q.options.length, (idx) {
          final isSelected = _selectedOption == idx;
          final isCorrect = idx == q.correctIndex;

          Color bgColor = AppColors.background;
          Color borderColor = AppColors.border;
          if (isSelected) {
            bgColor = isCorrect ? AppColors.greenSoft : AppColors.redSoft;
            borderColor = isCorrect ? AppColors.greenText : AppColors.redText;
          }

          return GestureDetector(
            onTap: _isCorrectAnswered
                ? null
                : () {
                    setState(() {
                      _selectedOption = idx;
                      _isCorrectAnswered = idx == q.correctIndex;
                    });
                  },
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(16),
                border: Border(
                  top: BorderSide(color: borderColor, width: 1.5),
                  left: BorderSide(color: borderColor, width: 1.5),
                  right: BorderSide(color: borderColor, width: 1.5),
                  bottom: BorderSide(
                    color: borderColor,
                    width: isSelected ? 4.5 : 3.5,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      q.options[idx],
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected
                            ? (isCorrect
                                  ? AppColors.greenText
                                  : AppColors.redText)
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                  if (isSelected)
                    Icon(
                      isCorrect
                          ? Icons.check_circle_rounded
                          : Icons.cancel_rounded,
                      color: isCorrect
                          ? AppColors.greenText
                          : AppColors.redText,
                      size: 20,
                    ),
                ],
              ),
            ),
          );
        }),
        if (_selectedOption != null) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _isCorrectAnswered
                  ? AppColors.greenSoft
                  : AppColors.redSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _isCorrectAnswered
                  ? 'Benar! ${q.explanation}'
                  : 'Kurang tepat. Coba pilih jawaban yang lain!',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: _isCorrectAnswered
                    ? AppColors.greenText
                    : AppColors.redText,
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _isCorrectAnswered ? _nextStep : null,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.indigo,
              disabledBackgroundColor: AppColors.border,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              isLastQuestion ? 'Selesaikan Materi & Kuis' : 'Pertanyaan Berikutnya',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}
