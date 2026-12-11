; Windows installer for the build in Builds/Windows. Needs Inno Setup 6 (winget install JRSoftware.InnoSetup).
; Build with Tools\BuildWindowsInstaller.ps1 (it makes Tools\AppIcon.ico first)  ->  Builds\Windows\Dungeons n' Puzzles v1.0 Setup.exe

#define AppName "Dungeons n' Puzzles"
#define AppVersion "1.0"
#define AppExe "Dungeons n' Puzzles.exe"

[Setup]
; Keep AppId fixed forever: it is how Windows matches upgrades and the uninstaller.
AppId={{FE49E82E-DEBB-4129-B9A1-C4E0C20C9AFB}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher=Doggo252
DefaultDirName={autopf}\{#AppName}
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
; Per-user install by default (no admin prompt); the user can pick all-users in the dialog.
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\Builds\Windows
OutputBaseFilename={#AppName} v{#AppVersion} Setup
SetupIconFile=AppIcon.ico
UninstallDisplayIcon={app}\{#AppExe}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "..\Builds\Windows\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion; Excludes: "*_BackUpThisFolder_ButDontShipItWithYourGame,* Setup.exe"

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\{#AppExe}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExe}"; Description: "{cm:LaunchProgram,{#AppName}}"; Flags: nowait postinstall skipifsilent
