; Installeur Windows de DAStv (T05, ADR 0022). Inno Setup 6.3 ou plus.
;
; iscc /DAppVersion=1.0.0-rc1 /DAppNumVersion=1.0.0 /DSourceDir=<dossier de l'app>
;      /DOutputDir=<dossier de sortie> packaging\windows\dastv.iss
;
; SourceDir contient l'app Flutter (build\windows\x64\runner\Release), le
; runtime Visual C++, LICENSE et THIRD_PARTY_NOTICES.txt. Installation par
; utilisateur, sans droits administrateur, sauf si l'utilisateur choisit
; « pour tous » dans le dialogue.

#ifndef AppVersion
  #error AppVersion manquant
#endif
#ifndef AppNumVersion
  #error AppNumVersion manquant
#endif
#ifndef SourceDir
  #error SourceDir manquant
#endif
#ifndef OutputDir
  #error OutputDir manquant
#endif

[Setup]
; Identifiant fixe : ne jamais le changer, il relie les mises à jour à
; l'installation existante.
AppId={{23000097-3933-45FD-B408-17698C4EDB44}
AppName=DAStv
AppVersion={#AppVersion}
AppVerName=DAStv {#AppVersion}
VersionInfoVersion={#AppNumVersion}
AppPublisher=DAStv
AppPublisherURL=https://github.com/lucasdslvra/DAS.TV
AppSupportURL=https://github.com/lucasdslvra/DAS.TV/issues
AppUpdatesURL=https://github.com/lucasdslvra/DAS.TV/releases
DefaultDirName={autopf}\dastv
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
LicenseFile={#SourceDir}\LICENSE
SetupIconFile=..\..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\dastv.exe
OutputDir={#OutputDir}
OutputBaseFilename=dastv-{#AppVersion}-windows-x64-setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes

[Languages]
Name: "french"; MessagesFile: "compiler:Languages\French.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\DAStv"; Filename: "{app}\dastv.exe"
Name: "{autodesktop}\DAStv"; Filename: "{app}\dastv.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\dastv.exe"; Description: "{cm:LaunchProgram,DAStv}"; Flags: nowait postinstall skipifsilent
