import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup_karier/widgets/game_ui.dart';

void main() {
  testWidgets('top resource indicators are display-only', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: GameTopHudBar(
            energy: 3,
            maxEnergy: 5,
            gems: 8,
            coins: 1234,
            xp: 42,
          ),
        ),
      ),
    );

    final hud = find.byType(GameTopHudBar);
    expect(find.text('3/5'), findsOneWidget);
    expect(find.text('1,234'), findsOneWidget);
    expect(find.text('42'), findsOneWidget);
    expect(
      find.descendant(of: hud, matching: find.byType(GestureDetector)),
      findsNothing,
    );
  });
}
