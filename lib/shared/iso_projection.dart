import 'dart:math' as math;
import 'dart:ui';

import 'treemap_layout.dart';

/// Orthographic camera looking at the treemap ground plane.
///
/// [yaw] turns the plane around its centre, [pitch] is the camera height in
/// radians (pi/2 looks straight down).
class IsoCamera {
  const IsoCamera({required this.yaw, required this.pitch});

  final double yaw;
  final double pitch;

  /// Ground point ([x], [y]) raised by [z], relative to the plane centre.
  Offset project(double x, double y, double z) {
    final rx = x * math.cos(yaw) - y * math.sin(yaw);
    final ry = x * math.sin(yaw) + y * math.cos(yaw);
    return Offset(rx, ry * math.sin(pitch) - z * math.cos(pitch));
  }

  /// Ground direction that points towards the viewer.
  Offset get towardViewer => Offset(math.sin(yaw), math.cos(yaw));
}

/// Back-to-front painting order for boxes standing on non-overlapping [rects].
///
/// Sorting by centre depth is wrong for long thin rectangles, so this orders
/// each pair by the axis that separates them.
List<int> isoDrawOrder(List<TreemapRect> rects, Offset towardViewer) {
  const eps = 1e-6;

  // -1: a is behind b on this axis, 1: a is in front, 0: no opinion.
  int axis(double a0, double a1, double b0, double b1, double dir) {
    if (dir.abs() < eps) return 0;
    if (a1 <= b0 + eps) return dir > 0 ? -1 : 1;
    if (b1 <= a0 + eps) return dir > 0 ? 1 : -1;
    return 0;
  }

  bool behind(TreemapRect a, TreemapRect b) {
    final x = axis(a.x, a.x + a.w, b.x, b.x + b.w, towardViewer.dx);
    final y = axis(a.y, a.y + a.h, b.y, b.y + b.h, towardViewer.dy);
    // Axes that disagree mean the two boxes never cover each other.
    return x + y < 0;
  }

  final order = <int>[];
  final seen = List<bool>.filled(rects.length, false);
  void visit(int i) {
    if (seen[i]) return;
    seen[i] = true;
    for (var j = 0; j < rects.length; j++) {
      if (j != i && behind(rects[j], rects[i])) visit(j);
    }
    order.add(i);
  }

  for (var i = 0; i < rects.length; i++) {
    visit(i);
  }
  return order;
}
