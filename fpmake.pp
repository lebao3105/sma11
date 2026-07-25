program fpmake;

uses fpmkunit, small.fs, sysutils;

Var
    P: TPackage;
    T: TTarget;
    C: string;

begin
    P := Installer.AddPackage('sma11');
    With P do
    begin
        Description:='A powerful utility library.';
        Author := 'lebao3105';
        License := 'MIT';
        HomepageURL := 'https://gitlab.com/lebao3105/sma11';
        Email := '';
        NeedLibC:= true;
        OSes := [linux,android,ios] + AllWindowsOSes + AllBSDOSes;
        CPUs := [i386,x86_64,aarch64];

        Dependencies.Add('rtl-console');
        Dependencies.Add('rtl-extra');
        Dependencies.Add('regexpr');
        SourcePath.Add('src');
        SourcePath.Add('src/unix', OSes - AllWindowsOSes);
        IncludePath.Add('include');
        Flags.Add('@cc.cfg');

        for C in TFSProperties.Create('src').GetDirEnumerator do
        begin
            if not C.EndsWith('.pp') then
                continue;

            case Defaults.OS of
                Low(AllWindowsOSes)..High(AllWindowsOSes):
                    if C.StartsWith('small.registry') then continue;
            end;

            T := Targets.AddUnit('src/'+C);
            T.ResourceStrings := True;
        end;

    end;
    Installer.Run;
end.
