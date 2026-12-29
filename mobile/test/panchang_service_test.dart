import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:panchang_app/services/panchang_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _validJson = '''
{
  "location": "Mysuru",
  "coordinates": {"lat": 12.2958, "lon": 76.6394, "alt_m": 770.0},
  "generated_at_ist": "2026-12-24T00:44:06+05:30",
  "rules_version": "1.0.0",
  "content_hash": "hash-v1",
  "last_sent_hash": null,
  "today": {
    "date": "2026-12-24",
    "vara": "Guruvara",
    "maasa": "Margashira",
    "paksha": "Shukla",
    "dinnada_tithi": {
      "name": "Hunnime",
      "name_kn": "ಹುಣ್ಣಿಮೆ",
      "number": 15,
      "ends_ist": "2026-12-24T06:58:16+05:30"
    },
    "dinnada_nakshatra": {
      "name": "Ardra",
      "name_kn": "ಆರ್ದ್ರಾ",
      "number": 6,
      "ends_ist": "2026-12-25T01:47:19+05:30"
    },
    "rahukala": {
      "start": "2026-12-24T13:48:25+05:30",
      "end": "2026-12-24T15:13:57+05:30",
      "slot_index": 6
    },
    "sunrise": "2026-12-24T06:40:45+05:30",
    "sunset": "2026-12-24T18:05:01+05:30",
    "moonrise": "2026-12-24T18:29:54+05:30",
    "significance": ["Hunnime"],
    "rules_version": "1.0.0",
    "content_hash": "hash-v1"
  },
  "tomorrow": {
    "date": "2026-12-25",
    "vara": "Shukravara",
    "maasa": "Margashira",
    "paksha": "Krishna",
    "dinnada_tithi": {
      "name": "Dwitiya",
      "name_kn": "ಬಿದಿಗೆ",
      "number": 17,
      "ends_ist": "2026-12-25T23:26:31+05:30"
    },
    "dinnada_nakshatra": {
      "name": "Punarvasu",
      "name_kn": "ಪುನರ್ವಸು",
      "number": 7,
      "ends_ist": "2026-12-25T22:50:18+05:30"
    },
    "rahukala": {
      "start": "2026-12-25T10:57:50+05:30",
      "end": "2026-12-25T12:23:23+05:30",
      "slot_index": 4
    },
    "sunrise": "2026-12-25T06:41:13+05:30",
    "sunset": "2026-12-25T18:05:32+05:30",
    "moonrise": "2026-12-25T19:38:16+05:30",
    "significance": [],
    "rules_version": "1.0.0",
    "content_hash": "hash-t1"
  }
}
''';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('recovers calmly from corrupt cache using fallback asset', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      PanchangService.cacheKey: '{corrupt-json',
    });

    final service = PanchangService(
      assetLoader: (_) async => _validJson,
      httpClient: MockClient((_) async => http.Response(_validJson, 200)),
    );

    await service.initialize(refreshInBackground: false);

    expect(service.snapshot, isNotNull);
    expect(service.snapshot!.contentHash, 'hash-v1');
    expect(service.noticeKind, PanchangNoticeKind.corruptCacheRecovered);
    expect(service.noticeMessage(), isNotNull);
  });

  test('handles timeout, offline, and corrupt remote JSON without crashing', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    final timeoutService = PanchangService(
      remoteUrl: 'https://example.com/mysuru_latest.json',
      assetLoader: (_) async => _validJson,
      httpClient: MockClient((_) => throw TimeoutException('timed out')),
    );
    await timeoutService.initialize(refreshInBackground: false);
    expect(await timeoutService.refreshFromRemote(userInitiated: true), isFalse);
    expect(timeoutService.snapshot?.contentHash, 'hash-v1');
    expect(timeoutService.noticeKind, PanchangNoticeKind.syncTimeout);

    final offlineService = PanchangService(
      remoteUrl: 'https://example.com/mysuru_latest.json',
      assetLoader: (_) async => _validJson,
      httpClient: MockClient((_) => throw const SocketException('no network')),
    );
    await offlineService.initialize(refreshInBackground: false);
    expect(await offlineService.refreshFromRemote(userInitiated: true), isFalse);
    expect(offlineService.noticeKind, PanchangNoticeKind.offlineFallback);

    final corruptRemoteService = PanchangService(
      remoteUrl: 'https://example.com/mysuru_latest.json',
      assetLoader: (_) async => _validJson,
      httpClient: MockClient((_) async => http.Response('<html>502</html>', 200)),
    );
    await corruptRemoteService.initialize(refreshInBackground: false);
    expect(
      await corruptRemoteService.refreshFromRemote(userInitiated: true),
      isFalse,
    );
    expect(corruptRemoteService.snapshot?.contentHash, 'hash-v1');
    expect(corruptRemoteService.noticeKind, PanchangNoticeKind.corruptRemote);
  });

  test('sets unavailable notice when both cache and fallback fail', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    final service = PanchangService(
      assetLoader: (_) async => 'not json',
      httpClient: MockClient((_) async => http.Response('not json', 500)),
    );

    await service.initialize(refreshInBackground: false);

    expect(service.snapshot, isNull);
    expect(service.noticeKind, PanchangNoticeKind.unavailable);
    expect(service.noticeMessage(), isNotNull);
  });

  test('validates UTF-8 and required keys before saving remote update', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    final invalidKeysService = PanchangService(
      remoteUrl: 'https://example.com/mysuru_latest.json',
      assetLoader: (_) async => _validJson,
      httpClient: MockClient(
        (_) async => http.Response('{"location": "Mysuru"}', 200),
      ),
    );
    await invalidKeysService.initialize(refreshInBackground: false);
    expect(await invalidKeysService.refreshFromRemote(), isFalse);
    expect(invalidKeysService.snapshot?.contentHash, 'hash-v1');
    expect(invalidKeysService.noticeKind, PanchangNoticeKind.corruptRemote);

    final updatedJson = _validJson.replaceAll('hash-v1', 'hash-v2');
    final validUtf8Service = PanchangService(
      remoteUrl: 'https://example.com/mysuru_latest.json',
      assetLoader: (_) async => _validJson,
      httpClient: MockClient(
        (_) async => http.Response.bytes(
          utf8.encode(updatedJson),
          200,
          headers: <String, String>{'content-type': 'application/json'},
        ),
      ),
    );
    await validUtf8Service.initialize(refreshInBackground: false);
    expect(await validUtf8Service.refreshFromRemote(), isTrue);
    expect(validUtf8Service.snapshot?.contentHash, 'hash-v2');
    expect(validUtf8Service.snapshot?.today.dinnadaTithi.nameKn, 'ಹುಣ್ಣಿಮೆ');
    expect(validUtf8Service.noticeKind, isNull);
  });
}
