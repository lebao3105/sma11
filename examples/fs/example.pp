program example;
{$COPERATORS ON} // required for +=, -= etc (not all known C operators are available here)

uses small.fs;

var p: TFSProperties;
    c: string;

begin
    if ParamCount <> 1 then begin
        writeln('What folder to open?');
        halt(1);
    end;

    p := TFSProperties.Create(ParamStr(1));
    // Iterate the path itself (for components).
    for c in p do
        writeln(c);

    // Iterate the folder
    for c in p.GetDirEnumerator do
        with TFSProperties.Create(c) do begin
            writeln('Name: ' + Name); // test.cxx / a.out / test.o
            writeln('Root: ' + Root); // / (the system root itself)
            writeln('Extension: ' + Extension); // cxx / out / o (notice that dots are NOT presented)
            writeln('Is executable: ', HasPermission(OWNER, EXECUTE)); // false / true / false
        end;

    // TODO: Add more TFSProperties demos
end.
