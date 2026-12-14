import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:levelup_karier/main.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> verifyFullFlowAtSize(WidgetTester tester, Size size) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const LevelUpKarierApp());

    // Splash screen renders
    expect(find.text('KarirQuest'), findsOneWidget);

    // Wait for splash timer (1400ms) + transition to AuthScreen
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();

    // AuthScreen: Register new account
    expect(find.text('Daftar Akun'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'andi@karirquest.app');
    await tester.enterText(find.byType(TextField).at(1), '123456');
    final toProfBtn = find.text('Lanjut Pilih Profesi');
    await tester.ensureVisible(toProfBtn);
    await tester.tap(toProfBtn);
    await tester.pumpAndSettle();

    // Step 1: Pilih Profesi
    expect(find.text('Pilih Jalur Profesimu!'), findsOneWidget);
    await tester.tap(find.text('Programmer'));
    await tester.pumpAndSettle();
    final nextBtn = find.text('Lanjut Buat Akun & Karakter');
    await tester.scrollUntilVisible(
      nextBtn,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(nextBtn);
    await tester.pumpAndSettle();

    // Step 2: Buat Akun & Karakter
    expect(find.text('Buat Profil & Pilih Karakter'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Andi Pratama');
    final foxy = find.text('Foxy');
    await tester.scrollUntilVisible(
      foxy,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(foxy);
    await tester.pumpAndSettle();
    final startBtn = find.text('Mulai Petualangan Karier!');
    await tester.scrollUntilVisible(
      startBtn,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(startBtn);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    // Tab 1: Misi
    expect(find.text('Halo, Andi Pratama!'), findsOneWidget);
    expect(find.text('1.1'), findsOneWidget);

    // Tab 2: Studi Kasus
    await tester.tap(find.text('Studi Kasus'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Studi Kasus & Pengumpulan'), findsOneWidget);

    // Tab 3: Evaluasi
    await tester.tap(find.text('Evaluasi'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Arsip Bedah Gagal'), findsOneWidget);

    // Tab 4: Portofolio
    await tester.tap(find.text('Portofolio'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Portofolio Otomatis'), findsOneWidget);
  }

  for (final size in const [
    Size(320, 568),
    Size(360, 800),
    Size(430, 932),
  ]) {
    testWidgets(
      'KarirQuest responsive full flow on ${size.width.toInt()}x${size.height.toInt()}',
      (tester) => verifyFullFlowAtSize(tester, size),
    );
  }
}
