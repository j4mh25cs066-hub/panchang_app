import 'package:flutter/foundation.dart';

@immutable
class PanchangLocation {
  const PanchangLocation({
    required this.id,
    required this.nameEn,
    required this.nameKn,
    required this.regionEn,
    required this.regionKn,
    required this.lat,
    required this.lon,
  });

  final String id;
  final String nameEn;
  final String nameKn;
  final String regionEn;
  final String regionKn;
  final double lat;
  final double lon;

  String get calendarAssetPath => 'assets/data/calendar_$id.json';

  String localizedName(bool isKannada) => isKannada ? nameKn : nameEn;

  String localizedFull(bool isKannada) =>
      isKannada ? '$nameKn, $regionKn' : '$nameEn, $regionEn';

  String get formattedCoords =>
      '${lat.toStringAsFixed(2)}°N, ${lon.toStringAsFixed(2)}°E';
}

const List<PanchangLocation> supportedLocations = <PanchangLocation>[
  PanchangLocation(
    id: 'mysuru',
    nameEn: 'Mysuru',
    nameKn: 'ಮೈಸೂರು',
    regionEn: 'Karnataka',
    regionKn: 'ಕರ್ನಾಟಕ',
    lat: 12.2958,
    lon: 76.6394,
  ),
  PanchangLocation(
    id: 'bengaluru',
    nameEn: 'Bengaluru',
    nameKn: 'ಬೆಂಗಳೂರು',
    regionEn: 'Karnataka',
    regionKn: 'ಕರ್ನಾಟಕ',
    lat: 12.9716,
    lon: 77.5946,
  ),
  PanchangLocation(
    id: 'mangaluru',
    nameEn: 'Mangaluru',
    nameKn: 'ಮಂಗಳೂರು',
    regionEn: 'Karnataka',
    regionKn: 'ಕರ್ನಾಟಕ',
    lat: 12.9141,
    lon: 74.8560,
  ),
  PanchangLocation(
    id: 'udupi',
    nameEn: 'Udupi',
    nameKn: 'ಉಡುಪಿ',
    regionEn: 'Karnataka',
    regionKn: 'ಕರ್ನಾಟಕ',
    lat: 13.3409,
    lon: 74.7421,
  ),
  PanchangLocation(
    id: 'hubballi',
    nameEn: 'Hubballi',
    nameKn: 'ಹುಬ್ಬಳ್ಳಿ',
    regionEn: 'Karnataka',
    regionKn: 'ಕರ್ನಾಟಕ',
    lat: 15.3647,
    lon: 75.1240,
  ),
  PanchangLocation(
    id: 'shivamogga',
    nameEn: 'Shivamogga',
    nameKn: 'ಶಿವಮೊಗ್ಗ',
    regionEn: 'Karnataka',
    regionKn: 'ಕರ್ನಾಟಕ',
    lat: 13.9299,
    lon: 75.5681,
  ),
  PanchangLocation(
    id: 'mumbai',
    nameEn: 'Mumbai',
    nameKn: 'ಮುಂಬೈ',
    regionEn: 'Maharashtra',
    regionKn: 'ಮಹಾರಾಷ್ಟ್ರ',
    lat: 19.0760,
    lon: 72.8777,
  ),
  PanchangLocation(
    id: 'delhi',
    nameEn: 'New Delhi',
    nameKn: 'ನವದೆಹಲಿ',
    regionEn: 'Delhi',
    regionKn: 'ದೆಹಲಿ',
    lat: 28.6139,
    lon: 77.2090,
  ),
];

PanchangLocation locationById(String? id) {
  for (final loc in supportedLocations) {
    if (loc.id == id) return loc;
  }
  return supportedLocations.first;
}
