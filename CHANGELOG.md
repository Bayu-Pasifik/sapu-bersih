# Changelog

## 1.2.0 (2026-12-26)

### Added
- Update from inside the app: the installed copy downloads the new installer, checks its SHA-256, installs over itself and reopens. The portable copy still links to the release page.

### Fixed
- The window no longer freezes while large folders move to the Recycle Bin or while the bin is emptied.
- Windows now asks before anything too big for the Recycle Bin is deleted permanently.

## 1.1.0 (2026-12-26)

### Added
- 3D view for large files: blocks whose floor area and height follow folder size. Drag to rotate, click to open a folder.

### Fixed
- An unexpected error no longer cascades into layout crashes while the error banner updates.
- Quick Scan no longer fails when you leave the Home page before it finishes.
- List rows no longer raise a Flutter assertion in debug builds.

## 1.0.0 (2026-12-02)

First version. See `docs/TASKS.md` for the task list this was built from.

### Added
- Duplicate finder with staged hashing (size, partial hash, full SHA-256), hash cache in SQLite, and auto-select by newest, oldest or shortest path.
- Junk categories: user Temp, Chrome and Edge cache, thumbnails, crash dumps, Windows Temp and Update cache, Recycle Bin, old installers and downloads.
- Dev project folders (`node_modules`, `build`, `.dart_tool`, `.gradle`, `target`, `__pycache__`, `.next`, `dist`) found only next to a project marker, skipped when git reports changes.
- Large files list and clickable treemap.
- Home with drive usage and one-click Quick Scan.
- Safe cleaning: simulation by default, Recycle Bin via the Windows shell API, hard safety rules, confirmation with an extra step above 1 GB.
- History of every run, excluded folders, thresholds, theme and language (Indonesian, English).
- Keyboard shortcuts, visible focus ring, layouts checked at 150% text size.
- Rotating log file and an error banner instead of a crash.
- Update check: asks GitHub for the latest release at start-up (can be turned off) or on demand in Settings, and shows a banner with a link. It never downloads or installs anything.
- Installer (Inno Setup), portable ZIP, and CI/release workflows.

### Performance
- 100,000 files: walk 2.6 s, duplicate detection 11 s (concurrent hashing, small files skip the third stage).
