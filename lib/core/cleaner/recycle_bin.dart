import 'dart:ffi';
import 'dart:io';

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

  late final _ShFileOpDart _shFileOperation = DynamicLibrary.open('shell32.dll')
      .lookupFunction<_ShFileOpNative, _ShFileOpDart>('SHFileOperationW');

  @override
  Future<RecycleResult> moveToRecycleBin(List<String> paths) async {
    if (paths.isEmpty) return const RecycleResult(ok: true);
    if (!Platform.isWindows) {
      return const RecycleResult(ok: false, errorCode: -1);
    }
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
        ..fFlags = _fofAllowUndo | _fofNoConfirmation | _fofSilent | _fofNoErrorUi
        ..fAnyOperationsAborted = 0
        ..hNameMappings = nullptr
        ..lpszProgressTitle = nullptr;
      final code = _shFileOperation(op);
      final aborted = op.ref.fAnyOperationsAborted != 0;
      return RecycleResult(ok: code == 0 && !aborted, errorCode: code, aborted: aborted);
    } finally {
      calloc.free(pFrom);
      calloc.free(op);
    }
  }
}
