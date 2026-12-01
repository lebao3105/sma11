program fpmake;

uses fpmkunit, small.fs, sysutils;

var
    P: TPackage;
    T: TTarget;
    C: string;

begin
    P := Installer.AddPackage('sma11');
    With P do
    begin
        Description := 'A powerful utility library.';
        Author := 'lebao3105';
        License := 'MIT';
        HomepageURL := 'https://gitlab.com/lebao3105/sma11';
        Email := '';
        NeedLibC := true;
        OSes := [linux,android,ios,iphonesim] + AllWindowsOSes + AllBSDOSes;
        CPUs := [i386,x86_64,aarch64];

        Dependencies.Add('rtl-console');
        Dependencies.Add('rtl-extra');
        Dependencies.Add('regexpr');
        SourcePath.Add('src');
        SourcePath.Add('src/unix', OSes - AllWindowsOSes);
        SourcePath.Add('src/win', AllWindowsOSes);
        IncludePath.Add('include');
        
        Options.Add('@build-aux/cc.cfg');
        Options.Add('-dNO_PROG');
        if FileExists('extra.cfg') then
            Options.Add('@extra.cfg');

        for C in TFSProperties.Create('src').GetDirEnumerator do
        begin
            if not C.EndsWith('.pp') then
                continue;

            if C.Contains('i18n') then
            begin
                writeln('Note: ignoring ' + C + ' as a i18n unit.');
                continue;
            end;

            T := Targets.AddUnit('src/'+C);
            if C.Contains('registry') then
                T.OSes := AllWindowsOSes;
        end;
    end;
    Installer.Run;
end.
