import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/initial_data.dart';
import '../models/user_profile.dart';
import '../services/storage_service.dart';
import '../widgets/game_ui.dart';
import '../widgets/illustrated_character.dart';
import '../widgets/profession_illustration.dart';
import '../widgets/typing_speech_bubble.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  final String email;
  final String password;
  final UserProfile? initialProfile;
  final bool showWelcomeOnly;

  const OnboardingScreen({
    super.key,
    this.email = '',
    this.password = '',
    this.initialProfile,
    this.showWelcomeOnly = false,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final StorageService _storage = StorageService();
  final TextEditingController _nameController = TextEditingController();

  // 0: Intro 1, 1: Intro 2, 2: 01/04 Profesi, 3: 02/04 Level,
  // 4: 03/04 Target Belajar, 5: 04/04 Nama & Hero, 6: Outro Ready
  int _step = 0;

  CareerProfession? _selectedProfession;
  ExperienceLevel? _selectedLevel;
  DailyStudyGoal? _selectedGoal;
  late int _starterCharacterId;

  String? _nameError;
  bool _isSaving = false;

  static const int _totalQuestionSteps = 4;

  @override
  void initState() {
    super.initState();
    final existing = widget.initialProfile;
    _starterCharacterId =
        existing?.characterId ?? UserProfile.starterCharacterId;
    if (existing != null && widget.showWelcomeOnly) {
      _nameController.text = existing.name;
      _selectedProfession = existing.profession;
      _selectedLevel = existing.experienceLevel;
      _selectedGoal = existing.dailyGoal;
    }
    if (widget.showWelcomeOnly) _step = 6;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  bool get _isQuestionStep => _step >= 2 && _step <= 5;

  bool get _canProceed {
    switch (_step) {
      case 0:
      case 1:
        return true;
      case 2:
        return _selectedProfession != null;
      case 3:
        return _selectedLevel != null;
      case 4:
        return _selectedGoal != null;
      case 5:
        return _nameController.text.trim().isNotEmpty;
      case 6:
        return !_isSaving;
      default:
        return true;
    }
  }

  String get _buttonLabel {
    switch (_step) {
      case 0:
      case 1:
        return 'LANJUTKAN';
      case 4:
        return 'AKU KOMITMEN!';
      case 5:
        return 'LIHAT RINGKASAN';
      case 6:
        return 'AYO MULAI!';
      default:
        return 'LANJUTKAN';
    }
  }

  void _onBack() {
    if (_step > 0) {
      setState(() => _step -= 1);
    }
  }

  Future<void> _onNext() async {
    if (_step == 5 && _nameController.text.trim().isEmpty) {
      setState(() => _nameError = 'Masukkan nama panggilanmu dulu ya!');
      return;
    }

    if (_step < 6) {
      setState(() => _step += 1);
      return;
    }

    await _finishOnboarding();
  }

  Future<void> _finishOnboarding() async {
    final name = _nameController.text.trim();
    setState(() => _isSaving = true);
    final existing = widget.initialProfile;
    final profile = (existing != null)
        ? existing.copyWith(
            name: name.isEmpty ? existing.name : name,
            profession: _selectedProfession ?? existing.profession,
            experienceLevel: _selectedLevel ?? existing.experienceLevel,
            dailyGoal: _selectedGoal ?? existing.dailyGoal,
            characterId: _starterCharacterId,
          )
        : UserProfile(
            email: widget.email,
            password: widget.password,
            name: name.isEmpty ? InitialData.defaultUserName : name,
            profession: _selectedProfession ?? CareerProfession.uiux,
            experienceLevel: _selectedLevel ?? ExperienceLevel.beginner,
            dailyGoal: _selectedGoal ?? DailyStudyGoal.regular,
            characterId: _starterCharacterId,
            coins: UserProfile.starterCoins,
            unlockedCharacterIds: const [UserProfile.starterCharacterId],
          );
    if (existing == null && widget.email.isNotEmpty) {
      await _storage.registerAccount(profile);
    } else {
      await _storage.saveProfile(profile);
    }

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => HomeScreen(initialProfile: profile)),
    );
  }

  Color _accentFor(CareerProfession prof) {
    switch (prof) {
      case CareerProfession.webDev:
        return const Color(0xFF0284C7);
      case CareerProfession.mobileDev:
        return const Color(0xFF10B981);
      case CareerProfession.gameDev:
        return const Color(0xFF7C3AED);
      case CareerProfession.dataAnalyst:
        return const Color(0xFFF59E0B);
      case CareerProfession.uiux:
        return const Color(0xFFEC4899);
    }
  }

  Color _lipFor(CareerProfession prof) {
    switch (prof) {
      case CareerProfession.webDev:
        return const Color(0xFF075985);
      case CareerProfession.mobileDev:
        return const Color(0xFF047857);
      case CareerProfession.gameDev:
        return const Color(0xFF5B21B6);
      case CareerProfession.dataAnalyst:
        return const Color(0xFFB45309);
      case CareerProfession.uiux:
        return const Color(0xFF9D174D);
    }
  }

  Future<void> _showLockedHeroWarning(CharacterOption hero) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: const Color(0xFFFFFDF9),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: const [
              BoxShadow(
                color: GamePalette.navyOutline,
                offset: Offset(0, 7),
                blurRadius: 0,
              ),
              BoxShadow(
                color: Color(0x55000000),
                offset: Offset(0, 12),
                blurRadius: 24,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 8,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [GamePalette.goldBright, GamePalette.newOrangeTop],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 104,
                          height: 104,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFEDE9FE),
                            border: Border.all(
                              color: GamePalette.goldBright,
                              width: 3,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: GamePalette.goldLip,
                                offset: Offset(0, 4),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                        ),
                        Opacity(
                          opacity: 0.42,
                          child: IllustratedCharacter(
                            characterId: hero.id,
                            level: 1,
                            size: 78,
                          ),
                        ),
                        Positioned(
                          right: 1,
                          bottom: 1,
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: GamePalette.navyPill,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 2.5,
                              ),
                            ),
                            child: const Icon(
                              Icons.lock_rounded,
                              size: 18,
                              color: GamePalette.goldBright,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const GameStrokeText(
                      'HERO TERKUNCI!',
                      fontSize: 22,
                      fillColor: GamePalette.goldBright,
                      strokeColor: GamePalette.navyDeep,
                      strokeWidth: 4,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${hero.name} · ${hero.trait}',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: GamePalette.navyDeep,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3B0),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: GamePalette.goldFace,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.monetization_on_rounded,
                            color: Color(0xFF9A5700),
                            size: 21,
                          ),
                          const SizedBox(width: 7),
                          Text(
                            '${hero.price} KOIN UNTUK MEMBUKA',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF6B3100),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Hero ini belum bisa dipakai. Kumpulkan koin dari misi, lalu buka ${hero.name} di Toko.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF475569),
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 16),
                    GameGlossyButton.purple(
                      label: 'PAKAI ELF GRATIS',
                      icon: Icons.sports_martial_arts_rounded,
                      fontSize: 13,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      onPressed: () {
                        setState(
                          () => _starterCharacterId =
                              UserProfile.starterCharacterId,
                        );
                        Navigator.of(dialogContext).pop();
                      },
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: Text(
                        'NANTI DULU',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: GamePalette.navyPill,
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final questionIndex = (_step - 1).clamp(1, _totalQuestionSteps);

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/arena_1.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  Container(color: const Color(0xFF3B82F6)),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.5, 1.0],
                  colors: [
                    const Color(0xFF6941E2).withValues(alpha: 0.76),
                    const Color(0xFF366BE5).withValues(alpha: 0.78),
                    const Color(0xFF04D6D3).withValues(alpha: 0.62),
                  ],
                ),
              ),
            ),
          ),
          // Softly blurred twinkling stars spread top-to-bottom at subtle opacity
          Positioned.fill(
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.55,
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: 1.8, sigmaY: 1.8),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      SvgPicture.asset(
                        'assets/images/splash/onboarding_stars.svg',
                        fit: BoxFit.cover,
                      ),
                      Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.diagonal3Values(-1.0, -1.0, 1.0),
                        child: SvgPicture.asset(
                          'assets/images/splash/onboarding_stars.svg',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Stack(
              children: [
                Column(
                  children: [
                    if (_isQuestionStep)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                        child: Row(
                          children: [
                            _GameBackButton(onTap: _onBack),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Container(
                                height: 18,
                                padding: const EdgeInsets.all(1.4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF281759)
                                      .withValues(alpha: 0.88),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 1.6,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.25),
                                      offset: const Offset(0, 2),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                                child: LayoutBuilder(
                                  builder: (context, constraints) {
                                    final frac =
                                        (questionIndex / _totalQuestionSteps)
                                            .clamp(0.0, 1.0);
                                    return Align(
                                      alignment: Alignment.centerLeft,
                                      child: AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 280,
                                        ),
                                        curve: Curves.easeOutCubic,
                                        width: constraints.maxWidth * frac,
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            begin: Alignment.centerLeft,
                                            end: Alignment.centerRight,
                                            stops: [0.0, 0.48, 1.0],
                                            colors: [
                                              Color(0xFF6941E2),
                                              Color(0xFF366BE5),
                                              Color(0xFF04D6D3),
                                            ],
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            GameStrokeText(
                              '${questionIndex.toString().padLeft(2, '0')}/0$_totalQuestionSteps',
                              fontSize: 14,
                              fillColor: GamePalette.goldBright,
                              strokeColor: GamePalette.navyDeep,
                              strokeWidth: 3.5,
                            ),
                          ],
                        ),
                      )
                    else if ((_step == 1 || _step == 6) &&
                        !widget.showWelcomeOnly)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _GameBackButton(onTap: _onBack),
                        ),
                      )
                    else
                      const SizedBox(height: 18),

                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 260),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, anim) {
                          return FadeTransition(
                            opacity: anim,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0.04, 0),
                                end: Offset.zero,
                              ).animate(anim),
                              child: child,
                            ),
                          );
                        },
                        child: _buildCurrentStep(),
                      ),
                    ),
                  ],
                ),

                // Smooth edge-to-edge bottom CTA overlay (clears home indicator)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: EdgeInsets.fromLTRB(
                      18,
                      26,
                      18,
                      MediaQuery.paddingOf(context).bottom + 14,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0xFF0A1426).withValues(alpha: 0.0),
                          const Color(0xFF0A1426).withValues(alpha: 0.52),
                        ],
                      ),
                    ),
                    child: _step == 6
                        ? GameGlossyButton.gold(
                            label: _isSaving ? 'MENYIAPKAN...' : _buttonLabel,
                            fontSize: 16,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 14,
                            ),
                            onPressed: _isSaving ? null : _onNext,
                          )
                        : Opacity(
                            opacity: _canProceed ? 1.0 : 0.48,
                            child: GameGlossyButton.purple(
                              label: _buttonLabel,
                              fontSize: 15.5,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 14,
                              ),
                              onPressed: _canProceed ? _onNext : null,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_step) {
      case 0:
        return _buildCenteredMascotStep(
          key: const ValueKey('intro_1'),
          characterId: 0,
          heading: 'SELAMAT DATANG!',
          message: 'Hai! Aku Questy, pemandu kariermu di Questify!',
          subtitle: 'Yuk siapkan jalur petualangan IT sesuai gayamu.',
        );
      case 1:
        return _buildCenteredMascotStep(
          key: const ValueKey('intro_2'),
          characterId: _starterCharacterId,
          heading: '4 LANGKAH SINGKAT',
          message: 'Cuma 4 pertanyaan singkat sebelum misi pertamamu!',
          subtitle: 'Tenang, semua pilihan bisa kamu ubah kapan saja.',
        );
      case 2:
        return _buildProfessionStep();
      case 3:
        return _buildLevelStep();
      case 4:
        return _buildGoalStep();
      case 5:
        return _buildProfileHeroStep();
      case 6:
        final displayName = _nameController.text.trim().isEmpty
            ? 'Petualang'
            : _nameController.text.trim();
        final profTitle =
            _selectedProfession?.title ?? CareerProfession.uiux.title;
        final levelTitle =
            _selectedLevel?.title ?? ExperienceLevel.beginner.title;
        final goalText =
            _selectedGoal?.durationLabel ??
            DailyStudyGoal.regular.durationLabel;
        final message = widget.showWelcomeOnly
            ? 'Selamat datang, $displayName! Yuk mulai petualanganmu!'
            : 'Mantap, $displayName! Jalur $profTitle ($levelTitle • $goalText) sudah menantimu!';
        return _buildCenteredMascotStep(
          key: const ValueKey('outro_ready'),
          characterId: _starterCharacterId,
          heading: 'SEMUA SIAP!',
          message: message,
          subtitle: 'Dapatkan koin dari tiap misi untuk membuka semua 9 hero.',
          showSummaryChips: true,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildCenteredMascotStep({
    required Key key,
    required int characterId,
    required String heading,
    required String message,
    required String subtitle,
    bool showSummaryChips = false,
  }) {
    return Center(
      key: key,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 124),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              heading,
              textAlign: TextAlign.center,
              style: GoogleFonts.jomhuria(
                fontSize: 64,
                fontWeight: FontWeight.w400,
                height: 0.85,
                letterSpacing: 1.8,
                color: GamePalette.goldBright,
                shadows: const [
                  Shadow(
                    color: Color(0x66441A02),
                    offset: Offset(0, 3),
                    blurRadius: 8,
                  ),
                  Shadow(
                    color: Color(0x45FFE54C),
                    offset: Offset(0, 0),
                    blurRadius: 16,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            TypingSpeechBubble(
              key: ValueKey('bubble_$message'),
              text: message,
              tailDirection: BubbleTailDirection.bottom,
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFDF9).withValues(alpha: 0.94),
                shape: BoxShape.circle,
                border: Border.all(
                  color: GamePalette.goldBright,
                  width: 3.5,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: GamePalette.goldLip,
                    offset: Offset(0, 6),
                    blurRadius: 0,
                  ),
                  BoxShadow(
                    color: Color(0x55000000),
                    offset: Offset(0, 14),
                    blurRadius: 24,
                  ),
                ],
              ),
              child: IllustratedCharacter(
                characterId: characterId,
                level: 2,
                size: 128,
              ),
            ),
            if (showSummaryChips) ...[
              const SizedBox(height: 22),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  _GameSummaryChip(
                    icon: Icons.work_rounded,
                    label: _selectedProfession?.badgeLabel ?? 'UI/UX',
                  ),
                  _GameSummaryChip(
                    icon: Icons.trending_up_rounded,
                    label: _selectedLevel?.title ?? 'Menengah',
                  ),
                  _GameSummaryChip(
                    icon: Icons.schedule_rounded,
                    label: _selectedGoal?.durationLabel ?? '10 menit / hari',
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPromptHeader({
    required int characterId,
    required String prompt,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFDF9),
            shape: BoxShape.circle,
            border: Border.all(color: GamePalette.goldBright, width: 2.5),
            boxShadow: const [
              BoxShadow(
                color: GamePalette.goldLip,
                offset: Offset(0, 3),
                blurRadius: 0,
              ),
            ],
          ),
          child: IllustratedCharacter(
            characterId: characterId,
            level: 2,
            size: 56,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TypingSpeechBubble(
            key: ValueKey('prompt_$prompt'),
            text: prompt,
            tailDirection: BubbleTailDirection.left,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.1,
        color: GamePalette.goldBright,
        shadows: const [
          Shadow(
            color: GamePalette.navyDeep,
            offset: Offset(0, 1.5),
            blurRadius: 0,
          ),
        ],
      ),
    );
  }

  Widget _buildOptionCard({
    required bool isSelected,
    required VoidCallback onTap,
    required Widget child,
    Color? selectedBorder,
    Color? selectedLip,
  }) {
    final borderCol = isSelected
        ? (selectedBorder ?? GamePalette.goldBright)
        : Colors.white;
    final lipCol = isSelected
        ? (selectedLip ?? GamePalette.goldLip)
        : const Color(0xFFCBD5E1);
    final bgCol = isSelected
        ? const Color(0xFFFFFBEB)
        : const Color(0xFFFFFDF9);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bgCol,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: borderCol,
            width: isSelected ? 3 : 2,
          ),
          boxShadow: [
            BoxShadow(
              color: lipCol,
              offset: const Offset(0, 4.5),
              blurRadius: 0,
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.14),
              offset: const Offset(0, 8),
              blurRadius: 14,
            ),
          ],
        ),
        child: child,
      ),
    );
  }

  Widget _buildProfessionStep() {
    return ListView(
      key: const ValueKey('step_profession'),
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 128),
      children: [
        _buildPromptHeader(
          characterId: 0,
          prompt: 'Profesi IT mana yang ingin kamu kuasai?',
        ),
        const SizedBox(height: 18),
        _buildSectionLabel('PILIH SATU JALUR'),
        const SizedBox(height: 10),
        ...CareerProfession.availableProfessions.map((prof) {
          final isSelected = prof == _selectedProfession;
          final accent = _accentFor(prof);
          final lip = _lipFor(prof);
          return _buildOptionCard(
            isSelected: isSelected,
            selectedBorder: accent,
            selectedLip: lip,
            onTap: () => setState(() => _selectedProfession = prof),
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
                        style: GoogleFonts.poppins(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w600,
                          color: GamePalette.navyDeep,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        prof.tagline,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF475569),
                          height: 1.32,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  isSelected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: isSelected ? accent : const Color(0xFF94A3B8),
                  size: 26,
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildLevelStep() {
    final profTitle = _selectedProfession?.title ?? 'bidang IT';
    const levelIcons = <ExperienceLevel, IconData>{
      ExperienceLevel.newbie: Icons.eco_rounded,
      ExperienceLevel.beginner: Icons.auto_stories_rounded,
      ExperienceLevel.intermediate: Icons.rocket_launch_rounded,
      ExperienceLevel.jobReady: Icons.workspace_premium_rounded,
    };

    return ListView(
      key: const ValueKey('step_level'),
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 128),
      children: [
        _buildPromptHeader(
          characterId: 1,
          prompt: 'Sejauh mana pengalamanmu di $profTitle?',
        ),
        const SizedBox(height: 18),
        _buildSectionLabel('TINGKAT SAAT INI'),
        const SizedBox(height: 10),
        ...ExperienceLevel.values.asMap().entries.map((entry) {
          final index = entry.key;
          final level = entry.value;
          final isSelected = level == _selectedLevel;
          return _buildOptionCard(
            isSelected: isSelected,
            selectedBorder: GamePalette.goldBright,
            selectedLip: GamePalette.goldLip,
            onTap: () => setState(() => _selectedLevel = level),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? const LinearGradient(
                            colors: [
                              GamePalette.goldBright,
                              GamePalette.goldFace,
                            ],
                          )
                        : const LinearGradient(
                            colors: [Color(0xFFE0E7FF), Color(0xFFC7D2FE)],
                          ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFF93C5FD),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    levelIcons[level] ?? Icons.star_rounded,
                    color: isSelected
                        ? const Color(0xFF6B3100)
                        : GamePalette.navyPill,
                    size: 23,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        level.title,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: GamePalette.navyDeep,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        level.subtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(4, (barIdx) {
                    final filled = barIdx <= index;
                    return Container(
                      width: 4.5,
                      height: 9.0 + barIdx * 4.5,
                      margin: const EdgeInsets.only(left: 2.5),
                      decoration: BoxDecoration(
                        color: filled
                            ? (isSelected
                                  ? GamePalette.goldLip
                                  : GamePalette.skyPlusFace)
                            : const Color(0xFFCBD5E1),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    );
                  }),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildGoalStep() {
    return ListView(
      key: const ValueKey('step_goal'),
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 128),
      children: [
        _buildPromptHeader(
          characterId: 6,
          prompt: 'Seberapa sering kamu ingin belajar di Questify?',
        ),
        const SizedBox(height: 18),
        _buildSectionLabel('TARGET BELAJAR HARIAN'),
        const SizedBox(height: 10),
        ...DailyStudyGoal.values.map((goal) {
          final isSelected = goal == _selectedGoal;
          return _buildOptionCard(
            isSelected: isSelected,
            selectedBorder: const Color(0xFF22C55E),
            selectedLip: const Color(0xFF15803D),
            onTap: () => setState(() => _selectedGoal = goal),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      goal.durationLabel,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        color: GamePalette.navyDeep,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF22C55E)
                          : const Color(0xFFE0E7FF),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      goal.paceLabel,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? Colors.white
                            : GamePalette.navyPill,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: GamePalette.navyDeep.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: GamePalette.goldBright.withValues(alpha: 0.85),
              width: 1.8,
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.lightbulb_rounded,
                color: GamePalette.goldBright,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Konsisten beberapa menit setiap hari jauh lebih efektif untuk menjaga streak dan koinmu!',
                  style: GoogleFonts.poppins(
                    fontSize: 12.2,
                    fontWeight: FontWeight.w700,
                    color: Colors.white.withValues(alpha: 0.94),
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

  Widget _buildProfileHeroStep() {
    return ListView(
      key: const ValueKey('step_account'),
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 128),
      children: [
        _buildPromptHeader(
          characterId: _starterCharacterId,
          prompt: 'Terakhir! Siapa nama panggilanmu, Petualang?',
        ),
        const SizedBox(height: 18),
        _buildSectionLabel('NAMA PANGGILAN'),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(
                color: GamePalette.goldLip,
                offset: Offset(0, 4),
                blurRadius: 0,
              ),
            ],
          ),
          child: TextField(
            controller: _nameController,
            onChanged: (_) {
              setState(() {
                if (_nameError != null) _nameError = null;
              });
            },
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              color: GamePalette.navyDeep,
            ),
            decoration: InputDecoration(
              hintText: 'Contoh: Petualang',
              hintStyle: GoogleFonts.poppins(
                fontSize: 14.5,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF94A3B8),
              ),
              errorText: _nameError,
              filled: true,
              fillColor: const Color(0xFFFFFDF9),
              prefixIcon: const Icon(
                Icons.person_rounded,
                color: GamePalette.skyPlusFace,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(
                  color: GamePalette.skyPlusFace,
                  width: 2.2,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(
                  color: Colors.white,
                  width: 2.2,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(
                  color: GamePalette.goldBright,
                  width: 2.6,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildSectionLabel('KOLEKSI HERO QUESTIFY'),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: GamePalette.navyPill,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Text(
                '${InitialData.characterOptions.length} HERO',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: GamePalette.goldBright,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Mulai gratis dengan Elf, lalu kumpulkan koin untuk membuka hero lain di Toko!',
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Colors.white.withValues(alpha: 0.9),
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 330;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 12,
                crossAxisSpacing: 10,
                childAspectRatio: isNarrow ? 0.78 : 0.84,
              ),
              itemCount: InitialData.characterOptions.length,
              itemBuilder: (context, index) {
                final option = InitialData.characterOptions[index];
                final isStarter = option.id == UserProfile.starterCharacterId;
                return GestureDetector(
                  onTap: () {
                    if (!isStarter) {
                      _showLockedHeroWarning(option);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isStarter
                          ? const Color(0xFFFFFBEB)
                          : const Color(0xFFFFFDF9).withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isStarter
                            ? GamePalette.goldBright
                            : Colors.white,
                        width: isStarter ? 2.8 : 1.8,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: isStarter
                              ? GamePalette.goldLip
                              : const Color(0xFF94A3B8),
                          offset: const Offset(0, 4),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Opacity(
                              opacity: isStarter ? 1.0 : 0.55,
                              child: IllustratedCharacter(
                                characterId: option.id,
                                level: 1,
                                size: isNarrow ? 44 : 50,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              option.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: GamePalette.navyDeep,
                              ),
                            ),
                            Text(
                              isStarter ? 'GRATIS' : '🪙 ${option.price}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 10.2,
                                fontWeight: FontWeight.w600,
                                color: isStarter
                                    ? const Color(0xFF15803D)
                                    : const Color(0xFF64748B),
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
                              size: 14,
                              color: Color(0xFF64748B),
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

class _GameBackButton extends StatelessWidget {
  final VoidCallback onTap;

  const _GameBackButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: GamePalette.navyPill,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: const [
            BoxShadow(
              color: GamePalette.navyOutline,
              offset: Offset(0, 3),
              blurRadius: 0,
            ),
          ],
        ),
        child: const Icon(
          Icons.arrow_back_rounded,
          color: Colors.white,
          size: 22,
        ),
      ),
    );
  }
}

class _GameSummaryChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _GameSummaryChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF9),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: GamePalette.goldBright, width: 2),
        boxShadow: const [
          BoxShadow(
            color: GamePalette.goldLip,
            offset: Offset(0, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: GamePalette.eventPurpleBot),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: GamePalette.navyDeep,
            ),
          ),
        ],
      ),
    );
  }
}
