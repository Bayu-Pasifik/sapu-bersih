import 'package:material_ui/material_ui.dart';

import '../core/scanner/large_files.dart';
import 'format.dart';
import 'l10n.dart';
import 'theme.dart';
import 'treemap_layout.dart';

Color kindColor(BuildContext context, FileKind kind) {
  final c = context.colors;
  final dark = Theme.of(context).brightness == Brightness.dark;
  return switch (kind) {
    FileKind.video => c.primary,
    FileKind.archive => c.warning,
    FileKind.diskImage => dark ? const Color(0xFFA48BE0) : const Color(0xFF6B4FB8),
    FileKind.other => dark ? const Color(0xFF6C7A92) : const Color(0xFF7C8AA3),
  };
}

String kindLabel(AppLocalizations l, FileKind kind) => switch (kind) {
      FileKind.video => l.kindVideo,
      FileKind.archive => l.kindArchive,
      FileKind.diskImage => l.kindDisk,
      FileKind.other => l.kindOther,
    };

/// One block of a treemap: a sub-folder, loose files or the merged rest.
class TreeCell {
  TreeCell(this.label, this.size, this.kind, {this.node});

  final String label;
  final int size;
  final FileKind kind;

  /// Null for the "files in this folder" and "others" cells.
  final FolderNode? node;
}

/// Cells under this share of the total are merged into one "others" cell.
const double _minShare = 0.01;

/// Blocks for the sub-folders of [node], largest first.
List<TreeCell> buildTreeCells(FolderNode node, AppLocalizations l) {
  final total = node.size;
  final cells = <TreeCell>[];
  var other = 0;
  for (final ch in node.children) {
    if (total > 0 && ch.size / total >= _minShare) {
      cells.add(TreeCell(ch.name, ch.size, ch.dominantKind, node: ch));
    } else {
      other += ch.size;
    }
  }
  if (node.looseBytes > 0) {
    if (total > 0 && node.looseBytes / total >= _minShare) {
      cells.add(TreeCell(l.treeLoose, node.looseBytes, FileKind.other));
    } else {
      other += node.looseBytes;
    }
  }
  if (other > 0) cells.add(TreeCell(l.treeOthers, other, FileKind.other));
  cells.sort((a, b) => b.size.compareTo(a.size));
  return cells;
}

/// Clickable treemap of the sub-folders of [node].
class FolderTreemap extends StatelessWidget {
  const FolderTreemap({super.key, required this.node, required this.onOpen});

  final FolderNode node;
  final ValueChanged<FolderNode> onOpen;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cells = buildTreeCells(node, l);
    if (cells.isEmpty) {
      return Center(
          child: Text(l.treeEmptyFolder, style: Theme.of(context).textTheme.bodySmall));
    }
    return LayoutBuilder(builder: (context, box) {
      final rects = squarify(
          [for (final c in cells) c.size.toDouble()], box.maxWidth, box.maxHeight);
      return Stack(children: [
        for (final r in rects)
          Positioned(
            left: r.x,
            top: r.y,
            width: r.w,
            height: r.h,
            child: _CellView(
              cell: cells[r.index],
              share: node.size == 0 ? 0 : cells[r.index].size / node.size,
              openHint: l.treeClickOpen,
              onTap: cells[r.index].node == null
                  ? null
                  : () => onOpen(cells[r.index].node!),
            ),
          ),
      ]);
    });
  }
}

class _CellView extends StatelessWidget {
  const _CellView({
    required this.cell,
    required this.share,
    required this.onTap,
    required this.openHint,
  });

  final TreeCell cell;
  final double share;
  final VoidCallback? onTap;
  final String openHint;

  @override
  Widget build(BuildContext context) {
    final color = kindColor(context, cell.kind);
    final c = context.colors;
    return Tooltip(
      message: '${cell.label}\n${formatBytes(cell.size)} (${(share * 100).toStringAsFixed(1)}%)'
          '${cell.node == null ? '' : '\n$openHint'}',
      waitDuration: const Duration(milliseconds: 300),
      child: Padding(
        padding: const EdgeInsets.all(1),
        child: Material(
          color: color.withValues(alpha: 0.78),
          borderRadius: BorderRadius.circular(4),
          child: InkWell(
            borderRadius: BorderRadius.circular(4),
            onTap: onTap,
            child: ClipRect(
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(cell.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: c.primaryContrast == Colors.white ? Colors.white : Colors.black)),
                    Text(formatBytes(cell.size),
                        style: TextStyle(
                            fontSize: 11,
                            color: (c.primaryContrast == Colors.white ? Colors.white : Colors.black)
                                .withValues(alpha: 0.85))),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class TreemapLegend extends StatelessWidget {
  const TreemapLegend({super.key});

  @override
  Widget build(BuildContext context) => Wrap(spacing: 16, children: [
        for (final k in FileKind.values)
          Row(mainAxisSize: MainAxisSize.min, children: [
            Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                    color: kindColor(context, k), borderRadius: BorderRadius.circular(2))),
            const SizedBox(width: 6),
            Text(kindLabel(context.l10n, k), style: Theme.of(context).textTheme.bodySmall),
          ]),
      ]);
}
