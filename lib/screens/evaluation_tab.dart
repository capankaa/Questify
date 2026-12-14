import 'package:flutter/material.dart';

import '../data/initial_data.dart';
import '../models/postmortem_item.dart';
import '../theme/app_colors.dart';
import '../widgets/postmortem_card.dart';
import 'add_postmortem_sheet.dart';

class EvaluationTab extends StatefulWidget {
  final List<PostmortemItem> items;
  final Future<void> Function(PostmortemItem item) onAddPostmortem;
  final Future<void> Function(String id) onToggleUpvote;
  final Future<void> Function(String id) onToggleBookmark;

  const EvaluationTab({
    super.key,
    required this.items,
    required this.onAddPostmortem,
    required this.onToggleUpvote,
    required this.onToggleBookmark,
  });

  @override
  State<EvaluationTab> createState() => _EvaluationTabState();
}

class _EvaluationTabState extends State<EvaluationTab> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedStage = 'Semua';
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openAddSheet() async {
    final newItem = await showModalBottomSheet<PostmortemItem>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddPostmortemSheet(),
    );

    if (newItem != null) {
      await widget.onAddPostmortem(newItem);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Catatan evaluasi berhasil ditambahkan!'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  List<PostmortemItem> get _filteredItems {
    return widget.items.where((item) {
      final matchesStage =
          _selectedStage == 'Semua' || item.stage == _selectedStage;
      if (!matchesStage) return false;

      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return item.roleApplied.toLowerCase().contains(q) ||
          item.stage.toLowerCase().contains(q) ||
          item.failureReason.toLowerCase().contains(q) ||
          item.solution.toLowerCase().contains(q) ||
          item.displayAuthor.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredItems;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Arsip Bedah Gagal'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: _openAddSheet,
              icon: const Icon(Icons.add_circle_rounded, size: 19),
              label: const Text(
                'Tulis',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.indigo,
                backgroundColor: AppColors.indigoSoft,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.card,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val.trim()),
                  decoration: InputDecoration(
                    hintText: 'Cari posisi, kendala, atau solusi...',
                    hintStyle: const TextStyle(
                      fontSize: 13.5,
                      color: AppColors.textMuted,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.textSecondary,
                    ),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.background,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.indigo,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: InitialData.postmortemStages.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final stage = InitialData.postmortemStages[index];
                      final isSelected = stage == _selectedStage;
                      return FilterChip(
                        label: Text(stage),
                        selected: isSelected,
                        onSelected: (_) {
                          setState(() => _selectedStage = stage);
                        },
                        showCheckmark: false,
                        selectedColor: AppColors.indigoSoft,
                        backgroundColor: AppColors.background,
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.indigo
                              : AppColors.border,
                        ),
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected
                              ? AppColors.indigo
                              : AppColors.textSecondary,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.search_off_rounded,
                            size: 48,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Belum ada catatan yang cocok',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Coba ubah kata kunci atau pilih filter tahap lain.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 104),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      return PostmortemCard(
                        item: item,
                        onToggleUpvote: () => widget.onToggleUpvote(item.id),
                        onToggleBookmark: () =>
                            widget.onToggleBookmark(item.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
