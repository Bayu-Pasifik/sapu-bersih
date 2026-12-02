import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

/// Space information for one fixed drive.
class DriveInfo {
  const DriveInfo({required this.letter, required this.total, required this.free});

  final String letter;
  final int total;
  final int free;

  int get used => total - free;
  double get usedFraction => total == 0 ? 0 : used / total;
  String get root => '$letter:\\';
}

typedef _GetLogicalDrivesN = Uint32 Function();
typedef _GetLogicalDrivesD = int Function();
typedef _GetDriveTypeN = Uint32 Function(Pointer<Utf16>);
typedef _GetDriveTypeD = int Function(Pointer<Utf16>);
typedef _GetDiskFreeN = Int32 Function(
    Pointer<Utf16>, Pointer<Uint64>, Pointer<Uint64>, Pointer<Uint64>);
typedef _GetDiskFreeD = int Function(
    Pointer<Utf16>, Pointer<Uint64>, Pointer<Uint64>, Pointer<Uint64>);

const _driveFixed = 3;

/// Lists local fixed drives (not network, optical or removable ones).
List<DriveInfo> listFixedDrives() {
  if (!Platform.isWindows) return const [];
  final k32 = DynamicLibrary.open('kernel32.dll');
  final getLogicalDrives =
      k32.lookupFunction<_GetLogicalDrivesN, _GetLogicalDrivesD>('GetLogicalDrives');
  final getDriveType = k32.lookupFunction<_GetDriveTypeN, _GetDriveTypeD>('GetDriveTypeW');
  final getDiskFree = k32.lookupFunction<_GetDiskFreeN, _GetDiskFreeD>('GetDiskFreeSpaceExW');

  final mask = getLogicalDrives();
  final out = <DriveInfo>[];
  for (var i = 0; i < 26; i++) {
    if (mask & (1 << i) == 0) continue;
    final letter = String.fromCharCode(65 + i);
    final root = '$letter:\\'.toNativeUtf16();
    final freeToCaller = calloc<Uint64>();
    final total = calloc<Uint64>();
    final totalFree = calloc<Uint64>();
    try {
      if (getDriveType(root) != _driveFixed) continue;
      if (getDiskFree(root, freeToCaller, total, totalFree) == 0) continue;
      out.add(DriveInfo(letter: letter, total: total.value, free: totalFree.value));
    } finally {
      calloc.free(root);
      calloc.free(freeToCaller);
      calloc.free(total);
      calloc.free(totalFree);
    }
  }
  return out;
}
