import 'package:flutter/foundation.dart';

enum SpecialDayCategory {
  all,
  ekadashi,
  hunnime,
  amavasya,
  sankashti,
  pradosha,
  habba,
}

@immutable
class Coordinates {
  const Coordinates({
    required this.lat,
    required this.lon,
    required this.altM,
  });

  final double lat;
  final double lon;
  final double altM;

  factory Coordinates.fromJson(Map<String, dynamic> json) {
    return Coordinates(
      lat: (json['lat'] as num).toDouble(),
      lon: (json['lon'] as num).toDouble(),
      altM: (json['alt_m'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'lat': lat,
      'lon': lon,
      'alt_m': altM,
    };
  }
}

@immutable
class PanchangElement {
  const PanchangElement({
    required this.name,
    required this.nameKn,
    required this.number,
    required this.endsIst,
  });

  final String name;
  final String nameKn;
  final int number;
  final DateTime endsIst;

  factory PanchangElement.fromJson(Map<String, dynamic> json) {
    return PanchangElement(
      name: json['name'] as String,
      nameKn: json['name_kn'] as String,
      number: (json['number'] as num).toInt(),
      endsIst: DateTime.parse(json['ends_ist'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'name': name,
      'name_kn': nameKn,
      'number': number,
      'ends_ist': endsIst.toIso8601String(),
    };
  }
}

@immutable
class MuhurtaWindow {
  const MuhurtaWindow({
    required this.start,
    required this.end,
    required this.slotIndex,
  });

  final DateTime start;
  final DateTime end;
  final int slotIndex;

  factory MuhurtaWindow.fromJson(Map<String, dynamic> json) {
    return MuhurtaWindow(
      start: DateTime.parse(json['start'] as String),
      end: DateTime.parse(json['end'] as String),
      slotIndex: (json['slot_index'] as num).toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'start': start.toIso8601String(),
      'end': end.toIso8601String(),
      'slot_index': slotIndex,
    };
  }
}

@immutable
class PanchangDay {
  const PanchangDay({
    required this.date,
    required this.vara,
    required this.maasa,
    required this.paksha,
    required this.dinnadaTithi,
    required this.dinnadaNakshatra,
    required this.rahukala,
    this.yamaganda,
    this.gulika,
    required this.sunrise,
    required this.sunset,
    this.moonrise,
    this.moonIllumination,
    this.kshayaTithi = false,
    this.kshayaTithiNote,
    required this.significance,
    required this.rulesVersion,
    required this.contentHash,
  });

  final String date;
  final String vara;
  final String maasa;
  final String paksha;
  final PanchangElement dinnadaTithi;
  final PanchangElement dinnadaNakshatra;
  final MuhurtaWindow rahukala;
  final MuhurtaWindow? yamaganda;
  final MuhurtaWindow? gulika;
  final DateTime sunrise;
  final DateTime sunset;
  final DateTime? moonrise;
  final double? moonIllumination;
  final bool kshayaTithi;
  final String? kshayaTithiNote;
  final List<String> significance;
  final String rulesVersion;
  final String contentHash;

  DateTime? get parsedDate => DateTime.tryParse(date);
  bool get isWaxing => paksha == 'Shukla';

  double get effectiveMoonIllumination {
    if (moonIllumination != null) {
      return moonIllumination!.clamp(0.0, 1.0);
    }
    final num = dinnadaTithi.number;
    if (num <= 15) {
      return (num / 15.0).clamp(0.0, 1.0);
    }
    return ((30 - num) / 15.0).clamp(0.0, 1.0);
  }

  static bool _isVrataTag(String tag) {
    return tag.contains('Ekadashi') ||
        tag == 'Hunnime' ||
        tag == 'Amavase' ||
        tag.contains('Sankashti') ||
        tag == 'Pradosha';
  }

  bool get hasHabba => significance.any((tag) => !_isVrataTag(tag));

  bool matchesCategory(SpecialDayCategory category) {
    switch (category) {
      case SpecialDayCategory.all:
        return significance.isNotEmpty;
      case SpecialDayCategory.ekadashi:
        return significance.any((s) => s.contains('Ekadashi'));
      case SpecialDayCategory.hunnime:
        return significance.contains('Hunnime');
      case SpecialDayCategory.amavasya:
        return significance.contains('Amavase');
      case SpecialDayCategory.sankashti:
        return significance.any((s) => s.contains('Sankashti'));
      case SpecialDayCategory.pradosha:
        return significance.contains('Pradosha');
      case SpecialDayCategory.habba:
        return hasHabba;
    }
  }

  factory PanchangDay.fromJson(Map<String, dynamic> json) {
    final significanceRaw = json['significance'] as List<dynamic>? ?? const [];
    return PanchangDay(
      date: json['date'] as String,
      vara: json['vara'] as String,
      maasa: json['maasa'] as String,
      paksha: json['paksha'] as String,
      dinnadaTithi: PanchangElement.fromJson(
        json['dinnada_tithi'] as Map<String, dynamic>,
      ),
      dinnadaNakshatra: PanchangElement.fromJson(
        json['dinnada_nakshatra'] as Map<String, dynamic>,
      ),
      rahukala: MuhurtaWindow.fromJson(
        json['rahukala'] as Map<String, dynamic>,
      ),
      yamaganda: json['yamaganda'] != null
          ? MuhurtaWindow.fromJson(json['yamaganda'] as Map<String, dynamic>)
          : null,
      gulika: json['gulika'] != null
          ? MuhurtaWindow.fromJson(json['gulika'] as Map<String, dynamic>)
          : null,
      sunrise: DateTime.parse(json['sunrise'] as String),
      sunset: DateTime.parse(json['sunset'] as String),
      moonrise: json['moonrise'] != null
          ? DateTime.parse(json['moonrise'] as String)
          : null,
      moonIllumination: json['moon_illumination'] != null
          ? (json['moon_illumination'] as num).toDouble()
          : null,
      kshayaTithi: json['kshaya_tithi'] as bool? ?? false,
      kshayaTithiNote: json['kshaya_tithi_note'] as String?,
      significance: significanceRaw.map((e) => e.toString()).toList(),
      rulesVersion: json['rules_version'] as String,
      contentHash: json['content_hash'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'date': date,
      'vara': vara,
      'maasa': maasa,
      'paksha': paksha,
      'dinnada_tithi': dinnadaTithi.toJson(),
      'dinnada_nakshatra': dinnadaNakshatra.toJson(),
      'rahukala': rahukala.toJson(),
      if (yamaganda != null) 'yamaganda': yamaganda!.toJson(),
      if (gulika != null) 'gulika': gulika!.toJson(),
      'sunrise': sunrise.toIso8601String(),
      'sunset': sunset.toIso8601String(),
      'moonrise': moonrise?.toIso8601String(),
      if (moonIllumination != null) 'moon_illumination': moonIllumination,
      'kshaya_tithi': kshayaTithi,
      if (kshayaTithiNote != null) 'kshaya_tithi_note': kshayaTithiNote,
      'significance': significance,
      'rules_version': rulesVersion,
      'content_hash': contentHash,
    };
  }
}

@immutable
class PanchangSnapshot {
  const PanchangSnapshot({
    required this.location,
    required this.coordinates,
    required this.generatedAtIst,
    required this.rulesVersion,
    required this.contentHash,
    this.lastSentHash,
    required this.today,
    required this.tomorrow,
  });

  final String location;
  final Coordinates coordinates;
  final DateTime generatedAtIst;
  final String rulesVersion;
  final String contentHash;
  final String? lastSentHash;
  final PanchangDay today;
  final PanchangDay tomorrow;

  factory PanchangSnapshot.fromJson(Map<String, dynamic> json) {
    return PanchangSnapshot(
      location: json['location'] as String,
      coordinates: Coordinates.fromJson(
        json['coordinates'] as Map<String, dynamic>,
      ),
      generatedAtIst: DateTime.parse(json['generated_at_ist'] as String),
      rulesVersion: json['rules_version'] as String,
      contentHash: json['content_hash'] as String,
      lastSentHash: json['last_sent_hash'] as String?,
      today: PanchangDay.fromJson(json['today'] as Map<String, dynamic>),
      tomorrow: PanchangDay.fromJson(json['tomorrow'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'location': location,
      'coordinates': coordinates.toJson(),
      'generated_at_ist': generatedAtIst.toIso8601String(),
      'rules_version': rulesVersion,
      'content_hash': contentHash,
      'last_sent_hash': lastSentHash,
      'today': today.toJson(),
      'tomorrow': tomorrow.toJson(),
    };
  }
}

@immutable
class PanchangCalendarBundle {
  const PanchangCalendarBundle({
    required this.location,
    required this.startDate,
    required this.endDate,
    required this.rulesVersion,
    required this.days,
  });

  final String location;
  final String startDate;
  final String endDate;
  final String rulesVersion;
  final List<PanchangDay> days;

  factory PanchangCalendarBundle.fromJson(Map<String, dynamic> json) {
    final daysRaw = json['days'] as List<dynamic>? ?? const [];
    return PanchangCalendarBundle(
      location: json['location'] as String,
      startDate: json['start_date'] as String,
      endDate: json['end_date'] as String,
      rulesVersion: json['rules_version'] as String,
      days: daysRaw
          .map((item) => PanchangDay.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}
