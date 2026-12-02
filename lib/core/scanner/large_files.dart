import 'models.dart';

/// Rough file type used to colour the treemap.
enum FileKind { video, archive, diskImage, other }

const _videoExt = {'mp4', 'mkv', 'avi', 'mov', 'wmv', 'flv', 'webm', 'm4v', 'ts'};
const _archiveExt = {'zip', 'rar', '7z', 'tar', 'gz', 'bz2', 'xz', 'cab'};
const _diskExt = {'iso', 'img', 'vhd', 'vhdx', 'vmdk', 'bin', 'wim'};

FileKind kindOf(String path) {
  final dot = path.lastIndexOf('.');
  final slash = path.lastIndexOf(r'\');
  if (dot < 0 || dot < slash) return FileKind.other;
  final ext = path.substring(dot + 1).toLowerCase();
  if (_videoExt.contains(ext)) return FileKind.video;
  if (_archiveExt.contains(ext)) return FileKind.archive;
  if (_diskExt.contains(ext)) return FileKind.diskImage;
  return FileKind.other;
}

/// The [n] biggest files, largest first.
List<FileEntry> topLargest(Iterable<FileEntry> files, {int n = 50}) {
  final list = files.toList()..sort((a, b) => b.size.compareTo(a.size));
  return list.length <= n ? list : list.sublist(0, n);
}

/// A folder in the size tree.
class FolderNode {
  FolderNode(this.name, this.path);

  final String name;
  final String path;
  int size = 0;
  int fileCount = 0;
  final Map<String, FolderNode> _children = {};
  final Map<FileKind, int> kindBytes = {};

  /// Direct sub-folders, largest first. Files sitting directly in this
  /// folder are in [looseBytes].
  List<FolderNode> get children =>
      _children.values.toList()..sort((a, b) => b.size.compareTo(a.size));

  int looseBytes = 0;

  FolderNode? child(String name) => _children[name.toLowerCase()];

  /// Colour group: the kind holding most bytes.
  FileKind get dominantKind {
    var best = FileKind.other;
    var bestBytes = -1;
    kindBytes.forEach((k, v) {
      if (v > bestBytes) {
        best = k;
        bestBytes = v;
      }
    });
    return best;
  }
}

/// Builds one tree per scan root from a flat file list.
///
/// Files outside every root are ignored. Matching is case-insensitive.
FolderNode buildFolderTree(List<FileEntry> files, List<String> roots) {
  final top = FolderNode('Semua folder', '');
  for (final root in roots) {
    final r = root.endsWith(r'\') ? root.substring(0, root.length - 1) : root;
    final rootNode = top._children.putIfAbsent(r.toLowerCase(), () => FolderNode(r, r));
    final prefix = '${r.toLowerCase()}\\';
    for (final f in files) {
      final lower = f.path.toLowerCase();
      if (!lower.startsWith(prefix)) continue;
      final parts = f.path.substring(prefix.length).split(r'\');
      final kind = kindOf(f.path);
      var node = rootNode;
      void add(FolderNode n) {
        n.size += f.size;
        n.fileCount++;
        n.kindBytes[kind] = (n.kindBytes[kind] ?? 0) + f.size;
      }

      add(node);
      var path = r;
      for (var i = 0; i < parts.length - 1; i++) {
        path = '$path\\${parts[i]}';
        node = node._children.putIfAbsent(parts[i].toLowerCase(), () => FolderNode(parts[i], path));
        add(node);
      }
      node.looseBytes += f.size;
    }
  }
  // Roots are listed under the synthetic top node.
  for (final c in top._children.values) {
    top.size += c.size;
    top.fileCount += c.fileCount;
    c.kindBytes.forEach((k, v) => top.kindBytes[k] = (top.kindBytes[k] ?? 0) + v);
  }
  return top;
}
