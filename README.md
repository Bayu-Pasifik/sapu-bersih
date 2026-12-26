# SapuBersih

<img src="docs/icon.png" alt="SapuBersih icon" width="96" align="right">

A Windows app that finds **duplicate files**, **system junk**, and **developer build folders** (`node_modules`, `build`, `.dart_tool`, `target`, ...) and cleans them **safely**: simulation first, and everything goes to the Recycle Bin.

Aplikasi Windows untuk mencari file duplikat, sampah sistem, dan folder build proyek dev, lalu membersihkannya dengan aman: simulasi dulu, semua masuk Recycle Bin. UI tersedia dalam Bahasa Indonesia dan English.

## Why it is safe

- **Simulation is on by default.** Nothing changes on disk until you turn it off on purpose.
- **Recycle Bin, not permanent delete.** Only well-known caches (browser cache, thumbnails, Temp) are deleted directly, and each one is labelled "Safe" or "Permanent" in the list.
- **Hard safety rules** (`lib/core/cleaner/safety_rules.dart`) refuse `C:\Windows`, `Program Files`, `ProgramData`, drive roots, user profile roots and Windows internals, even if you select them. Links and `..` paths cannot escape.
- **A group of duplicates can never be emptied.** At least one copy is always kept.
- **Dev folders need a project marker** (`package.json`, `pubspec.yaml`, `Cargo.toml`, ...) next to them, and a folder with uncommitted git changes is never offered.
- **Confirmation** before every real clean, plus an extra checkbox above 1 GB.
- **History** of every run, with a button that opens the Recycle Bin.
- **Excluded folders** you choose are never scanned or cleaned.
- Everything is local. Nothing is sent anywhere.

## Features

| Page | What it does |
|---|---|
| Home | Drive usage, one-click **Quick Scan**, summary per category |
| Duplicates | Staged detection (size, partial hash, full SHA-256), auto-select by newest, oldest or shortest path |
| Junk | User Temp, Chrome and Edge cache, thumbnails, crash dumps, Windows Temp and Update cache (admin), Recycle Bin, old installers in Downloads |
| Dev projects | Finds regenerable folders, shows how to recreate them, respects git state |
| Large files | Top 50 list, a clickable treemap and a rotatable 3D view |
| History | Every simulation and clean, with the items |
| Settings | Excluded folders, thresholds, language, theme, hash cache, update check and one-click update (installed copy) |

Keyboard: `Ctrl+F` quick scan, `Ctrl+A` select all, `Delete` run the visible action (still asks first), `Esc` cancel a scan.

## Install

Download from the [Releases](https://github.com/Bayu-Pasifik/sapu-bersih/releases) page:

- `SapuBersih-Setup-<version>.exe`: installer, per-user, no admin needed
- `SapuBersih-<version>-portable.zip`: unzip and run `sapubersih.exe`
- `SHA256SUMS.txt`: checksums

The installer is not code-signed yet, so Windows SmartScreen may warn. Choose "More info", then "Run anyway".

Data (database and logs) lives in `%LOCALAPPDATA%\SapuBersih`.

## Build from source

Requirements: Flutter (stable) with Windows desktop support, Visual Studio with the C++ workload.

```powershell
flutter pub get
flutter gen-l10n          # only after editing lib/l10n/*.arb
flutter run -d windows
flutter test
flutter build windows --release
```

Slow performance checks are skipped by default:

```powershell
flutter test --run-skipped --tags perf     # 100,000 files
dart run tool/smoke.dart                   # read-only check against this machine
```

Build the installer (needs Inno Setup 6):

```powershell
powershell -ExecutionPolicy Bypass -File installer\build_installer.ps1
```

## Project layout

```
lib/
  core/        scanner, cleaner, junk, dev detector, SQLite, logging (no UI)
  features/    one folder per page (controller + page)
  shared/      theme tokens, formatting, treemap
  l10n/        ARB strings (id, en) and generated code
docs/          PRD, architecture, design, tasks, test plan, roadmap
test/          unit, widget and sandbox integration tests
tool/          icon generator, read-only smoke check
installer/     Inno Setup script and build script
```

See [`docs/`](docs) for the product requirements, architecture, design system, task list and test plan.

## Known limits

- Windows 10/11, x64 only.
- Cleaning Windows Temp and the Windows Update cache needs administrator rights; without them those items are reported as failed, nothing else is affected.
- Performance is verified on 100,000 files. A 500 GB disk has not been measured yet.
- The installer is unsigned.
