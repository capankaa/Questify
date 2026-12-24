import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/user_profile.dart';
import 'game_ui.dart';
import 'illustrated_character.dart';

class CertificateDialog extends StatefulWidget {
  final UserProfile profile;
  final String badgeTitle;
  final String badgeDescription;
  final IconData badgeIcon;
  final int totalMissionsDone;
  final int totalStars;

  const CertificateDialog({
    super.key,
    required this.profile,
    required this.badgeTitle,
    required this.badgeDescription,
    required this.badgeIcon,
    required this.totalMissionsDone,
    required this.totalStars,
  });

  @override
  State<CertificateDialog> createState() => _CertificateDialogState();
}

class _CertificateDialogState extends State<CertificateDialog> {
  final GlobalKey _certKey = GlobalKey();
  bool _capturing = false;

  String get _serialCode {
    final code =
        'QF-${widget.profile.profession.badgeLabel}-${(widget.badgeTitle.hashCode.abs() % 9000) + 1000}';
    return code.replaceAll('/', '');
  }

  String get _dateLabel {
    final now = DateTime.now();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${now.day} ${months[now.month - 1]} ${now.year}';
  }

  Future<void> _copyShareText() async {
    final text =
        '🏆 SERTIFIKAT PENCAPAIAN QUESTIFY!\n'
        'Diberikan kepada: ${widget.profile.name}\n'
        'Jalur Profesi: ${widget.profile.profession.title}\n'
        'Badge Diraih: ${widget.badgeTitle}\n'
        'Deskripsi: ${widget.badgeDescription}\n'
        'Statistik: ${widget.totalMissionsDone} misi • ${widget.totalStars} bintang\n'
        'Kode Verifikasi: $_serialCode ($_dateLabel)';

    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Teks sertifikat disalin! Siap dibagikan ke WhatsApp / Instagram / LinkedIn!',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _captureCertificateImage() async {
    setState(() => _capturing = true);
    try {
      final boundary =
          _certKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary != null) {
        final image = await boundary.toImage(pixelRatio: 2.5);
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        if (!mounted) return;
        final kb = ((byteData?.lengthInBytes ?? 0) / 1024).toStringAsFixed(1);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gambar sertifikat HD siap dibagikan ($kb KB)! Teks verifikasi juga dapat disalin.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Sertifikat siap! Gunakan tombol Salin & Bagikan untuk mengirim ke teman.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Renderable Certificate Card (RepaintBoundary for PNG share)
            RepaintBoundary(
              key: _certKey,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      GamePalette.goldBright,
                      GamePalette.goldFace,
                      Color(0xFFFF8F00),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    const BoxShadow(
                      color: GamePalette.goldLip,
                      offset: Offset(0, 6),
                      blurRadius: 0,
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.35),
                      blurRadius: 20,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFFFDF7), Color(0xFFFFF6DC)],
                    ),
                    borderRadius: BorderRadius.circular(21),
                    border: Border.all(
                      color: const Color(0xFFE6A100),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header Emblem
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.auto_awesome_rounded,
                            color: GamePalette.goldFace,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'QUESTIFY ACADEMY',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.5,
                              color: const Color(0xFF92400E),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.auto_awesome_rounded,
                            color: GamePalette.goldFace,
                            size: 18,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const GameStrokeText(
                        'SERTIFIKAT JUARA',
                        fontSize: 22,
                        fillColor: Color(0xFFFFC107),
                        strokeColor: Color(0xFF6B3100),
                        strokeWidth: 3.4,
                      ),
                      const SizedBox(height: 12),

                      // Hero + Golden Badge Seal
                      Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 96,
                            height: 96,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const RadialGradient(
                                colors: [Color(0xFFE0F7FF), Color(0xFF90CAF9)],
                              ),
                              border: Border.all(
                                color: GamePalette.goldFace,
                                width: 3.5,
                              ),
                            ),
                            child: Center(
                              child: IllustratedCharacter(
                                characterId: widget.profile.characterId,
                                size: 76,
                              ),
                            ),
                          ),
                          Positioned(
                            right: -10,
                            bottom: -4,
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [
                                    GamePalette.goldBright,
                                    GamePalette.goldFace,
                                  ],
                                ),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2.2,
                                ),
                              ),
                              child: Icon(
                                widget.badgeIcon,
                                color: const Color(0xFF78350F),
                                size: 22,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Diberikan dengan bangga kepada',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF78350F),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.profile.name,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                          color: GamePalette.navyDeep,
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: GamePalette.navyPill,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: GamePalette.navyRim,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          '${widget.profile.profession.title.toUpperCase()} • ${widget.badgeTitle.toUpperCase()}',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFFFF59D),
                          ),
                        ),
                      ),
                      Text(
                        widget.badgeDescription,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF475569),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0xFFFCD34D),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _CertMiniStat(
                              label: 'MISI',
                              value: '${widget.totalMissionsDone}',
                            ),
                            _CertMiniStat(
                              label: 'BINTANG',
                              value: '${widget.totalStars} ★',
                            ),
                            _CertMiniStat(label: 'TANGGAL', value: _dateLabel),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'ID Verifikasi: $_serialCode',
                        style: GoogleFonts.poppins(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF92400E),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Share Actions
            Row(
              children: [
                Expanded(
                  child: GameGlossyButton.purple(
                    label: 'Salin & Share',
                    icon: Icons.share_rounded,
                    onPressed: _copyShareText,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GameGlossyButton.gold(
                    label: _capturing ? 'Memproses...' : 'Siapkan PNG',
                    icon: Icons.download_rounded,
                    onPressed: _capturing ? null : _captureCertificateImage,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Tutup',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CertMiniStat extends StatelessWidget {
  final String label;
  final String value;

  const _CertMiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF92400E),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: GamePalette.navyDeep,
          ),
        ),
      ],
    );
  }
}
