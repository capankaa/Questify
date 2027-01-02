import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/challenge_data.dart';
import '../models/challenge_item.dart';
import '../models/mission.dart';
import '../models/user_profile.dart';
import '../widgets/daily_login_dialog.dart';
import '../widgets/game_ui.dart';
import '../widgets/illustrated_character.dart';

/// Playful Challenge Hub offering 2 modes requested by user:
/// 1. Skenario (Essay / scenario-based question)
/// 2. Temukan Kesalahan (Find the mistake)
/// Questions are unlocked & linked directly to learned mission materials.
class CaseStudiesTab extends StatefulWidget {
  final UserProfile profile;
  final List<Mission> missions;
  final Future<void> Function(String challengeId, int coins, int gems)
  onCompleteChallenge;
  final Future<void> Function(String challengeId) onFailChallenge;

  const CaseStudiesTab({
    super.key,
    required this.profile,
    required this.missions,
    required this.onCompleteChallenge,
    required this.onFailChallenge,
  });

  @override
  State<CaseStudiesTab> createState() => _CaseStudiesTabState();
}

class _CaseStudiesTabState extends State<CaseStudiesTab> {
  ChallengeType _mode = ChallengeType.scenario;

  int get _completedMissionsCount =>
      widget.missions.where((m) => m.status == MissionStatus.completed).length;

  void _openScenarioModal(ScenarioChallenge item) {
    final alreadyDone = widget.profile.isChallengeCompleted(item.id);
    final canClaimReward =
        !alreadyDone && !widget.profile.isChallengeFailed(item.id);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _ScenarioPlaySheet(
          item: item,
          characterId: widget.profile.characterId,
          canClaimReward: canClaimReward,
          onPassed: () async {
            if (canClaimReward) {
              await widget.onCompleteChallenge(
                item.id,
                item.rewardCoins,
                item.rewardGems,
              );
            }
          },
          onFailed: () => widget.onFailChallenge(item.id),
        ),
      ),
    );
  }

  void _openFindMistakeModal(FindMistakeChallenge item) {
    final alreadyDone = widget.profile.isChallengeCompleted(item.id);
    final canClaimReward =
        !alreadyDone && !widget.profile.isChallengeFailed(item.id);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _FindMistakePlaySheet(
          item: item,
          characterId: widget.profile.characterId,
          canClaimReward: canClaimReward,
          onPassed: () async {
            if (canClaimReward) {
              await widget.onCompleteChallenge(
                item.id,
                item.rewardCoins,
                item.rewardGems,
              );
            }
          },
          onFailed: () => widget.onFailChallenge(item.id),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scenarios = ChallengeData.scenariosFor(widget.profile.profession);
    final mistakes = ChallengeData.findMistakesFor(widget.profile.profession);
    final completedCount = widget.profile.completedChallengeIds.length;
    final totalCount = scenarios.length + mistakes.length;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _ChallengeBackdrop(),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                GameTopHudBar(
                  energy: widget.profile.energy,
                  maxEnergy: UserProfile.maxEnergy,
                  gems: widget.profile.gems,
                  coins: widget.profile.coins,
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 118),
                    children: [
                      // Hero Banner
                      GameChunkyCard(
                        color: const Color(0xFF34305E),
                        borderColor: const Color(0xFFFFED59),
                        lipColor: const Color(0xFF0A1426),
                        borderWidth: 2.8,
                        child: Row(
                          children: [
                            IllustratedCharacter(
                              characterId: widget.profile.characterId,
                              size: 62,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const GameStrokeText(
                                    'ARENA TANTANGAN!',
                                    fontSize: 18,
                                    fillColor: Color(0xFFFFED59),
                                    strokeColor: Color(0xFF0A1426),
                                    textAlign: TextAlign.left,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Uji materi yang sudah dipelajari! ($completedCount/$totalCount selesai)',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12.2,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white.withValues(
                                        alpha: 0.92,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Playful 2-Mode Switcher
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0A1426),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                            color: const Color(0xFF366BE5),
                            width: 2.5,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0xFF0A1426),
                              offset: Offset(0, 4),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            const gap = 6.0;
                            final segmentWidth =
                                (constraints.maxWidth - gap) / 2;

                            return SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: Stack(
                                children: [
                                  AnimatedPositioned(
                                    duration: const Duration(milliseconds: 340),
                                    curve: Curves.easeInOutCubic,
                                    top: 0,
                                    bottom: 0,
                                    left: _mode == ChallengeType.scenario
                                        ? 0
                                        : segmentWidth + gap,
                                    width: segmentWidth,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [
                                            Color(0xFF6941E2),
                                            Color(0xFF366BE5),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(22),
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 2,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _ModeTabButton(
                                          active:
                                              _mode == ChallengeType.scenario,
                                          label: 'Esai',
                                          onTap: () => setState(
                                            () =>
                                                _mode = ChallengeType.scenario,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: gap),
                                      Expanded(
                                        child: _ModeTabButton(
                                          active:
                                              _mode ==
                                              ChallengeType.findMistake,
                                          label: 'Temukan Masalah',
                                          onTap: () => setState(
                                            () => _mode =
                                                ChallengeType.findMistake,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),

                      if (_mode == ChallengeType.scenario)
                        ...scenarios.asMap().entries.map((entry) {
                          final level = entry.key + 1;
                          final sc = entry.value;
                          final locked =
                              _completedMissionsCount <
                              sc.requiredCompletedMissions;
                          final done = widget.profile.isChallengeCompleted(
                            sc.id,
                          );
                          return _ChallengeCard(
                            badgeText: 'ESAI • LEVEL $level',
                            title: sc.title,
                            subtitle: sc.scenario,
                            rewardCoins: sc.rewardCoins,
                            rewardGems: sc.rewardGems,
                            isLocked: locked,
                            isDone: done,
                            lockHint:
                                'Selesaikan ${sc.requiredCompletedMissions} misi dulu',
                            onTap: locked ? null : () => _openScenarioModal(sc),
                          );
                        })
                      else
                        ...mistakes.asMap().entries.map((entry) {
                          final level = entry.key + 1;
                          final fm = entry.value;
                          final locked =
                              _completedMissionsCount <
                              fm.requiredCompletedMissions;
                          final done = widget.profile.isChallengeCompleted(
                            fm.id,
                          );
                          return _ChallengeCard(
                            badgeText: 'TEMUKAN MASALAH • LEVEL $level',
                            title: fm.title,
                            subtitle: fm.contextHint,
                            rewardCoins: fm.rewardCoins,
                            rewardGems: fm.rewardGems,
                            isLocked: locked,
                            isDone: done,
                            lockHint:
                                'Selesaikan ${fm.requiredCompletedMissions} misi dulu',
                            onTap: locked
                                ? null
                                : () => _openFindMistakeModal(fm),
                          );
                        }),
                    ],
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

class _ChallengeBackdrop extends StatelessWidget {
  const _ChallengeBackdrop();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/images/map_data.jpg', fit: BoxFit.cover),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xD96941E2), Color(0xB9366BE5), Color(0xD904BDB8)],
              stops: [0, 0.48, 1],
            ),
          ),
        ),
      ],
    );
  }
}

class _ChallengeDetailHeader extends StatelessWidget {
  final VoidCallback onBack;

  const _ChallengeDetailHeader({required this.onBack});

  @override
  Widget build(BuildContext context) {
    final closeButton = SizedBox(
      width: 52,
      height: 52,
      child: IconButton(
        onPressed: onBack,
        style: IconButton.styleFrom(
          backgroundColor: const Color(0xFF152542),
          foregroundColor: Colors.white,
          shape: const CircleBorder(),
          side: const BorderSide(color: Colors.white, width: 2.5),
        ),
        icon: const Icon(
          Icons.close,
          size: 28,
          semanticLabel: 'Kembali ke tantangan',
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
      child: Align(alignment: Alignment.centerLeft, child: closeButton),
    );
  }
}

class _ChallengePrompt extends StatelessWidget {
  final int characterId;
  final String title;
  final String description;

  const _ChallengePrompt({
    required this.characterId,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        IllustratedCharacter(characterId: characterId, size: 66),
        const SizedBox(width: 8),
        Expanded(
          child: GameChunkyCard(
            color: const Color(0xFFFFFDF9),
            borderColor: const Color(0xFF04D6D3),
            lipColor: const Color(0xFF027876),
            radius: 22,
            borderWidth: 3,
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: GamePalette.navyDeep,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF475569),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

Future<void> _showChallengeRewardDialog({
  required BuildContext context,
  required String challengeTitle,
  required int rewardCoins,
  required int rewardGems,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: const Color(0xAA0A1426),
    builder: (dialogContext) => ClaimedRewardDialog(
      contextLabel: challengeTitle,
      rewardCoins: rewardCoins,
      rewardGems: rewardGems,
      description: 'Hadiah tantangan berhasil diklaim.',
      onContinue: () => Navigator.of(dialogContext).pop(),
      frameKey: const ValueKey('challenge_reward_dialog_frame'),
      titleKey: const ValueKey('challenge_reward_dialog_title'),
      continueButtonKey: const ValueKey(
        'challenge_reward_dialog_continue_button',
      ),
    ),
  );
}

class _ModeTabButton extends StatelessWidget {
  final bool active;
  final String label;
  final VoidCallback onTap;

  const _ModeTabButton({
    required this.active,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox.expand(
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 340),
            curve: Curves.easeInOutCubic,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : Colors.white70,
            ),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  final String badgeText;
  final String title;
  final String subtitle;
  final int rewardCoins;
  final int rewardGems;
  final bool isLocked;
  final bool isDone;
  final String lockHint;
  final VoidCallback? onTap;

  const _ChallengeCard({
    required this.badgeText,
    required this.title,
    required this.subtitle,
    required this.rewardCoins,
    required this.rewardGems,
    required this.isLocked,
    required this.isDone,
    required this.lockHint,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GameChunkyCard(
        color: Colors.white,
        borderColor: isDone
            ? const Color(0xFF309539)
            : isLocked
            ? const Color(0xFFCBD5E1)
            : const Color(0xFF6941E2),
        lipColor: isDone
            ? const Color(0xFF1E6A25)
            : isLocked
            ? const Color(0xFF7D7D7D)
            : const Color(0xFF3B1FA6),
        radius: 28,
        borderWidth: 3,
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isLocked
                              ? const [Color(0xFF858585), Color(0xFF737373)]
                              : const [Color(0xFF6941E2), Color(0xFF6941E2)],
                        ),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: Text(
                        badgeText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: isDone ? const Color(0xFFDCFCE7) : Colors.white,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: isDone
                          ? const Color(0xFF309539)
                          : const Color(0xFFFFC019),
                      width: 1.5,
                    ),
                  ),
                  child: isDone
                      ? Text(
                          '✓ SELESAI',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF309539),
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              'assets/images/misi/hud_coin.png',
                              width: 17,
                              height: 17,
                            ),
                            Text(
                              '+$rewardCoins',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF995900),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Image.asset(
                              'assets/images/misi/hud_xp.png',
                              width: 17,
                              height: 17,
                            ),
                            Text(
                              '+$rewardGems',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF27813C),
                              ),
                            ),
                          ],
                        ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: GamePalette.navyDeep,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF475569),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            if (isLocked)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF858585),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: const [
                    BoxShadow(color: Color(0xFF475569), offset: Offset(0, 4)),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.lock_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      lockHint,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              )
            else
              GameGlossyButton(
                label: isDone ? 'MAINKAN LAGI' : 'MULAI TANTANGAN!',
                icon: isDone ? Icons.refresh_rounded : Icons.play_arrow_rounded,
                gradientColors: isDone
                    ? const [Color(0xFF04D6D3), Color(0xFF366BE5)]
                    : const [Color(0xFFFFED59), Color(0xFFFFC019)],
                lipColor: isDone
                    ? const Color(0xFF0A1426)
                    : const Color(0xFF995900),
                textColor: isDone ? Colors.white : const Color(0xFF6B3600),
                borderRadius: 26,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                fontSize: 16,
                onPressed: onTap,
              ),
          ],
        ),
      ),
    );
  }
}

class _ScenarioPlaySheet extends StatefulWidget {
  final ScenarioChallenge item;
  final int characterId;
  final bool canClaimReward;
  final Future<void> Function() onPassed;
  final Future<void> Function() onFailed;

  const _ScenarioPlaySheet({
    required this.item,
    required this.characterId,
    required this.canClaimReward,
    required this.onPassed,
    required this.onFailed,
  });

  @override
  State<_ScenarioPlaySheet> createState() => _ScenarioPlaySheetState();
}

class _ScenarioPlaySheetState extends State<_ScenarioPlaySheet> {
  final TextEditingController _controller = TextEditingController();
  bool _evaluated = false;
  bool _isCorrect = false;
  bool _isRecordingFailure = false;
  int _matchedPoints = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submitEssay() async {
    final text = _controller.text.trim().toLowerCase();
    var hits = 0;
    for (final kw in widget.item.expectedKeywords) {
      if (text.contains(kw.toLowerCase())) hits++;
    }
    final isCorrect =
        text.length >= 15 && (hits >= 1 || text.split(' ').length >= 8);

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _evaluated = true;
      _isCorrect = isCorrect;
      _isRecordingFailure = !isCorrect && widget.canClaimReward;
      _matchedPoints = hits;
    });
    if (!isCorrect && widget.canClaimReward) {
      await widget.onFailed();
      if (!mounted) return;
      setState(() => _isRecordingFailure = false);
    }
  }

  Future<void> _claimEssay() async {
    if (widget.canClaimReward) {
      await widget.onPassed();
      if (!mounted) return;
      await _showChallengeRewardDialog(
        context: context,
        challengeTitle: widget.item.title,
        rewardCoins: widget.item.rewardCoins,
        rewardGems: widget.item.rewardGems,
      );
      if (!mounted) return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _ChallengeBackdrop(),
          SafeArea(
            child: Column(
              children: [
                _ChallengeDetailHeader(
                  onBack: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ChallengePrompt(
                          characterId: widget.characterId,
                          title: widget.item.title,
                          description: widget.item.question,
                        ),
                        const SizedBox(height: 12),
                        GameChunkyCard(
                          color: const Color(0xFFFFFDF9),
                          borderColor: const Color(0xFF6941E2),
                          lipColor: const Color(0xFF3B1FA6),
                          radius: 28,
                          borderWidth: 3,
                          padding: const EdgeInsets.all(17),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF6941E2),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  'SKENARIO',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                widget.item.scenario,
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF475569),
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _controller,
                          maxLines: 4,
                          enabled: !_evaluated,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: GamePalette.navyDeep,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Isi jawabanmu di sini...',
                            hintStyle: GoogleFonts.poppins(
                              color: const Color(0xFF64748B),
                            ),
                            filled: true,
                            fillColor: const Color(0xFFFFFDF9),
                            contentPadding: const EdgeInsets.all(16),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: const BorderSide(
                                color: Color(0xFF6941E2),
                                width: 2.5,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: const BorderSide(
                                color: Color(0xFF6941E2),
                                width: 2.5,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: const BorderSide(
                                color: Color(0xFF04B8B5),
                                width: 3,
                              ),
                            ),
                          ),
                        ),
                        if (_evaluated) ...[
                          const SizedBox(height: 18),
                          GameChunkyCard(
                            color: _isCorrect
                                ? const Color(0xFFDCFCE7)
                                : const Color(0xFFFFE4E6),
                            borderColor: _isCorrect
                                ? GamePalette.greenFace
                                : GamePalette.coralFace,
                            lipColor: _isCorrect
                                ? GamePalette.greenLip
                                : GamePalette.coralLip,
                            radius: 28,
                            borderWidth: 3,
                            padding: const EdgeInsets.all(17),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _isCorrect
                                        ? const Color(0xFF4ADE80)
                                        : GamePalette.coralFace,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    _isCorrect ? 'BENAR!' : 'SALAH!',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  _isCorrect
                                      ? 'Mantap! ($_matchedPoints kata kunci relevan terdeteksi) 🎉'
                                      : 'Kurang tepat!',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: _isCorrect
                                        ? const Color(0xFF14532D)
                                        : const Color(0xFF881337),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Contoh Jawaban Ideal:',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: _isCorrect
                                        ? const Color(0xFF166534)
                                        : const Color(0xFF881337),
                                  ),
                                ),
                                Text(
                                  widget.item.sampleAnswer,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: _isCorrect
                                        ? const Color(0xFF14532D)
                                        : const Color(0xFF881337),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
                    child: !_evaluated
                        ? GameGlossyButton.gold(
                            label: 'KIRIM JAWABAN',
                            icon: Icons.send_rounded,
                            borderRadius: 26,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            fontSize: 16,
                            onPressed: _submitEssay,
                          )
                        : _isCorrect
                        ? GameGlossyButton.gold(
                            label: widget.canClaimReward
                                ? 'KLAIM HADIAH!'
                                : 'KEMBALI',
                            borderRadius: 26,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            fontSize: 16,
                            onPressed: _claimEssay,
                          )
                        : GameGlossyButton.gold(
                            label: 'KEMBALI',
                            borderRadius: 26,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            fontSize: 16,
                            onPressed: _isRecordingFailure
                                ? null
                                : () => Navigator.of(context).pop(),
                          ),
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

class _FindMistakePlaySheet extends StatefulWidget {
  final FindMistakeChallenge item;
  final int characterId;
  final bool canClaimReward;
  final Future<void> Function() onPassed;
  final Future<void> Function() onFailed;

  const _FindMistakePlaySheet({
    required this.item,
    required this.characterId,
    required this.canClaimReward,
    required this.onPassed,
    required this.onFailed,
  });

  @override
  State<_FindMistakePlaySheet> createState() => _FindMistakePlaySheetState();
}

class _FindMistakePlaySheetState extends State<_FindMistakePlaySheet> {
  int? _picked;
  bool _checked = false;
  bool _isRecordingFailure = false;

  Future<void> _check() async {
    if (_picked == null) return;
    final isCorrect = _picked == widget.item.mistakeIndex;
    setState(() {
      _checked = true;
      _isRecordingFailure = !isCorrect && widget.canClaimReward;
    });
    if (!isCorrect && widget.canClaimReward) {
      await widget.onFailed();
      if (!mounted) return;
      setState(() => _isRecordingFailure = false);
    }
  }

  Future<void> _claimFindMistake() async {
    if (widget.canClaimReward) {
      await widget.onPassed();
      if (!mounted) return;
      await _showChallengeRewardDialog(
        context: context,
        challengeTitle: widget.item.title,
        rewardCoins: widget.item.rewardCoins,
        rewardGems: widget.item.rewardGems,
      );
      if (!mounted) return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isCorrect = _checked && _picked == widget.item.mistakeIndex;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _ChallengeBackdrop(),
          SafeArea(
            child: Column(
              children: [
                _ChallengeDetailHeader(
                  onBack: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ChallengePrompt(
                          characterId: widget.characterId,
                          title: widget.item.title,
                          description: widget.item.contextHint,
                        ),
                        const SizedBox(height: 20),
                        ...List.generate(widget.item.lines.length, (i) {
                          final line = widget.item.lines[i];
                          final isPicked = _picked == i;
                          final isTarget = i == widget.item.mistakeIndex;

                          Color bg = const Color(0xFFFFFDF9);
                          Color border = const Color(0xFFCBD5E1);
                          Color lip = const Color(0xFF64748B);

                          if (_checked) {
                            if (isTarget) {
                              bg = const Color(0xFFDCFCE7);
                              border = const Color(0xFF22C55E);
                              lip = const Color(0xFF15803D);
                            } else if (isPicked) {
                              bg = const Color(0xFFFFE4E6);
                              border = GamePalette.coralFace;
                              lip = GamePalette.coralLip;
                            }
                          } else if (isPicked) {
                            bg = const Color(0xFFFFFBEB);
                            border = const Color(0xFFFFC019);
                            lip = const Color(0xFF995900);
                          }

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Semantics(
                              button: true,
                              selected: isPicked,
                              child: InkWell(
                                onTap: _checked
                                    ? null
                                    : () => setState(() => _picked = i),
                                borderRadius: BorderRadius.circular(24),
                                child: Container(
                                  width: double.infinity,
                                  constraints: const BoxConstraints(
                                    minHeight: 76,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 13,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: bg,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: border,
                                      width: 2.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: lip,
                                        offset: const Offset(0, 4),
                                        blurRadius: 0,
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: _checked && isTarget
                                              ? const Color(0xFF4ADE80)
                                              : GamePalette.navyPill,
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          line.label,
                                          style: GoogleFonts.poppins(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: _checked && isTarget
                                                ? const Color(0xFF166534)
                                                : Colors.white,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          line.content,
                                          style: GoogleFonts.robotoMono(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: GamePalette.navyDeep,
                                          ),
                                        ),
                                      ),
                                      if (_checked && isTarget) ...[
                                        const SizedBox(width: 6),
                                        const Icon(
                                          Icons.check_circle,
                                          color: Color(0xFF16A34A),
                                          size: 26,
                                        ),
                                      ],
                                      if (_checked &&
                                          isPicked &&
                                          !isTarget) ...[
                                        const SizedBox(width: 6),
                                        const Icon(
                                          Icons.cancel,
                                          color: Color(0xFFEF476F),
                                          size: 24,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                        if (_checked) ...[
                          const SizedBox(height: 6),
                          GameChunkyCard(
                            color: isCorrect
                                ? const Color(0xFFDCFCE7)
                                : const Color(0xFFFFE4E6),
                            borderColor: isCorrect
                                ? const Color(0xFF22C55E)
                                : GamePalette.coralFace,
                            lipColor: isCorrect
                                ? const Color(0xFF15803D)
                                : GamePalette.coralLip,
                            radius: 28,
                            borderWidth: 3,
                            padding: const EdgeInsets.all(17),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isCorrect
                                      ? 'Ketemu! Mata Detektifmu Tajam! 🕵️‍♂️'
                                      : 'Belum Tepat! Ini Kesalahan Sebenarnya:',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: isCorrect
                                        ? const Color(0xFF14532D)
                                        : const Color(0xFF881337),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  widget.item.explanation,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF334155),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Perbaikan: ${widget.item.fixSuggestion}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF166534),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
                    child: !_checked
                        ? GameGlossyButton.gold(
                            label: 'CEK KESALAHAN!',
                            icon: Icons.search_rounded,
                            borderRadius: 26,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            fontSize: 16,
                            onPressed: _picked == null ? null : _check,
                          )
                        : GameGlossyButton.gold(
                            label: isCorrect
                                ? widget.canClaimReward
                                      ? 'KLAIM HADIAH'
                                      : 'KEMBALI'
                                : 'KEMBALI',
                            borderRadius: 26,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            fontSize: 16,
                            onPressed: _isRecordingFailure
                                ? null
                                : isCorrect && widget.canClaimReward
                                ? _claimFindMistake
                                : () => Navigator.of(context).pop(),
                          ),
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
