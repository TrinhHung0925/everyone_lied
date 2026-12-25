import 'dart:convert';
import 'package:flutter/services.dart';

class Spot {
  const Spot(this.x, this.y, this.size, this.angle);
  final double x, y, size, angle;
}

/// Animation speeds and item positions, read once at start.
abstract final class Art {
  static final Map<String, (int fps, int frames)> anims = {};
  static final Map<String, Map<String, Spot>> spots = {};
  static final Map<String, (double w, double h)> sizes = {};
  static Set<String> images = {};

  /// Rooms that stand in for scene pictures that are not drawn yet. A finished picture takes over by itself.
  static const _standIn = {
    'scenes/husband': 'rooms/13_chapel',
    'scenes/ball': 'rooms/15_ballroom',
    'scenes/chandelier': 'rooms/15_ballroom',
    'scenes/pony_balcony': 'rooms/15_ballroom',
    'scenes/clock_fall': 'rooms/16_clock_tower',
    'scenes/clock_hand': 'rooms/16_clock_tower',
    'scenes/ham': 'rooms/10_wine_cellar',
    'scenes/dognap': 'rooms/12_secret_room',
    'scenes/ransom': 'rooms/03_rose_bedroom',
    'scenes/vat': 'rooms/17_pickle_factory',
    'scenes/crash': 'rooms/17_pickle_factory',
    'scenes/reunion': 'rooms/17_pickle_factory',
    'scenes/pantry': 'rooms/04_kitchen',
    'scenes/reno': 'rooms/01_library',
    'scenes/end_duke': 'rooms/13_chapel',
  };
  static String scene(String id) => images.contains(id) ? id : _standIn[id] ?? id;

  static String path(String id) => 'assets/$id.webp';
  static String item(String room, String id) => 'items/$room/$id';

  static Future<void> load() async {
    final manifest = jsonDecode(await rootBundle.loadString('assets/manifest.json')) as Map<String, dynamic>;
    images = {for (final f in manifest['images'] as List) (f as String).replaceAll('.webp', '')};
    (manifest['animations'] as Map<String, dynamic>).forEach((k, v) {
      anims[k] = ((v['fps'] as num).toInt(), (v['frames'] as num).toInt());
    });
    (manifest['sizes'] as Map<String, dynamic>? ?? const {}).forEach((k, v) {
      sizes[k] = ((v[0] as num).toDouble(), (v[1] as num).toDouble());
    });
    final raw = jsonDecode(await rootBundle.loadString('assets/data/spots.json')) as Map<String, dynamic>;
    raw.forEach((room, items) {
      if (items is! Map<String, dynamic>) return;
      spots[room] = items.map((id, v) {
        final n = (v as List).map((e) => (e as num).toDouble()).toList();
        return MapEntry(id, Spot(n[0], n[1], n[2], n[3]));
      });
    });
  }
}
