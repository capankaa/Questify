import 'package:flutter/material.dart';

import '../data/initial_data.dart';
import '../models/postmortem_item.dart';
import '../theme/app_colors.dart';

class AddPostmortemSheet extends StatefulWidget {
  const AddPostmortemSheet({super.key});

  @override
  State<AddPostmortemSheet> createState() => _AddPostmortemSheetState();
}

class _AddPostmortemSheetState extends State<AddPostmortemSheet> {
  final _formKey = GlobalKey<FormState>();
  final _roleController = TextEditingController();
  final _failureController = TextEditingController();
  final _solutionController = TextEditingController();

  late String _selectedStage;
  bool _isAnonymous = true;

  List<String> get _stageOptions =>
      InitialData.postmortemStages.where((s) => s != 'Semua').toList();

  @override
  void initState() {
    super.initState();
    _selectedStage = _stageOptions.first;
  }

  @override
  void dispose() {
    _roleController.dispose();
    _failureController.dispose();
    _solutionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final item = PostmortemItem(
      id: 'pm_${DateTime.now().millisecondsSinceEpoch}',
      authorName: InitialData.defaultUserName,
      isAnonymous: _isAnonymous,
      roleApplied: _roleController.text.trim(),
      stage: _selectedStage,
      failureReason: _failureController.text.trim(),
      solution: _solutionController.text.trim(),
      upvotes: 0,
      createdAt: DateTime.now(),
    );

    Navigator.of(context).pop(item);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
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
              const Text(
                'Bagikan Catatan Evaluasi',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Ceritakan pengalaman gagal seleksimu agar mahasiswa lain bisa belajar dari solusinya.',
                style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _roleController,
                decoration: _inputDecoration(
                  label: 'Posisi Dilamar',
                  hint: 'Contoh: UI/UX Designer Intern',
                ),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Posisi dilamar wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedStage,
                decoration: _inputDecoration(label: 'Tahap Gugur', hint: ''),
                items: _stageOptions
                    .map(
                      (stage) =>
                          DropdownMenuItem(value: stage, child: Text(stage)),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedStage = val);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _failureController,
                maxLines: 3,
                decoration: _inputDecoration(
                  label: 'Penyebab Gagal',
                  hint: 'Apa kesalahan atau kendala utama saat tahap tersebut?',
                ),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Penyebab gagal wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _solutionController,
                maxLines: 3,
                decoration: _inputDecoration(
                  label: 'Solusi Perbaikan',
                  hint: 'Langkah konkret apa yang akan kamu perbaiki?',
                ),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Solusi perbaikan wajib diisi'
                    : null,
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: SwitchListTile(
                  value: _isAnonymous,
                  onChanged: (val) => setState(() => _isAnonymous = val),
                  activeThumbColor: AppColors.indigo,
                  title: const Text(
                    'Posting sebagai Anonim',
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    _isAnonymous
                        ? 'Ditampilkan sebagai "Mahasiswa Anonim"'
                        : 'Ditampilkan sebagai "${InitialData.defaultUserName}"',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.indigo,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Simpan & Bagikan Evaluasi',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13, color: AppColors.textMuted),
      filled: true,
      fillColor: AppColors.background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
        borderSide: const BorderSide(color: AppColors.indigo, width: 1.5),
      ),
    );
  }
}
