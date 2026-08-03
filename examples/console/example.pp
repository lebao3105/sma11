program example;

uses small.console, typinfo;

var colorInf: PTypeInfo;
    color: Colors;
begin
    colorInf := TypeInfo(colorInf);
    for color := Low(Colors) to High(Colors) do
    begin
        textBackground(color);
        if color = Colors.BLACK then
            textColor(Colors.WHITE)
        else if color = Colors.WHITE then
            textColor(Colors.BLACK);
        writeln(GetEnumName(colorInf, ord(color)));
    end;

    writeln('Press any key to clear the screen');
    readln;
    screenClear;
end.
