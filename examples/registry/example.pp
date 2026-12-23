program example;

uses
    small.registry,
    small.logging,
    small.base,
    sysutils,
    windows
    ;

var
    RKey: HKEY;
    dwMajor, dwMinor: DWORD;

const
    KEY_PATH = 'SOFTWARE\Microsoft\Windows NT\CurrentVersion';

begin
    if not RegOpenKey(HKEY_LOCAL_MACHINE, KEY_PATH, KEY_QUERY_VALUE, @RKey) then
        FatalAndTerminate(1, 'Failed to open HKLM\%s : %s', [KEY_PATH, GetLastStrErrno]);

    writeln('Current OS Build: ' + RegGetString(RKey, 'CurrentBuild'));
    if (RegGetDWORD(RKey, 'CurrentMajorVersionNumber', dwMajor)) and
       (RegGetDWORD(RKey, 'CurrentMinorVersionNumber', dwMinor)) then
    begin
        writeln('Version number: ' + Format('%u.%u', [ dwMajor, dwMinor ]));
        RegCloseKey(RKey);
    end
    else
        writeln('Failed to get major+minor version number!');
end.
