import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:ffi/ffi.dart';

// SHFILEOPSTRUCTW (shell32). Natural alignment matches the Windows x64 ABI.
base class _ShFileOpStruct extends Struct {
  @IntPtr()
  external int hwnd;

  @Uint32()
  external int wFunc;

  external Pointer<Utf16> pFrom;
  external Pointer<Utf16> pTo;

  @Uint16()
  external int fFlags;

  @Int32()
  external int fAnyOperationsAborted;

  external Pointer<Void> hNameMappings;
  external Pointer<Utf16> lpszProgressTitle;
}

const int _foDelete = 0x0003;
const int _fofSilent = 0x0004;
const int _fofNoConfirmation = 0x0010;
const int _fofAllowUndo = 0x0040;
const int _fofNoErrorUi = 0x0400;

// Without this, "yes to all" also answers the question whether something too
// big for the Recycle Bin should be deleted permanently.
const int _fofWantNukeWarning = 0x4000;

typedef _ShFileOpNative = Int32 Function(Pointer<_ShFileOpStruct>);
typedef _ShFileOpDart = int Function(Pointer<_ShFileOpStruct>);

/// Result of sending paths to the Recycle Bin.
class RecycleResult {
  const RecycleResult({required this.ok, this.errorCode = 0, this.aborted = false});

  final bool ok;
  final int errorCode;
  final bool aborted;
}

/// Sends files and folders to the Recycle Bin (never deletes permanently).
abstract class RecycleBin {
  Future<RecycleResult> moveToRecycleBin(List<String> paths);
}

class WindowsRecycleBin implements RecycleBin {
  WindowsRecycleBin();

  @override
  Future<RecycleResult> moveToRecycleBin(List<String> paths) async {
    if (paths.isEmpty) return const RecycleResult(ok: true);
    if (!Platform.isWindows) {
      return const RecycleResult(ok: false, errorCode: -1);
    }
    // The shell call blocks until everything is moved, which takes minutes for
    // large folders. Run it off the UI isolate so the window stays responsive.
    return Isolate.run(() => _recycle(paths));
  }
}

typedef _CoInitNative = Int32 Function(Pointer<Void>, Uint32);
typedef _CoInitDart = int Function(Pointer<Void>, int);
typedef _CoUninitNative = Void Function();
typedef _CoUninitDart = void Function();

/// Blocking. Must stay synchronous so COM is used on one thread.
RecycleResult _recycle(List<String> paths) {
  final ole32 = DynamicLibrary.open('ole32.dll');
  final shFileOperation = DynamicLibrary.open('shell32.dll')
      .lookupFunction<_ShFileOpNative, _ShFileOpDart>('SHFileOperationW');
  // COINIT_APARTMENTTHREADED, which the shell expects.
  final hr = ole32.lookupFunction<_CoInitNative, _CoInitDart>('CoInitializeEx')(nullptr, 0x2);

  // pFrom is a double-null-terminated list of full paths.
  final joined = '${paths.join('\u0000')}\u0000';
  final pFrom = joined.toNativeUtf16();
  final op = calloc<_ShFileOpStruct>();
  try {
    op.ref
      ..hwnd = 0
      ..wFunc = _foDelete
      ..pFrom = pFrom
      ..pTo = nullptr
      ..fFlags = _fofAllowUndo |
          _fofNoConfirmation |
          _fofSilent |
          _fofNoErrorUi |
          _fofWantNukeWarning
      ..fAnyOperationsAborted = 0
      ..hNameMappings = nullptr
      ..lpszProgressTitle = nullptr;
    final code = shFileOperation(op);
    final aborted = op.ref.fAnyOperationsAborted != 0;
    return RecycleResult(ok: code == 0 && !aborted, errorCode: code, aborted: aborted);
  } finally {
    calloc.free(pFrom);
    calloc.free(op);
    if (hr >= 0) {
      ole32.lookupFunction<_CoUninitNative, _CoUninitDart>('CoUninitialize')();
    }
  }
}

// SHQUERYRBINFO: cbSize must be set before the call.
base class _QueryInfo extends Struct {
  @Uint32()
  external int cbSize;

  @Int64()
  external int size;

  @Int64()
  external int numItems;
}

typedef _QueryNative = Int32 Function(Pointer<Utf16>, Pointer<_QueryInfo>);
typedef _QueryDart = int Function(Pointer<Utf16>, Pointer<_QueryInfo>);
typedef _EmptyNative = Int32 Function(IntPtr, Pointer<Utf16>, Uint32);
typedef _EmptyDart = int Function(int, Pointer<Utf16>, int);

/// Size and item count of the whole Recycle Bin, and a way to empty it.
class RecycleBinStats {
  const RecycleBinStats({required this.bytes, required this.items});

  final int bytes;
  final int items;

  static const empty = RecycleBinStats(bytes: 0, items: 0);

  static RecycleBinStats query() {
    if (!Platform.isWindows) return empty;
    final fn = DynamicLibrary.open('shell32.dll')
        .lookupFunction<_QueryNative, _QueryDart>('SHQueryRecycleBinW');
    final info = calloc<_QueryInfo>();
    try {
      info.ref.cbSize = sizeOf<_QueryInfo>();
      final hr = fn(nullptr, info);
      if (hr != 0) return empty;
      return RecycleBinStats(bytes: info.ref.size, items: info.ref.numItems);
    } finally {
      calloc.free(info);
    }
  }

  /// Empties the Recycle Bin for all drives. This is permanent.
  /// Runs off the UI isolate: a full bin takes minutes.
  static Future<bool> emptyAll() async {
    if (!Platform.isWindows) return false;
    return Isolate.run(_emptyAll);
  }

  static bool _emptyAll() {
    final fn = DynamicLibrary.open('shell32.dll')
        .lookupFunction<_EmptyNative, _EmptyDart>('SHEmptyRecycleBinW');
    // SHERB_NOCONFIRMATION | SHERB_NOPROGRESSUI | SHERB_NOSOUND
    final hr = fn(0, nullptr, 0x1 | 0x2 | 0x4);
    // S_OK, or S_FALSE (0x1) when the bin was already empty.
    return hr == 0 || hr == 1;
  }
}
