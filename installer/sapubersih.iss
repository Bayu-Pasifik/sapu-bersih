; SapuBersih installer (Inno Setup 6). Build it with installer\build_installer.ps1.
; Per-user install without admin by default; the user may choose all users.

#ifndef AppVersion
  #define AppVersion "1.2.0"
#endif
#define AppName "SapuBersih"
#define AppExe "sapubersih.exe"
#define StageDir "..\build\installer_stage"

[Setup]
AppId={{B7C3D1E4-5A92-4F68-8D3B-2E91A6F04C77}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher=Bayu-Pasifik
AppPublisherURL=https://github.com/Bayu-Pasifik/sapu-bersih
AppSupportURL=https://github.com/Bayu-Pasifik/sapu-bersih/issues
VersionInfoVersion={#AppVersion}
DefaultDirName={autopf}\{#AppName}
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
SetupIconFile=..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#AppExe}
UninstallDisplayName={#AppName}
OutputDir=..\build\installer
OutputBaseFilename=SapuBersih-Setup-{#AppVersion}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes
RestartApplications=no
MinVersion=10.0

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Messages]
SetupAppTitle=Pasang {#AppName}
SetupWindowTitle=Pasang - %1
UninstallAppTitle=Hapus {#AppName}
UninstallAppFullTitle=Hapus %1
ButtonBack=< &Kembali
ButtonNext=&Lanjut >
ButtonInstall=&Pasang
ButtonFinish=&Selesai
ButtonCancel=Batal
WelcomeLabel1=Selamat datang di Pemasang [name]
WelcomeLabel2=[name/ver] akan dipasang di komputer ini.%n%nAplikasi untuk mencari file duplikat, sampah sistem, dan folder build proyek dev, lalu membersihkannya dengan aman (simulasi dulu, hapus ke Recycle Bin).%n%nTutup aplikasi lain sebelum melanjutkan.
SelectDirDesc=Di mana [name] akan dipasang?
SelectDirLabel3=Pemasang akan memasang [name] di folder berikut.
SelectDirBrowseLabel=Klik Lanjut untuk meneruskan. Untuk memilih folder lain, klik Telusuri.
ButtonBrowse=&Telusuri...
SelectTasksDesc=Pilih tugas tambahan yang diinginkan.
SelectTasksLabel2=Pilih tugas tambahan yang dijalankan saat memasang [name], lalu klik Lanjut.
ReadyLabel1=Pemasang siap memasang [name] di komputer ini.
ReadyLabel2a=Klik Pasang untuk melanjutkan.
FinishedHeadingLabel=Pemasangan [name] selesai
FinishedLabelNoIcons=[name] sudah terpasang di komputer ini.
FinishedLabel=[name] sudah terpasang. Jalankan aplikasi dari pintasan yang dibuat.

[Tasks]
Name: "desktopicon"; Description: "Buat pintasan di Desktop"; GroupDescription: "Pintasan:"; Flags: unchecked

[Files]
Source: "{#StageDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\{#AppName}"; Filename: "{app}\{#AppExe}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExe}"; Description: "Jalankan {#AppName}"; Flags: nowait postinstall skipifsilent
; The in-app update installs silently and asks to be reopened.
Filename: "{app}\{#AppExe}"; Flags: nowait runasoriginaluser; Check: ShouldRelaunch

[Code]
function ShouldRelaunch: Boolean;
begin
  Result := WizardSilent and (Pos('/RELAUNCH', Uppercase(GetCmdTail)) > 0);
end;

[UninstallDelete]
; The database and logs live in %LOCALAPPDATA%\SapuBersih. They are kept on
; uninstall so the cleaning history survives a reinstall.
