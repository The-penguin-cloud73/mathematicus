[Setup]
AppId=MathematicusTalasia
AppName=Mathematicus
AppVersion={#AppVersion}
DefaultDirName={autopf}\Mathematicus
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
SetupIconFile=..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\mathematicus.exe
OutputDir=..
OutputBaseFilename=mathematicus-setup

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"

[Files]
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion

[Icons]
Name: "{autoprograms}\Mathematicus"; Filename: "{app}\mathematicus.exe"
Name: "{autodesktop}\Mathematicus"; Filename: "{app}\mathematicus.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\mathematicus.exe"; Description: "Start Mathematicus"; Flags: nowait postinstall skipifsilent
