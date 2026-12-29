import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:panchang_app/models/panchang_location.dart';
import 'package:panchang_app/screens/day_detail_screen.dart';
import 'package:panchang_app/screens/dina_varshika_screen.dart';
import 'package:panchang_app/screens/main_shell.dart';
import 'package:panchang_app/screens/songs_screen.dart';
import 'package:panchang_app/services/audio_service.dart';
import 'package:panchang_app/services/panchang_service.dart';
import 'package:panchang_app/theme/sanatan_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'supports location switching, hides moonrise & offline banner, and navigates 4 tabs at 1.3x scale',
    (WidgetTester tester) async {
      final fallbackJson =
          File('assets/data/fallback_mysuru.json').readAsStringSync();
      SharedPreferences.setMockInitialValues(<String, Object>{});

      final panchangService = PanchangService(
        assetLoader: (path) async {
          if (path.startsWith('assets/data/calendar_')) {
            return File(path).readAsStringSync();
          }
          return fallbackJson;
        },
        httpClient: MockClient((_) async => http.Response('not found', 404)),
        nowProvider: () => DateTime(2026, 12, 29, 10, 0),
      );
      await panchangService.initialize(refreshInBackground: true);

      await tester.binding.setSurfaceSize(const Size(360, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          theme: SanatanTheme.lightTheme,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.3),
            ),
            child: child!,
          ),
          home: MainShell(
            panchangService: panchangService,
            audioService: AudioService.instance,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Page 1: Dashboard opens in Kannada by default — no false offline banner and no Moonrise
      expect(find.text('ಮೈಸೂರು ಪಂಚಾಂಗ'), findsOneWidget);
      expect(find.textContaining('ಇಂಟರ್ನೆಟ್ ಸಂಪರ್ಕವಿಲ್ಲ'), findsNothing);
      expect(find.textContaining('ಚಂದ್ರೋದಯ'), findsNothing);

      // Switch location to Bengaluru via Location Picker sheet
      await tester.tap(find.text('ಮೈಸೂರು, ಕರ್ನಾಟಕ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ಬೆಂಗಳೂರು, ಕರ್ನಾಟಕ'));
      await tester.pumpAndSettle();

      expect(panchangService.selectedLocation.id, supportedLocations[1].id);
      expect(find.text('ಬೆಂಗಳೂರು ಪಂಚಾಂಗ'), findsOneWidget);

      // Quick filter Ekadashi -> Special Days (in Kannada)
      await tester.scrollUntilVisible(
        find.text('ಏಕಾದಶಿ'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('ಏಕಾದಶಿ'));
      await tester.pumpAndSettle();
      expect(find.text('ವಿಶೇಷ ದಿನಗಳು'), findsOneWidget);
      expect(find.textContaining('ಚಂದ್ರೋದಯ'), findsNothing);

      // Page 2: Dina Varshika (in Kannada)
      await tester.tap(find.text('ದಿನವಾರ್ಷಿಕ').last);
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.label == 'Amavase (New Moon)',
        ),
        findsWidgets,
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.label == 'Hunnime (Full Moon)',
        ),
        findsWidgets,
      );

      // Open Day Detail from Dina Varshika (in Kannada)
      await tester.tap(
        find.descendant(
          of: find.byType(DinaVarshikaScreen),
          matching: find.text('1'),
        ).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('ಪಂಚಾಂಗ'), findsOneWidget);
      expect(find.textContaining('ಚಂದ್ರೋದಯ'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('ಬೆಂಗಳೂರು, ಕರ್ನಾಟಕ'),
        200,
        scrollable: find.descendant(
          of: find.byType(DayDetailScreen),
          matching: find.byType(Scrollable),
        ),
      );
      expect(find.text('ಬೆಂಗಳೂರು, ಕರ್ನಾಟಕ'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Page 3: Stotras (in Kannada), then switch to English
      await tester.tap(find.text('ಸ್ತೋತ್ರಗಳು'));
      await tester.pumpAndSettle();
      expect(find.text('ಸುಪ್ರಭಾತಮ್'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('ಕನಕಧಾರಾ ಸ್ತೋತ್ರಮ್'),
        200,
        scrollable: find.descendant(
          of: find.byType(SongsScreen),
          matching: find.byType(Scrollable),
        ),
      );
      expect(find.text('ಕನಕಧಾರಾ ಸ್ತೋತ್ರಮ್'), findsOneWidget);

      await tester.tap(find.text('EN').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.text('Bengaluru Panchangam'), findsOneWidget);
      expect(find.textContaining('Offline right now'), findsNothing);
      expect(find.textContaining('Moonrise'), findsNothing);
    },
  );
}
