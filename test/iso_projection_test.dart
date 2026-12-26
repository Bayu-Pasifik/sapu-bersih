import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:sapubersih/shared/iso_projection.dart';
import 'package:sapubersih/shared/treemap_layout.dart';

void main() {
  test('nearer boxes are painted after farther ones at any angle', () {
    final rects = squarify([40, 25, 15, 8, 5, 4, 2, 1], 1000, 640);
    for (var step = 0; step < 36; step++) {
      final d = IsoCamera(yaw: step * math.pi / 18, pitch: 0.6).towardViewer;
      final order = isoDrawOrder(rects, d);
      expect(order.toSet().length, rects.length);
      // Walking from any box towards the viewer only meets later boxes.
      for (var a = 0; a < rects.length; a++) {
        final r = rects[order[a]];
        for (var t = 1.0; t < 1200; t += 5) {
          final x = r.x + r.w / 2 + d.dx * t, y = r.y + r.h / 2 + d.dy * t;
          for (var b = 0; b < a; b++) {
            final o = rects[order[b]];
            expect(x > o.x && x < o.x + o.w && y > o.y && y < o.y + o.h, isFalse,
                reason: 'yaw step $step');
          }
        }
      }
    }
  });

  test('looking straight down ignores height', () {
    const cam = IsoCamera(yaw: 0, pitch: math.pi / 2);
    expect(cam.project(3, 4, 100).dx, closeTo(3, 1e-9));
    expect(cam.project(3, 4, 100).dy, closeTo(4, 1e-9));
  });
}
