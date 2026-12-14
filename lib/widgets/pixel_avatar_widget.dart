import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class PixelAvatarWidget extends StatelessWidget {
  final int level;
  final double size;
  final bool showBorder;

  const PixelAvatarWidget({
    super.key,
    required this.level,
    this.size = 72,
    this.showBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    final clampedLevel = level.clamp(1, 5);
    final bgColor = switch (clampedLevel) {
      1 => const Color(0xFFF1F5F9),
      2 => const Color(0xFFFEF3C7),
      3 => const Color(0xFFEEF2FF),
      4 => const Color(0xFFE0E7FF),
      _ => const Color(0xFFFEF9C3),
    };
    final borderColor = clampedLevel == 5
        ? AppColors.gold
        : clampedLevel >= 3
        ? AppColors.indigo.withValues(alpha: 0.35)
        : AppColors.border;

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.08),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(size * 0.2),
        border: showBorder
            ? Border.all(color: borderColor, width: clampedLevel == 5 ? 2 : 1.5)
            : null,
      ),
      child: CustomPaint(painter: _PixelAvatarPainter(level: clampedLevel)),
    );
  }
}

class _PixelAvatarPainter extends CustomPainter {
  final int level;

  _PixelAvatarPainter({required this.level});

  // Color palette keys for 16x16 pixel grid:
  // '.' = transparent
  // 'H' = hair (#1E293B)
  // 'S' = skin (#FDBA74)
  // 's' = skin shadow (#FB923C)
  // 'E' = eyes (#0F172A)
  // 'W' = white (#FFFFFF)
  // 'M' = mouth/detail (#9A3412)
  // 'Q' = question mark / sweat / accent (#EF4444 or #38BDF8)
  // 'T' = plain tee (#64748B)
  // 't' = tee shadow (#475569)
  // 'F' = flannel red (#DC2626)
  // 'f' = flannel dark (#7F1D1D)
  // 'B' = backpack strap/bag (#92400E)
  // 'C' = neat shirt (#E0E7FF)
  // 'c' = shirt shadow (#C7D2FE)
  // 'L' = blue laptop (#2563EB)
  // 'l' = laptop screen glow (#60A5FA)
  // 'Z' = blazer/suit (#1E293B)
  // 'z' = suit highlight (#334155)
  // 'I' = lanyard strap (#4F46E5)
  // 'G' = gold trophy/star/badge (#F59E0B)
  // 'g' = gold highlight (#FDE047)
  // 'P' = pants (#334155)
  // 'K' = shoes (#0F172A)

  static const Map<String, Color> _palette = {
    'H': Color(0xFF1E293B),
    'S': Color(0xFFFDBA74),
    's': Color(0xFFFB923C),
    'E': Color(0xFF0F172A),
    'W': Color(0xFFFFFFFF),
    'M': Color(0xFF9A3412),
    'Q': Color(0xFF4F46E5),
    'T': Color(0xFF64748B),
    't': Color(0xFF475569),
    'F': Color(0xFFDC2626),
    'f': Color(0xFF7F1D1D),
    'B': Color(0xFF92400E),
    'C': Color(0xFFE0E7FF),
    'c': Color(0xFFC7D2FE),
    'L': Color(0xFF2563EB),
    'l': Color(0xFF60A5FA),
    'Z': Color(0xFF1E293B),
    'z': Color(0xFF334155),
    'I': Color(0xFF4F46E5),
    'G': Color(0xFFF59E0B),
    'g': Color(0xFFFDE047),
    'P': Color(0xFF334155),
    'K': Color(0xFF0F172A),
  };

  List<String> _gridForLevel(int lv) {
    switch (lv) {
      case 1:
        // Lv. 1: Maba Bingung - plain tee, confused brow + '?' pixel
        return const [
          '............QQ..',
          '.....HHHHHH..Q..',
          '....HHHHHHHH....',
          '....HHSSSSHH.Q..',
          '....HSSSSSSH....',
          '....HSEsSESH....',
          '....HSSSSSSH....',
          '.....SSMMSS.....',
          '......SSSS......',
          '....TTTTTTTT....',
          '...STTTTTTTTS...',
          '...STtTTTTtTS...',
          '.....TTTTTT.....',
          '.....PPPPPP.....',
          '.....PP..PP.....',
          '....KKK..KKK....',
        ];
      case 2:
        // Lv. 2: Perintis Portofolio - flannel shirt & backpack
        return const [
          '................',
          '.....HHHHHH.....',
          '....HHHHHHHH....',
          '....HHSSSSHH....',
          '....HSSSSSSH....',
          '....HSEsSESH....',
          '....HSSSSSSH....',
          '.....SSMMSS.....',
          '....BBSSSSBB....',
          '...BBFfFFfFBB...',
          '...BStFFFFtSB...',
          '...BBFfFFfFBB...',
          '.....FFFFFF.....',
          '.....PPPPPP.....',
          '.....PP..PP.....',
          '....KKK..KKK....',
        ];
      case 3:
        // Lv. 3: Pejuang Magang - neat shirt + holding blue laptop
        return const [
          '................',
          '.....HHHHHH.....',
          '....HHHHHHHH....',
          '....HHSSSSHH....',
          '....HSSSSSSH....',
          '....HSEsSESH....',
          '....HSSSSSSH....',
          '.....SSWWSS.....',
          '......SSSS......',
          '....CCWWWWCC....',
          '...SCCcCCcCCS...',
          '...SSLLLLLLSS...',
          '.....LllllL.....',
          '.....LLLLLL.....',
          '.....PP..PP.....',
          '....KKK..KKK....',
        ];
      case 4:
        // Lv. 4: Kandidat Unggulan - blazer + lanyard ID card
        return const [
          '................',
          '.....HHHHHH.....',
          '....HHHHHHHH....',
          '....HHSSSSHH....',
          '....HSSSSSSH....',
          '....HSEsSESH....',
          '....HSSSSSSH....',
          '.....SSWWSS.....',
          '.....ISSSSI.....',
          '....ZZIWWIZZ....',
          '...SZZzIIzZZS...',
          '...SZZZWWZZZS...',
          '.....ZZGGZZ.....',
          '.....PPPPPP.....',
          '.....PP..PP.....',
          '....KKK..KKK....',
        ];
      case 5:
      default:
        // Lv. 5: Siap Kerja - professional suit + golden star trophy
        return const [
          '..g..........g..',
          '.....HHHHHH.....',
          '....HHHHHHHH....',
          '....HHSSSSHH....',
          '....HSSSSSSH....',
          '....HSEsSESH....',
          '....HSSSSSSH....',
          '.....SSWWSS.....',
          '..G...SSSS......',
          '.GgG.ZZWWZZ.....',
          '..G.SZZIIZZS....',
          '..S.SZZIIZZS....',
          '.....ZZZZZZ.....',
          '.....PPPPPP.....',
          '.....PP..PP.....',
          '....KKK..KKK....',
        ];
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final grid = _gridForLevel(level);
    final rows = grid.length;
    final cols = grid[0].length;
    final cellW = size.width / cols;
    final cellH = size.height / rows;

    final paint = Paint()
      ..style = PaintingStyle.fill
      ..isAntiAlias = false;

    for (var r = 0; r < rows; r++) {
      final row = grid[r];
      for (var c = 0; c < cols; c++) {
        final ch = row[c];
        if (ch == '.') continue;
        final color = _palette[ch];
        if (color == null) continue;
        paint.color = color;
        canvas.drawRect(
          Rect.fromLTWH(c * cellW, r * cellH, cellW + 0.3, cellH + 0.3),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PixelAvatarPainter oldDelegate) {
    return oldDelegate.level != level;
  }
}
