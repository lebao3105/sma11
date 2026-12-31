program example;

uses
    small.regex,
    small.logging,
    small.arr
    ;

var i: integer;
    termIdx: integer = 0;

procedure Stringize(const arr: specialize TArray<string>);
var match: string;
begin
    write('[ ');
    for match in arr do
        write(match + ' ');
    writeln(']');
end;

procedure Help;
begin
    writeln('Usage: example [modifiers] [expressions...] -- [inputs...]');
    writeln('See modifiers in https://regex.sorokin.engineer/regular_expressions/#modifiers.');
end;

begin
    if ParamCount <= 2 then begin
        Help;
        halt(1);
    end;

    RegexSetModifiers(ParamStr(1));
    for i := 1 to ParamCount do
    begin
        if ParamStr(i) = '--' then begin
            termIdx := i;
            continue;
        end;

        if (i < termIdx) or (termIdx = 0) then
        begin
            RegexAppendExpr(ParamStr(i));
            if not RegexVerifyExpr then
                Fatal(REGEX_FAILED_LOC, [
                    RegexGetExpr, RegexGetLastCompileErrorPos,
                    RegexGetLastError
                ]);
            continue;
        end;

        writeln(ParamStr(i) + ' => ');
        Stringize(RegexGetMatches(ParamStr(i)));
    end;

    if termIdx = 0 then begin
        Help;
        Fatal('No input strings found, did you forget to add -- ?');
    end;
end.
