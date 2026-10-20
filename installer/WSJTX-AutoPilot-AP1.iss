#define MyAppName "WSJT-X AutoPilot AP1"
#define MyAppVersion "1.0"
#define MyAppPublisher "F4NJU"
#define MyAppExeName "bin\wsjtx.exe"

#ifndef AP1Source
  #define AP1Source "..\release-build\package"
#endif

[Setup]
AppId={{EBD937A4-77DB-40BA-B4EA-00766CAF59D8}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL=https://github.com/F4NJU/WSJTX-AutoPilot-AP1
AppSupportURL=https://github.com/F4NJU/WSJTX-AutoPilot-AP1/issues
DefaultDirName={localappdata}\Programs\WSJTX-AutoPilot-AP1
DefaultGroupName=WSJT-X AutoPilot AP1
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
OutputDir=..\release-output
#ifdef AP1Test
OutputBaseFilename=WSJTX-AutoPilot-AP1-v1.0-TestSetup
#else
OutputBaseFilename=WSJTX-AutoPilot-AP1-v1.0-Setup
#endif
#ifdef AP1Test
Compression=none
SolidCompression=no
#else
Compression=lzma2/ultra64
SolidCompression=yes
#endif
WizardStyle=modern
SetupLogging=yes
CloseApplications=no
LicenseFile=..\LICENSE
UninstallDisplayIcon={app}\{#MyAppExeName}
VersionInfoVersion=1.0.0.0
VersionInfoProductName={#MyAppName}
VersionInfoProductVersion={#MyAppVersion}
VersionInfoCompany={#MyAppPublisher}
#ifdef AP1Test
Uninstallable=no
CreateUninstallRegKey=no
#endif

[Languages]
Name: "french"; MessagesFile: "compiler:Languages\French.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Créer un raccourci sur le Bureau"; GroupDescription: "Raccourcis :"; Flags: checkedonce

[Files]
Source: "{#AP1Source}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\README.md"; DestDir: "{app}"; DestName: "README-AP1.md"; Flags: ignoreversion

[Icons]
Name: "{group}\WSJT-X AutoPilot AP1"; Filename: "{app}\{#MyAppExeName}"; Parameters: "--rig-name=AP1"; WorkingDir: "{app}\bin"
Name: "{autodesktop}\WSJT-X AutoPilot AP1"; Filename: "{app}\{#MyAppExeName}"; Parameters: "--rig-name=AP1"; WorkingDir: "{app}\bin"; Tasks: desktopicon
Name: "{group}\Désinstaller WSJT-X AutoPilot AP1"; Filename: "{uninstallexe}"

[Run]
Filename: "{app}\{#MyAppExeName}"; Parameters: "--rig-name=AP1"; WorkingDir: "{app}\bin"; Description: "Lancer WSJT-X AutoPilot AP1"; Flags: nowait postinstall skipifsilent
