import 'package:flutter/foundation.dart';

@immutable
class StotraTrack {
  const StotraTrack({
    required this.id,
    required this.titleEn,
    required this.titleKn,
    required this.subtitleEn,
    required this.subtitleKn,
    required this.assetPath,
    required this.duration,
    this.highlightWeekdays = const <int>{},
    this.morningPick = false,
  });

  final String id;
  final String titleEn;
  final String titleKn;
  final String subtitleEn;
  final String subtitleKn;
  final String assetPath;
  final Duration duration;
  final Set<int> highlightWeekdays;
  final bool morningPick;

  String localizedTitle(bool isKannada) => isKannada ? titleKn : titleEn;

  String localizedSubtitle(bool isKannada) =>
      isKannada ? subtitleKn : subtitleEn;

  bool isRecommendedFor(DateTime now) {
    if (morningPick && now.hour >= 4 && now.hour < 10) {
      return true;
    }
    return highlightWeekdays.contains(now.weekday);
  }

  String get formattedDuration {
    final totalMinutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60);
    return '$totalMinutes:${seconds.toString().padLeft(2, '0')}';
  }
}

const List<StotraTrack> stotraCatalog = <StotraTrack>[
  StotraTrack(
    id: 'suprabhatam',
    titleEn: 'Suprabhatam',
    titleKn: 'ಸುಪ್ರಭಾತಮ್',
    subtitleEn: 'M.S. Subbulakshmi',
    subtitleKn: 'ಎಂ.ಎಸ್. ಸುಬ್ಬುಲಕ್ಷ್ಮಿ',
    assetPath: 'assets/audio/suprabhatam.mp3',
    duration: Duration(minutes: 20, seconds: 41),
    highlightWeekdays: <int>{DateTime.friday, DateTime.saturday},
    morningPick: true,
  ),
  StotraTrack(
    id: 'hanuman_chalisa',
    titleEn: 'Hanuman Chalisa',
    titleKn: 'ಹನುಮಾನ್ ಚಾಲೀಸಾ',
    subtitleEn: 'M.S. Subbulakshmi',
    subtitleKn: 'ಎಂ.ಎಸ್. ಸುಬ್ಬುಲಕ್ಷ್ಮಿ',
    assetPath: 'assets/audio/hanuman_chalisa.mp3',
    duration: Duration(minutes: 9, seconds: 35),
    highlightWeekdays: <int>{DateTime.tuesday, DateTime.saturday},
  ),
  StotraTrack(
    id: 'vishnu_sahasranama',
    titleEn: 'Vishnu Sahasranama',
    titleKn: 'ವಿಷ್ಣು ಸಹಸ್ರನಾಮ',
    subtitleEn: 'M.S. Subbulakshmi',
    subtitleKn: 'ಎಂ.ಎಸ್. ಸುಬ್ಬುಲಕ್ಷ್ಮಿ',
    assetPath: 'assets/audio/vishnu_sahasranama.mp3',
    duration: Duration(minutes: 29, seconds: 46),
    highlightWeekdays: <int>{
      DateTime.wednesday,
      DateTime.thursday,
      DateTime.sunday,
    },
  ),
  StotraTrack(
    id: 'venkatesha_stotram',
    titleEn: 'Venkatesha Stotram',
    titleKn: 'ವೆಂಕಟೇಶ ಸ್ತೋತ್ರಮ್',
    subtitleEn: 'M.S. Subbulakshmi',
    subtitleKn: 'ಎಂ.ಎಸ್. ಸುಬ್ಬುಲಕ್ಷ್ಮಿ',
    assetPath: 'assets/audio/venkatesha_stotram.mp3',
    duration: Duration(minutes: 5, seconds: 30),
    highlightWeekdays: <int>{DateTime.saturday},
  ),
  StotraTrack(
    id: 'bhaja_govindam',
    titleEn: 'Bhaja Govindam',
    titleKn: 'ಭಜ ಗೋವಿಂದಮ್',
    subtitleEn: 'M.S. Subbulakshmi',
    subtitleKn: 'ಎಂ.ಎಸ್. ಸುಬ್ಬುಲಕ್ಷ್ಮಿ',
    assetPath: 'assets/audio/bhaja_govindam.mp3',
    duration: Duration(minutes: 11, seconds: 0),
    highlightWeekdays: <int>{DateTime.thursday, DateTime.sunday},
  ),
  StotraTrack(
    id: 'lalita_sahasranama',
    titleEn: 'Lalita Sahasranama',
    titleKn: 'ಲಲಿತಾ ಸಹಸ್ರನಾಮ',
    subtitleEn: 'Priya Sisters',
    subtitleKn: 'ಪ್ರಿಯಾ ಸಿಸ್ಟರ್ಸ್',
    assetPath: 'assets/audio/lalita_sahasranama.mp3',
    duration: Duration(minutes: 58, seconds: 18),
    highlightWeekdays: <int>{DateTime.tuesday, DateTime.friday},
  ),
  StotraTrack(
    id: 'kanakadhara_stotram',
    titleEn: 'Kanakadhara Stotram',
    titleKn: 'ಕನಕಧಾರಾ ಸ್ತೋತ್ರಮ್',
    subtitleEn: 'M.S. Subbulakshmi',
    subtitleKn: 'ಎಂ.ಎಸ್. ಸುಬ್ಬುಲಕ್ಷ್ಮಿ',
    assetPath: 'assets/audio/kanakadhara_stotram.mp3',
    duration: Duration(minutes: 8, seconds: 51),
    highlightWeekdays: <int>{DateTime.friday},
  ),
];
