# Targeted UI audit follow-up

Approved findings 1 and 2 from `audit-001-2026-12-23.md` are resolved.

1. The onboarding name step now shows the starter character and a centered
   nickname field. The bonus copy and extra character chips are removed; the
   starter rewards and character data remain unchanged.
2. Mission-map actions now vary between circular and rounded-square faces, with
   distinct colors and visible action labels. Their existing actions are kept,
   and each control has an explicit semantic name. The megaphone action still
   opens the tips dialog, so it is labeled “TIPS” rather than implying an audio
   toggle.

The map button's level sheet also overflowed at a 360 × 760 phone viewport.
It is now height-constrained and scrollable.

Verification:

- `flutter test`: passed, including onboarding at 360 × 640 and all mission-map
  controls plus the map sheet at 360 × 760.
- `git diff --check`: passed; Git only reported existing CRLF conversion
  warnings.
- `flutter analyze` on the changed Dart files reported no errors, but exits
  non-zero for two existing unused declarations: `totalStars` in
  `missions_tab.dart` and `_GlossyGemBadge` in `game_ui.dart`. These are outside
  this UI request and were left unchanged.
- Checked button icon contrast against the endpoints of the new color
  gradients; the lowest tested ratio is 3.06:1 for non-text icon contrast.
