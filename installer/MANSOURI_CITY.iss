[Setup]
AppId={{A7E4B91D-62C0-4A91-9C6D-0A10A2026001}
AppName=MANSOURI CITY - VALORIA
AppVersion=0.2.1
AppPublisher=MANSOURI GAME
DefaultDirName={localappdata}\Programs\MANSOURI CITY - VALORIA
DefaultGroupName=MANSOURI CITY - VALORIA
UninstallDisplayIcon={app}\MANSOURI_CITY.exe
OutputDir=.
OutputBaseFilename=MANSOURI_CITY_SETUP
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ArchitecturesInstallIn64BitMode=x64
ArchitecturesAllowed=x64
PrivilegesRequired=lowest
DisableProgramGroupPage=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional shortcuts:"; Flags: checkedonce

[Files]
Source: "..\game\MANSOURI_CITY.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\game\START_MANSOURI_CITY.vbs"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\game\READ_ME_FIRST.txt"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\MANSOURI CITY - VALORIA"; Filename: "{sys}\wscript.exe"; Parameters: """{app}\START_MANSOURI_CITY.vbs"""
Name: "{autodesktop}\MANSOURI CITY - VALORIA"; Filename: "{sys}\wscript.exe"; Parameters: """{app}\START_MANSOURI_CITY.vbs"""; Tasks: desktopicon

[Run]
Filename: "{sys}\wscript.exe"; Parameters: """{app}\START_MANSOURI_CITY.vbs"""; Description: "Launch MANSOURI CITY - VALORIA"; Flags: postinstall nowait skipifsilent
