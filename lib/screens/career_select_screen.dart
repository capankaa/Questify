import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/arena_themes.dart';
import '../models/mission.dart';
import '../models/user_profile.dart';
import '../services/storage_service.dart';
import '../widgets/game_ui.dart';
import '../widgets/illustrated_character.dart';
import '../widgets/profession_illustration.dart';
import 'home_screen.dart';

/// Playful game-styled Career Selection screen shown right after Login,
/// and also reusable anytime from the Adventure Map / Profile so players can
/// freely visit & try other careers without losing progress in any career.
class CareerSelectScreen extends StatefulWidget {
  final UserProfile profile;
  final bool isSwitchingMode;

  const CareerSelectScreen({
    super.key,
    required this.profile,
    this.isSwitchingMode = false,
  });

  @override
  State<CareerSelectScreen> createState() => _CareerSelectScreenState();
}

class _CareerSelectScreenState extends State<CareerSelectScreen> {
  final StorageService _storage = StorageService();

  late CareerProfession _selected;
  final Map<CareerProfession, int> _completedByCareer = {};
  final Map<CareerProfession, int> _totalByCareer = {};
  final Map<CareerProfession, int> _starsByCareer = {};
  bool _loadingProgress = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selected = widget.profile.profession;
    _loadAllCareerProgress();
  }

  Future<void> _loadAllCareerProgress() async {
    for (final prof in CareerProfession.values) {
      final missions = await _storage.loadMissions(profession: prof);
      _completedByCareer[prof] = missions
          .where((m) => m.status == MissionStatus.completed)
          .length;
      _totalByCareer[prof] = missions.length;
      _starsByCareer[prof] = missions.fold<int>(0, (s, m) => s + m.stars);
    }
    if (!mounted) return;
    setState(() => _loadingProgress = false);
  }

  Future<void> _confirmCareer() async {
    if (_saving) return;
    setState(() => _saving = true);

    final updated = widget.profile.copyWith(profession: _selected);
    await _storage.saveProfile(updated);

    if (!mounted) return;
    if (widget.isSwitchingMode) {
      Navigator.of(context).pop(updated);
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => HomeScreen(initialProfile: updated)),
      );
    }
  }

  Color _accentFor(CareerProfession prof) {
    switch (prof) {
      case CareerProfession.webDev:
        return const Color(0xFF0284C7);
      case CareerProfession.mobileDev:
        return const Color(0xFF10B981);
      case CareerProfession.gameDev:
        return const Color(0xFF7C3AED);
      case CareerProfession.dataAnalyst:
        return const Color(0xFFF59E0B);
      case CareerProfession.uiux:
        return const Color(0xFFEC4899);
    }
  }

  Color _lipFor(CareerProfession prof) {
    switch (prof) {
      case CareerProfession.webDev:
        return const Color(0xFF075985);
      case CareerProfession.mobileDev:
        return const Color(0xFF047857);
      case CareerProfession.gameDev:
        return const Color(0xFF5B21B6);
      case CareerProfession.dataAnalyst:
        return const Color(0xFFB45309);
      case CareerProfession.uiux:
        return const Color(0xFF9D174D);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/arena_1.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  Container(color: const Color(0xFF3B82F6)),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.5, 1.0],
                  colors: [
                    const Color(0xFF6941E2).withValues(alpha: 0.76),
                    const Color(0xFF366BE5).withValues(alpha: 0.78),
                    const Color(0xFF04D6D3).withValues(alpha: 0.62),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Top Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                  child: Row(
                    children: [
                      if (widget.isSwitchingMode) ...[
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: GamePalette.navyPill,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 2,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: GamePalette.navyOutline,
                                  offset: Offset(0, 3),
                                  blurRadius: 0,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.arrow_back_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: widget.isSwitchingMode
                              ? CrossAxisAlignment.start
                              : CrossAxisAlignment.center,
                          children: [
                            GameStrokeText(
                              widget.isSwitchingMode
                                  ? 'MAMPIR KARIER LAIN'
                                  : 'PILIH KARIERMU!',
                              fontSize: 22,
                              fillColor: GamePalette.goldBright,
                              strokeColor: GamePalette.navyDeep,
                              strokeWidth: 4,
                              textAlign: widget.isSwitchingMode
                                  ? TextAlign.left
                                  : TextAlign.center,
                            ),
                            Text(
                              'Halo, ${widget.profile.name}! Progres tiap karier tersimpan aman.',
                              textAlign: widget.isSwitchingMode
                                  ? TextAlign.left
                                  : TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: 12.2,
                                fontWeight: FontWeight.w700,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Mascot Greeting Bubble
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                  child: Row(
                    children: [
                      IllustratedCharacter(
                        characterId: widget.profile.characterId,
                        size: 54,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: GamePalette.tealTop,
                              width: 2,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: GamePalette.tealLip,
                                offset: Offset(0, 3),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                          child: Text(
                            'Pilih jalur utama dulu — nanti kamu bebas mampir & coba semua karier lainnya kapan saja!',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: GamePalette.navyDeep,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Career Cards List
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    physics: const BouncingScrollPhysics(),
                    itemCount: CareerProfession.values.length,
                    itemBuilder: (context, index) {
                      final prof = CareerProfession.values[index];
                      final isSelected = prof == _selected;
                      final isCurrent = prof == widget.profile.profession;
                      final accent = _accentFor(prof);
                      final lip = _lipFor(prof);
                      final done = _completedByCareer[prof] ?? 0;
                      final total = _totalByCareer[prof] ?? 45;
                      final stars = _starsByCareer[prof] ?? 0;
                      final ratio = total == 0 ? 0.0 : done / total;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: GestureDetector(
                          onTap: () => setState(() => _selected = prof),
                          child: AnimatedScale(
                            scale: isSelected ? 1.02 : 1.0,
                            duration: const Duration(milliseconds: 120),
                            child: GameChunkyCard(
                              color: isSelected
                                  ? const Color(0xFFFFFEF5)
                                  : Colors.white,
                              borderColor: isSelected
                                  ? GamePalette.goldBright
                                  : accent,
                              lipColor: isSelected
                                  ? GamePalette.goldLip
                                  : lip,
                              borderWidth: isSelected ? 3.2 : 2.2,
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  Container(
                                    width: 58,
                                    height: 58,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: accent,
                                        width: 2.2,
                                      ),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          Image.asset(
                                            CareerMapStyle.forProfession(
                                              prof,
                                            ).levelAssets.first,
                                            fit: BoxFit.cover,
                                          ),
                                          Container(
                                            color: Colors.black.withValues(
                                              alpha: 0.12,
                                            ),
                                          ),
                                          Center(
                                            child: ProfessionIllustration(
                                              profession: prof,
                                              size: 38,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                prof.title,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: GoogleFonts.poppins(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w700,
                                                  color: GamePalette.navyDeep,
                                                ),
                                              ),
                                            ),
                                            if (isCurrent) ...[
                                              const SizedBox(width: 6),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 6,
                                                      vertical: 2,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: GamePalette.tealFace,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        999,
                                                      ),
                                                ),
                                                child: Text(
                                                  'AKTIF',
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 8.5,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        Text(
                                          prof.tagline,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.poppins(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF475569),
                                            height: 1.25,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        if (!_loadingProgress) ...[
                                          Row(
                                            children: [
                                              Expanded(
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        999,
                                                      ),
                                                  child:
                                                      LinearProgressIndicator(
                                                        value: ratio,
                                                        minHeight: 7,
                                                        backgroundColor:
                                                            const Color(
                                                              0xFFE2E8F0,
                                                            ),
                                                        valueColor:
                                                            AlwaysStoppedAnimation<
                                                              Color
                                                            >(accent),
                                                      ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                '$done/$total • ★$stars',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 10.5,
                                                  color: const Color(
                                                    0xFF334155,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(
                                    isSelected
                                        ? Icons.check_circle_rounded
                                        : Icons.radio_button_unchecked_rounded,
                                    size: 28,
                                    color: isSelected
                                        ? GamePalette.greenFace
                                        : const Color(0xFFCBD5E1),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Bottom Play CTA
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    8,
                    16,
                    MediaQuery.paddingOf(context).bottom + 14,
                  ),
                  child: GameGlossyButton(
                    label: _saving
                        ? 'MEMUAT ARENA...'
                        : 'MAIN ${_selected.title.toUpperCase()}!',
                    icon: Icons.play_arrow_rounded,
                    fontSize: 15.5,
                    onPressed: _saving ? null : _confirmCareer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
