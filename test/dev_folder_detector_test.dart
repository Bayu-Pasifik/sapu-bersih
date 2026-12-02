import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sapubersih/core/dev/dev_folder_detector.dart';
import 'package:sapubersih/core/dev/git_checker.dart';

void main() {
  late Directory tmp;

  setUp(() => tmp = Directory.systemTemp.createTempSync('sapu_dev_'));
  tearDown(() => tmp.deleteSync(recursive: true));

  void file(String rel, [String content = 'x']) {
    File('${tmp.path}\\$rel')
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
  }

  Future<List<DevFolder>> find() =>
      findDevFolders([tmp.path], sizeOf: (_) => 1234);

  test('node_modules is found only when package.json sits beside it', () async {
    file('app\\package.json');
    file('app\\node_modules\\lib\\a.js');
    file('other\\node_modules\\lib\\a.js'); // no marker
    final r = await find();
    expect(r, hasLength(1));
    expect(r.single.path, endsWith('app\\node_modules'));
    expect(r.single.kind, 'Node.js');
    expect(r.single.projectName, 'app');
    expect(r.single.status, DevStatus.safe);
    expect(r.single.size, 1234);
  });

  test('flutter project: build and .dart_tool are found', () async {
    file('fl\\pubspec.yaml');
    file('fl\\build\\x.o');
    file('fl\\.dart_tool\\y');
    final r = await find();
    expect(r.map((d) => d.path.split(r'\').last), unorderedEquals(['build', '.dart_tool']));
  });

  test('build without any marker is ignored', () async {
    file('misc\\build\\x.o');
    expect(await find(), isEmpty);
  });

  test('rust target needs Cargo.toml; python pycache needs a .py file', () async {
    file('r\\Cargo.toml');
    file('r\\target\\debug\\a');
    file('py\\main.py');
    file('py\\__pycache__\\main.pyc');
    file('nopy\\__pycache__\\main.pyc');
    final r = await find();
    expect(r.map((d) => d.kind), unorderedEquals(['Rust', 'Python']));
  });

  test('matched folders are not entered (no nested duplicates)', () async {
    file('app\\package.json');
    file('app\\node_modules\\dep\\package.json');
    file('app\\node_modules\\dep\\node_modules\\inner\\x');
    final r = await find();
    expect(r, hasLength(1));
  });

  test('blocked roots return nothing', () async {
    final r = await findDevFolders([r'C:\Windows']);
    expect(r, isEmpty);
  });

  group('git status', () {
    Future<void> git(List<String> args) async {
      final r = await Process.run('git', args, workingDirectory: tmp.path);
      if (r.exitCode != 0) fail('git ${args.join(' ')} failed: ${r.stderr}');
    }

    test('ignored folder in a clean repo is safe', () async {
      file('package.json');
      file('.gitignore', 'node_modules/\n');
      file('node_modules\\a.js');
      await git(['init', '-q']);
      final r = await find();
      expect(r.single.status, DevStatus.safe);
    });

    test('untracked, non-ignored folder is dirty and not removable', () async {
      file('package.json');
      file('dist\\bundle.js');
      await git(['init', '-q']);
      final r = await find();
      expect(r.single.path, endsWith('dist'));
      expect(r.single.status, DevStatus.dirty);
      expect(r.single.removable, isFalse);
    });

    test('modified tracked file inside the folder is dirty', () async {
      file('package.json');
      file('dist\\bundle.js', 'v1');
      await git(['init', '-q']);
      await git(['add', '-A']);
      await git(['-c', 'user.email=t@t', '-c', 'user.name=t', 'commit', '-q', '-m', 'x']);
      file('dist\\bundle.js', 'v2');
      final r = await find();
      expect(r.single.status, DevStatus.dirty);
    });

    test('git unavailable inside a repo gives unknown', () async {
      file('package.json');
      file('dist\\bundle.js');
      Directory('${tmp.path}\\.git').createSync();
      final checker = GitChecker(runner: (_, _) async => null);
      final r = await findDevFolders([tmp.path], git: checker, sizeOf: (_) => 1);
      expect(r.single.status, DevStatus.unknown);
      expect(r.single.removable, isFalse);
    });

    test('no repo at all is safe', () async {
      file('package.json');
      file('dist\\bundle.js');
      // tmp lives in %TEMP%, which is not inside a repo on a normal machine.
      final root = GitChecker.findRepoRoot(tmp.path);
      if (root != null) return; // environment has a repo above temp; skip
      final r = await find();
      expect(r.single.status, DevStatus.safe);
    });
  });
}
