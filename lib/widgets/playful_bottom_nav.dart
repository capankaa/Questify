import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'game_ui.dart';

class PlayfulNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final Color activeColor;
  final String? imageAsset;
  final Widget? customIcon;
  final int badgeCount;
  final String? tagText;
  final bool tagIsOrange;

  const PlayfulNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.activeColor,
    this.imageAsset,
    this.customIcon,
    this.badgeCount = 0,
    this.tagText,
    this.tagIsOrange = false,
  });
}

/// Floating mobile-game bottom navbar built to match the exact look of the
/// reference screenshot: protruding cute illustrated icons sitting right above
/// chunky glossy dark-navy rounded-pill label badges with sky-blue bevel rims.
class PlayfulBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<PlayfulNavItem> items;

  const PlayfulBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(
        6,
        18,
        6,
        bottomPadding > 0 ? bottomPadding + 2 : 10,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            const Color(0xFF0A1426).withValues(alpha: 0.45),
            const Color(0xFF0A1426).withValues(alpha: 0.78),
          ],
          stops: const [0.0, 0.42, 1.0],
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(items.length, (index) {
          final item = items[index];
          final isSelected = index == currentIndex;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2.5),
              child: _GameNavTab(
                item: item,
                isSelected: isSelected,
                onTap: () => onTap(index),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _GameNavTab extends StatefulWidget {
  final PlayfulNavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _GameNavTab({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_GameNavTab> createState() => _GameNavTabState();
}

class _GameNavTabState extends State<_GameNavTab> {
  bool _isPressed = false;
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final isSelected = widget.isSelected;
    final iconSize = isSelected ? 52.0 : 44.0;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) {
          setState(() => _isPressed = false);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedScale(
          scale: _isPressed ? 0.90 : 1.0,
          duration: const Duration(milliseconds: 110),
          scale: _isPressed
              ? 0.92
              : (isSelected ? 1.02 : (_isHovered ? 1.06 : 1.0)),
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          child: SizedBox(
            height: 82,
            child: Stack(
              alignment: Alignment.bottomCenter,
              clipBehavior: Clip.none,
              children: [
                // Protruding cute illustrated icon above the dark pill badge
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutBack,
                  bottom: isSelected ? 22 : 18,
                  child: Container(
                    decoration: isSelected
                        ? BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: GamePalette.goldBright.withValues(
                                  alpha: 0.45,
                                ),
                                blurRadius: 16,
                                spreadRadius: 2,
                              ),
                            ],
                          )
                        : null,
                    child: item.customIcon != null
                        ? SizedBox(
                            width: iconSize,
                            height: iconSize,
                            child: item.customIcon,
                          )
                        : item.imageAsset != null
                        ? Image.asset(
                            item.imageAsset!,
                            width: iconSize,
                            height: iconSize,
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.high,
                          )
                        : Container(
                            width: iconSize * 0.88,
                            height: iconSize * 0.88,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0xFF9DFBFF),
                                  Color(0xFF2AA2FF),
                                ],
                              ),
                              border: Border.all(
                                color: Colors.white,
                                width: 2.2,
                              ),
                            ),
                            child: Icon(
                              isSelected ? item.activeIcon : item.icon,
                              color: Colors.white,
                              size: iconSize * 0.48,
                            ),
                          ),
                  ),
                ),

                // Floating EVENT / NEW pill tag above icon (like reference image!)
                if (item.tagText != null)
                  Positioned(
                    top: -6,
                    child: item.tagIsOrange
                        ? GameFloatingTag.orange(text: item.tagText!)
                        : GameFloatingTag(text: item.tagText!),
                  )
                else if (item.badgeCount > 0)
                  Positioned(
                    top: 0,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5.5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            GamePalette.newOrangeTop,
                            GamePalette.newOrangeBot,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: Colors.white, width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            offset: const Offset(0, 2),
                            blurRadius: 3,
                          ),
                        ],
                      ),
                      child: Text(
                        item.badgeCount > 9 ? '9+' : '${item.badgeCount}',
                        style: GoogleFonts.fredoka(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.0,
                        ),
                      ),
                    ),
                  ),

                // Glossy dark-navy rounded pill label badge (exact match to screenshot!)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    height: 28,
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: isSelected
                            ? const [Color(0xFF28467A), Color(0xFF10203D)]
                            : const [Color(0xFF1C2C4D), Color(0xFF0C1628)],
                      ),
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: isSelected
                            ? GamePalette.goldBright
                            : GamePalette.navyRim,
                        width: isSelected ? 2.2 : 1.7,
                      ),
                      boxShadow: [
                        const BoxShadow(
                          color: GamePalette.navyOutline,
                          offset: Offset(0, 3),
                          blurRadius: 0,
                        ),
                        if (isSelected)
                          BoxShadow(
                            color: GamePalette.goldBright.withValues(
                              alpha: 0.4,
                            ),
                            blurRadius: 10,
                            offset: const Offset(0, 0),
                          ),
                      ],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Subtle top specular highlight strip
                        Positioned(
                          top: 2,
                          left: 4,
                          right: 4,
                          child: Container(
                            height: 6,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              color: Colors.white.withValues(
                                alpha: isSelected ? 0.22 : 0.12,
                              ),
                            ),
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            item.label.toUpperCase(),
                            maxLines: 1,
                            style: GoogleFonts.fredoka(
                              fontSize: 10.2,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                              color: isSelected
                                  ? const Color(0xFFFFF59D)
                                  : Colors.white,
                              shadows: const [
                                Shadow(
                                  color: Colors.black,
                                  offset: Offset(0, 1.2),
                                  blurRadius: 1,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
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
