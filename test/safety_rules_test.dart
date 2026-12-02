import 'package:flutter_test/flutter_test.dart';
import 'package:sapubersih/core/cleaner/safety_rules.dart';

void main() {
  final rules = SafetyRules(
    exclusions: [r'D:\Foto Penting'],
    resolveLink: (p) =>
        p == r'D:\Coding\link-ke-windows' ? r'C:\Windows\System32' : p,
  );

  group('SafetyRules blocks system paths', () {
    for (final path in [
      r'C:\Windows',
      r'C:\Windows\System32\cmd.exe',
      r'c:\windows',
      r'C:\Program Files',
      r'C:\Program Files\App\a.dll',
      r'C:\Program Files (x86)\App',
      r'C:\ProgramData\x',
      r'C:\',
      r'D:\',
      r'C:\Users',
      r'C:\Users\PC',
      r'C:\Users\PC\AppData\Local\Microsoft\Windows\INetCache',
      r'C:\System Volume Information',
    ]) {
      test(path, () => expect(rules.check(path).allowed, isFalse));
    }
  });

  group('SafetyRules allows normal paths', () {
    for (final path in [
      r'D:\Coding\proj\node_modules',
      r'C:\Users\PC\Downloads\a.zip',
      r'C:\Users\PC\AppData\Local\Temp\x.tmp',
      r'E:\Video\film.mkv',
    ]) {
      test(path, () => expect(rules.check(path).allowed, isTrue));
    }
  });

  test('rejects relative, empty and dot-dot paths', () {
    expect(rules.check('').allowed, isFalse);
    expect(rules.check(r'foo\bar').allowed, isFalse);
    expect(rules.check(r'D:\Coding\..\..\Windows').allowed, isFalse);
  });

  test('rejects user exclusions and their children', () {
    expect(rules.check(r'D:\Foto Penting').allowed, isFalse);
    expect(rules.check(r'D:\foto penting\2024\a.jpg').allowed, isFalse);
    expect(rules.check(r'D:\Foto Penting Lain\a.jpg').allowed, isTrue);
  });

  test('rejects link pointing to blocked folder', () {
    final v = rules.check(r'D:\Coding\link-ke-windows');
    expect(v.allowed, isFalse);
    expect(v.reason, contains('Link'));
  });

  test('rejects paths escaping the scan root', () {
    expect(rules.check(r'D:\Coding\a\b.txt', scanRoot: r'D:\Coding').allowed,
        isTrue);
    expect(rules.check(r'D:\Lain\b.txt', scanRoot: r'D:\Coding').allowed,
        isFalse);
    expect(rules.check(r'D:\CodingLain\b.txt', scanRoot: r'D:\Coding').allowed,
        isFalse);
  });

  test('normalize is case and separator insensitive', () {
    expect(SafetyRules.normalize('D:/Coding/A/'),
        SafetyRules.normalize(r'd:\coding\a'));
    expect(SafetyRules.isUnder(r'D:\Coding\a', r'd:\coding'), isTrue);
  });
}
