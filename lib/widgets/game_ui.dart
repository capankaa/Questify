import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Shared palette inspired directly by the glossy, cute, chunky mobile-game
/// aesthetic (BT21 Pop Star vibe) adapted for Questify's Adventure theme.
class GamePalette {
  static const Color navyDeep = Color(0xFF0A1426);
  static const Color navyPill = Color(0xFF152542);
  static const Color navyRim = Color(0xFF366BE5);
  static const Color navyOutline = Color(0xFF081020);

  // Core Questify Splash Palette (#6941E2, #366BE5, #04D6D3)
  static const Color tealTop = Color(0xFF04D6D3);
  static const Color tealFace = Color(0xFF04B8B5);
  static const Color tealLip = Color(0xFF027876);

  static const Color goldBright = Color(0xFFFFED59);
  static const Color goldFace = Color(0xFFFFC019);
  static const Color goldLip = Color(0xFF995900);

  static const Color skyPlusTop = Color(0xFF5E8BF2);
  static const Color skyPlusFace = Color(0xFF366BE5);
  static const Color skyPlusLip = Color(0xFF1F47AA);

  static const Color eventPurpleTop = Color(0xFF6941E2);
  static const Color eventPurpleBot = Color(0xFF366BE5);
  static const Color purpleLip = Color(0xFF3B1FA6);

  static const Color newOrangeTop = Color(0xFFFFC14D);
  static const Color newOrangeBot = Color(0xFFF26D16);

  static const Color coralTop = Color(0xFFFF7A9A);
  static const Color coralFace = Color(0xFFF43F68);
  static const Color coralLip = Color(0xFF9F1239);

  // Harmonized accents
  static const Color greenTop = Color(0xFFFFED59);
  static const Color greenFace = Color(0xFFFFC019);
  static const Color greenLip = Color(0xFF995900);

  static const Color starGold = Color(0xFFFFE54C);
  static const Color starGoldDark = Color(0xFFD97706);
  static const Color starEmpty = Color(0xFF334155);
}

/// Outlined chunky white game text with crisp dark drop stroke.
class GameStrokeText extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color fillColor;
  final Color strokeColor;
  final double strokeWidth;
  final FontWeight fontWeight;
  final TextAlign textAlign;
  final double letterSpacing;
  final int? maxLines;

  const GameStrokeText(
    this.text, {
    super.key,
    this.fontSize = 14,
    this.fillColor = Colors.white,
    this.strokeColor = GamePalette.navyDeep,
    this.strokeWidth = 3.0,
    this.fontWeight = FontWeight.w700,
    this.textAlign = TextAlign.center,
    this.letterSpacing = 0.2,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    final baseStyle = GoogleFonts.jomhuria(
      fontSize: fontSize * 1.92,
      fontWeight: FontWeight.w400,
      letterSpacing: letterSpacing + 0.8,
      height: 0.84,
    );
    return Stack(
      alignment: Alignment.center,
      children: [
        Text(
          text,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: maxLines != null ? TextOverflow.ellipsis : null,
          style: baseStyle.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = strokeWidth
              ..strokeJoin = StrokeJoin.round
              ..color = strokeColor,
          ),
        ),
        Text(
          text,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: maxLines != null ? TextOverflow.ellipsis : null,
          style: baseStyle.copyWith(color: fillColor),
        ),
      ],
    );
  }
}

/// Glossy top HUD bar matching the Figma `misi` frame:
/// Heart (Energy), Coin (Koin), XP (Poin/XP).
class GameTopHudBar extends StatelessWidget {
  final int energy;
  final int maxEnergy;
  final int gems;
  final int coins;
  final int? xp;
  final VoidCallback? onTapEnergy;
  final VoidCallback? onTapGems;
  final VoidCallback? onTapCoins;

  const GameTopHudBar({
    super.key,
    required this.energy,
    this.maxEnergy = 5,
    required this.gems,
    required this.coins,
    this.xp,
    this.onTapEnergy,
    this.onTapGems,
    this.onTapCoins,
  });

  String _formatNumber(int n) {
    final s = n.toString();
    if (s.length <= 3) return s;
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: 0.45),
            Colors.black.withValues(alpha: 0.0),
          ],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 10,
            child: _HudResourcePill(
              iconAsset: 'assets/images/misi/hud_heart.png',
              fallbackIcon: const _GlossyHeartBadge(),
              value: '$energy/$maxEnergy',
              onPlusTap: onTapEnergy,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 12,
            child: _HudResourcePill(
              iconAsset: 'assets/images/misi/hud_coin.png',
              fallbackIcon: const _GlossyCoinBadge(),
              value: _formatNumber(coins),
              onPlusTap: onTapCoins,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 10,
            child: _HudResourcePill(
              iconAsset: 'assets/images/misi/hud_xp.png',
              fallbackIcon: const _GlossyGemBadge(),
              value: _formatNumber(xp ?? gems),
              onPlusTap: onTapGems,
            ),
          ),
        ],
      ),
    );
  }
}

class _HudResourcePill extends StatelessWidget {
  final String iconAsset;
  final Widget fallbackIcon;
  final String value;
  final VoidCallback? onPlusTap;

  const _HudResourcePill({
    required this.iconAsset,
    required this.fallbackIcon,
    required this.value,
    this.onPlusTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPlusTap,
      child: SizedBox(
        height: 38,
        child: Stack(
          alignment: Alignment.centerLeft,
          clipBehavior: Clip.none,
          children: [
            // Dark purple-navy rounded pill behind 3D icon
            Positioned.fill(
              left: 14,
              top: 4,
              bottom: 4,
              child: Container(
                padding: const EdgeInsets.only(left: 20, right: 10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF3E3B6E), Color(0xFF23214A)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.88),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0A0B1E).withValues(alpha: 0.6),
                      offset: const Offset(0, 2.5),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      value,
                      style: GoogleFonts.poppins(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.2,
                        shadows: const [
                          Shadow(
                            color: Color(0xFF0A0B1E),
                            offset: Offset(0, 1.5),
                            blurRadius: 1,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Protruding 3D glossy resource emblem on the left
            SizedBox(
              width: 36,
              height: 36,
              child: Image.asset(
                iconAsset,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.medium,
                errorBuilder: (_, _, _) => fallbackIcon,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlossyHeartBadge extends StatelessWidget {
  const _GlossyHeartBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-0.3, -0.3),
          colors: [Color(0xFF9DFBFF), Color(0xFF00B8E6), Color(0xFF025A8C)],
        ),
        border: Border.all(color: Colors.white, width: 1.8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            offset: const Offset(0, 2),
            blurRadius: 3,
          ),
        ],
      ),
      child: const Center(
        child: Icon(Icons.favorite_rounded, size: 17, color: Color(0xFFFFEE58)),
      ),
    );
  }
}

// ignore: unused_element
class _GlossyGemBadge extends StatelessWidget {
  const _GlossyGemBadge();

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: math.pi / 4,
      child: Container(
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFB27A), Color(0xFFFF4D2D), Color(0xFFB31919)],
          ),
          border: Border.all(color: Colors.white, width: 1.6),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              offset: const Offset(1, 2),
              blurRadius: 3,
            ),
          ],
        ),
        child: Center(
          child: Transform.rotate(
            angle: -math.pi / 4,
            child: const Icon(
              Icons.diamond_rounded,
              size: 13,
              color: Color(0xFFFFF59D),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlossyCoinBadge extends StatelessWidget {
  const _GlossyCoinBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-0.3, -0.35),
          colors: [Color(0xFFFFF59D), Color(0xFFFFC107), Color(0xFFD97706)],
        ),
        border: Border.all(color: Colors.white, width: 1.8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            offset: const Offset(0, 2),
            blurRadius: 3,
          ),
        ],
      ),
      child: Center(
        child: Text(
          'C',
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF92400E),
          ),
        ),
      ),
    );
  }
}

enum GameSideButtonShape { circle, roundedSquare }

/// Floating mission-map action with a raised game-style face and label.
class GameSideButton extends StatefulWidget {
  final Widget icon;
  final String? imageAsset;
  final String label;
  final String semanticLabel;
  final VoidCallback onTap;
  final Color ringColor;
  final List<Color> bgColors;
  final double size;
  final String? badgeText;
  final Color badgeColor;
  final GameSideButtonShape shape;

  const GameSideButton({
    super.key,
    required this.icon,
    this.imageAsset,
    required this.label,
    required this.semanticLabel,
    required this.onTap,
    this.ringColor = const Color(0xFFE0F2FE),
    this.bgColors = const [Color(0xFF283E6B), Color(0xFF101C36)],
    this.size = 50,
    this.badgeText,
    this.badgeColor = const Color(0xFFF43F5E),
    this.shape = GameSideButtonShape.circle,
  });

  @override
  State<GameSideButton> createState() => _GameSideButtonState();
}

class _GameSideButtonState extends State<GameSideButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final hasCustomArt = widget.imageAsset != null;
    if (hasCustomArt) {
      return Semantics(
        button: true,
        label: widget.semanticLabel,
        onTap: widget.onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => setState(() => _pressed = true),
            onTapUp: (_) {
              setState(() => _pressed = false);
              widget.onTap();
            },
            onTapCancel: () => setState(() => _pressed = false),
            child: AnimatedScale(
              scale: _pressed ? 0.90 : 1.0,
              duration: const Duration(milliseconds: 110),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  // Royal Match-style chunky 3D gold-bevel circular medallion
                  Container(
                    width: widget.size,
                    height: widget.size,
                    padding: const EdgeInsets.all(4.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFFFFF394),
                          GamePalette.goldBright,
                          GamePalette.goldFace,
                          GamePalette.goldLip,
                        ],
                        stops: [0.0, 0.25, 0.65, 1.0],
                      ),
                      boxShadow: const [
                        // Chunky 3D metallic bottom lip
                        BoxShadow(
                          color: Color(0xFF7A4400),
                          offset: Offset(0, 4.5),
                          blurRadius: 0,
                        ),
                        // Soft ambient drop shadow
                        BoxShadow(
                          color: Color(0x660A1426),
                          offset: Offset(0, 8),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.9),
                          width: 1.6,
                        ),
                        gradient: RadialGradient(
                          center: const Alignment(-0.25, -0.35),
                          radius: 0.9,
                          colors: widget.bgColors,
                        ),
                      ),
                      child: ClipOval(
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              widget.imageAsset!,
                              fit: BoxFit.cover,
                              filterQuality: FilterQuality.medium,
                              errorBuilder: (_, _, _) => widget.icon,
                            ),
                            // Subtle top curved glass specular sheen
                            Align(
                              alignment: Alignment.topCenter,
                              child: Container(
                                height: widget.size * 0.32,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.white.withValues(alpha: 0.28),
                                      Colors.white.withValues(alpha: 0.0),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (widget.badgeText != null)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5.5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: widget.badgeColor,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: Colors.white, width: 1.6),
                        ),
                        child: Text(
                          widget.badgeText!,
                          style: GoogleFonts.poppins(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            height: 1.0,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Semantics(
      button: true,
      label: widget.semanticLabel,
      onTap: widget.onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) {
            setState(() => _pressed = false);
            widget.onTap();
          },
          onTapCancel: () => setState(() => _pressed = false),
          child: AnimatedScale(
            scale: _pressed ? 0.90 : 1.0,
            duration: const Duration(milliseconds: 110),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: widget.size,
                      height: widget.size,
                      decoration: BoxDecoration(
                        shape: widget.shape == GameSideButtonShape.circle
                            ? BoxShape.circle
                            : BoxShape.rectangle,
                        borderRadius:
                            widget.shape == GameSideButtonShape.roundedSquare
                            ? BorderRadius.circular(15)
                            : null,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: widget.bgColors,
                        ),
                        border: Border.all(
                          color: widget.ringColor,
                          width: 2.8,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: GamePalette.navyOutline.withValues(
                              alpha: 0.72,
                            ),
                            offset: const Offset(0, 4),
                            blurRadius: 0,
                          ),
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.28),
                            offset: const Offset(0, 6),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned(
                            top: 3,
                            child: Container(
                              width: widget.size * 0.62,
                              height: widget.size * 0.26,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                color: Colors.white.withValues(alpha: 0.24),
                              ),
                            ),
                          ),
                          ExcludeSemantics(child: widget.icon),
                        ],
                      ),
                    ),
                    if (widget.badgeText != null)
                      Positioned(
                        right: -4,
                        top: -4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5.5,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: widget.badgeColor,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: Colors.white, width: 1.6),
                          ),
                          child: Text(
                            widget.badgeText!,
                            style: GoogleFonts.poppins(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              height: 1.0,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                Transform.translate(
                  offset: const Offset(0, -6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF283268), Color(0xFF141B40)],
                      ),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: GamePalette.navyRim,
                        width: 1.6,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: GamePalette.navyOutline,
                          offset: Offset(0, 2),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      style: GoogleFonts.poppins(
                        fontSize: 9.2,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                        color: Colors.white,
                        height: 1.0,
                      ),
                    ),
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

/// 3 glossy stars tucked underneath circular mission nodes (like the reference!).
class GameNodeStars extends StatelessWidget {
  final int stars; // 0..3
  final double starSize;

  const GameNodeStars({super.key, required this.stars, this.starSize = 16});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        final filled = i < stars;
        final isCenter = i == 1;
        return Transform.translate(
          offset: Offset(0, isCenter ? 3.5 : 0),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Dark thick outline star
              Icon(
                Icons.star_rounded,
                size: (isCenter ? starSize + 2 : starSize) + 4,
                color: GamePalette.navyOutline,
              ),
              Icon(
                Icons.star_rounded,
                size: isCenter ? starSize + 2 : starSize,
                color: filled ? GamePalette.starGold : GamePalette.starEmpty,
              ),
            ],
          ),
        );
      }),
    );
  }
}

/// Bouncy chunky 3D glossy game button with solid bottom lip & top highlight.
class GameGlossyButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final List<Color> gradientColors;
  final Color lipColor;
  final Color borderColor;
  final Color? textColor;
  final double fontSize;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final bool expand;

  const GameGlossyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.gradientColors = const [GamePalette.goldBright, GamePalette.goldFace],
    this.lipColor = GamePalette.goldLip,
    this.borderColor = Colors.white,
    this.textColor,
    this.fontSize = 15,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
    this.borderRadius = 18,
    this.expand = true,
  });

  const GameGlossyButton.gold({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.fontSize = 14.5,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
    this.borderRadius = 18,
    this.expand = true,
  }) : gradientColors = const [GamePalette.goldBright, GamePalette.goldFace],
       lipColor = GamePalette.goldLip,
       borderColor = Colors.white,
       textColor = const Color(0xFF6B3600);

  const GameGlossyButton.blue({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.fontSize = 14.5,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
    this.borderRadius = 18,
    this.expand = true,
  }) : gradientColors = const [GamePalette.skyPlusTop, GamePalette.skyPlusFace],
       lipColor = GamePalette.skyPlusLip,
       borderColor = Colors.white,
       textColor = Colors.white;

  const GameGlossyButton.purple({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.fontSize = 14.5,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
    this.borderRadius = 18,
    this.expand = true,
  }) : gradientColors = const [
         GamePalette.eventPurpleTop,
         GamePalette.eventPurpleBot,
       ],
       lipColor = GamePalette.purpleLip,
       borderColor = Colors.white,
       textColor = Colors.white;

  const GameGlossyButton.coral({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.fontSize = 14.5,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
    this.borderRadius = 18,
    this.expand = true,
  }) : gradientColors = const [GamePalette.coralTop, GamePalette.coralFace],
       lipColor = GamePalette.coralLip,
       borderColor = Colors.white,
       textColor = Colors.white;

  @override
  State<GameGlossyButton> createState() => _GameGlossyButtonState();
}

class _GameGlossyButtonState extends State<GameGlossyButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final lipY = (_pressed && enabled) ? 1.5 : 4.5;
    final fgColor = widget.textColor ??
        (widget.gradientColors.first.computeLuminance() > 0.45
            ? const Color(0xFF6B3600)
            : Colors.white);

    final body = GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled
          ? (_) {
              setState(() => _pressed = false);
              widget.onPressed?.call();
            }
          : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 85),
        margin: const EdgeInsets.only(bottom: 5),
        transform: Matrix4.translationValues(
          0,
          (_pressed && enabled) ? 3 : 0,
          0,
        ),
        padding: widget.padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: enabled
                ? widget.gradientColors
                : const [Color(0xFFCBD5E1), Color(0xFF94A3B8)],
          ),
          border: Border.all(
            color: enabled ? widget.borderColor : Colors.white70,
            width: 2.2,
          ),
          boxShadow: [
            BoxShadow(
              color: enabled ? widget.lipColor : const Color(0xFF64748B),
              offset: Offset(0, lipY),
              blurRadius: 0,
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.16),
              offset: const Offset(0, 6),
              blurRadius: 10,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.icon != null) ...[
              Transform.translate(
                offset: Offset(0, -widget.fontSize * 0.22),
                child: Icon(
                  widget.icon,
                  size: widget.fontSize + 4,
                  color: fgColor,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.jomhuria(
                  fontSize: widget.fontSize * 2.25,
                  fontWeight: FontWeight.w400,
                  height: 0.78,
                  color: enabled ? fgColor : const Color(0xFF475569),
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return widget.expand ? SizedBox(width: double.infinity, child: body) : body;
  }
}

/// Chunky cute game card with bright rounded corners, playful outline, and solid 3D lip.
class GameChunkyCard extends StatelessWidget {
  final Widget child;
  final Color color;
  final Color borderColor;
  final Color lipColor;
  final double radius;
  final double borderWidth;
  final EdgeInsetsGeometry padding;

  const GameChunkyCard({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.borderColor = const Color(0xFF8CC8FF),
    this.lipColor = const Color(0xFF4E95DC),
    this.radius = 22,
    this.borderWidth = 2.4,
    this.padding = const EdgeInsets.all(14),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: [
          BoxShadow(color: lipColor, offset: const Offset(0, 4), blurRadius: 0),
          BoxShadow(
            color: const Color(0xFF0A1E46).withValues(alpha: 0.10),
            offset: const Offset(0, 8),
            blurRadius: 16,
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Floating tilted promo tag matching `EVENT` (purple) and `NEW` (orange)
/// hovering right above the bottom navigation icons in the reference image.
class GameFloatingTag extends StatelessWidget {
  final String text;
  final List<Color> gradientColors;

  const GameFloatingTag({
    super.key,
    required this.text,
    this.gradientColors = const [
      GamePalette.eventPurpleTop,
      GamePalette.eventPurpleBot,
    ],
  });

  const GameFloatingTag.orange({super.key, required this.text})
    : gradientColors = const [
        GamePalette.newOrangeTop,
        GamePalette.newOrangeBot,
      ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: gradientColors,
        ),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.32),
            offset: const Offset(0, 2),
            blurRadius: 3,
          ),
        ],
      ),
      child: Text(
        text,
        maxLines: 1,
        style: GoogleFonts.poppins(
          fontSize: 8.5,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: 0.4,
          height: 1.0,
        ),
      ),
    );
  }
}
