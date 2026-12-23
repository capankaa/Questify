import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/user_profile.dart';
import '../services/storage_service.dart';
import '../widgets/game_ui.dart';
import '../widgets/illustrated_character.dart';
import 'onboarding_screen.dart';

class AuthScreen extends StatefulWidget {
  final UserProfile? lastProfile;

  const AuthScreen({super.key, this.lastProfile});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final StorageService _storage = StorageService();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoginMode = true;
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (widget.lastProfile != null && widget.lastProfile!.email.isNotEmpty) {
      _emailController.text = widget.lastProfile!.email;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || !email.contains('@')) {
      setState(() => _errorMessage = 'Masukkan alamat email yang valid ya!');
      return;
    }
    if (password.length < 4) {
      setState(() => _errorMessage = 'Password minimal 4 karakter ya!');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    if (_isLoginMode) {
      final profile = await _storage.loginAccount(email, password);
      if (!mounted) return;
      setState(() => _isLoading = false);

      if (profile == null) {
        setState(
          () => _errorMessage =
              'Akun belum cocok. Coba Daftar dulu atau tekan Main Demo!',
        );
        return;
      }

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => OnboardingScreen(
            email: profile.email,
            password: profile.password,
            initialProfile: profile,
          ),
        ),
      );
    } else {
      final exists = await _storage.emailExists(email);
      if (!mounted) return;
      setState(() => _isLoading = false);

      if (exists) {
        setState(
          () => _errorMessage =
              'Email ini sudah terdaftar. Pindah ke tab Masuk ya!',
        );
        return;
      }

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => OnboardingScreen(email: email, password: password),
        ),
      );
    }
  }

  Future<void> _loginDemo() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    const demoEmail = 'demo@questify.app';
    UserProfile profile = const UserProfile(
      email: demoEmail,
      password: '123456',
      name: 'Petualang Cilik',
      profession: CareerProfession.programmer,
      characterId: 0,
      coins: 220,
      gems: 30,
      energy: 5,
      unlockedCharacterIds: [3, 0],
    );

    try {
      final existing = await _storage.loginAccount(demoEmail, '123456');
      if (existing != null) {
        profile = existing;
      } else {
        await _storage.saveProfile(profile);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Gagal memuat akun demo: $e';
      });
      return;
    }

    if (!mounted) return;
    setState(() => _isLoading = false);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => OnboardingScreen(
          email: profile.email,
          password: profile.password,
          initialProfile: profile,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Soft playful Adventure Map blurred background
          Positioned.fill(
            child: Image.asset(
              'assets/images/arena_1.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  Container(color: const Color(0xFF4F46E5)),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF3B82F6).withValues(alpha: 0.72),
                    const Color(0xFF1E1B4B).withValues(alpha: 0.78),
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Cute Peeking Chibi Mascot + Game Title
                    Image.asset(
                      'assets/images/splash/logo_hd.png',
                      width: 240,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const GameStrokeText(
                        'QUESTIFY',
                        fontSize: 36,
                        fillColor: GamePalette.goldBright,
                        strokeColor: GamePalette.navyDeep,
                        strokeWidth: 6,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Stack(
                      alignment: Alignment.bottomCenter,
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 46),
                          child: GameChunkyCard(
                            color: const Color(0xFFFFFDF9),
                            borderColor: GamePalette.goldBright,
                            lipColor: GamePalette.goldLip,
                            borderWidth: 3,
                            radius: 28,
                            padding: const EdgeInsets.fromLTRB(18, 42, 18, 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Playful Masuk / Daftar Toggle
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: GamePalette.navyDeep,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: GamePalette.navyRim,
                                      width: 1.8,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      _AuthModePill(
                                        label: 'Masuk',
                                        active: _isLoginMode,
                                        onTap: () => setState(() {
                                          _isLoginMode = true;
                                          _errorMessage = null;
                                        }),
                                      ),
                                      _AuthModePill(
                                        label: 'Daftar Baru',
                                        active: !_isLoginMode,
                                        onTap: () => setState(() {
                                          _isLoginMode = false;
                                          _errorMessage = null;
                                        }),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // Email input
                                TextField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  decoration: InputDecoration(
                                    hintText: 'Email Petualang',
                                    prefixIcon: const Icon(
                                      Icons.email_rounded,
                                      color: GamePalette.skyPlusFace,
                                    ),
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
                                const SizedBox(height: 12),

                                // Password input
                                TextField(
                                  controller: _passwordController,
                                  obscureText: _obscurePassword,
                                  decoration: InputDecoration(
                                    hintText: 'Kata Sandi',
                                    prefixIcon: const Icon(
                                      Icons.lock_rounded,
                                      color: GamePalette.eventPurpleBot,
                                    ),
                                    suffixIcon: IconButton(
                                      onPressed: () => setState(
                                        () => _obscurePassword =
                                            !_obscurePassword,
                                      ),
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_rounded
                                            : Icons.visibility_off_rounded,
                                        color: const Color(0xFF64748B),
                                      ),
                                    ),
                                    filled: true,
                                    fillColor: const Color(0xFFF5F3FF),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: const BorderSide(
                                        color: GamePalette.eventPurpleTop,
                                        width: 2,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFC4B5FD),
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                ),

                                if (_errorMessage != null) ...[
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFE4E6),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: GamePalette.coralFace,
                                      ),
                                    ),
                                    child: Text(
                                      _errorMessage!,
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.nunito(
                                        fontSize: 12.2,
                                        fontWeight: FontWeight.w800,
                                        color: const Color(0xFF9F1239),
                                      ),
                                    ),
                                  ),
                                ],

                                const SizedBox(height: 16),
                                GameGlossyButton(
                                  label: _isLoading
                                      ? 'TUNGGU SEBENTAR...'
                                      : _isLoginMode
                                      ? 'MASUK & MAIN!'
                                      : 'LANJUT PILIH HERO!',
                                  icon: _isLoginMode
                                      ? Icons.play_arrow_rounded
                                      : Icons.arrow_forward_rounded,
                                  fontSize: 16,
                                  onPressed: _isLoading ? null : _submit,
                                ),
                                const SizedBox(height: 8),
                                GameGlossyButton.gold(
                                  label: 'MAIN CEPAT (AKUN DEMO)',
                                  icon: Icons.bolt_rounded,
                                  fontSize: 13.5,
                                  onPressed: _isLoading ? null : _loginDemo,
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Peeking Hero Character sitting right on top of the login card!
                        const Positioned(
                          top: 0,
                          child: IllustratedCharacter(
                            characterId: 0,
                            size: 86,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthModePill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _AuthModePill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            gradient: active
                ? const LinearGradient(
                    colors: [GamePalette.skyPlusTop, GamePalette.skyPlusFace],
                  )
                : null,
            borderRadius: BorderRadius.circular(12),
            border: active
                ? Border.all(color: Colors.white, width: 1.5)
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.fredoka(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : Colors.white60,
            ),
          ),
        ),
      ),
    );
  }
}
