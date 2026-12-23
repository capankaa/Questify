import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/user_profile.dart';
import '../services/storage_service.dart';
import '../widgets/game_ui.dart';
import '../widgets/illustrated_character.dart';
import '../widgets/profession_illustration.dart';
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
          );
        }),
      ],
    );
  }

  Widget _buildAccountStep() {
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
            ],
          ),
        ),
      ],
    );
  }
}
