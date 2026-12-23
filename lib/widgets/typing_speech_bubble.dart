import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum BubbleTailPosition { left, bottom }

class TypingSpeechBubble extends StatefulWidget {
  final String text;
  final BubbleTailPosition tailPosition;
  final TextStyle? textStyle;
  final TextAlign textAlign;
  final Duration charDuration;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onComplete;

  const TypingSpeechBubble({
    super.key,
    required this.text,
    this.tailPosition = BubbleTailPosition.left,
    this.textStyle,
    this.textAlign = TextAlign.left,
    this.charDuration = const Duration(milliseconds: 26),
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    this.onComplete,
  });

  @override
  State<TypingSpeechBubble> createState() => _TypingSpeechBubbleState();
}

class _TypingSpeechBubbleState extends State<TypingSpeechBubble> {
  Timer? _typingTimer;
  Timer? _cursorTimer;
  int _visibleCount = 0;
  bool _cursorVisible = true;
  bool _completed = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _startTyping();
    }
  }

  @override
  void didUpdateWidget(covariant TypingSpeechBubble oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _startTyping();
    }
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    _cursorTimer?.cancel();
    super.dispose();
  }

  void _startTyping() {
    _typingTimer?.cancel();
    _cursorTimer?.cancel();

    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion || widget.text.isEmpty) {
      _visibleCount = widget.text.length;
      _cursorVisible = false;
      _completed = true;
      if (mounted) {
        setState(() {});
        widget.onComplete?.call();
      }
      return;
    }

    _visibleCount = 0;
    _completed = false;
    _cursorVisible = true;

    _cursorTimer = Timer.periodic(const Duration(milliseconds: 420), (_) {
      if (!mounted || _completed) return;
      setState(() => _cursorVisible = !_cursorVisible);
    });

    _typingTimer = Timer.periodic(widget.charDuration, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_visibleCount >= widget.text.length) {
        timer.cancel();
        _cursorTimer?.cancel();
        setState(() {
          _completed = true;
          _cursorVisible = false;
        });
        widget.onComplete?.call();
        return;
      }
      setState(() => _visibleCount++);
    });
  }

  void _skipToEnd() {
    if (_completed) return;
    _typingTimer?.cancel();
    _cursorTimer?.cancel();
    setState(() {
      _visibleCount = widget.text.length;
      _completed = true;
      _cursorVisible = false;
    });
    widget.onComplete?.call();
  }

  @override
  Widget build(BuildContext context) {
    final visibleText = widget.text.substring(
      0,
      _visibleCount.clamp(0, widget.text.length),
    );
    final hiddenText = widget.text.substring(
      _visibleCount.clamp(0, widget.text.length),
    );

    final effectiveStyle =
        widget.textStyle ??
        AppTheme.spaceGrotesk(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ).copyWith(height: 1.35);

    final bubble = GestureDetector(
      onTap: _skipToEnd,
      child: Container(
        padding: widget.padding,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border, width: 1.8),
          boxShadow: [
            BoxShadow(
              color: AppColors.violet.withValues(alpha: 0.08),
              offset: const Offset(0, 4),
              blurRadius: 0,
            ),
          ],
        ),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(text: visibleText, style: effectiveStyle),
              if (!_completed)
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 120),
                    opacity: _cursorVisible ? 1.0 : 0.0,
                    child: Container(
                      width: 2.2,
                      height: (effectiveStyle.fontSize ?? 15) * 1.15,
                      margin: const EdgeInsets.only(left: 1.5, right: 1),
                      decoration: BoxDecoration(
                        color: AppColors.violet,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              // Keep full bubble height stable while typing (no layout jump)
              TextSpan(
                text: hiddenText,
                style: effectiveStyle.copyWith(color: Colors.transparent),
              ),
            ],
          ),
          textAlign: widget.textAlign,
        ),
      ),
    );

    if (widget.tailPosition == BubbleTailPosition.bottom) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          bubble,
          Transform.translate(
            offset: const Offset(0, -1.6),
            child: CustomPaint(
              size: const Size(20, 11),
              painter: _BubbleTailPainter(
                direction: BubbleTailPosition.bottom,
                fillColor: AppColors.card,
                borderColor: AppColors.border,
              ),
            ),
          ),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Transform.translate(
          offset: const Offset(1.8, 0),
          child: CustomPaint(
            size: const Size(10, 18),
            painter: _BubbleTailPainter(
              direction: BubbleTailPosition.left,
              fillColor: AppColors.card,
              borderColor: AppColors.border,
            ),
          ),
        ),
        Expanded(child: bubble),
      ],
    );
  }
}

class _BubbleTailPainter extends CustomPainter {
  final BubbleTailPosition direction;
  final Color fillColor;
  final Color borderColor;

  const _BubbleTailPainter({
    required this.direction,
    required this.fillColor,
    required this.borderColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    final strokePath = Path();

    if (direction == BubbleTailPosition.bottom) {
      path
        ..moveTo(0, 0)
        ..lineTo(size.width / 2, size.height)
        ..lineTo(size.width, 0)
        ..close();

      strokePath
        ..moveTo(0, 0)
        ..lineTo(size.width / 2, size.height)
        ..lineTo(size.width, 0);
    } else {
      path
        ..moveTo(size.width, 0)
        ..lineTo(0, size.height / 2)
        ..lineTo(size.width, size.height)
        ..close();

      strokePath
        ..moveTo(size.width, 0)
        ..lineTo(0, size.height / 2)
        ..lineTo(size.width, size.height);
    }

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(strokePath, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _BubbleTailPainter oldDelegate) {
    return oldDelegate.direction != direction ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.borderColor != borderColor;
  }
}
