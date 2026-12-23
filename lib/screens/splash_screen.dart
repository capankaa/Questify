import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/storage_service.dart';
import '../theme/app_colors.dart';
import 'home_screen.dart';
import 'onboarding_screen.dart';

class _CharacterLayerSpec {
  final String assetPath;
  final double x;
  final double y;
  final double width;
  final double height;
  final double intervalStart;
  final double intervalEnd;
  final Offset enterOffset;
  final double rotation;
  final double bobAmplitude;
  final double bobPhase;

  const _CharacterLayerSpec({
    required this.assetPath,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.intervalStart,
    required this.intervalEnd,
    required this.enterOffset,
    this.rotation = 0.0,
    this.bobAmplitude = 3.5,
    this.bobPhase = 0,
  });
}

class SplashScreen extends StatefulWidget {
  final Duration delay;

  const SplashScreen({
    super.key,
    this.delay = const Duration(milliseconds: 6500),
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Normalized cluster box (Group 17 in Figma spans x: 12..387, y: 295..669)
  static const double _clusterWidth = 375;
  static const double _clusterHeight = 375;
  static const double _clusterOriginX = 12;
  static const double _clusterOriginY = 295;

  // Exact 8-character back-to-front pyramid matching reference sizes, overlap & tilts
  static const List<_CharacterLayerSpec> _backCharacters = [
    // 1. Back top center: Ninja (lifted higher above Wizard & Witch)
    _CharacterLayerSpec(
      assetPath: 'assets/images/splash/hero_ninja.png',
      x: 131.0,
      y: 292.0,
      width: 136.0,
      height: 137.0,
      intervalStart: 0.22,
      intervalEnd: 0.58,
      enterOffset: Offset(0, -40),
      rotation: 0.0,
      bobAmplitude: 2.6,
      bobPhase: 0.2,
    ),
    // 2. Far-left peeking: Hooded Rogue (smaller & tucked lower behind Cleric hood)
    _CharacterLayerSpec(
      assetPath: 'assets/images/splash/hero_rogue.png',
      x: 44.0,
      y: 382.0,
      width: 74.0,
      height: 93.0,
      intervalStart: 0.36,
      intervalEnd: 0.72,
      enterOffset: Offset(-40, 12),
      rotation: -0.14,
      bobAmplitude: 2.2,
      bobPhase: 1.9,
    ),
    // 3. Far-right peeking: Elf Archer (smaller, tilted right)
    _CharacterLayerSpec(
      assetPath: 'assets/images/splash/hero_elf.png',
      x: 280.0,
      y: 382.0,
      width: 86.0,
      height: 102.0,
      intervalStart: 0.38,
      intervalEnd: 0.74,
      enterOffset: Offset(40, 12),
      rotation: 0.18,
      bobAmplitude: 2.2,
      bobPhase: 2.8,
    ),
    // 4. Mid-back left: Wizard (shifted up -16 together with Ninja & Witch)
    _CharacterLayerSpec(
      assetPath: 'assets/images/splash/hero_wizard.png',
      x: 96.0,
      y: 350.0,
      width: 112.0,
      height: 139.0,
      intervalStart: 0.28,
      intervalEnd: 0.64,
      enterOffset: Offset(-38, 14),
      rotation: -0.16,
      bobAmplitude: 2.6,
      bobPhase: 1.1,
    ),
    // 5. Mid-back right: Witch / Mage (nudged slightly right)
    _CharacterLayerSpec(
      assetPath: 'assets/images/splash/hero_witch.png',
      x: 194.0,
      y: 340.0,
      width: 122.0,
      height: 126.0,
      intervalStart: 0.30,
      intervalEnd: 0.66,
      enterOffset: Offset(38, 14),
      rotation: 0.14,
      bobAmplitude: 2.6,
      bobPhase: 3.4,
    ),
    // 6. Front left (grounded, slightly smaller, straight)
    _CharacterLayerSpec(
      assetPath: 'assets/images/splash/hero_cleric.png',
      x: 34.0,
      y: 446.0,
      width: 132.0,
      height: 152.0,
      intervalStart: 0.40,
      intervalEnd: 0.76,
      enterOffset: Offset(-36, 30),
      rotation: 0.0,
      bobAmplitude: 0.0,
      bobPhase: 0.0,
    ),
    // 7. Front right (grounded, slightly smaller, straight)
    _CharacterLayerSpec(
      assetPath: 'assets/images/splash/hero_pirate.png',
      x: 242.0,
      y: 448.0,
      width: 124.0,
      height: 144.0,
      intervalStart: 0.42,
      intervalEnd: 0.78,
      enterOffset: Offset(36, 30),
      rotation: 0.0,
      bobAmplitude: 0.0,
      bobPhase: 0.0,
    ),
  ];

  // 8. Center foreground hero (topmost, grounded with shadow): Silver Knight
  static const _CharacterLayerSpec _heroKnight = _CharacterLayerSpec(
    assetPath: 'assets/images/splash/hero_knight.png',
    x: 99.0,
    y: 406.0,
    width: 198.0,
    height: 240.0,
    intervalStart: 0.14,
    intervalEnd: 0.56,
    enterOffset: Offset(0, 62),
    rotation: 0.0,
    bobAmplitude: 0.0,
    bobPhase: 0.0,
  );

  late final AnimationController _introController;
  late final AnimationController _idleController;
  late final AnimationController _progressController;
  late final Animation<double> _progressAnim;
  bool _loadingComplete = false;
  bool _isNavigating = false;
  bool _reducedMotion = false;
  bool _controllersStarted = false;

  @override
  void initState() {
    super.initState();
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    );
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
    _progressController = AnimationController(
      vsync: this,
      duration: widget.delay,
    )..addStatusListener(_onProgressStatusChanged);

    // Game-style realistic pacing with brief pauses around 50% and 74%
    _progressAnim = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 0.48).chain(
          CurveTween(curve: Curves.easeOutCubic),
        ),
        weight: 22,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.48, end: 0.52).chain(
          CurveTween(curve: Curves.easeInOutSine),
        ),
        weight: 14,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.52, end: 0.74).chain(
          CurveTween(curve: Curves.easeInOutCubic),
        ),
        weight: 16,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.74, end: 0.77).chain(
          CurveTween(curve: Curves.easeInOutSine),
        ),
        weight: 16,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.77, end: 0.95).chain(
          CurveTween(curve: Curves.easeOutQuart),
        ),
        weight: 18,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.95, end: 1.0).chain(
          CurveTween(curve: Curves.easeOutSine),
        ),
        weight: 14,
      ),
    ]).animate(_progressController);
  }

  void _onProgressStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted && !_loadingComplete) {
      Future<void>.delayed(const Duration(milliseconds: 280), () {
        if (mounted && !_loadingComplete) {
          setState(() => _loadingComplete = true);
        }
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disable = MediaQuery.disableAnimationsOf(context);
    if (_controllersStarted && disable == _reducedMotion) return;
    _reducedMotion = disable;
    _controllersStarted = true;

    if (_reducedMotion) {
      _introController.value = 1.0;
      _idleController.stop();
      _idleController.value = 0.0;
      _progressController.value = 1.0;
      _loadingComplete = true;
    } else {
      if (!_introController.isAnimating && _introController.value == 0) {
        _introController.forward();
      }
      if (!_idleController.isAnimating) {
        _idleController.repeat();
      }
      if (!_progressController.isAnimating && _progressController.value == 0) {
        _progressController.forward();
      }
    }
  }

  Future<void> _onPlayPressed() async {
    if (_isNavigating) return;
    setState(() => _isNavigating = true);

    final profile = await StorageService().loadProfile();
    if (!mounted) return;

    final Widget destination = profile == null
        ? const OnboardingScreen()
        : HomeScreen(initialProfile: profile);

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, _, _) => destination,
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 420),
      ),
    );
  }

  @override
  void dispose() {
    _progressController.removeStatusListener(_onProgressStatusChanged);
    _introController.dispose();
    _idleController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  Widget _buildAnimatedCharacter(
    _CharacterLayerSpec spec, {
    bool isHero = false,
  }) {
    final enterCurve = CurvedAnimation(
      parent: _introController,
      curve: Interval(
        spec.intervalStart,
        spec.intervalEnd,
        curve: Curves.easeOutBack,
      ),
    );
    final fadeCurve = CurvedAnimation(
      parent: _introController,
      curve: Interval(
        spec.intervalStart,
        (spec.intervalStart + 0.20).clamp(0.0, 1.0),
        curve: Curves.easeOut,
      ),
    );

    Widget img = Image.asset(
      spec.assetPath,
      width: spec.width,
      height: spec.height,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
    );

    if (isHero) {
      img = Hero(tag: 'mascot_hero', child: img);
    }

    return Positioned(
      left: spec.x - _clusterOriginX,
      top: spec.y - _clusterOriginY,
      width: spec.width,
      height: spec.height,
      child: AnimatedBuilder(
        animation: Listenable.merge([_introController, _idleController]),
        builder: (context, child) {
          final enter = enterCurve.value;
          final inv = 1.0 - enter;
          final bob = _reducedMotion
              ? 0.0
              : math.sin(_idleController.value * 2 * math.pi + spec.bobPhase) *
                    spec.bobAmplitude;
          final offset = Offset(
            spec.enterOffset.dx * inv,
            spec.enterOffset.dy * inv + bob,
          );
          final scale = (isHero ? 0.50 : 0.62) + (isHero ? 0.50 : 0.38) * enter;
          return Opacity(
            opacity: fadeCurve.value.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: offset,
              child: Transform.rotate(
                angle: spec.rotation,
                alignment: Alignment.center,
                child: Transform.scale(
                  scale: scale,
                  alignment: Alignment.bottomCenter,
                  child: child,
                ),
              ),
            ),
          );
        },
        child: img,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final logoScale = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.48, curve: Curves.easeOutBack),
    );
    final logoFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.24, curve: Curves.easeOut),
    );
    final castleRise = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.05, 0.50, curve: Curves.easeOutCubic),
    );
    final propPop = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.56, 0.92, curve: Curves.easeOutBack),
    );
    final footerEnter = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.50, 0.88, curve: Curves.easeOutCubic),
    );

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final screenW = constraints.maxWidth;
          final screenH = constraints.maxHeight;
          final meadowHeight = (screenH * 0.34).clamp(190.0, 340.0);
          final castleHeight = (screenH * 0.19).clamp(115.0, 200.0);
          final propScale = (screenW / 393.0).clamp(0.75, 1.15);

          return Stack(
            fit: StackFit.expand,
            children: [
              // 1. Seamless full-bleed sky gradient using Questify brand palette
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppColors.skyGradient,
                ),
              ),
              // 2. Twinkling stars spread across the upper sky
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: screenH * 0.58,
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: Listenable.merge([
                      _introController,
                      _idleController,
                    ]),
                    builder: (context, child) {
                      final introAlpha = _introController.value.clamp(0.0, 1.0);
                      final twinkle = _reducedMotion
                          ? 1.0
                          : 0.72 +
                                0.28 *
                                    math.sin(
                                      _idleController.value * 2 * math.pi,
                                    );
                      return Opacity(
                        opacity: introAlpha * twinkle,
                        child: child,
                      );
                    },
                    child: Image.asset(
                      'assets/images/splash/stars.png',
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                    ),
                  ),
                ),
              ),
              // 2.5. Soft white glowing halos tucked BELOW castle & green meadow hill (matching Figma 4:768 & 4:769)
              Positioned(
                left: 0,
                right: 0,
                bottom: meadowHeight - (screenW * 0.28),
                height: screenW * 0.90,
                child: IgnorePointer(
                  child: Center(
                    child: AnimatedBuilder(
                      animation: Listenable.merge([
                        _introController,
                        _idleController,
                      ]),
                      builder: (context, _) {
                        final haloEnter = Curves.easeOutBack.transform(
                          (_introController.value * 1.4).clamp(0.0, 1.0),
                        );
                        final pulse = _reducedMotion
                            ? 1.0
                            : 1.0 +
                                  0.04 *
                                      math.sin(
                                        _idleController.value * 2 * math.pi,
                                      );
                        final outerSize = (screenW * 0.86).clamp(290.0, 360.0);
                        final innerSize = outerSize * (283.0 / 345.0);
                        return Transform.scale(
                          scale: haloEnter * pulse,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: outerSize,
                                height: outerSize,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.14),
                                ),
                              ),
                              Container(
                                width: innerSize,
                                height: innerSize,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.18),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              // 3. Castle silhouette rising gently behind the hill curve
              Positioned(
                left: 0,
                right: 0,
                bottom: meadowHeight - (castleHeight * 0.28),
                height: castleHeight,
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: castleRise,
                    builder: (context, child) {
                      return Opacity(
                        opacity: castleRise.value.clamp(0.0, 1.0),
                        child: Transform.translate(
                          offset: Offset(0, (1.0 - castleRise.value) * 32),
                          child: child,
                        ),
                      );
                    },
                    child: Image.asset(
                      'assets/images/splash/castle.png',
                      fit: BoxFit.cover,
                      alignment: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),
              // 4. Full-bleed green meadow hill anchored to bottom edge
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: meadowHeight,
                child: IgnorePointer(
                  child: Image.asset(
                    'assets/images/splash/meadow.png',
                    fit: BoxFit.fill,
                  ),
                ),
              ),
              // 5. Signpost (left) scaled more naturally on the hill
              Positioned(
                left: 14 * propScale,
                bottom: meadowHeight * 0.56,
                width: 65 * propScale,
                height: 73 * propScale,
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: propPop,
                    builder: (context, child) {
                      final s = propPop.value.clamp(0.0, 1.25);
                      return Opacity(
                        opacity: propPop.value.clamp(0.0, 1.0),
                        child: Transform.scale(
                          scale: s,
                          alignment: Alignment.bottomCenter,
                          child: child,
                        ),
                      );
                    },
                    child: Image.asset(
                      'assets/images/splash/signpost.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              // 6. Real Figma bush asset (10286964) anchored left (smaller, matching right bush) + tiny white flowers
              Positioned(
                left: -34 * propScale,
                bottom: meadowHeight * 0.44,
                width: 124 * propScale,
                height: 62 * propScale,
                child: IgnorePointer(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Image.asset(
                        'assets/images/splash/bush.png',
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                      ),
                      const Positioned(
                        right: 16,
                        bottom: -4,
                        width: 44,
                        height: 26,
                        child: CustomPaint(
                          painter: _FlowerPairPainter(isLeft: true),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // 7. Responsive 3-zone foreground layout
              SafeArea(
                child: Column(
                  children: [
                    // Top zone: Questify logo drops in with bounce & slight tilt settle
                    Expanded(
                      flex: 27,
                      child: Center(
                        child: AnimatedBuilder(
                          animation: Listenable.merge([
                            _introController,
                            _idleController,
                          ]),
                          builder: (context, child) {
                            final enter = logoScale.value;
                            final dropY = (1.0 - enter) * -36.0;
                            final tilt = (1.0 - enter.clamp(0.0, 1.0)) * -0.05;
                            final floatY = _reducedMotion
                                ? 0.0
                                : math.sin(
                                        _idleController.value * 2 * math.pi,
                                      ) *
                                      3.5;
                            return Opacity(
                              opacity: logoFade.value.clamp(0.0, 1.0),
                              child: Transform.translate(
                                offset: Offset(0, dropY + floatY),
                                child: Transform.rotate(
                                  angle: tilt,
                                  child: Transform.scale(
                                    scale: 0.65 + 0.35 * enter,
                                    child: child,
                                  ),
                                ),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: SizedBox(
                              width: (screenW * 0.96).clamp(320.0, 460.0),
                              child: Image.asset(
                                'assets/images/splash/logo_hd.png',
                                fit: BoxFit.contain,
                                filterQuality: FilterQuality.high,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Middle zone: 6 animated RPG characters tightly framed & grounded on the hill
                    Expanded(
                      flex: 55,
                      child: Align(
                        alignment: const Alignment(0, 0.56),
                        child: FittedBox(
                          fit: BoxFit.contain,
                          child: SizedBox(
                            width: _clusterWidth,
                            height: _clusterHeight,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                for (final spec in _backCharacters)
                                  _buildAnimatedCharacter(spec),
                                _buildAnimatedCharacter(
                                  _heroKnight,
                                  isHero: true,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Bottom zone: swaps smoothly from LOADING bar → PLAY button
                    Expanded(
                      flex: 18,
                      child: AnimatedBuilder(
                        animation: footerEnter,
                        builder: (context, child) {
                          return Opacity(
                            opacity: footerEnter.value.clamp(0.0, 1.0),
                            child: Transform.translate(
                              offset: Offset(
                                0,
                                (1.0 - footerEnter.value) * 20,
                              ),
                              child: child,
                            ),
                          );
                        },
                        child: Center(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 420),
                            switchInCurve: Curves.easeOutBack,
                            switchOutCurve: Curves.easeInCubic,
                            transitionBuilder: (child, animation) {
                              return FadeTransition(
                                opacity: animation,
                                child: ScaleTransition(
                                  scale: Tween<double>(
                                    begin: 0.78,
                                    end: 1.0,
                                  ).animate(animation),
                                  child: child,
                                ),
                              );
                            },
                            child: _loadingComplete
                                ? _QuestifyPlayButton(
                                    key: const ValueKey('play_button'),
                                    idleAnimation: _idleController,
                                    reducedMotion: _reducedMotion,
                                    isLoading: _isNavigating,
                                    onPressed: _onPlayPressed,
                                  )
                                : Column(
                                    key: const ValueKey('loading_bar'),
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      AnimatedBuilder(
                                        animation: _progressAnim,
                                        builder: (context, _) {
                                          final pct =
                                              (_progressAnim.value * 100)
                                                  .round()
                                                  .clamp(0, 100);
                                          return Text(
                                            'LOADING... $pct%',
                                            textAlign: TextAlign.center,
                                            style: GoogleFonts.fredoka(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 1.0,
                                              color: Colors.white,
                                              shadows: [
                                                Shadow(
                                                  color: Colors.black
                                                      .withValues(alpha: 0.28),
                                                  offset: const Offset(0, 2),
                                                  blurRadius: 4,
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                      const SizedBox(height: 10),
                                      AnimatedBuilder(
                                        animation: Listenable.merge([
                                          _progressAnim,
                                          _idleController,
                                        ]),
                                        builder: (context, _) {
                                          final barProgress = _progressAnim
                                              .value
                                              .clamp(0.06, 1.0);
                                          return _QuestifyProgressBar(
                                            width: (screenW * 0.68).clamp(
                                              215.0,
                                              296.0,
                                            ),
                                            progress: barProgress,
                                            sparklePhase: _reducedMotion
                                                ? 0.0
                                                : _idleController.value,
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // 8. Treasure chest placed IN FRONT of the Pirate character & shadow
              Positioned(
                right: 22 * propScale,
                bottom: meadowHeight * 0.80,
                width: 48 * propScale,
                height: 39 * propScale,
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: propPop,
                    builder: (context, child) {
                      final s = propPop.value.clamp(0.0, 1.25);
                      return Opacity(
                        opacity: propPop.value.clamp(0.0, 1.0),
                        child: Transform.scale(
                          scale: s,
                          alignment: Alignment.bottomCenter,
                          child: child,
                        ),
                      );
                    },
                    child: Image.asset(
                      'assets/images/splash/chest.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              // Right bush smaller & slightly higher, lightly touching the bottom-right corner of the chest
              Positioned(
                right: -46 * propScale,
                bottom: meadowHeight * 0.64,
                width: 128 * propScale,
                height: 64 * propScale,
                child: IgnorePointer(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Transform.flip(
                        flipX: true,
                        child: Image.asset(
                          'assets/images/splash/bush.png',
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                        ),
                      ),
                      const Positioned(
                        left: 14,
                        bottom: -6,
                        width: 44,
                        height: 28,
                        child: CustomPaint(
                          painter: _FlowerPairPainter(isLeft: false),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _QuestifyPlayButton extends StatefulWidget {
  final Animation<double> idleAnimation;
  final bool reducedMotion;
  final bool isLoading;
  final VoidCallback onPressed;

  const _QuestifyPlayButton({
    super.key,
    required this.idleAnimation,
    required this.reducedMotion,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  State<_QuestifyPlayButton> createState() => _QuestifyPlayButtonState();
}

class _QuestifyPlayButtonState extends State<_QuestifyPlayButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.idleAnimation,
      builder: (context, child) {
        final pulse = widget.reducedMotion || _pressed
            ? 1.0
            : 1.0 + 0.035 * math.sin(widget.idleAnimation.value * 2 * math.pi);
        return Transform.scale(scale: pulse, child: child);
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) {
            setState(() => _pressed = false);
            widget.onPressed();
          },
          onTapCancel: () => setState(() => _pressed = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 90),
            transform: Matrix4.translationValues(0, _pressed ? 4 : 0, 0),
            padding: const EdgeInsets.symmetric(horizontal: 42, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(36),
              border: Border.all(color: Colors.white, width: 3.5),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFFFF566),
                  Color(0xFFFCD21D),
                  Color(0xFFF59E0B),
                ],
              ),
              boxShadow: [
                // 3D arcade lip matching Questify logo crimson/brown outline
                BoxShadow(
                  color: const Color(0xFF9F1239),
                  offset: Offset(0, _pressed ? 2 : 6),
                  blurRadius: 0,
                ),
                // Outer soft glow
                BoxShadow(
                  color: const Color(0xFFFDE047).withValues(alpha: 0.48),
                  blurRadius: _pressed ? 10 : 20,
                  spreadRadius: _pressed ? 0 : 2,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.isLoading)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: Color(0xFF881337),
                    ),
                  )
                else
                  const Icon(
                    Icons.play_arrow_rounded,
                    size: 30,
                    color: Color(0xFF881337),
                  ),
                const SizedBox(width: 6),
                Text(
                  'PLAY',
                  style: GoogleFonts.fredoka(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.0,
                    color: const Color(0xFF881337),
                    shadows: [
                      Shadow(
                        color: Colors.white.withValues(alpha: 0.7),
                        offset: const Offset(0, 1.5),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuestifyProgressBar extends StatelessWidget {
  final double width;
  final double progress;
  final double sparklePhase;

  const _QuestifyProgressBar({
    required this.width,
    required this.progress,
    required this.sparklePhase,
  });

  @override
  Widget build(BuildContext context) {
    const double trackHeight = 20;
    const double borderWidth = 2.5;
    const double innerHeight = trackHeight - borderWidth * 2;
    final double innerMaxWidth = width - borderWidth * 2;
    final double fillWidth = (innerMaxWidth * progress).clamp(
      innerHeight,
      innerMaxWidth,
    );
    final double starCenterX = borderWidth + fillWidth - 4;
    final double starScale =
        0.90 + 0.22 * math.sin(sparklePhase * 4 * math.pi).abs();

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: width,
          height: trackHeight,
          decoration: BoxDecoration(
            color: const Color(0xFF155A38),
            borderRadius: BorderRadius.circular(trackHeight / 2),
            border: Border.all(color: Colors.white, width: borderWidth),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.24),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          alignment: Alignment.centerLeft,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(innerHeight / 2),
            child: SizedBox(
              width: fillWidth,
              height: innerHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFFFFF566),
                          Color(0xFFFCD21D),
                          Color(0xFFEBA800),
                        ],
                      ),
                    ),
                  ),
                  // Subtle glossy top highlight stripe
                  Align(
                    alignment: Alignment.topCenter,
                    child: Container(
                      height: innerHeight * 0.36,
                      color: Colors.white.withValues(alpha: 0.35),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: starCenterX - 12,
          top: -2,
          width: 24,
          height: 24,
          child: IgnorePointer(
            child: Transform.scale(
              scale: starScale,
              child: const CustomPaint(painter: _SparkleStarPainter()),
            ),
          ),
        ),
      ],
    );
  }
}

class _SparkleStarPainter extends CustomPainter {
  const _SparkleStarPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final outer = size.width * 0.48;
    final inner = size.width * 0.14;

    final path = Path()
      ..moveTo(cx, cy - outer)
      ..quadraticBezierTo(cx + inner * 0.4, cy - inner * 0.4, cx + outer, cy)
      ..quadraticBezierTo(cx + inner * 0.4, cy + inner * 0.4, cx, cy + outer)
      ..quadraticBezierTo(cx - inner * 0.4, cy + inner * 0.4, cx - outer, cy)
      ..quadraticBezierTo(cx - inner * 0.4, cy - inner * 0.4, cx, cy - outer)
      ..close();

    final glowPaint = Paint()
      ..color = const Color(0xFFFFF9C4).withValues(alpha: 0.78)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawPath(path, glowPaint);

    final fillPaint = Paint()..color = Colors.white;
    canvas.drawPath(path, fillPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FlowerPairPainter extends CustomPainter {
  final bool isLeft;

  const _FlowerPairPainter({required this.isLeft});

  @override
  void paint(Canvas canvas, Size size) {
    if (isLeft) {
      _drawFlower(
        canvas,
        const Offset(12, 16),
        petalColor: Colors.white,
        centerColor: const Color(0xFFFBBF24),
      );
      _drawFlower(
        canvas,
        const Offset(30, 12),
        petalColor: Colors.white,
        centerColor: const Color(0xFFFBBF24),
      );
    } else {
      _drawFlower(
        canvas,
        const Offset(14, 14),
        petalColor: const Color(0xFFFACC15),
        centerColor: const Color(0xFFEA580C),
      );
      _drawFlower(
        canvas,
        const Offset(32, 18),
        petalColor: const Color(0xFFFDE047),
        centerColor: const Color(0xFFEA580C),
      );
    }
  }

  void _drawFlower(
    Canvas canvas,
    Offset center, {
    required Color petalColor,
    required Color centerColor,
  }) {
    final petalPaint = Paint()..color = petalColor;
    for (var i = 0; i < 5; i++) {
      final angle = (i * 2 * math.pi) / 5;
      final dx = math.cos(angle) * 5.0;
      final dy = math.sin(angle) * 5.0;
      canvas.drawCircle(center.translate(dx, dy), 3.8, petalPaint);
    }
    canvas.drawCircle(center, 3.2, Paint()..color = centerColor);
  }

  @override
  bool shouldRepaint(covariant _FlowerPairPainter oldDelegate) =>
      oldDelegate.isLeft != isLeft;
}
