; Portfly — Windows installer (Inno Setup 6).
; Qo'lda emas, scripts/build_windows.ps1 orqali kompilyatsiya qilinadi — versiya pubspec.yaml dan uzatiladi:
;   ISCC /DAppVersion=1.2.3 /DAppBuild=45 /DSourceDir=...\Release /DOutputDir=...\dist /DRepoDir=... portfly.iss

#ifndef AppVersion
  #error AppVersion berilmagan (scripts/build_windows.ps1 dan ishga tushiring)
#endif
#ifndef AppBuild
  #define AppBuild "0"
#endif
#ifndef SourceDir
  #error SourceDir berilmagan (flutter build windows natijasi)
#endif
#ifndef OutputDir
  #define OutputDir "..\..\dist"
#endif
#ifndef RepoDir
  #define RepoDir "..\.."
#endif

#define AppName "Portfly"
#define AppExe "portfly.exe"
#define AppPublisher "Portfly"
#define AppUrl "https://portfly.me"

[Setup]
; AppId O'ZGARTIRILMAYDI: yangi versiya shu ID bo'yicha avvalgisini topib, o'rniga o'rnatadi
AppId={{76EB11EF-0AFF-49FA-A444-B053712C359A}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
VersionInfoVersion={#AppVersion}.{#AppBuild}
VersionInfoProductVersion={#AppVersion}
AppPublisher={#AppPublisher}
AppPublisherURL={#AppUrl}
AppSupportURL={#AppUrl}
DefaultDirName={autopf}\{#AppName}
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
; Odatiy — joriy foydalanuvchi uchun (administrator so'ramaydi, avtomatik yangilanish UAC'siz ishlaydi);
; o'rnatishda "barcha foydalanuvchilar uchun" ni tanlash mumkin
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog commandline
UsedUserAreasWarning=no
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
OutputDir={#OutputDir}
OutputBaseFilename=portfly-setup-{#AppVersion}
SetupIconFile={#RepoDir}\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#AppExe}
UninstallDisplayName={#AppName}
WizardStyle=modern
Compression=lzma2/max
SolidCompression=yes
; Yangilashda ishlab turgan ilova yopiladi
CloseApplications=force
RestartApplications=no
ChangesEnvironment=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "russian"; MessagesFile: "compiler:Languages\Russian.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[InstallDelete]
; Eski versiyaning Flutter resurslari qolib ketmasin (yangilashda toza almashtirish)
Type: filesandordirs; Name: "{app}\data"

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\{#AppName}"; Filename: "{app}\{#AppExe}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; Tasks: desktopicon
Name: "{userappdata}\Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar\{#AppName}"; Filename: "{app}\{#AppExe}"; Check: IsPinned

[Code]
function IsPinned: Boolean;
begin
  Result := FileExists(ExpandConstant('{userappdata}\Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar\{#AppName}.lnk'));
end;

function EnvRoot: Integer;
begin
  if IsAdminInstallMode then
    Result := HKEY_LOCAL_MACHINE
  else
    Result := HKEY_CURRENT_USER;
end;

function EnvKey: String;
begin
  if IsAdminInstallMode then
    Result := 'SYSTEM\CurrentControlSet\Control\Session Manager\Environment'
  else
    Result := 'Environment';
end;

function PathEntryPos(Paths, Dir: String): Integer;
begin
  Result := Pos(';' + Uppercase(Dir) + ';', ';' + Uppercase(Paths) + ';');
end;

function RemovePathEntry(Paths, Dir: String): String;
var
  At: Integer;
begin
  Result := Paths;
  At := PathEntryPos(Result, Dir);
  while At > 0 do
  begin
    if At > 1 then
      Delete(Result, At - 1, Length(Dir) + 1)
    else
      Delete(Result, 1, Length(Dir) + 1);
    At := PathEntryPos(Result, Dir);
  end;
end;

procedure AddAppToPath;
var
  Paths, Dir: String;
begin
  Dir := ExpandConstant('{app}\bin');
  if not RegQueryStringValue(EnvRoot, EnvKey, 'Path', Paths) then
    Paths := '';
  Paths := RemovePathEntry(Paths, ExpandConstant('{app}'));
  if PathEntryPos(Paths, Dir) = 0 then
  begin
    if (Paths <> '') and (Copy(Paths, Length(Paths), 1) <> ';') then
      Paths := Paths + ';';
    Paths := Paths + Dir;
  end;
  RegWriteExpandStringValue(EnvRoot, EnvKey, 'Path', Paths);
end;

procedure RemoveAppFromPath;
var
  Paths: String;
begin
  if not RegQueryStringValue(EnvRoot, EnvKey, 'Path', Paths) then
    exit;
  Paths := RemovePathEntry(RemovePathEntry(Paths, ExpandConstant('{app}\bin')), ExpandConstant('{app}'));
  RegWriteExpandStringValue(EnvRoot, EnvKey, 'Path', Paths);
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssPostInstall then
    AddAppToPath;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usUninstall then
    RemoveAppFromPath;
end;

[Registry]
; "Kompyuter yonganda ochilsin" yozuvi (ilova o'zi qo'shadi) — o'chirilganda qolib ketmasin
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: none; ValueName: "Portfly"; Flags: uninsdeletevalue dontcreatekey

[Run]
; Oddiy o'rnatishdan keyin — "ishga tushirish" belgisi; avtomatik yangilanish (jim rejim) — ilova o'zi qayta ochiladi
Filename: "{app}\{#AppExe}"; Description: "{cm:LaunchProgram,{#AppName}}"; Flags: nowait postinstall skipifsilent
Filename: "{app}\{#AppExe}"; Flags: nowait runasoriginaluser; Check: WizardSilent

; Foydalanuvchi ma'lumotlari (sessiya, sozlamalar — %APPDATA%) o'chirilmaydi: qayta o'rnatilganda saqlanadi
