import 'dart:math' as math;

/// A rectangle in the layout, tied to the input index.
class TreemapRect {
  const TreemapRect(this.index, this.x, this.y, this.w, this.h);

  final int index;
  final double x, y, w, h;

  double get area => w * h;
}

/// Squarified treemap layout (Bruls, Huizing, van Wijk).
///
/// [values] must be positive and sorted largest first. The rectangles tile
/// the box exactly and each area is proportional to its value.
List<TreemapRect> squarify(List<double> values, double width, double height) {
  final out = <TreemapRect>[];
  if (values.isEmpty || width <= 0 || height <= 0) return out;
  final total = values.fold<double>(0, (a, b) => a + b);
  if (total <= 0) return out;

  final scale = width * height / total;
  final areas = [for (final v in values) v * scale];

  var x = 0.0, y = 0.0, w = width, h = height;
  var i = 0;
  while (i < areas.length) {
    final shortSide = math.min(w, h);
    // Grow the row while the worst aspect ratio keeps improving.
    var end = i + 1;
    var worst = _worst(areas, i, end, shortSide);
    while (end < areas.length) {
      final next = _worst(areas, i, end + 1, shortSide);
      if (next > worst) break;
      worst = next;
      end++;
    }
    final rowSum = areas.sublist(i, end).fold<double>(0, (a, b) => a + b);
    if (w >= h) {
      // Row is a column on the left.
      final colW = rowSum / h;
      var cy = y;
      for (var k = i; k < end; k++) {
        final ch = areas[k] / colW;
        out.add(TreemapRect(k, x, cy, colW, ch));
        cy += ch;
      }
      x += colW;
      w -= colW;
    } else {
      final rowH = rowSum / w;
      var cx = x;
      for (var k = i; k < end; k++) {
        final cw = areas[k] / rowH;
        out.add(TreemapRect(k, cx, y, cw, rowH));
        cx += cw;
      }
      y += rowH;
      h -= rowH;
    }
    i = end;
  }
  return out;
}

double _worst(List<double> areas, int from, int to, double side) {
  var sum = 0.0, maxA = 0.0, minA = double.infinity;
  for (var k = from; k < to; k++) {
    sum += areas[k];
    maxA = math.max(maxA, areas[k]);
    minA = math.min(minA, areas[k]);
  }
  final s2 = side * side;
  return math.max(s2 * maxA / (sum * sum), sum * sum / (s2 * minA));
}
