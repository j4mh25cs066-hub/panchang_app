import 'package:flutter/material.dart';

import 'screens/main_shell.dart';
import 'services/audio_service.dart';
import 'services/panchang_service.dart';
import 'theme/sanatan_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final panchangService = PanchangService()..initialize();
  final audioService = AudioService.instance;

  runApp(
    PanchangApp(
      panchangService: panchangService,
      audioService: audioService,
    ),
  );
}

/// Root widget for the Mysuru Panchangam & Nitya Parayana application.
class PanchangApp extends StatelessWidget {
  const PanchangApp({
    super.key,
    required this.panchangService,
    required this.audioService,
  });

  final PanchangService panchangService;
  final AudioService audioService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ಸನಾತನ ಪಂಚಾಂಗ',
      debugShowCheckedModeBanner: false,
      theme: SanatanTheme.lightTheme,
      home: MainShell(
        panchangService: panchangService,
        audioService: audioService,
      ),
    );
  }
}
