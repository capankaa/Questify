import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'game_ui.dart';

enum BubbleTailDirection { bottom, left }

/// Chunky RPG-style speech bubble with character-by-character typing animation.
class TypingSpeechBubble extends StatefulWidget {
  final String text;
  final BubbleTailDirection tailDirection;
  final Duration charDelay;
  final TextStyle? textStyle;
  final VoidCallback? onCompleted;

  const TypingSpeechBubble({
    super.key,
    required this.text,
    this.tailDirection = BubbleTailDirection.left,
    this.charDelay = const Duration(milliseconds: 22),
    this.textStyle,
    this.onCompleted,
  });

  @override
  State<TypingSpeechBubble> createState() => _TypingSpeechBubbleState();
}

class _TypingSpeechBubbleState extends State<TypingSpeechBubble> {
  Timer? _timer;
  int _visibleCount = 0;
  bool _cursorVisible = true;
  Timer? _cursorTimer;

  @override
  void initState() {
    super.initState();
    _startTyping();
  }

  @override
  void didUpdateWidget(covariant TypingSpeechBubble oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _startTyping();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) &&
        _visibleCount < widget.text.length) {
      _timer?.cancel();
      _cursorTimer?.cancel();
      _visibleCount = widget.text.length;
      _cursorVisible = false;
    }
  }

  void _startTyping() {
    _timer?.cancel();
    _cursorTimer?.cancel();

    final chars = widget.text.characters;
    if (chars.isEmpty) {
      _visibleCount = 0;
      _cursorVisible = false;
      return;
    }

    _visibleCount = 0;
    _cursorVisible = true;

    _cursorTimer = Timer.periodic(const Duration(milliseconds: 420), (_) {
      if (!mounted) return;
      if (_visibleCount >= chars.length) {
        _cursorTimer?.cancel();
        setState(() => _cursorVisible = false);
        return;
      }
      setState(() => _cursorVisible = !_cursorVisible);
    });

    _timer = Timer.periodic(widget.charDelay, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_visibleCount >= chars.length) {
        timer.cancel();
        _cursorTimer?.cancel();
        setState(() => _cursorVisible = false);
        widget.onCompleted?.call();
        return;
      }
      setState(() => _visibleCount++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _cursorTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fullChars = widget.text.characters;
    final shownText = fullChars.take(_visibleCount).toString();
    final isTyping = _visibleCount < fullChars.length;

    final style = widget.textStyle ??
        GoogleFonts.nunito(
          fontSize: widget.tailDirection == BubbleTailDirection.bottom
              ? 17.5
              : 14.5,
          fontWeight: FontWeight.w800,
          color: GamePalette.navyDeep,
          height: 1.32,
        );

    final bubble = CustomPaint(
      painter: _SpeechBubblePainter(
        tailDirection: widget.tailDirection,
        fillColor: const Color(0xFFFFFDF9),
        borderColor: GamePalette.tealTop,
        lipColor: GamePalette.tealLip,
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          widget.tailDirection == BubbleTailDirection.left ? 24 : 20,
          14,
          18,
          widget.tailDirection == BubbleTailDirection.bottom ? 26 : 16,
        ),
        child: Stack(
          children: [
            // Invisible full text reserves final height so layout never jumps while typing
            Opacity(
              opacity: 0,
              child: Text(
                widget.text,
                style: style,
                textAlign: widget.tailDirection == BubbleTailDirection.bottom
                    ? TextAlign.center
                    : TextAlign.left,
              ),
            ),
            Text.rich(
              TextSpan(
                style: style,
                children: [
                  TextSpan(text: shownText),
                  if (isTyping && _cursorVisible)
                    const TextSpan(
                      text: '▍',
                      style: TextStyle(color: GamePalette.eventPurpleBot),
                    ),
                ],
              ),
              textAlign: widget.tailDirection == BubbleTailDirection.bottom
                  ? TextAlign.center
                  : TextAlign.left,
            ),
          ],
        ),
      ),
    );

    return GestureDetector(
      onTap: () {
        if (isTyping) {
          _timer?.cancel();
          _cursorTimer?.cancel();
          setState(() {
            _visibleCount = fullChars.length;
            _cursorVisible = false;
          });
          widget.onCompleted?.call();
        }
      },
      child: bubble,
    );
  }
}

class _SpeechBubblePainter extends CustomPainter {
  final BubbleTailDirection tailDirection;
  final Color fillColor;
  final Color borderColor;
  final Color lipColor;

  _SpeechBubblePainter({
    required this.tailDirection,
    required this.fillColor,
    required this.borderColor,
    required this.lipColor,
  });

  Path _buildBubblePath(Size size, {double offsetY = 0}) {
    const radius = 18.0;
    const tailSize = 11.0;
    final path = Path();

    if (tailDirection == BubbleTailDirection.bottom) {
      final bodyBottom = size.height - tailSize - 3;
      final cx = size.width / 2;
      path.moveTo(radius, offsetY);
      path.lineTo(size.width - radius, offsetY);
      path.quadraticBezierTo(size.width, offsetY, size.width, offsetY + radius);
      path.lineTo(size.width, bodyBottom - radius + offsetY);
      path.quadraticBezierTo(
        size.width,
        bodyBottom + offsetY,
        size.width - radius,
        bodyBottom + offsetY,
      );
      path.lineTo(cx + 10, bodyBottom + offsetY);
      path.lineTo(cx, size.height - 3 + offsetY);
      path.lineTo(cx - 10, bodyBottom + offsetY);
      path.lineTo(radius, bodyBottom + offsetY);
      path.quadraticBezierTo(
        0,
        bodyBottom + offsetY,
        0,
        bodyBottom - radius + offsetY,
      );
      path.lineTo(0, offsetY + radius);
      path.quadraticBezierTo(0, offsetY, radius, offsetY);
    } else {
      const bodyLeft = tailSize;
      final bodyBottom = size.height - 3;
      final cy = (bodyBottom * 0.5).clamp(24.0, bodyBottom - 20.0);
      path.moveTo(bodyLeft + radius, offsetY);
      path.lineTo(size.width - radius, offsetY);
      path.quadraticBezierTo(size.width, offsetY, size.width, offsetY + radius);
      path.lineTo(size.width, bodyBottom - radius + offsetY);
      path.quadraticBezierTo(
        size.width,
        bodyBottom + offsetY,
        size.width - radius,
        bodyBottom + offsetY,
      );
      path.lineTo(bodyLeft + radius, bodyBottom + offsetY);
      path.quadraticBezierTo(
        bodyLeft,
        bodyBottom + offsetY,
        bodyLeft,
        bodyBottom - radius + offsetY,
      );
      path.lineTo(bodyLeft, cy + 8 + offsetY);
      path.lineTo(0, cy + offsetY);
      path.lineTo(bodyLeft, cy - 8 + offsetY);
      path.lineTo(bodyLeft, offsetY + radius);
      path.quadraticBezierTo(bodyLeft, offsetY, bodyLeft + radius, offsetY);
    }
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Hard chunky 3D lip underneath
    final lipPath = _buildBubblePath(size, offsetY: 3.5);
    canvas.drawPath(
      lipPath,
      Paint()
        ..color = lipColor
        ..style = PaintingStyle.fill,
    );

    final mainPath = _buildBubblePath(size, offsetY: 0);
    canvas.drawPath(
      mainPath,
      Paint()
        ..color = fillColor
        ..style = PaintingStyle.fill,
    );

    canvas.drawPath(
      mainPath,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
  }

  @override
  bool shouldRepaint(covariant _SpeechBubblePainter oldDelegate) {
    return oldDelegate.tailDirection != tailDirection ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.lipColor != lipColor;
  }
}
