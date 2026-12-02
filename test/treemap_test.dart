import 'package:flutter_test/flutter_test.dart';
import 'package:sapubersih/core/scanner/large_files.dart';
import 'package:sapubersih/core/scanner/models.dart';
import 'package:sapubersih/shared/treemap_layout.dart';

FileEntry f(String path, int size) => FileEntry(path: path, size: size, mtime: 0);

void main() {
  group('squarify', () {
    test('tiles the box exactly with areas proportional to values', () {
      final values = [60.0, 30.0, 6.0, 4.0];
      final rects = squarify(values, 200, 100);
      expect(rects, hasLength(4));
      final total = rects.fold<double>(0, (a, r) => a + r.area);
      expect(total, closeTo(200 * 100, 1e-6));
      for (final r in rects) {
        expect(r.area / (200 * 100), closeTo(values[r.index] / 100, 1e-9));
        expect(r.x, greaterThanOrEqualTo(-1e-9));
        expect(r.y, greaterThanOrEqualTo(-1e-9));
        expect(r.x + r.w, lessThanOrEqualTo(200 + 1e-6));
        expect(r.y + r.h, lessThanOrEqualTo(100 + 1e-6));
      }
    });

    test('rectangles do not overlap', () {
      final rects = squarify([50, 25, 12, 8, 5], 300, 200);
      for (var i = 0; i < rects.length; i++) {
        for (var j = i + 1; j < rects.length; j++) {
          final a = rects[i], b = rects[j];
          final ox = (a.x + a.w).clamp(0, double.infinity) - b.x;
          final overlapX = a.x < b.x + b.w - 1e-6 && b.x < a.x + a.w - 1e-6;
          final overlapY = a.y < b.y + b.h - 1e-6 && b.y < a.y + a.h - 1e-6;
          expect(overlapX && overlapY, isFalse, reason: 'rects $i and $j overlap ($ox)');
        }
      }
    });

    test('single value fills the box; empty or degenerate input gives nothing', () {
      final one = squarify([5], 80, 40).single;
      expect([one.x, one.y, one.w, one.h], [0, 0, 80, 40]);
      expect(squarify([], 10, 10), isEmpty);
      expect(squarify([1, 2], 0, 10), isEmpty);
    });

    test('keeps aspect ratios reasonable for many similar values', () {
      final rects = squarify(List.filled(20, 1.0), 400, 300);
      for (final r in rects) {
        final ratio = r.w > r.h ? r.w / r.h : r.h / r.w;
        expect(ratio, lessThan(3));
      }
    });
  });

  group('file helpers', () {
    test('kindOf recognises videos, archives and disk images', () {
      expect(kindOf(r'D:\a\movie.MKV'), FileKind.video);
      expect(kindOf(r'D:\a\x.zip'), FileKind.archive);
      expect(kindOf(r'D:\a\win.iso'), FileKind.diskImage);
      expect(kindOf(r'D:\a\notes.txt'), FileKind.other);
      expect(kindOf(r'D:\a.b\noext'), FileKind.other);
    });

    test('topLargest sorts and limits', () {
      final files = [f('a', 5), f('b', 50), f('c', 20), f('d', 1)];
      expect(topLargest(files, n: 2).map((e) => e.path), ['b', 'c']);
      expect(topLargest(files, n: 10), hasLength(4));
    });
  });

  group('buildFolderTree', () {
    test('aggregates sizes up the tree and tracks loose files', () {
      final tree = buildFolderTree([
        f(r'D:\Data\a.txt', 10),
        f(r'D:\Data\Video\x.mkv', 500),
        f(r'D:\Data\Video\y.mkv', 300),
        f(r'D:\Data\Video\sub\z.zip', 40),
        f(r'E:\Other\q.txt', 7),
      ], [r'D:\Data']);
      expect(tree.size, 850); // E:\ is outside the scanned root
      final root = tree.children.single;
      expect(root.name, r'D:\Data');
      expect(root.size, 850);
      expect(root.looseBytes, 10);
      final video = root.children.single;
      expect(video.name, 'Video');
      expect(video.size, 840);
      expect(video.looseBytes, 800);
      expect(video.children.single.size, 40);
      expect(video.dominantKind, FileKind.video);
    });

    test('is case-insensitive and tolerates a trailing separator in the root', () {
      final tree = buildFolderTree([f(r'd:\data\A\b.txt', 3)], [r'D:\Data\']);
      expect(tree.size, 3);
      expect(tree.children.single.children.single.name, 'A');
    });

    test('children are sorted largest first', () {
      final tree = buildFolderTree([
        f(r'D:\R\small\a', 1),
        f(r'D:\R\big\a', 100),
        f(r'D:\R\mid\a', 10),
      ], [r'D:\R']);
      expect(tree.children.single.children.map((c) => c.name), ['big', 'mid', 'small']);
    });
  });
}
