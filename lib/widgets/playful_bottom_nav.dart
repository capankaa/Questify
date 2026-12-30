import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'game_ui.dart';

class PlayfulNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final Color activeColor;
  final String? imageAsset;
  final String? activeImageAsset;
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
    this.activeImageAsset,
    this.customIcon,
    this.badgeCount = 0,
    this.tagText,
    this.tagIsOrange = false,
  });
}

/// Exact 1:1 implementation of Figma `Component 2` (`393×98` tray + 4 glossy
/// 3D buttons swapping between purple idle & gold active variants, no outer glow).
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

  // Balanced bounding boxes (x, y, width, height) inside 393×98 where every
  // active gold button pops prominently at uniform 116×87 across all 4 tabs.
  static const List<List<Rect>> _stateRects = [
    // State 0: Misi active
    [
      Rect.fromLTWH(20, 4, 116, 87),
      Rect.fromLTWH(130, 7, 85, 85),
      Rect.fromLTWH(214, 17, 69, 69),
      Rect.fromLTWH(279, 3, 93, 93),
    ],
    // State 1: Challenge active
    [
      Rect.fromLTWH(21, 7, 84, 84),
      Rect.fromLTWH(100, 4, 116, 87),
      Rect.fromLTWH(214, 17, 69, 69),
      Rect.fromLTWH(279, 3, 93, 93),
    ],
    // State 2: Reward active
    [
      Rect.fromLTWH(21, 7, 84, 84),
      Rect.fromLTWH(98, 7, 85, 85),
      Rect.fromLTWH(175, 2, 122, 92),
      Rect.fromLTWH(281, 3, 93, 93),
    ],
    // State 3: Profil active
    [
      Rect.fromLTWH(21, 7, 84, 84),
      Rect.fromLTWH(98, 7, 85, 85),
      Rect.fromLTWH(183, 17, 69, 69),
      Rect.fromLTWH(252, 2, 122, 92),
    ],
  ];

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final safeState = currentIndex.clamp(0, _stateRects.length - 1);
    final rects = _stateRects[safeState];

    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding > 0 ? bottomPadding : 4),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : MediaQuery.sizeOf(context).width;
          final scale = width / 393.0;
          final height = 98.0 * scale;

          return SizedBox(
            width: width,
            height: height,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // 1. Exact dark navy tray from Figma Component 2
                Positioned.fill(
                  child: Image.asset(
                    'assets/images/nav/tray.png',
                    fit: BoxFit.fill,
                    filterQuality: FilterQuality.medium,
                  ),
                ),

                // 2. Render visual 3D buttons (ignore pointer so hitboxes below handle ALL taps cleanly!)
                for (var i = 0; i < items.length && i < rects.length; i++)
                  _buildPositionedTab(
                    index: i,
                    item: items[i],
                    rect: rects[i],
                    scale: scale,
                    isSelected: i == safeState,
                  ),

                // 3. Dedicated full-height non-overlapping 4-column tap hitboxes on top
                Positioned.fill(
                  child: Row(
                    children: List.generate(items.length, (i) {
                      return Expanded(
                        child: Semantics(
                          button: true,
                          selected: i == safeState,
                          label: items[i].label,
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => onTap(i),
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPositionedTab({
    required int index,
    required PlayfulNavItem item,
    required Rect rect,
    required double scale,
    required bool isSelected,
  }) {
    final asset = isSelected
        ? (item.activeImageAsset ?? item.imageAsset)
        : item.imageAsset;

    return AnimatedPositioned(
      key: ValueKey<int>(index),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      left: rect.left * scale,
      top: rect.top * scale,
      width: rect.width * scale,
      height: rect.height * scale,
      child: IgnorePointer(
        child: _Component2NavButton(
          label: item.label,
          asset: asset,
          fallbackIcon: isSelected ? item.activeIcon : item.icon,
          badgeCount: item.badgeCount,
          isSelected: isSelected,
        ),
      ),
    );
  }
}

class _Component2NavButton extends StatelessWidget {
  final String label;
  final String? asset;
  final IconData fallbackIcon;
  final int badgeCount;
  final bool isSelected;

  const _Component2NavButton({
    required this.label,
    required this.asset,
    required this.fallbackIcon,
    required this.badgeCount,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        if (asset != null)
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.90, end: 1.0).animate(animation),
                  child: child,
                ),
              );
            },
            child: Image.asset(
              asset!,
              key: ValueKey<String>(asset!),
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => Icon(
                fallbackIcon,
                color: Colors.white,
                size: 28,
              ),
            ),
          )
        else
          Icon(
            fallbackIcon,
            color: Colors.white,
            size: 28,
          ),
        if (badgeCount > 0)
          Positioned(
            top: 2,
            right: 2,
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
              ),
              child: Text(
                badgeCount > 9 ? '9+' : '$badgeCount',
                style: GoogleFonts.poppins(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.0,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
