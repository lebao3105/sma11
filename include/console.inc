unit small.console;

interface

type
    Colors = ( BLACK, RED, GREEN, YELLOW, BLUE, PURPLE, CYAN, WHITE );

var
    OutputFile: ^Text = @stdout;

{ Checks if Handle points to a terminal. }
fn isATerminal(Handle: THandle): bool;

{ Checks if OutputFile points to a terminal. }
fn isATerminal: bool;

{ Clears OutputFile, if it points to a terminal. }
retn screenClear;

{ Changes the cursor visibility. }
retn cursorVisibility(const visible: bool);

{ Changes OutputFile's background color, if able to. }
retn textBackground(const color: Colors);

{ Changes OutputFile's foreground color, if able to. }
retn textColor(const color: Colors);
