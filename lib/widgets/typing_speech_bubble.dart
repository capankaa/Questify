import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'game_ui.dart';

enum BubbleTailDirection { bottom, left }

/// Chunky RPG-style speech bubble with golden border matching the hero badge
/// and silky-smooth AnimationController-driven typing + pop-in animation.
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

class _TypingSpeechBubbleState extends State<TypingSpeechBubble>
    with TickerProviderStateMixin {
  late final AnimationController _typingController;
  late final AnimationController _popController;
  late final Animation<double> _popScale;
  late final Animation<double> _popFade;
  bool _completedCalled = false;

  @override
  void initState() {
    super.initState();
    _popController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _popScale = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _popController, curve: Curves.easeOutBack),
    );
    _popFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _popController, curve: Curves.easeOutCubic),
    );

    _typingController = AnimationController(vsync: this)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && !_completedCalled) {
          _completedCalled = true;
          widget.onCompleted?.call();
        }
      });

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
    if (MediaQuery.disableAnimationsOf(context)) {
      _popController.value = 1.0;
      _typingController.value = 1.0;
    }
  }

  void _startTyping() {
    _completedCalled = false;
    final len = widget.text.characters.length;
    if (len == 0) {
      _typingController.value = 1.0;
      _popController.value = 1.0;
      return;
    }

    final totalMs = (len * widget.charDelay.inMilliseconds).clamp(480, 2200);
    _typingController.duration = Duration(milliseconds: totalMs);
    _popController.forward(from: 0.0);
    _typingController.forward(from: 0.0);
  }

  @override
  void dispose() {
    _typingController.dispose();
    _popController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fullChars = widget.text.characters;
    final totalLen = fullChars.length;

    final style = widget.textStyle ??
        GoogleFonts.poppins(
          fontSize: widget.tailDirection == BubbleTailDirection.bottom
              ? 15.5
              : 14,
          fontWeight: FontWeight.w500,
          color: GamePalette.navyDeep,
          height: 1.4,
        );

    final align = widget.tailDirection == BubbleTailDirection.bottom
        ? TextAlign.center
        : TextAlign.left;

    return GestureDetector(
      onTap: () {
        if (_typingController.isAnimating) {
          _typingController.value = 1.0;
          if (!_completedCalled) {
            _completedCalled = true;
            widget.onCompleted?.call();
          }
        }
      },
      child: FadeTransition(
        opacity: _popFade,
        child: ScaleTransition(
          scale: _popScale,
          child: CustomPaint(
            painter: _SpeechBubblePainter(
              tailDirection: widget.tailDirection,
              fillColor: const Color(0xFFFFFDF9),
              borderColor: GamePalette.goldBright,
              lipColor: GamePalette.goldLip,
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                widget.tailDirection == BubbleTailDirection.left ? 24 : 20,
                14,
                18,
                widget.tailDirection == BubbleTailDirection.bottom ? 26 : 16,
              ),
              child: AnimatedBuilder(
                animation: _typingController,
                builder: (context, _) {
                  final progress = Curves.linear.transform(
                    _typingController.value,
                  );
                  final exactCount = progress * totalLen;
                  final solidCount = exactCount.floor().clamp(0, totalLen);
                  final nextFrac = (exactCount - solidCount).clamp(0.0, 1.0);
                  final isTyping = solidCount < totalLen;

                  final solidText = fullChars.take(solidCount).toString();
                  final nextChar = isTyping
                      ? fullChars.skip(solidCount).take(1).toString()
                      : '';

                  return Stack(
                    children: [
                      // Reserves final bubble height so layout never jumps while typing
                      Opacity(
                        opacity: 0,
                        child: Text(
                          widget.text,
                          style: style,
                          textAlign: align,
                        ),
                      ),
                      Text.rich(
                        TextSpan(
                          style: style,
                          children: [
                            TextSpan(text: solidText),
                            if (nextChar.isNotEmpty)
                              TextSpan(
                                text: nextChar,
                                style: style.copyWith(
                                  color: (style.color ?? GamePalette.navyDeep)
                                      .withValues(alpha: nextFrac),
                                ),
                              ),
                            if (isTyping)
                              TextSpan(
                                text: '▍',
                                style: TextStyle(
                                  color: GamePalette.goldFace.withValues(
                                    alpha: 0.7 +
                                        0.3 *
                                            ((_typingController.value * 8)
                                                    .floor() %
                                                2),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        textAlign: align,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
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
      final bodyBottom = size.height - tailSize - 4;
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
      path.lineTo(cx, size.height - 4 + offsetY);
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
      final bodyBottom = size.height - 4;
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
    // Soft ambient shadow matching hero medallion
    final shadowPath = _buildBubblePath(size, offsetY: 6.5);
    canvas.drawPath(
      shadowPath,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // Chunky 3D gold lip underneath (matching hero circle)
    final lipPath = _buildBubblePath(size, offsetY: 4.0);
    canvas.drawPath(
      lipPath,
      Paint()
        ..color = lipColor
        ..style = PaintingStyle.fill,
    );

    // Cream-white inner surface
    final mainPath = _buildBubblePath(size, offsetY: 0);
    canvas.drawPath(
      mainPath,
      Paint()
        ..color = fillColor
        ..style = PaintingStyle.fill,
    );

    // Bold bright gold border (matching hero circle)
    canvas.drawPath(
      mainPath,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2,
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
