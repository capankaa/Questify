import 'package:flutter/material.dart';

import '../models/postmortem_item.dart';
import '../theme/app_colors.dart';
import '../widgets/tactile_card.dart';

class PostmortemCard extends StatefulWidget {
  final PostmortemItem item;
  final VoidCallback onToggleUpvote;
  final VoidCallback onToggleBookmark;

  const PostmortemCard({
    super.key,
    required this.item,
    required this.onToggleUpvote,
    required this.onToggleBookmark,
  });

  @override
  State<PostmortemCard> createState() => _PostmortemCardState();
}

class _PostmortemCardState extends State<PostmortemCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TactileCard(
        onTap: () => setState(() => _expanded = !_expanded),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Clean Header: Role + Stage Pill
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: item.isAnonymous
                      ? const Color(0xFFF1F5F9)
                      : AppColors.indigoSoft,
                  child: Icon(
                    item.isAnonymous
                        ? Icons.visibility_off_rounded
                        : Icons.person_rounded,
                    size: 17,
                    color: item.isAnonymous
                        ? AppColors.textSecondary
                        : AppColors.indigo,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.roleApplied,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.displayHeading(
                          fontSize: 15.5,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        item.displayAuthor,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.indigoSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    item.stage,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.indigo,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Compact Red Problem Pill
            _SummaryStrip(
              bgColor: AppColors.redSoft,
              textColor: AppColors.redText,
              icon: Icons.error_outline_rounded,
              label: 'Gagal',
              text: item.failureReason,
              expanded: _expanded,
            ),
            const SizedBox(height: 8),

            // Compact Green Solution Pill
            _SummaryStrip(
              bgColor: AppColors.greenSoft,
              textColor: AppColors.greenText,
              icon: Icons.check_circle_outline_rounded,
              label: 'Solusi',
              text: item.solution,
              expanded: _expanded,
            ),
            const SizedBox(height: 10),

            // Minimal Footer
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: InkWell(
                      onTap: widget.onToggleUpvote,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: item.isUpvoted
                              ? AppColors.indigoSoft
                              : AppColors.background,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: item.isUpvoted
                                ? AppColors.indigo
                                : AppColors.borderSubtle,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              item.isUpvoted
                                  ? Icons.thumb_up_alt_rounded
                                  : Icons.thumb_up_alt_outlined,
                              size: 14,
                              color: item.isUpvoted
                                  ? AppColors.indigo
                                  : AppColors.textSecondary,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                'Membantu (${item.upvotes})',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: item.isUpvoted
                                      ? AppColors.indigo
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Text(
                  _expanded ? 'Tutup' : 'Detail',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.indigo,
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  onPressed: widget.onToggleBookmark,
                  tooltip: item.isBookmarked ? 'Hapus Simpanan' : 'Simpan',
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    item.isBookmarked
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    size: 20,
                    color: item.isBookmarked
                        ? AppColors.gold
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryStrip extends StatelessWidget {
  final Color bgColor;
  final Color textColor;
  final IconData icon;
  final String label;
  final String text;
  final bool expanded;

  const _SummaryStrip({
    required this.bgColor,
    required this.textColor,
    required this.icon,
    required this.label,
    required this.text,
    required this.expanded,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 15, color: textColor),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              maxLines: expanded ? 12 : 2,
              overflow: TextOverflow.ellipsis,
              text: TextSpan(
                style: TextStyle(
                  fontSize: 12.5,
                  color: textColor,
                  height: 1.4,
                ),
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  TextSpan(text: text),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
