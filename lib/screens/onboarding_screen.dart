import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/user_profile.dart';
import '../services/storage_service.dart';
import '../widgets/game_ui.dart';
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

  int _step = 0; // 0 = Pilih Profesi, 1 = Nama Panggilan
  CareerProfession _selectedProfession = CareerProfession.webDev;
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
      gems: UserProfile.starterGems,
      energy: UserProfile.maxEnergy,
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
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF3B82F6), Color(0xFF6366F1), Color(0xFFEDE9FE)],
            stops: [0.0, 0.42, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Playful Step Progress Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    if (_step == 1)
                      Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: GestureDetector(
                          onTap: () => setState(() => _step = 0),
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: GamePalette.navyPill,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(
                              Icons.arrow_back_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    Expanded(
                      child: Container(
                        height: 14,
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: GamePalette.navyDeep,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: Colors.white, width: 1.6),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: _step == 0 ? 0.5 : 1.0,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    GamePalette.tealTop,
                                    GamePalette.goldBright,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: GamePalette.navyPill,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: GamePalette.navyRim,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        '${_step + 1}/2',
                        style: GoogleFonts.fredoka(
                          fontSize: 12,
                          color: GamePalette.goldBright,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: _step == 0
                      ? _buildProfessionStep()
                      : _buildAccountStep(),
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                child: _step == 0
                    ? GameGlossyButton.gold(
                        label: 'LANJUT PILIH HERO!',
                        icon: Icons.arrow_forward_rounded,
                        onPressed: () => setState(() => _step = 1),
                      )
                    : GameGlossyButton(
                        label: _isSaving
                            ? 'MENYIAPKAN PETA...'
                            : 'MULAI PETUALANGAN!',
                        icon: Icons.play_arrow_rounded,
                        fontSize: 16,
                        onPressed: _isSaving ? null : _finishOnboarding,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfessionStep() {
    return ListView(
      key: const ValueKey('step_prof'),
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
      children: [
        const Center(
          child: GameStrokeText(
            'PILIH JALUR PETUALANGAN!',
            fontSize: 20,
            fillColor: GamePalette.goldBright,
            strokeColor: GamePalette.navyDeep,
            strokeWidth: 3.6,
          ),
        ),
        const SizedBox(height: 12),
        ...CareerProfession.values.map((prof) {
          final isSelected = prof == _selectedProfession;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GestureDetector(
              onTap: () => setState(() => _selectedProfession = prof),
              child: GameChunkyCard(
                color: isSelected ? const Color(0xFFFFFBEB) : Colors.white,
                borderColor: isSelected
                    ? GamePalette.goldFace
                    : const Color(0xFF93C5FD),
                lipColor: isSelected
                    ? GamePalette.goldLip
                    : const Color(0xFF60A5FA),
                borderWidth: isSelected ? 3 : 2,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    ProfessionIllustration(profession: prof, size: 52),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            prof.title,
                            style: GoogleFonts.fredoka(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: GamePalette.navyDeep,
                            ),
                          ),
                          Text(
                            prof.tagline,
                            style: GoogleFonts.nunito(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF475569),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      isSelected
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: isSelected
                          ? GamePalette.greenFace
                          : const Color(0xFF94A3B8),
                      size: 28,
                    ),
                  ],
                ),
              ),
            ),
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
        ...CareerProfession.availableProfessions.map((prof) {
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
      key: const ValueKey('step_acc'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 118,
                height: 118,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    colors: [Color(0xFFFFF59D), GamePalette.goldFace],
                  ),
                  border: Border.all(color: Colors.white, width: 4),
                  boxShadow: const [
                    BoxShadow(
                      color: GamePalette.goldLip,
                      offset: Offset(0, 5),
                      blurRadius: 0,
                    ),
                  ],
                ),
              ),
              const IllustratedCharacter(
                characterId: UserProfile.starterCharacterId,
                size: 94,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        GameChunkyCard(
          color: Colors.white,
          borderColor: GamePalette.navyRim,
          lipColor: const Color(0xFF28588A),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'Nama panggilan',
                style: GoogleFonts.fredoka(
                  fontSize: 14,
                  color: GamePalette.navyDeep,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController,
                textAlign: TextAlign.center,
                onChanged: (_) {
                  if (_nameError != null) setState(() => _nameError = null);
                },
                decoration: InputDecoration(
                  hintText: 'Contoh: Salsa / Raka',
                  errorText: _nameError,
                  filled: true,
                  fillColor: const Color(0xFFF0F9FF),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: GamePalette.skyPlusFace,
                      width: 2,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: Color(0xFF93C5FD),
                      width: 2,
                    ),
                  ),
                ),
              ),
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
