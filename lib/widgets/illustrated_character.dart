import 'package:flutter/material.dart';

class IllustratedCharacter extends StatefulWidget {
  final int characterId;
  final int level;
  final double size;

  const IllustratedCharacter({
    super.key,
    required this.characterId,
    this.level = 1,
    this.size = 76,
  });

  static const List<String> heroAssets = [
    'assets/images/heroes/knight.png',   // 0 - Knight
    'assets/images/heroes/wizard.png',   // 1 - Wizard
    'assets/images/heroes/ninja.png',    // 2 - Ninja
    'assets/images/heroes/elf.png',      // 3 - Elf (Starter)
    'assets/images/heroes/cleric.png',   // 4 - Cleric
    'assets/images/heroes/pirate.png',   // 5 - Captain / Pirate
    'assets/images/heroes/witch.png',    // 6 - Witch
    'assets/images/heroes/rogue.png',    // 7 - Rogue
    'assets/images/heroes/valkyrie.png', // 8 - Valkyrie
  ];

  @override
  State<IllustratedCharacter> createState() => _IllustratedCharacterState();
}

class _IllustratedCharacterState extends State<IllustratedCharacter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _motionCurve;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _motionCurve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutSine,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final safeIndex = widget.characterId.clamp(
      0,
      IllustratedCharacter.heroAssets.length - 1,
    );
    return AnimatedBuilder(
      animation: _motionCurve,
      builder: (context, child) {
        final t = _motionCurve.value;
        return Transform.translate(
          offset: Offset(0, -3.5 * t),
          child: Transform.scale(
            scale: 1.0 + (0.025 * t),
            child: child,
          ),
        );
      },
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: Image.asset(
          IllustratedCharacter.heroAssets[safeIndex],
          width: widget.size,
          height: widget.size,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
        ),
      ),
    );
  }
}
