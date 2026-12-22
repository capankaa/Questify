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
    'assets/images/heroes/knight.png',
    'assets/images/heroes/wizard.png',
    'assets/images/heroes/ninja.png',
    'assets/images/heroes/elf.png',
    'assets/images/heroes/red_knight.png',
    'assets/images/heroes/pirate.png',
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
