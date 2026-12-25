import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/initial_data.dart';
import '../models/mission.dart';
import '../models/user_profile.dart';
import '../widgets/game_ui.dart';
import '../widgets/illustrated_character.dart';

/// Profile Screen focused cleanly on User Settings & Game Settings,
/// with a quick launcher into the Shop popup to buy/equip heroes.
class ProfileTab extends StatefulWidget {
  final UserProfile profile;
  final List<Mission> missions;
  final VoidCallback onOpenStore;
  final VoidCallback onEditProfile;
  final VoidCallback onSwitchCareer;
  final Future<void> Function() onResetProgress;
  final VoidCallback onLogout;

  const ProfileTab({
    super.key,
    required this.profile,
    required this.missions,
    required this.onOpenStore,
    required this.onEditProfile,
    required this.onSwitchCareer,
    required this.onResetProgress,
    required this.onLogout,
  });

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  bool _sfxEnabled = true;
  bool _animationsEnabled = true;
  bool _remindersEnabled = true;

  Future<void> _confirmReset() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(
          'Reset Progres Misi?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Semua bintang dan status misi pada jalur karier ini akan diulang dari awal.',
          style: GoogleFonts.poppins(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Reset',
              style: TextStyle(color: Color(0xFFBE123C)),
            ),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await widget.onResetProgress();
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.profile;
    final completedCount = widget.missions
        .where((m) => m.status == MissionStatus.completed)
        .length;
    final totalStars = widget.missions.fold<int>(0, (s, m) => s + m.stars);
    final levelInfo = InitialData.getLevelInfo(completedCount);
    final ownedCount = profile.unlockedCharacterIds.length;
    final totalHeroes = InitialData.characterOptions.length;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.35, 0.72, 1.0],
            colors: [
              Color(0xFF6941E2),
              Color(0xFF366BE5),
              Color(0xFFE0ECFF),
              Color(0xFFF2F7FF),
            ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              GameTopHudBar(
                energy: profile.energy,
                maxEnergy: UserProfile.maxEnergy,
                gems: profile.gems,
                coins: profile.coins,
                onTapCoins: widget.onOpenStore,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 120),
                  children: [
                    // Profile Summary Card
                    GameChunkyCard(
                      color: const Color(0xFF152542),
                      borderColor: GamePalette.goldBright,
                      lipColor: GamePalette.navyOutline,
                      borderWidth: 3,
                      radius: 26,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFFDF9),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: GamePalette.goldBright,
                                    width: 2.6,
                                  ),
                                ),
                                child: IllustratedCharacter(
                                  characterId: profile.characterId,
                                  size: 68,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [
                                            GamePalette.tealTop,
                                            GamePalette.tealFace,
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        'LV.${levelInfo.level} • ${profile.profession.badgeLabel}',
                                        style: GoogleFonts.poppins(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      profile.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.poppins(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                    Text(
                                      profile.profession.title,
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              _StatMini(label: 'Misi', value: '$completedCount'),
                              const SizedBox(width: 8),
                              _StatMini(label: 'Bintang', value: '★ $totalStars'),
                              const SizedBox(width: 8),
                              _StatMini(
                                label: 'Hero',
                                value: '$ownedCount/$totalHeroes',
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          GameGlossyButton.purple(
                            label: 'BUKA TOKO HERO ($ownedCount/$totalHeroes)',
                            icon: Icons.storefront_rounded,
                            fontSize: 14,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 11,
                            ),
                            onPressed: widget.onOpenStore,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),
                    _SectionHeader(label: 'PENGATURAN USER'),
                    const SizedBox(height: 8),
                    GameChunkyCard(
                      color: const Color(0xFFFFFDF9),
                      borderColor: Colors.white,
                      lipColor: const Color(0xFFCBD5E1),
                      radius: 22,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      child: Column(
                        children: [
                          _SettingRow(
                            icon: Icons.edit_rounded,
                            iconColor: const Color(0xFF6941E2),
                            title: 'Edit Nama & Avatar',
                            subtitle: profile.name,
                            onTap: widget.onEditProfile,
                          ),
                          const Divider(height: 1),
                          _SettingRow(
                            icon: Icons.swap_horiz_rounded,
                            iconColor: const Color(0xFF366BE5),
                            title: 'Ganti Jalur Karier',
                            subtitle: profile.profession.title,
                            onTap: widget.onSwitchCareer,
                          ),
                          const Divider(height: 1),
                          _SettingRow(
                            icon: Icons.schedule_rounded,
                            iconColor: const Color(0xFF04B8B5),
                            title: 'Target Belajar Harian',
                            subtitle:
                                '${profile.dailyGoal.durationLabel} (${profile.dailyGoal.paceLabel})',
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),
                    _SectionHeader(label: 'PENGATURAN GAME'),
                    const SizedBox(height: 8),
                    GameChunkyCard(
                      color: const Color(0xFFFFFDF9),
                      borderColor: Colors.white,
                      lipColor: const Color(0xFFCBD5E1),
                      radius: 22,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      child: Column(
                        children: [
                          _ToggleRow(
                            icon: Icons.volume_up_rounded,
                            iconColor: const Color(0xFF6941E2),
                            title: 'Efek Suara (SFX)',
                            subtitle: 'Bunyi tombol & klaim hadiah',
                            value: _sfxEnabled,
                            onChanged: (v) => setState(() => _sfxEnabled = v),
                          ),
                          const Divider(height: 1),
                          _ToggleRow(
                            icon: Icons.motion_photos_on_rounded,
                            iconColor: const Color(0xFF366BE5),
                            title: 'Animasi Karakter',
                            subtitle: 'Gerakan idle & transisi menu',
                            value: _animationsEnabled,
                            onChanged: (v) =>
                                setState(() => _animationsEnabled = v),
                          ),
                          const Divider(height: 1),
                          _ToggleRow(
                            icon: Icons.notifications_active_rounded,
                            iconColor: const Color(0xFFF5B700),
                            title: 'Pengingat Harian',
                            subtitle: 'Jaga streak belajarmu setiap hari',
                            value: _remindersEnabled,
                            onChanged: (v) =>
                                setState(() => _remindersEnabled = v),
                          ),
                          const Divider(height: 1),
                          _SettingRow(
                            icon: Icons.restart_alt_rounded,
                            iconColor: const Color(0xFFBE123C),
                            title: 'Reset Progres Misi',
                            subtitle: 'Ulangi level dari awal',
                            onTap: _confirmReset,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),
                    GameGlossyButton.coral(
                      label: 'KELUAR AKUN (LOGOUT)',
                      icon: Icons.logout_rounded,
                      fontSize: 14.5,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      onPressed: widget.onLogout,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;

  const _SectionHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: GoogleFonts.poppins(
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.1,
        color: const Color(0xFF152542),
      ),
    );
  }
}

class _StatMini extends StatelessWidget {
  final String label;
  final String value;

  const _StatMini({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: GamePalette.goldBright,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.poppins(fontSize: 10.5, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _SettingRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: GamePalette.navyDeep,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.poppins(
          fontSize: 11.5,
          color: const Color(0xFF475569),
        ),
      ),
      trailing: onTap != null
          ? const Icon(Icons.chevron_right_rounded, color: Color(0xFF64748B))
          : null,
      onTap: onTap,
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
      contentPadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      secondary: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: GamePalette.navyDeep,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.poppins(
          fontSize: 11.5,
          color: const Color(0xFF475569),
        ),
      ),
      activeThumbColor: const Color(0xFF6941E2),
      value: value,
      onChanged: onChanged,
    );
  }
}
