import 'package:flutter/material.dart';

class TactileCard extends StatefulWidget {
  final Widget child;
  final Color color;
  final Color borderColor;
  final Color lipColor;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const TactileCard({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.borderColor = const Color(0xFFE2E8F0),
    this.lipColor = const Color(0xFFCBD5E1),
    this.borderRadius = 20,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  @override
  State<TactileCard> createState() => _TactileCardState();
}

class _TactileCardState extends State<TactileCard> {
  bool _isPressed = false;
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isInteractive = widget.onTap != null;
    final content = AnimatedScale(
      scale: _isPressed ? 0.975 : (isInteractive && _isHovered ? 1.015 : 1.0),
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: widget.padding,
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: Border.all(color: widget.borderColor, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: widget.lipColor,
              offset: Offset(0, _isPressed ? 1.5 : 4),
              blurRadius: 0,
            ),
            if (!_isPressed)
              BoxShadow(
                color: const Color(0xFF4F46E5).withValues(alpha: 0.06),
                offset: const Offset(0, 10),
                blurRadius: 18,
              ),
          ],
        ),
        child: widget.child,
      ),
    );

    if (!isInteractive) return content;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) {
          setState(() => _isPressed = false);
          widget.onTap?.call();
        },
        onTapCancel: () => setState(() => _isPressed = false),
        child: content,
      ),
    );
  }
}
