import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';

class QuestifyPrimaryButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool iconAfterLabel;
  final bool isLoading;
  final List<Color> gradientColors;
  final Color lipColor;
  final Color textColor;

  const QuestifyPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconAfterLabel = false,
    this.isLoading = false,
    this.gradientColors = const [AppColors.violet, AppColors.blue],
    this.lipColor = const Color(0xFF4324A8),
    this.textColor = Colors.white,
  });

  const QuestifyPrimaryButton.start({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon = Icons.play_arrow_rounded,
    this.iconAfterLabel = false,
    this.isLoading = false,
  }) : gradientColors = const [Color(0xFFFFED59), Color(0xFFFFC019)],
       lipColor = const Color(0xFF995900),
       textColor = const Color(0xFF6B3600);

  @override
  State<QuestifyPrimaryButton> createState() => _QuestifyPrimaryButtonState();
}

class _QuestifyPrimaryButtonState extends State<QuestifyPrimaryButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.isLoading;

  @override
  Widget build(BuildContext context) {
    final lipHeight = _pressed && _enabled ? 2.0 : 5.0;

    return MouseRegion(
      cursor: _enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: _enabled
            ? (_) {
                setState(() => _pressed = false);
                widget.onPressed?.call();
              }
            : null,
        onTapCancel: _enabled ? () => setState(() => _pressed = false) : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 5),
          transform: Matrix4.translationValues(
            0,
            _pressed && _enabled ? 3.0 : 0.0,
            0,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.45),
              width: 1.5,
            ),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: _enabled
                  ? widget.gradientColors
                  : [AppColors.textMuted, AppColors.textMuted],
            ),
            boxShadow: [
              BoxShadow(
                color: _enabled ? widget.lipColor : const Color(0xFF64748B),
                offset: Offset(0, lipHeight),
                blurRadius: 0,
              ),
              if (_enabled)
                BoxShadow(
                  color: widget.gradientColors.first.withValues(alpha: 0.28),
                  offset: const Offset(0, 8),
                  blurRadius: 16,
                ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.isLoading) ...[
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: widget.textColor,
                  ),
                ),
              ] else ...[
                if (widget.icon != null && !widget.iconAfterLabel) ...[
                  Transform.translate(
                    offset: const Offset(0, -3.5),
                    child: Icon(widget.icon, size: 22, color: widget.textColor),
                  ),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.jomhuria(
                      fontSize: 36,
                      fontWeight: FontWeight.w400,
                      height: 0.78,
                      letterSpacing: 1.0,
                      color: widget.textColor,
                    ),
                  ),
                ),
                if (widget.icon != null && widget.iconAfterLabel) ...[
                  const SizedBox(width: 8),
                  Transform.translate(
                    offset: const Offset(0, -3.5),
                    child: Icon(widget.icon, size: 22, color: widget.textColor),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
