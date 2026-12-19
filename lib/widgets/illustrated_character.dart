import 'package:flutter/material.dart';

class IllustratedCharacter extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final safeIndex = characterId.clamp(0, heroAssets.length - 1);
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        heroAssets[safeIndex],
        width: size,
        height: size,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      ),
    );
  }
}
