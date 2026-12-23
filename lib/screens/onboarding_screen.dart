import 'package:flutter/material.dart';

import '../data/initial_data.dart';
import '../models/user_profile.dart';
import '../services/storage_service.dart';
import '../theme/app_colors.dart';
import '../widgets/illustrated_character.dart';
import '../widgets/profession_illustration.dart';
import '../widgets/questify_button.dart';
import '../widgets/typing_speech_bubble.dart';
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

  // Flow steps matching reference rhythm:
  // 0 = Intro mascot ("Hai! Aku Elf...")
  // 1 = 01/04 Pilih Profesi
  // 2 = 02/04 Level Pengalaman
  // 3 = 03/04 Target / Frekuensi Belajar
  // 4 = 04/04 Nama & Karakter Awal
  // 5 = Outro / Ready summary ("Siap, <Nama>!...")
  int _step = 0;

  CareerProfession _selectedProfession = CareerProfession.uiux;
  ExperienceLevel _selectedLevel = ExperienceLevel.beginner;
  DailyGoal _selectedGoal = DailyGoal.regular;
  String? _nameError;
  bool _isSaving = false;

  static const int _totalQuestions = 4;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _goBack() {
    if (_step > 0) {
      setState(() => _step--);
    }
  }

  void _goNext() {
    if (_step == 4) {
      final name = _nameController.text.trim();
      if (name.isEmpty) {
        setState(() => _nameError = 'Masukkan nama panggilanmu dulu ya!');
        return;
      }
      FocusScope.of(context).unfocus();
      setState(() => _step = 5);
      return;
    }

    if (_step < 5) {
      setState(() => _step++);
    }
  }

  Future<void> _finishOnboarding() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() {
        _step = 4;
        _nameError = 'Masukkan nama panggilanmu dulu ya!';
      });
      return;
    }

    setState(() => _isSaving = true);
    final profile = UserProfile(
      email: widget.email,
      password: widget.password,
      name: name,
      profession: _selectedProfession,
      experienceLevel: _selectedLevel,
      dailyGoal: _selectedGoal,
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
    final showProgressHeader = _step >= 1 && _step <= _totalQuestions;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            if (showProgressHeader) _buildProgressHeader(),

            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  final slide = Tween<Offset>(
                    begin: const Offset(0.05, 0),
                    end: Offset.zero,
                  ).animate(animation);
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(position: slide, child: child),
                  );
                },
                child: _buildCurrentStep(),
              ),
            ),

            _buildBottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressHeader() {
    final progress = _step / _totalQuestions;
    final stepText = '0$_step/0$_totalQuestions';

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 20, 6),
      child: Row(
        children: [
          IconButton(
            onPressed: _goBack,
            icon: const Icon(Icons.arrow_back_rounded),
            color: AppColors.textPrimary,
            tooltip: 'Kembali',
          ),
          const SizedBox(width: 4),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: progress),
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  return LinearProgressIndicator(
                    value: value,
                    minHeight: 10,
                    backgroundColor: AppColors.borderSubtle,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.violet,
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            stepText,
            style: AppTheme.spaceGrotesk(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.violet,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_step) {
      case 0:
        return _buildIntroStep();
      case 1:
        return _buildProfessionStep();
      case 2:
        return _buildLevelStep();
      case 3:
        return _buildDailyGoalStep();
      case 4:
        return _buildProfileStep();
      default:
        return _buildReadyStep();
    }
  }

  Widget _buildBottomBar() {
    final Widget button;
    switch (_step) {
      case 0:
        button = QuestifyPrimaryButton(
          label: 'LANJUT',
          icon: Icons.arrow_forward_rounded,
          iconAfterLabel: true,
          onPressed: _goNext,
        );
        break;
      case 1:
        button = QuestifyPrimaryButton(
          label: 'LANJUT',
          icon: Icons.arrow_forward_rounded,
          iconAfterLabel: true,
          onPressed: _goNext,
        );
        break;
      case 2:
        button = QuestifyPrimaryButton(
          label: 'LANJUT',
          icon: Icons.arrow_forward_rounded,
          iconAfterLabel: true,
          onPressed: _goNext,
        );
        break;
      case 3:
        button = QuestifyPrimaryButton(
          label: 'AKU SIAP!',
          icon: Icons.bolt_rounded,
          iconAfterLabel: true,
          onPressed: _goNext,
        );
        break;
      case 4:
        button = QuestifyPrimaryButton(
          label: 'LANJUT',
          icon: Icons.arrow_forward_rounded,
          iconAfterLabel: true,
          onPressed: _goNext,
        );
        break;
      default:
        button = QuestifyPrimaryButton.start(
          label: 'AYO MULAI!',
          isLoading: _isSaving,
          onPressed: _isSaving ? null : _finishOnboarding,
        );
        break;
    }

    return Container(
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
      child: button,
    );
  }

  // Step 0: Centered mascot + typing speech bubble
  Widget _buildIntroStep() {
    return Center(
      key: const ValueKey('step_intro'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TypingSpeechBubble(
              text:
                  'Hai! Aku Elf, teman belajarmu di Questify. Cuma 4 langkah singkat sebelum misi pertamamu!',
              tailPosition: BubbleTailPosition.bottom,
              textAlign: TextAlign.center,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              textStyle: AppTheme.spaceGrotesk(
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ).copyWith(height: 1.4),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.indigoSoft,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.violet.withValues(alpha: 0.14),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: const IllustratedCharacter(
                characterId: UserProfile.starterCharacterId,
                level: 1,
                size: 132,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Ketuk balon teks untuk mempercepat',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textMuted.withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionHeader(String question) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.indigoSoft,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.border, width: 1.5),
          ),
          child: const IllustratedCharacter(
            characterId: UserProfile.starterCharacterId,
            level: 1,
            size: 54,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: TypingSpeechBubble(
            text: question,
            tailPosition: BubbleTailPosition.left,
          ),
        ),
      ],
    );
  }

  // Step 1 (01/04): Pilih Profesi
  Widget _buildProfessionStep() {
    return ListView(
      key: const ValueKey('step_profession'),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
      children: [
        _buildQuestionHeader('Jalur profesi mana yang mau kamu kuasai?'),
        const SizedBox(height: 18),
        Text(
          'PILIHAN POPULER',
          style: AppTheme.spaceGrotesk(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 10),
        ...CareerProfession.values.map((prof) {
          final isSelected = prof == _selectedProfession;
          return _SelectableOptionCard(
            isSelected: isSelected,
            onTap: () => setState(() => _selectedProfession = prof),
            leading: ProfessionIllustration(profession: prof, size: 48),
            title: prof.title,
            subtitle: prof.tagline,
          );
        }),
      ],
    );
  }

  // Step 2 (02/04): Level Pengalaman
  Widget _buildLevelStep() {
    return ListView(
      key: const ValueKey('step_level'),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
      children: [
        _buildQuestionHeader(
          'Seberapa jauh pengalamanmu di ${_selectedProfession.title}?',
        ),
        const SizedBox(height: 20),
        ...ExperienceLevel.values.map((level) {
          final isSelected = level == _selectedLevel;
          return _SelectableOptionCard(
            isSelected: isSelected,
            onTap: () => setState(() => _selectedLevel = level),
            leading: _SignalBars(activeBars: level.bars, selected: isSelected),
            title: level.title,
            trailingText: level.label,
          );
        }),
      ],
    );
  }

  // Step 3 (03/04): Frekuensi / Target Belajar Harian
  Widget _buildDailyGoalStep() {
    return ListView(
      key: const ValueKey('step_daily_goal'),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
      children: [
        _buildQuestionHeader(
          'Seberapa sering kamu mau belajar di Questify?',
        ),
        const SizedBox(height: 20),
        ...DailyGoal.values.map((goal) {
          final isSelected = goal == _selectedGoal;
          return _SelectableOptionCard(
            isSelected: isSelected,
            onTap: () => setState(() => _selectedGoal = goal),
            title: goal.title,
            trailingText: goal.tag,
          );
        }),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.aquaSoft,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.aqua.withValues(alpha: 0.45)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                color: AppColors.indigoDark,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Konsisten ${_selectedGoal.title} sudah cukup buat naik level tiap minggu!',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.indigoDark,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Step 4 (04/04): Nama & Preview Karakter Awal
  Widget _buildProfileStep() {
    final starterHero = InitialData.characterOptions.firstWhere(
      (c) => c.id == UserProfile.starterCharacterId,
      orElse: () => InitialData.characterOptions.first,
    );

    return ListView(
      key: const ValueKey('step_profile'),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
      children: [
        _buildQuestionHeader('Terakhir, siapa nama panggilanmu?'),
        const SizedBox(height: 20),
        const Text(
          'Nama Kamu',
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _goNext(),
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
              borderSide: const BorderSide(color: AppColors.border, width: 1.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.border, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.violet, width: 2),
            ),
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'Karakter Awal Kamu',
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Selesaikan misi untuk dapat koin & buka karakter lain di Toko!',
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: AppTheme.clayCard(
            color: AppColors.indigoSoft,
            borderColor: AppColors.violet,
            lipColor: const Color(0xFF4324A8).withValues(alpha: 0.25),
            radius: 18,
            borderWidth: 1.8,
          ),
          child: Row(
            children: [
              IllustratedCharacter(
                characterId: starterHero.id,
                level: 1,
                size: 62,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      starterHero.name,
                      style: AppTheme.spaceGrotesk(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.indigoDark,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Gratis • Bonus awal 50 koin',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.greenText,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.violet,
                size: 24,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Step 5: Outro / Ready summary with typing animation
  Widget _buildReadyStep() {
    final name = _nameController.text.trim();
    final displayName = name.isEmpty ? 'Pejuang' : name;

    return Center(
      key: const ValueKey('step_ready'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TypingSpeechBubble(
              text:
                  'Mantap, $displayName! Jalur ${_selectedProfession.title} kamu sudah siap. Yuk taklukkan misi pertamamu!',
              tailPosition: BubbleTailPosition.bottom,
              textAlign: TextAlign.center,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              textStyle: AppTheme.spaceGrotesk(
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ).copyWith(height: 1.4),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.goldSoft,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.gold, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.gold.withValues(alpha: 0.22),
                    blurRadius: 26,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const IllustratedCharacter(
                characterId: UserProfile.starterCharacterId,
                level: 2,
                size: 126,
              ),
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                _SummaryChip(
                  icon: Icons.work_outline_rounded,
                  label: _selectedProfession.title,
                ),
                _SummaryChip(
                  icon: Icons.signal_cellular_alt_rounded,
                  label: _selectedLevel.label,
                ),
                _SummaryChip(
                  icon: Icons.schedule_rounded,
                  label: _selectedGoal.title,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectableOptionCard extends StatelessWidget {
  final bool isSelected;
  final VoidCallback onTap;
  final Widget? leading;
  final String title;
  final String? subtitle;
  final String? trailingText;

  const _SelectableOptionCard({
    required this.isSelected,
    required this.onTap,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailingText,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 11),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.indigoSoft : AppColors.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected ? AppColors.violet : AppColors.border,
              width: isSelected ? 2 : 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? AppColors.violet.withValues(alpha: 0.16)
                    : AppColors.borderSubtle,
                offset: const Offset(0, 3),
                blurRadius: 0,
              ),
            ],
          ),
          child: Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 14)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isSelected
                            ? AppColors.indigoDark
                            : AppColors.textPrimary,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: const TextStyle(
                          fontSize: 12.2,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailingText != null) ...[
                const SizedBox(width: 10),
                Text(
                  trailingText!,
                  style: AppTheme.spaceGrotesk(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: isSelected
                        ? AppColors.violet
                        : AppColors.textSecondary,
                  ),
                ),
              ] else ...[
                const SizedBox(width: 8),
                Icon(
                  isSelected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: isSelected ? AppColors.violet : AppColors.textMuted,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SignalBars extends StatelessWidget {
  final int activeBars;
  final bool selected;

  const _SignalBars({required this.activeBars, required this.selected});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      height: 24,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(5, (index) {
          final isFilled = index < activeBars;
          return Container(
            width: 4,
            height: 7.0 + (index * 3.8),
            decoration: BoxDecoration(
              color: isFilled
                  ? (selected ? AppColors.violet : AppColors.blue)
                  : AppColors.borderSubtle,
              borderRadius: BorderRadius.circular(2),
            ),
          );
        }),
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SummaryChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.violet),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
