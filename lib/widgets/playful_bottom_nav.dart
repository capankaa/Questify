import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PlayfulNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final Color activeColor;
  final String? imageAsset;
  final int badgeCount;

  const PlayfulNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.activeColor,
    this.imageAsset,
    this.badgeCount = 0,
  });
}

/// Frosted glassmorphic floating game dock with 3D icons and
/// Questify violet -> blue active pill.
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

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: EdgeInsets.fromLTRB(
            8,
            8,
            8,
            bottomPadding > 0 ? bottomPadding : 10,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: 0.78),
                const Color(0xFFEAF2FF).withValues(alpha: 0.82),
              ],
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            border: Border(
              top: BorderSide(
                color: Colors.white.withValues(alpha: 0.90),
                width: 1.8,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF366BE5).withValues(alpha: 0.14),
                blurRadius: 20,
                offset: const Offset(0, -6),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isSelected = index == currentIndex;
              final isHero = item.label == 'Misi';
              return Expanded(
                flex: isHero ? 12 : 10,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: _GlassNavItem(
                    item: item,
                    isSelected: isSelected,
                    isHero: isHero,
                    onTap: () => onTap(index),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _GlassNavItem extends StatefulWidget {
  final PlayfulNavItem item;
  final bool isSelected;
  final bool isHero;
  final VoidCallback onTap;

  const _GlassNavItem({
    required this.item,
    required this.isSelected,
    required this.isHero,
    required this.onTap,
  });

  @override
  State<_GlassNavItem> createState() => _GlassNavItemState();
}

class _GlassNavItemState extends State<_GlassNavItem> {
  bool _isPressed = false;
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final isSelected = widget.isSelected;
    final isHero = widget.isHero;
    final iconSize = isSelected ? (isHero ? 36 : 32) : (isHero ? 32 : 28);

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
          scale: _isPressed
              ? 0.92
              : (isSelected ? 1.02 : (_isHovered ? 1.06 : 1.0)),
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: isSelected
                  ? const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF7B57EE),
                        Color(0xFF6941E2),
                        Color(0xFF366BE5),
                      ],
                    )
                  : null,
              border: isSelected
                  ? Border.all(
                      color: Colors.white.withValues(alpha: 0.75),
                      width: 1.5,
                    )
                  : null,
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: const Color(0xFF6941E2).withValues(alpha: 0.34),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    if (item.imageAsset != null)
                      Image.asset(
                        item.imageAsset!,
                        width: iconSize.toDouble(),
                        height: iconSize.toDouble(),
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                      )
                    else
                      Icon(
                        isSelected ? item.activeIcon : item.icon,
                        size: iconSize * 0.78,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF366BE5),
                      ),
                    if (item.badgeCount > 0)
                      Positioned(
                        right: -8,
                        top: -4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE11D48),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: Colors.white, width: 1.8),
                          ),
                          child: Text(
                            '${item.badgeCount}',
                            style: GoogleFonts.fredoka(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.fredoka(
                    fontSize: isSelected ? 10.5 : 9.8,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.15,
                    color: isSelected
                        ? Colors.white
                        : const Color(0xFF171F3A),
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
