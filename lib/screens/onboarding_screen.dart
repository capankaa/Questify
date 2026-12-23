import 'package:flutter/material.dart';

import '../data/initial_data.dart';
import '../models/user_profile.dart';
import '../services/storage_service.dart';
import '../theme/app_colors.dart';
import '../widgets/illustrated_character.dart';
import '../widgets/profession_illustration.dart';
import '../widgets/questify_button.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  final String email;
  final String password;

  const OnboardingScreen({super.key, this.email = '', this.password = ''});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final StorageService _storage = StorageService();
  final TextEditingController _nameController = TextEditingController();

  int _step = 0; // 0 = Pilih Profesi, 1 = Buat Profil & Karakter
  CareerProfession _selectedProfession = CareerProfession.uiux;
  int _selectedCharacterId = UserProfile.starterCharacterId;
  String? _nameError;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Masukkan nama panggilanmu dulu ya!');
      return;
    }

    setState(() => _isSaving = true);
    final profile = UserProfile(
      email: widget.email,
      password: widget.password,
      name: name,
      profession: _selectedProfession,
      characterId: UserProfile.starterCharacterId,
      coins: UserProfile.starterCoins,
      unlockedCharacterIds: const [UserProfile.starterCharacterId],
    );
    if (widget.email.isNotEmpty) {
      await _storage.registerAccount(profile);
    } else {
      await _storage.saveProfile(profile);
    }

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => HomeScreen(initialProfile: profile)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top step indicator
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  if (_step == 1)
                    IconButton(
                      onPressed: () => setState(() => _step = 0),
                      icon: const Icon(Icons.arrow_back_rounded),
                      tooltip: 'Kembali',
                    ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: _step == 0 ? 0.5 : 1.0,
                        minHeight: 8,
                        backgroundColor: AppColors.border,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.indigo,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Langkah ${_step + 1}/2',
                    style: AppTheme.spaceGrotesk(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.indigo,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: _step == 0
                    ? _buildProfessionStep()
                    : _buildAccountStep(),
              ),
            ),

            // Pinned bottom CTA bar — stays fixed across both steps
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
              decoration: BoxDecoration(
                color: AppColors.card,
                border: const Border(
                  top: BorderSide(color: AppColors.borderSubtle, width: 1.5),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.violet.withValues(alpha: 0.08),
                    offset: const Offset(0, -6),
                    blurRadius: 16,
                  ),
                ],
              ),
              child: _step == 0
                  ? QuestifyPrimaryButton(
                      label: 'Lanjut Pilih Karakter',
                      icon: Icons.arrow_forward_rounded,
                      iconAfterLabel: true,
                      onPressed: () => setState(() => _step = 1),
                    )
                  : QuestifyPrimaryButton.start(
                      label: 'Mulai Petualangan!',
                      isLoading: _isSaving,
                      onPressed: _isSaving ? null : _finishOnboarding,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfessionStep() {
    return ListView(
      key: const ValueKey('step_profession'),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFEEF2FF), Color(0xFFE0E7FF)],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const IllustratedCharacter(characterId: 0, level: 2, size: 68),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pilih Jalur Profesimu!',
                      style: AppTheme.spaceGrotesk(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.indigo,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Misi peta & studi kasus akan disesuaikan otomatis dengan profesi pilihanmu.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        ...CareerProfession.availableProfessions.map((prof) {
          final isSelected = prof == _selectedProfession;
          return GestureDetector(
            onTap: () => setState(() => _selectedProfession = prof),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isSelected ? AppColors.indigo : AppColors.border,
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.indigo.withValues(alpha: 0.12),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                children: [
                  ProfessionIllustration(profession: prof, size: 54),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          prof.title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          prof.tagline,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isSelected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: isSelected ? AppColors.indigo : AppColors.textMuted,
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildAccountStep() {
    return ListView(
      key: const ValueKey('step_account'),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Text(
          'Buat Profil & Pilih Karakter',
          style: AppTheme.spaceGrotesk(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Kamu memilih jalur ${_selectedProfession.title}. Karakter & nama bisa diganti kapan saja.',
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 18),
        Center(
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.gold, width: 2.5),
            ),
            child: IllustratedCharacter(
              characterId: _selectedCharacterId,
              level: 1,
              size: 100,
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Nama Kamu',
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _nameController,
          onChanged: (_) {
            if (_nameError != null) setState(() => _nameError = null);
          },
          decoration: InputDecoration(
            hintText: 'Contoh: Budi Santoso',
            errorText: _nameError,
            filled: true,
            fillColor: AppColors.card,
            prefixIcon: const Icon(Icons.person_outline_rounded),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.indigo, width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Karakter Awal Kamu',
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 3),
        const Text(
          'Selesaikan misi untuk dapat koin & buka karakter lain di Toko!',
          style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 340;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: isNarrow ? 1.0 : 1.24,
              ),
              itemCount: InitialData.characterOptions.length,
              itemBuilder: (context, index) {
                final option = InitialData.characterOptions[index];
                final isStarter = option.id == UserProfile.starterCharacterId;
                return GestureDetector(
                  onTap: () {
                    if (isStarter) {
                      setState(() => _selectedCharacterId = option.id);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${option.name} bisa dibuka di Toko dengan ${option.price} koin!',
                          ),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isStarter ? AppColors.indigoSoft : AppColors.card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isStarter ? AppColors.indigo : AppColors.border,
                        width: isStarter ? 2 : 1,
                      ),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Opacity(
                              opacity: isStarter ? 1.0 : 0.45,
                              child: IllustratedCharacter(
                                characterId: option.id,
                                level: 1,
                                size: isNarrow ? 42 : 48,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              option.name,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: isStarter
                                    ? AppColors.indigo
                                    : AppColors.textMuted,
                              ),
                            ),
                            Text(
                              isStarter
                                  ? 'Gratis (Awal)'
                                  : '🪙 ${option.price}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: isStarter
                                    ? AppColors.greenText
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        if (!isStarter)
                          const Positioned(
                            top: 0,
                            right: 0,
                            child: Icon(
                              Icons.lock_rounded,
                              size: 16,
                              color: AppColors.textMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}
