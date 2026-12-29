import '../models/panchang_day.dart';
import '../widgets/rahukala_bar.dart';

/// Shared English and Kannada localization helpers for verified Panchangam fields.
abstract final class PanchangL10n {
  static const Map<String, String> varaKn = <String, String>{
    'Ravivara': 'ಭಾನುವಾರ',
    'Somavara': 'ಸೋಮವಾರ',
    'Mangalavara': 'ಮಂಗಳವಾರ',
    'Budhavara': 'ಬುಧವಾರ',
    'Guruvara': 'ಗುರುವಾರ',
    'Shukravara': 'ಶುಕ್ರವಾರ',
    'Shanivara': 'ಶನಿವಾರ',
  };

  static const List<String> weekdayRailEn = <String>[
    'SUN',
    'MON',
    'TUE',
    'WED',
    'THU',
    'FRI',
    'SAT',
  ];

  static const List<String> weekdayRailKn = <String>[
    'ರವಿ',
    'ಸೋಮ',
    'ಮಂಗಳ',
    'ಬುಧ',
    'ಗುರು',
    'ಶುಕ್ರ',
    'ಶನಿ',
  ];

  static const List<String> monthsShortEn = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<String> monthsFullEn = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> monthsFullKn = <String>[
    'ಜನವರಿ',
    'ಫೆಬ್ರವರಿ',
    'ಮಾರ್ಚ್',
    'ಏಪ್ರಿಲ್',
    'ಮೇ',
    'ಜೂನ್',
    'ಜುಲೈ',
    'ಆಗಸ್ಟ್',
    'ಸೆಪ್ಟೆಂಬರ್',
    'ಅಕ್ಟೋಬರ್',
    'ನವೆಂಬರ್',
    'ಡಿಸೆಂಬರ್',
  ];

  static const Map<String, String> maasaKn = <String, String>{
    'Chaitra': 'ಚೈತ್ರ',
    'Vaishakha': 'ವೈಶಾಖ',
    'Jyeshtha': 'ಜ್ಯೇಷ್ಠ',
    'Ashadha': 'ಆಷಾಢ',
    'Shravana': 'ಶ್ರಾವಣ',
    'Bhadrapada': 'ಭಾದ್ರಪದ',
    'Ashwayuja': 'ಆಶ್ವಯುಜ',
    'Kartika': 'ಕಾರ್ತಿಕ',
    'Margashira': 'ಮಾರ್ಗಶಿರ',
    'Pushya': 'ಪುಷ್ಯ',
    'Magha': 'ಮಾಘ',
    'Phalguna': 'ಫಾಲ್ಗುಣ',
  };

  static const Map<String, String> significanceKn = <String, String>{
    'Hunnime': 'ಹುಣ್ಣಿಮೆ',
    'Amavase': 'ಅಮಾವಾಸ್ಯೆ',
    'Shukla Ekadashi': 'ಶುಕ್ಲ ಏಕಾದಶಿ',
    'Krishna Ekadashi': 'ಕೃಷ್ಣ ಏಕಾದಶಿ',
    'Sankashti Chaturthi': 'ಸಂಕಷ್ಟಹರ ಚತುರ್ಥಿ',
    'Angaraki Sankashti Chaturthi': 'ಅಂಗಾರಕಿ ಸಂಕಷ್ಟಹರ ಚತುರ್ಥಿ',
    'Pradosha': 'ಪ್ರದೋಷ',
    'Ugadi': 'ಯುಗಾದಿ',
    'Sri Rama Navami': 'ಶ್ರೀ ರಾಮ ನವಮಿ',
    'Akshaya Tritiya': 'ಅಕ್ಷಯ ತೃತೀಯ',
    'Nagara Panchami': 'ನಾಗರ ಪಂಚಮಿ',
    'Sri Krishna Janmashtami': 'ಶ್ರೀ ಕೃಷ್ಣ ಜನ್ಮಾಷ್ಟಮಿ',
    'Ganesha Chaturthi': 'ಗಣೇಶ ಚತುರ್ಥಿ',
    'Vijayadashami': 'ವಿಜಯದಶಮಿ',
    'Naraka Chaturdashi': 'ನರಕ ಚತುರ್ದಶಿ',
    'Deepavali Lakshmi Puja': 'ದೀಪಾವಳಿ ಲಕ್ಷ್ಮೀ ಪೂಜೆ',
    'Balipadyami': 'ಬಲಿಪಾಡ್ಯಮಿ',
    'Maha Shivaratri': 'ಮಹಾ ಶಿವರಾತ್ರಿ',
  };

  static String vara(String value, bool isKannada) =>
      isKannada ? (varaKn[value] ?? value) : value;

  static String monthName(int month, bool isKannada, {bool short = false}) {
    if (month < 1 || month > 12) return '';
    if (isKannada) return monthsFullKn[month - 1];
    return short ? monthsShortEn[month - 1] : monthsFullEn[month - 1];
  }

  static String monthYearLabel(DateTime monthDate, bool isKannada) {
    return '${monthName(monthDate.month, isKannada)} ${monthDate.year}';
  }

  static String maasa(String value, bool isKannada) {
    if (!isKannada) return '$value Maasa';
    if (value.startsWith('Adhika ')) {
      final base = value.substring('Adhika '.length);
      return 'ಅಧಿಕ ${maasaKn[base] ?? base} ಮಾಸ';
    }
    return '${maasaKn[value] ?? value} ಮಾಸ';
  }

  static String maasaNameOnly(String value, bool isKannada) {
    if (!isKannada) return value;
    if (value.startsWith('Adhika ')) {
      final base = value.substring('Adhika '.length);
      return 'ಅಧಿಕ ${maasaKn[base] ?? base}';
    }
    return maasaKn[value] ?? value;
  }

  static String paksha(String value, bool isKannada) {
    if (!isKannada) return '$value Paksha';
    return value == 'Shukla' ? 'ಶುಕ್ಲ ಪಕ್ಷ' : 'ಕೃಷ್ಣ ಪಕ್ಷ';
  }

  static String pakshaShort(String value, bool isKannada) {
    if (!isKannada) return value == 'Shukla' ? 'Shu' : 'Kri';
    return value == 'Shukla' ? 'ಶು' : 'ಕೃ';
  }

  static String significanceItem(String tag, bool isKannada) =>
      isKannada ? (significanceKn[tag] ?? tag) : tag;

  static String significanceLine(List<String> tags, bool isKannada) =>
      tags.map((t) => significanceItem(t, isKannada)).join(' • ');

  static String endsIst(DateTime endsIst, String baseDateStr, bool isKannada) {
    final local = endsIst.toLocal();
    final timeStr = RahukalaBar.formatShortTime(local);
    final baseDate = DateTime.tryParse(baseDateStr);
    final isNextDay = baseDate != null &&
        (local.year != baseDate.year ||
            local.month != baseDate.month ||
            local.day != baseDate.day);
    final nextSuffix = isNextDay
        ? ' (${local.day} ${monthName(local.month, isKannada, short: true)})'
        : '';
    return isKannada
        ? '$timeStr$nextSuffix ವರೆಗೆ'
        : 'until $timeStr$nextSuffix';
  }

  static String categoryLabel(SpecialDayCategory cat, bool isKannada) {
    switch (cat) {
      case SpecialDayCategory.all:
        return isKannada ? 'ಎಲ್ಲಾ' : 'All';
      case SpecialDayCategory.ekadashi:
        return isKannada ? 'ಏಕಾದಶಿ' : 'Ekadashi';
      case SpecialDayCategory.hunnime:
        return isKannada ? 'ಹುಣ್ಣಿಮೆ' : 'Hunnime';
      case SpecialDayCategory.amavasya:
        return isKannada ? 'ಅಮಾವಾಸ್ಯೆ' : 'Amavasya';
      case SpecialDayCategory.sankashti:
        return isKannada ? 'ಸಂಕಷ್ಟಿ' : 'Sankashti';
      case SpecialDayCategory.pradosha:
        return isKannada ? 'ಪ್ರದೋಷ' : 'Pradosha';
      case SpecialDayCategory.habba:
        return isKannada ? 'ಹಬ್ಬಗಳು' : 'Habba';
    }
  }
}
