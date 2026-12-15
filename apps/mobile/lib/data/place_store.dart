import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/place.dart';

/// يحفظ الأماكن الأخيرة والأماكن المحفوظة (المنزل والعمل) على الجهاز.
class PlaceStore {
  static const String _recentKey = 'recent_places';
  static const String _homeKey = 'saved_home';
  static const String _workKey = 'saved_work';
  static const int maxRecent = 5;

  Future<List<Place>> recent() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_recentKey);
    if (raw == null || raw.isEmpty) {
      return const <Place>[];
    }
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((item) => _decode(item as Map<String, dynamic>))
          .whereType<Place>()
          .toList();
    } catch (_) {
      return const <Place>[];
    }
  }

  Future<void> remember(Place place) async {
    final current = await recent();
    final updated = <Place>[
      place,
      ...current.where(
        (item) =>
            item.label != place.label ||
            (item.lat - place.lat).abs() > 0.0005 ||
            (item.lng - place.lng).abs() > 0.0005,
      ),
    ].take(maxRecent).toList();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _recentKey,
      jsonEncode(updated.map(_encode).toList()),
    );
  }

  Future<Place?> savedHome() => _readSaved(_homeKey);

  Future<Place?> savedWork() => _readSaved(_workKey);

  Future<void> saveHome(Place place) => _writeSaved(_homeKey, place);

  Future<void> saveWork(Place place) => _writeSaved(_workKey, place);

  Future<Place?> _readSaved(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      return _decode(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeSaved(String key, Place place) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(_encode(place)));
  }

  static Map<String, dynamic> _encode(Place place) => {
        'label': place.label,
        'lat': place.lat,
        'lng': place.lng,
      };

  static Place? _decode(Map<String, dynamic> json) {
    final label = json['label'] as String?;
    final lat = (json['lat'] as num?)?.toDouble();
    final lng = (json['lng'] as num?)?.toDouble();
    if (label == null || lat == null || lng == null) {
      return null;
    }
    return Place(label: label, lat: lat, lng: lng);
  }
}
