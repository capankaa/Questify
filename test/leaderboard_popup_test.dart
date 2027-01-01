import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:levelup_karier/models/user_profile.dart';
import 'package:levelup_karier/screens/leaderboard_tab.dart';

void main() {
  testWidgets(
    'leaderboard filter slides to role and header stays above panel',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var closed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: LeaderboardTab(
            profile: const UserProfile(
              name: 'Tester',
              profession: CareerProfession.webDev,
            ),
            onClose: () => closed = true,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      final panelTop = tester
          .getTopLeft(find.byKey(const ValueKey('leaderboard_content_panel')))
          .dy;
      expect(
        tester.getTopLeft(find.text('PERINGKAT').first).dy,
        lessThan(panelTop),
      );
      expect(
        tester.getTopLeft(find.byIcon(Icons.close_rounded)).dy,
        lessThan(panelTop),
      );
      expect(find.text('Semua'), findsOneWidget);

      final activeFilter = find.byKey(
        const ValueKey('leaderboard_active_filter'),
      );
      final startLeft = tester.getTopLeft(activeFilter).dx;
      await tester.tap(find.byKey(const ValueKey('leaderboard_filter_role')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      final midwayLeft = tester.getTopLeft(activeFilter).dx;
      expect(midwayLeft, greaterThan(startLeft));

      await tester.pump(const Duration(milliseconds: 180));
      final endLeft = tester.getTopLeft(activeFilter).dx;
      expect(endLeft, greaterThan(midwayLeft));

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();
      expect(closed, isTrue);

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
