program example;

uses small.console{, small.keyboard}, typinfo;

var colorInf: PTypeInfo;
    color: Colors;

begin
    colorInf := TypeInfo(Colors);
    for color := Low(Colors) to High(Colors) do
    begin
        textBackground(color);
        if color = Colors.BLACK then
            textColor(Colors.WHITE)
        else if color = Colors.WHITE then
            textColor(Colors.BLACK);
        writeln(GetEnumName(colorInf, ord(color)) + ' background');

        if color = Colors.BLACK then
            textBackground(Colors.WHITE)
        else
            textBackground(Colors.BLACK);
        textColor(color);
        writeln(GetEnumName(colorInf, ord(color)) + ' foreground');
    end;

    resetForeground;
    writeln('resetForeground called');
    resetBackground;
    writeln('resetBackground called');

    writeln('Press any key to clear the screen');
    // ReadKeyFromKeyboard;
    readln;
    screenClear;
end.
