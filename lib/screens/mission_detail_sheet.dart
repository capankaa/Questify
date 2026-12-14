import 'package:flutter/material.dart';

import '../models/mission.dart';
import '../theme/app_colors.dart';

class MissionSubmissionResult {
  final List<bool> checkedRequirements;
  final String submissionUrl;
  final String processNotes;

  const MissionSubmissionResult({
    required this.checkedRequirements,
    required this.submissionUrl,
    required this.processNotes,
  });
}

class MissionDetailSheet extends StatefulWidget {
  final Mission mission;

  const MissionDetailSheet({super.key, required this.mission});

  @override
  State<MissionDetailSheet> createState() => _MissionDetailSheetState();
}

class _MissionDetailSheetState extends State<MissionDetailSheet> {
  late List<bool> _checked;
  late TextEditingController _urlController;
  late TextEditingController _notesController;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _checked = List<bool>.from(widget.mission.checkedRequirements);
    _urlController = TextEditingController(
      text: widget.mission.submissionUrl ?? '',
    );
    _notesController = TextEditingController(
      text: widget.mission.processNotes ?? '',
    );
  }

  @override
  void dispose() {
    _urlController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    final allChecked = _checked.every((item) => item);
    final url = _urlController.text.trim();

    if (!allChecked) {
      setState(() {
        _errorMessage =
            'Centang semua 3 syarat kelulusan sebelum menyelesaikan misi.';
      });
      return;
    }

    if (url.isEmpty) {
      setState(() {
        _errorMessage = 'Tautan hasil karya (URL) wajib diisi.';
      });
      return;
    }

    Navigator.of(context).pop(
      MissionSubmissionResult(
        checkedRequirements: _checked,
        submissionUrl: url,
        processNotes: _notesController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitted = widget.mission.isCaseStudySubmitted;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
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
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isSubmitted
                        ? AppColors.goldSoft
                        : AppColors.indigoSoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'STUDI KASUS ${widget.mission.order} • ${widget.mission.estimatedDuration}',
                    style: AppTheme.spaceGrotesk(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isSubmitted
                          ? const Color(0xFFB45309)
                          : AppColors.indigo,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '+${widget.mission.xpReward} XP',
                  style: AppTheme.spaceGrotesk(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.gold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              widget.mission.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.mission.description,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Syarat Kelulusan Misi',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            ...List.generate(widget.mission.requirements.length, (index) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _checked[index]
                        ? AppColors.indigo.withValues(alpha: 0.4)
                        : AppColors.border,
                  ),
                ),
                child: CheckboxListTile(
                  value: _checked[index],
                  onChanged: isSubmitted
                      ? null
                      : (val) {
                          setState(() {
                            _checked[index] = val ?? false;
                            _errorMessage = null;
                          });
                        },
                  activeColor: AppColors.indigo,
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 2,
                  ),
                  title: Text(
                    widget.mission.requirements[index],
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textPrimary,
                      height: 1.35,
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 12),
            const Text(
              'Tautan Hasil Karya (URL)',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _urlController,
              enabled: !isSubmitted,
              keyboardType: TextInputType.url,
              onChanged: (_) {
                if (_errorMessage != null) {
                  setState(() => _errorMessage = null);
                }
              },
              decoration: InputDecoration(
                hintText: 'https://figma.com/file/... atau link portofolio',
                hintStyle: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
                filled: true,
                fillColor: AppColors.background,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.indigo,
                    width: 1.5,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Catatan Proses Singkat',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _notesController,
              enabled: !isSubmitted,
              maxLines: 3,
              decoration: InputDecoration(
                hintText:
                    'Ceritakan singkat tantangan atau keputusan desain yang kamu buat...',
                hintStyle: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
                filled: true,
                fillColor: AppColors.background,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.indigo,
                    width: 1.5,
                  ),
                ),
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.redSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.redText,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: isSubmitted
                  ? OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Tutup Detail',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    )
                  : FilledButton.icon(
                      onPressed: _submit,
                      icon: const Icon(Icons.upload_file_rounded),
                      label: const Text(
                        'Kumpulkan Studi Kasus',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.indigo,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
