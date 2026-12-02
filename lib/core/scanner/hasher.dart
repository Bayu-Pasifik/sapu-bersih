import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import 'models.dart';

/// Number of bytes read from the start and end for the partial hash.
const int partialChunk = 64 * 1024;

/// Computes file hashes. Abstract so tests can inject fakes.
abstract class FileHasher {
  /// Cheap hash: size + first and last [partialChunk] bytes.
  Future<String> partial(FileEntry e);

  /// Full-content hash, streamed (never loads the whole file in memory).
  Future<String> full(FileEntry e);
}

class FsHasher implements FileHasher {
  const FsHasher();

  @override
  Future<String> partial(FileEntry e) async {
    final raf = await File(e.path).open();
    try {
      final length = await raf.length();
      final out = _Collector();
      final sink = sha256.startChunkedConversion(out);
      sink.add(Uint8List.fromList('${e.size}|'.codeUnits));
      if (length <= partialChunk * 2) {
        sink.add(await raf.read(length));
      } else {
        sink.add(await raf.read(partialChunk));
        await raf.setPosition(length - partialChunk);
        sink.add(await raf.read(partialChunk));
      }
      sink.close();
      return out.digest.toString();
    } finally {
      await raf.close();
    }
  }

  @override
  Future<String> full(FileEntry e) async {
    final digest = await sha256.bind(File(e.path).openRead()).first;
    return digest.toString();
  }
}

class _Collector implements Sink<Digest> {
  late final Digest digest;

  @override
  void add(Digest data) => digest = data;

  @override
  void close() {}
}
