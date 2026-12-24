import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/user_profile.dart';
import '../services/storage_service.dart';
import '../theme/app_colors.dart';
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
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoginMode = true;
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final last = widget.lastProfile;
    if (last != null && last.email.isNotEmpty) {
      _emailController.text = last.email;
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
      profession: CareerProfession.webDev,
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
    final screenH = MediaQuery.sizeOf(context).height;
    final topPadding = MediaQuery.paddingOf(context).top;
    final headerHeight = (screenH * 0.34).clamp(210.0, 310.0);

    return Scaffold(
      backgroundColor: AppColors.violet,
      body: Stack(
        children: [
          // Adventure Map background tinted with the Questify Splash Palette
          Positioned.fill(
            child: Image.asset(
              'assets/images/arena_1.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(color: AppColors.violet),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.45, 1.0],
                  colors: [
                    AppColors.violet.withValues(alpha: 0.72),
                    AppColors.blue.withValues(alpha: 0.76),
                    AppColors.aqua.withValues(alpha: 0.58),
                  ],
                ),
              ),
            ),
          ),
          // Soft twinkling sparkles matching Splash Screen
          Positioned.fill(
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.65,
                child: Image.asset(
                  'assets/images/splash/stars.png',
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),

          SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Top area: Questify logo
                SizedBox(
                  height: headerHeight,
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      Positioned(
                        top: 18,
                        left: 24,
                        right: 24,
                        child: Center(
                          child: Image.asset(
                            'assets/images/splash/logo_hd.png',
                            width: 280,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => const GameStrokeText(
                              'QUESTIFY',
                              fontSize: 40,
                              fillColor: GamePalette.goldBright,
                              strokeColor: GamePalette.navyDeep,
                              strokeWidth: 6,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // White rounded bottom sheet panel matching mockup
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(36),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x281E1B4B),
                          blurRadius: 24,
                          offset: Offset(0, -6),
                        ),
                      ],
                    ),
                    child: SafeArea(
                      top: false,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(24, 48, 24, 20),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: constraints.maxHeight - 54,
                              ),
                              child: IntrinsicHeight(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    // Mode toggle (Masuk | Daftar Baru)
                                    Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: GamePalette.navyDeep,
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                          color: AppColors.blue,
                                          width: 2,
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
                                    const SizedBox(height: 22),

                                    // Email field
                                    TextField(
                                      controller: _emailController,
                                      keyboardType: TextInputType.emailAddress,
                                      style: GoogleFonts.poppins(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w400,
                                        color: AppColors.textPrimary,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: 'contoh@gmail.com',
                                        hintStyle: GoogleFonts.poppins(
                                          fontSize: 13.5,
                                          color: AppColors.textMuted,
                                        ),
                                        prefixIcon: const Icon(
                                          Icons.email_rounded,
                                          color: AppColors.blue,
                                        ),
                                        filled: true,
                                        fillColor: const Color(0xFFEDF4FF),
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 16,
                                              vertical: 14,
                                            ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          borderSide: const BorderSide(
                                            color: Color(0xFF93B8F7),
                                            width: 1.8,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          borderSide: const BorderSide(
                                            color: Color(0xFF93B8F7),
                                            width: 1.8,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          borderSide: const BorderSide(
                                            color: AppColors.blue,
                                            width: 2.2,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 16),

                                    // Password field
                                    TextField(
                                      controller: _passwordController,
                                      obscureText: _obscurePassword,
                                      style: GoogleFonts.poppins(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w400,
                                        color: AppColors.textPrimary,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: 'Kata Sandi',
                                        hintStyle: GoogleFonts.poppins(
                                          fontSize: 13.5,
                                          color: AppColors.textMuted,
                                        ),
                                        prefixIcon: const Icon(
                                          Icons.lock_rounded,
                                          color: AppColors.violet,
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
                                        fillColor: const Color(0xFFF3EEFF),
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 16,
                                              vertical: 14,
                                            ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          borderSide: const BorderSide(
                                            color: Color(0xFFBFA8F8),
                                            width: 1.8,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          borderSide: const BorderSide(
                                            color: Color(0xFFBFA8F8),
                                            width: 1.8,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          borderSide: const BorderSide(
                                            color: AppColors.violet,
                                            width: 2.2,
                                          ),
                                        ),
                                      ),
                                    ),

                                    if (_errorMessage != null) ...[
                                      const SizedBox(height: 12),
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: AppColors.redSoft,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          border: Border.all(
                                            color: AppColors.berry.withValues(
                                              alpha: 0.4,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          _errorMessage!,
                                          textAlign: TextAlign.center,
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.berry,
                                          ),
                                        ),
                                      ),
                                    ],

                                    const Spacer(),
                                    const SizedBox(height: 24),

                                    // Purple Gradient Primary CTA
                                    GameGlossyButton.purple(
                                      label: _isLoading
                                          ? 'TUNGGU SEBENTAR...'
                                          : _isLoginMode
                                          ? 'MASUK & MAIN!'
                                          : 'LANJUT PILIH HERO!',
                                      fontSize: 15.5,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 20,
                                        vertical: 14,
                                      ),
                                      onPressed: _isLoading ? null : _submit,
                                    ),
                                    const SizedBox(height: 10),

                                    // Yellow Gradient Secondary CTA (Demo)
                                    GameGlossyButton.gold(
                                      label: 'MAIN CEPAT (AKUN DEMO)',
                                      fontSize: 14,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 20,
                                        vertical: 13,
                                      ),
                                      onPressed: _isLoading ? null : _loginDemo,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Peeking Knight drawn IN FRONT of the white bottom-sheet edge
          Positioned(
            top: topPadding + headerHeight - 104,
            left: 0,
            right: 0,
            child: const IgnorePointer(
              child: Center(
                child: IllustratedCharacter(
                  characterId: 0,
                  size: 132,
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
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            gradient: active
                ? const LinearGradient(
                    colors: [AppColors.violet, AppColors.blue],
                  )
                : null,
            borderRadius: BorderRadius.circular(14),
            border: active
                ? Border.all(color: Colors.white, width: 1.5)
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              color: active ? Colors.white : Colors.white70,
            ),
          ),
        ),
      ),
    );
  }
}
