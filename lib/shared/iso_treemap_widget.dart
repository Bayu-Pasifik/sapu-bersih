import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/scanner/large_files.dart';
import 'format.dart';
import 'iso_projection.dart';
import 'l10n.dart';
import 'theme.dart';
import 'treemap_layout.dart';
import 'treemap_widget.dart';

/// Size of the ground plane the boxes stand on, in model units.
const _planeW = 1000.0;
const _planeH = 640.0;
const _maxBoxH = 300.0;
const _minBoxH = 12.0;

const _startCamera = IsoCamera(yaw: math.pi / 6, pitch: 0.65);

/// 3D treemap: floor area and box height both follow folder size.
/// Drag to turn the view, click a box to open the folder.
class IsoTreemap extends StatefulWidget {
  const IsoTreemap({super.key, required this.node, required this.onOpen});

  final FolderNode node;
  final ValueChanged<FolderNode> onOpen;

  @override
  State<IsoTreemap> createState() => _IsoTreemapState();
}

class _IsoTreemapState extends State<IsoTreemap> {
  IsoCamera _camera = _startCamera;
  int? _hover;
  Offset _pointer = Offset.zero;

  @override
  void didUpdateWidget(IsoTreemap old) {
    super.didUpdateWidget(old);
    if (old.node != widget.node) _hover = null;
  }

  void _turn(Offset delta) => setState(() {
        _hover = null;
        _camera = IsoCamera(
          yaw: _camera.yaw + delta.dx * 0.01,
          pitch: (_camera.pitch + delta.dy * 0.005).clamp(0.3, 1.35),
        );
      });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final theme = Theme.of(context);
    final cells = buildTreeCells(widget.node, l);
    if (cells.isEmpty) {
      return Center(child: Text(l.treeEmptyFolder, style: theme.textTheme.bodySmall));
    }
    final rects =
        squarify([for (final cell in cells) cell.size.toDouble()], _planeW, _planeH);

    return LayoutBuilder(builder: (context, box) {
      final size = box.biggest;
      final scene = _Scene(cells, rects, _camera, size);
      final hover = _hover;
      final hovered = hover == null ? null : cells[hover];
      return Stack(children: [
        MouseRegion(
          cursor: hovered?.node != null ? SystemMouseCursors.click : SystemMouseCursors.grab,
          onHover: (e) => setState(() {
            _pointer = e.localPosition;
            _hover = scene.hit(e.localPosition);
          }),
          onExit: (_) => setState(() => _hover = null),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanUpdate: (d) => _turn(d.delta),
            onTapUp: (d) {
              final i = scene.hit(d.localPosition);
              final node = i == null ? null : cells[i].node;
              if (node != null) widget.onOpen(node);
            },
            child: CustomPaint(
              size: size,
              painter: _IsoPainter(
                scene: scene,
                hover: hover,
                colors: [for (final cell in cells) kindColor(context, cell.kind)],
                labelColor:
                    c.primaryContrast == Colors.white ? Colors.white : Colors.black,
                outline: c.textMuted,
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          top: 0,
          child: Text(l.view3dHint,
              style: theme.textTheme.bodySmall?.copyWith(color: c.textMuted)),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: IconButton(
            tooltip: l.view3dReset,
            icon: const Icon(Icons.restart_alt),
            onPressed: () => setState(() => _camera = _startCamera),
          ),
        ),
        if (hovered != null)
          Positioned(
            left: math.min(_pointer.dx + 14, math.max(0, size.width - 260)),
            top: math.min(_pointer.dy + 14, math.max(0, size.height - 80)),
            child: IgnorePointer(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 260),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: c.surface,
                  border: Border.all(color: c.border),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${hovered.label}\n${formatBytes(hovered.size)} '
                  '(${(widget.node.size == 0 ? 0 : hovered.size / widget.node.size * 100).toStringAsFixed(1)}%)'
                  '${hovered.node == null ? '' : '\n${l.treeClickOpen}'}',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ),
          ),
      ]);
    });
  }
}

/// One visible face of a box in screen coordinates.
class _Face {
  _Face(List<Offset> points, this.shade) : path = Path()..addPolygon(points, true);

  final Path path;

  /// Amount of black mixed into the box colour.
  final double shade;
}

class _Box {
  _Box(this.index, this.cell, this.faces, this.topCentre);

  /// Position of the cell in the input list.
  final int index;
  final TreeCell cell;

  /// Visible sides, then the top face last.
  final List<_Face> faces;
  final Offset topCentre;
}

/// Boxes projected for one camera and canvas size, back to front.
class _Scene {
  _Scene(List<TreeCell> cells, List<TreemapRect> rects, this.camera, this.size) {
    // Scale from the plane diagonal so turning the view does not zoom it.
    final diag = math.sqrt(_planeW * _planeW + _planeH * _planeH);
    final rise = _maxBoxH * math.cos(camera.pitch);
    final tall = diag * math.sin(camera.pitch) + rise;
    final scale = math.max(0.0, math.min(size.width / diag, (size.height - 24) / tall));
    final origin = Offset(size.width / 2, 12 + size.height / 2 + rise * scale / 2);
    Offset at(double x, double y, double z) =>
        origin + camera.project(x - _planeW / 2, y - _planeH / 2, z) * scale;

    final biggest = cells.first.size;
    final toward = camera.towardViewer;
    for (final i in isoDrawOrder(rects, toward)) {
      final r = rects[i];
      final cell = cells[r.index];
      final z = _minBoxH +
          (_maxBoxH - _minBoxH) * (biggest == 0 ? 0 : math.sqrt(cell.size / biggest));
      final gx = math.min(3.0, r.w / 4), gy = math.min(3.0, r.h / 4);
      final x0 = r.x + gx, x1 = r.x + r.w - gx;
      final y0 = r.y + gy, y1 = r.y + r.h - gy;

      final faces = <_Face>[];
      void side(double nx, double ny, double ax, double ay, double bx, double by) {
        if (nx * toward.dx + ny * toward.dy <= 0) return;
        final screenNx = nx * math.cos(camera.yaw) - ny * math.sin(camera.yaw);
        faces.add(_Face([at(ax, ay, 0), at(bx, by, 0), at(bx, by, z), at(ax, ay, z)],
            0.3 + 0.15 * screenNx));
      }

      side(0, -1, x0, y0, x1, y0);
      side(1, 0, x1, y0, x1, y1);
      side(0, 1, x1, y1, x0, y1);
      side(-1, 0, x0, y1, x0, y0);
      faces.add(_Face([at(x0, y0, z), at(x1, y0, z), at(x1, y1, z), at(x0, y1, z)], 0));
      boxes.add(_Box(r.index, cell, faces, at((x0 + x1) / 2, (y0 + y1) / 2, z)));
    }
  }

  final IsoCamera camera;
  final Size size;
  final boxes = <_Box>[];

  /// Cell index of the front-most box under [p].
  int? hit(Offset p) {
    for (final box in boxes.reversed) {
      if (box.faces.any((f) => f.path.contains(p))) return box.index;
    }
    return null;
  }
}

class _IsoPainter extends CustomPainter {
  _IsoPainter({
    required this.scene,
    required this.hover,
    required this.colors,
    required this.labelColor,
    required this.outline,
  });

  final _Scene scene;
  final int? hover;
  final List<Color> colors;
  final Color labelColor;
  final Color outline;

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint();
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6
      ..color = outline.withValues(alpha: 0.5);
    for (final box in scene.boxes) {
      var base = colors[box.index];
      if (box.index == hover) base = Color.lerp(base, Colors.white, 0.2)!;
      for (final face in box.faces) {
        fill.color = Color.lerp(base, Colors.black, face.shade)!;
        canvas.drawPath(face.path, fill);
        canvas.drawPath(face.path, edge);
      }
      _label(canvas, box);
    }
  }

  // Painted with its box so that nearer boxes cover it.
  void _label(Canvas canvas, _Box box) {
    final top = box.faces.last.path;
    final bounds = top.getBounds();
    final maxW = bounds.width * 0.7;
    if (maxW < 48) return;
    final text = TextPainter(
      text: TextSpan(
        style: TextStyle(fontSize: 11, color: labelColor, fontWeight: FontWeight.w600),
        text: '${box.cell.label}\n${formatBytes(box.cell.size)}',
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      maxLines: 2,
      ellipsis: '…',
    )..layout(maxWidth: maxW);
    if (text.height < bounds.height * 0.8) {
      canvas.save();
      canvas.clipPath(top);
      text.paint(canvas, box.topCentre - Offset(text.width / 2, text.height / 2));
      canvas.restore();
    }
    text.dispose();
  }

  // The scene is rebuilt on every change of data, camera, size or hover.
  @override
  bool shouldRepaint(_IsoPainter old) => true;
}
