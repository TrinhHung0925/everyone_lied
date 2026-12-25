import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/assets.dart';

/// Where a drawn frame may stretch. Numbers are pixels in the picture and alternate:
/// keep, stretch, keep, stretch, keep. Corners and jewels are never distorted.
class _Cut {
  const _Cut(this.cols, [this.rows = const []]);
  final List<double> cols;

  /// Empty means the picture is scaled to the height of the box.
  final List<double> rows;
}

abstract final class Skins {
  static const _button = _Cut([96, 150, 284, 338]);
  static const _cuts = <String, _Cut>{
    'btn_gold': _button,
    'btn_green': _button,
    'btn_red': _button,
    'btn_blue': _button,
    'btn_grey': _button,
    'name_tag': _Cut([70, 333]),
    'dialog_box': _Cut([88, 353], [80, 187]),
    'item_slot': _Cut([70, 249], [70, 247]),
    'item_slot_found': _Cut([70, 240], [70, 238]),
    'paper_note': _Cut([80, 215], [75, 225]),
  };
  static final Map<String, ui.Image> _images = {};

  static Future<void> load() => Future.wait([
        for (final id in _cuts.keys)
          () async {
            try {
              final data = await rootBundle.load(Art.path('ui/$id'));
              final codec = await ui.instantiateImageCodec(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
              _images[id] = (await codec.getNextFrame()).image;
            } on Object catch (e) {
              debugPrint('Skin $id is missing: $e');
            }
          }(),
      ]);
}

/// A box that wears a drawn frame.
class SkinBox extends StatelessWidget {
  const SkinBox(this.id, {super.key, this.child, this.padding = EdgeInsets.zero, this.scale = 1});
  final String id;
  final Widget? child;
  final EdgeInsets padding;
  final double scale;
  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _SkinPainter(Skins._images[id], Skins._cuts[id]!, scale),
        child: Padding(padding: padding, child: child),
      );
}

class _SkinPainter extends CustomPainter {
  _SkinPainter(this.image, this.cut, this.scale);
  final ui.Image? image;
  final _Cut cut;
  final double scale;

  /// Returns (source start, source size, target start, target size) for each strip.
  static List<(double, double, double, double)> _strips(List<double> cuts, double source, double target, double scale) {
    final edges = [0.0, ...cuts, source];
    var fixed = 0.0, loose = 0.0;
    for (var i = 0; i + 1 < edges.length; i++) {
      final w = edges[i + 1] - edges[i];
      i.isEven ? fixed += w : loose += w;
    }
    // Too small for the corners: shrink them together.
    final k = fixed * scale > target ? target / fixed : scale;
    final rest = target - fixed * k;
    final out = <(double, double, double, double)>[];
    var at = 0.0;
    for (var i = 0; i + 1 < edges.length; i++) {
      final w = edges[i + 1] - edges[i];
      final t = i.isEven ? w * k : (loose == 0 ? 0.0 : rest * w / loose);
      out.add((edges[i], w, at, t));
      at += t;
    }
    return out;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final img = image;
    if (img == null) {
      canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(18)), Paint()..color = const Color(0xFF3B1D1A));
      return;
    }
    final w = img.width.toDouble(), h = img.height.toDouble();
    final fit = cut.rows.isEmpty;
    final cols = _strips(cut.cols, w, size.width, fit ? size.height / h : scale);
    final rows = fit ? [(0.0, h, 0.0, size.height)] : _strips(cut.rows, h, size.height, scale);
    final paint = Paint()..filterQuality = FilterQuality.medium;
    for (final (sy, sh, ty, th) in rows) {
      for (final (sx, sw, tx, tw) in cols) {
        if (tw <= 0 || th <= 0) continue;
        // Half a pixel of overlap hides the seams.
        final seamX = tx + tw < size.width - .1 ? .5 : 0.0, seamY = ty + th < size.height - .1 ? .5 : 0.0;
        canvas.drawImageRect(img, Rect.fromLTWH(sx, sy, sw, sh), Rect.fromLTWH(tx, ty, tw + seamX, th + seamY), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_SkinPainter old) => old.image != image || old.scale != scale;
}
