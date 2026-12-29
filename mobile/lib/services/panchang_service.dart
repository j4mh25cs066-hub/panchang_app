import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/panchang_day.dart';
import '../models/panchang_location.dart';

/// Calm, user-facing notice states for Panchangam loading and sync.
enum PanchangNoticeKind {
  corruptCacheRecovered,
  offlineFallback,
  syncTimeout,
  corruptRemote,
  unavailable,
}

/// Loads location-tailored Panchangam daily data and 12-month offline calendar.
class PanchangService extends ChangeNotifier {
  PanchangService({
    String remoteUrl = defaultRemoteUrl,
    http.Client? httpClient,
    Future<String> Function(String assetPath)? assetLoader,
    DateTime Function()? nowProvider,
  })  : _remoteUrl = remoteUrl,
        _httpClient = httpClient ?? http.Client(),
        _assetLoader = assetLoader ?? rootBundle.loadString,
        _nowProvider = nowProvider ?? DateTime.now;

  static const String cacheKey = 'mysuru_latest_json_v1';
  static const String locationKey = 'selected_location_id_v1';
  static const String fallbackAssetPath = 'assets/data/fallback_mysuru.json';
  static const String calendarAssetPath = 'assets/data/calendar_mysuru.json';
  static const String defaultRemoteUrl =
      'https://raw.githubusercontent.com/j4mh25cs066-hub/panchang_app/main/data/mysuru_latest.json';

  final String _remoteUrl;
  final http.Client _httpClient;
  final Future<String> Function(String assetPath) _assetLoader;
  final DateTime Function()? _nowProvider;

  PanchangLocation _selectedLocation = supportedLocations.first;
  PanchangSnapshot? _snapshot;
  final Map<String, PanchangDay> _daysByIso = <String, PanchangDay>{};
  List<DateTime> _availableMonths = const <DateTime>[];

  bool _isLoading = false;
  bool _isRefreshing = false;
  PanchangNoticeKind? _noticeKind;

  PanchangLocation get selectedLocation => _selectedLocation;
  PanchangSnapshot? get snapshot => _snapshot;

  PanchangDay? get today {
    final nowDate = _nowProvider!();
    return dayForDate(nowDate) ?? _snapshot?.today;
  }

  PanchangDay? get tomorrow {
    final nextDate = _nowProvider!().add(const Duration(days: 1));
    return dayForDate(nextDate) ?? _snapshot?.tomorrow;
  }

  List<DateTime> get availableMonths => _availableMonths;
  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  PanchangNoticeKind? get noticeKind => _noticeKind;

  String? noticeMessage({bool isKannada = false}) {
    final city = _selectedLocation.localizedName(isKannada);
    switch (_noticeKind) {
      case null:
        return null;
      case PanchangNoticeKind.corruptCacheRecovered:
        return isKannada
            ? 'ಹಳೆಯ ಸಂಗ್ರಹಿಸಿದ ಮಾಹಿತಿ ದೋಷಪೂರಿತವಾಗಿತ್ತು; ಉಳಿಸಿದ ಪಂಚಾಂಗವನ್ನು ತೋರಿಸಲಾಗುತ್ತಿದೆ.'
            : 'Saved cache was refreshed from the built-in $city Panchangam.';
      case PanchangNoticeKind.offlineFallback:
        return isKannada
            ? 'ಇಂಟರ್ನೆಟ್ ಸಂಪರ್ಕವಿಲ್ಲ — ಉಳಿಸಿದ $city ಪಂಚಾಂಗವನ್ನು ತೋರಿಸಲಾಗುತ್ತಿದೆ.'
            : 'Offline right now — showing saved $city Panchangam.';
      case PanchangNoticeKind.syncTimeout:
        return isKannada
            ? 'ನವೀಕರಣಕ್ಕೆ ಸಮಯ ಮೀರಿದೆ — ಉಳಿಸಿದ $city ಪಂಚಾಂಗವನ್ನು ತೋರಿಸಲಾಗುತ್ತಿದೆ.'
            : 'Sync timed out — showing saved $city Panchangam.';
      case PanchangNoticeKind.corruptRemote:
        return isKannada
            ? 'ಹೊಸ ಪಂಚಾಂಗ ದತ್ತಾಂಶವನ್ನು ಓದಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ — ಉಳಿಸಿದ ಮಾಹಿತಿ ತೋರಿಸಲಾಗುತ್ತಿದೆ.'
            : 'Latest update could not be read — showing saved $city Panchangam.';
      case PanchangNoticeKind.unavailable:
        return isKannada
            ? 'ಪಂಚಾಂಗ ದತ್ತಾಂಶ ಲಭ್ಯವಿಲ್ಲ. ಮರುಪ್ರಯತ್ನಿಸಲು ಕೆಳಗೆ ಎಳೆಯಿರಿ.'
            : 'Panchangam data could not be loaded. Pull down or tap retry.';
    }
  }

  void dismissNotice() {
    if (_noticeKind == null) return;
    _noticeKind = null;
    notifyListeners();
  }

  /// Looks up verified backend Panchangam data for [date] if available.
  PanchangDay? dayForDate(DateTime date) => _daysByIso[_isoDate(date)];

  /// Returns all available days in ([year], [month]) sorted chronologically.
  List<PanchangDay> daysInMonth(int year, int month) {
    final prefix = '$year-${month.toString().padLeft(2, '0')}-';
    final result = _daysByIso.entries
        .where((e) => e.key.startsWith(prefix))
        .map((e) => e.value)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return result;
  }

  /// Returns special/vrata days filtered by [category] and optional ([year], [month]).
  List<PanchangDay> specialDays({
    int? year,
    int? month,
    SpecialDayCategory category = SpecialDayCategory.all,
  }) {
    final prefix = (year != null && month != null)
        ? '$year-${month.toString().padLeft(2, '0')}-'
        : null;
    final result = _daysByIso.values.where((day) {
      if (prefix != null && !day.date.startsWith(prefix)) {
        return false;
      }
      return day.matchesCategory(category);
    }).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return result;
  }

  /// Returns the next [limit] upcoming significant days on or after [fromDate].
  List<PanchangDay> upcomingHighlights({
    required DateTime fromDate,
    int limit = 4,
  }) {
    final startIso = _isoDate(fromDate);
    final result = _daysByIso.values
        .where(
          (day) => day.date.compareTo(startIso) >= 0 && day.significance.isNotEmpty,
        )
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    if (result.length <= limit) return result;
    return result.sublist(0, limit);
  }

  static String _isoDate(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}-$m-$d';
  }

  /// Switches the active location, persists the preference, and loads its
  /// backend-computed 12-month calendar data.
  Future<void> setLocation(PanchangLocation location) async {
    if (_selectedLocation.id == location.id && _daysByIso.isNotEmpty) {
      return;
    }
    _selectedLocation = location;
    _noticeKind = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(locationKey, location.id);
    } catch (_) {
      // Non-fatal if SharedPreferences fails
    }

    await _loadCalendarBundle(location);
    if (location.id == 'mysuru') {
      _mergeSnapshotIntoCalendar(_snapshot);
    }
    notifyListeners();
  }

  static bool _isPlaceholderUrl(String url) =>
      url.contains('<YOUR_GITHUB_USERNAME>');

  /// Loads cached/fallback snapshot and the selected location's offline calendar.
  Future<void> initialize({bool refreshInBackground = true}) async {
    _isLoading = true;
    _noticeKind = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      _selectedLocation = locationById(prefs.getString(locationKey));

      await _loadCalendarBundle(_selectedLocation);

      final cachedRaw = prefs.getString(cacheKey);
      if (cachedRaw != null && cachedRaw.trim().isNotEmpty) {
        try {
          _snapshot = _decodeSnapshot(cachedRaw);
        } catch (_) {
          await prefs.remove(cacheKey);
          _snapshot = await _loadFallbackSnapshot();
          _noticeKind = PanchangNoticeKind.corruptCacheRecovered;
        }
      } else {
        _snapshot = await _loadFallbackSnapshot();
      }
      if (_selectedLocation.id == 'mysuru') {
        _mergeSnapshotIntoCalendar(_snapshot);
      }
    } catch (_) {
      _snapshot = null;
      _noticeKind = PanchangNoticeKind.unavailable;
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    if (refreshInBackground && !_isPlaceholderUrl(_remoteUrl)) {
      refreshFromRemote();
    }
  }

  /// Fetches the latest `mysuru_latest.json` with an 8s timeout, validates
  /// UTF-8 JSON and required keys (`today`, `location`), and updates cache
  /// only when `content_hash` has changed. Returns true if updated.
  Future<bool> refreshFromRemote({bool userInitiated = false}) async {
    if (_isRefreshing) return false;
    if (_isPlaceholderUrl(_remoteUrl) && !userInitiated) {
      return false;
    }

    _isRefreshing = true;
    notifyListeners();

    try {
      final response = await _httpClient
          .get(Uri.parse(_remoteUrl))
          .timeout(const Duration(seconds: 8));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        if (_snapshot == null) {
          _noticeKind = PanchangNoticeKind.unavailable;
        } else if (userInitiated || !_hasTodayBundled()) {
          _noticeKind = PanchangNoticeKind.offlineFallback;
        }
        return false;
      }

      final utf8Body = utf8.decode(response.bodyBytes);
      final remoteSnapshot = _decodeSnapshot(utf8Body);
      final currentHash = _snapshot?.contentHash;
      if (currentHash == remoteSnapshot.contentHash) {
        _noticeKind = null;
        return false;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(cacheKey, utf8Body);

      _snapshot = remoteSnapshot;
      if (_selectedLocation.id == 'mysuru') {
        _mergeSnapshotIntoCalendar(_snapshot);
      }
      _noticeKind = null;
      return true;
    } on TimeoutException {
      _noticeKind = _snapshot == null
          ? PanchangNoticeKind.unavailable
          : PanchangNoticeKind.syncTimeout;
      return false;
    } on http.ClientException {
      _noticeKind = _snapshot == null
          ? PanchangNoticeKind.unavailable
          : PanchangNoticeKind.offlineFallback;
      return false;
    } on FormatException {
      _noticeKind = _snapshot == null
          ? PanchangNoticeKind.unavailable
          : PanchangNoticeKind.corruptRemote;
      return false;
    } on TypeError {
      _noticeKind = _snapshot == null
          ? PanchangNoticeKind.unavailable
          : PanchangNoticeKind.corruptRemote;
      return false;
    } catch (error) {
      if (_snapshot == null) {
        _noticeKind = PanchangNoticeKind.unavailable;
      } else if (error.toString().contains('SocketException')) {
        _noticeKind = PanchangNoticeKind.offlineFallback;
      } else {
        _noticeKind = PanchangNoticeKind.corruptRemote;
      }
      return false;
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  bool _hasTodayBundled() {
    final nowIso = _isoDate(_nowProvider!());
    return _daysByIso.containsKey(nowIso) || _snapshot?.today.date == nowIso;
  }

  Future<void> _loadCalendarBundle(PanchangLocation location) async {
    try {
      final raw = await _assetLoader(location.calendarAssetPath);
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;
      final bundle = PanchangCalendarBundle.fromJson(decoded);
      _daysByIso.clear();
      for (final day in bundle.days) {
        _daysByIso[day.date] = day;
      }
      _rebuildAvailableMonths();
    } catch (_) {
      // Calendar bundle is optional in isolated unit tests using only fallback JSON.
    }
  }

  void _mergeSnapshotIntoCalendar(PanchangSnapshot? snap) {
    if (snap == null) return;
    _daysByIso[snap.today.date] = snap.today;
    _daysByIso[snap.tomorrow.date] = snap.tomorrow;
    _rebuildAvailableMonths();
  }

  void _rebuildAvailableMonths() {
    final months = <String, DateTime>{};
    for (final day in _daysByIso.values) {
      final dt = day.parsedDate;
      if (dt == null) continue;
      final key = '${dt.year}-${dt.month.toString().padLeft(2, '0')}';
      months.putIfAbsent(key, () => DateTime(dt.year, dt.month, 1));
    }
    final list = months.values.toList()..sort((a, b) => a.compareTo(b));
    _availableMonths = list;
  }

  Future<PanchangSnapshot> _loadFallbackSnapshot() async {
    final raw = await _assetLoader(fallbackAssetPath);
    return _decodeSnapshot(raw);
  }

  PanchangSnapshot _decodeSnapshot(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic> ||
        decoded['today'] is! Map<String, dynamic> ||
        decoded['location'] is! String) {
      throw const FormatException(
        'Expected JSON object with required keys (today, location).',
      );
    }
    return PanchangSnapshot.fromJson(decoded);
  }
}
