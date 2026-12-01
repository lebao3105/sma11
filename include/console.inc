unit small.console;
{< Console utilities.
   They are functions that can change console's fore/background, cursor visibility,
   clear the console, and more: most are stuff found in RTL's crt unit.
   However, all must be+are done in the output file set by setUseStdErr(), which should be pointer of one of the 2
   most-known outputs: stdout and stderr. If nothing changes, you can use write[ln] just fine.

   Obviously this unit uses escape sequences for certain tasks, but only if able to.
   One runtime check is done by isATerminal(the output file set by setUseStdErr()). Compile-time checks are done using the
   UST_VT_SEQ definition and the target platform. If USE_VT_SEQ is defined, escape sequences will be used.
   You generally don't need to care if your program targets UNIX.
   For Windows, only a limited range of Windows Command Prompt version is able to handle escape sequences.
   To maximum platform compatibility, do not define USE_VT_SEQ and let small use Windows Console API.
}
{$modeswitch defaultparameters}
{$modeswitch result}

{$ifdef UNIX}
    {$define USE_VT_SEQ}
{$endif}

interface

var
    OutputFile: ^Text = @stdout;

procedure setUseStdErr(const v: bool);

{ Checks if Handle points to a terminal. }
function isATerminal(Handle: THandle): bool;

{ Checks if the output file set by setUseStdErr() points to a terminal. }
function isATerminal: bool;

{ Clears the output file set by setUseStdErr(), if it points to a terminal. }
procedure screenClear;

{$region Colors}

type
    Colors = ( BLACK, RED, GREEN, YELLOW, BLUE, PURPLE, CYAN, WHITE );

{ Changes the output file set by setUseStdErr()'s background color, if able to. }
procedure textBackground(const color: Colors);

{ Changes the output file set by setUseStdErr()'s foreground color, if able to. }
procedure textColor(const color: Colors; const bold: bool = false);

{ Resets the output file set by setUseStdErr()'s foreground color. }
procedure resetForeground;

{ Resets the output file set by setUseStdErr()'s background color. }
procedure resetBackground;

{$endregion}

{$region Cursor}

{ Changes the cursor visibility. }
procedure cursorVisibility(const visible: bool);

{ Enables/disables cursor blinking. }
procedure cursorBlinking(const enable: bool);

type
    CursorMoveOperation = (
        UP, DOWN, LEFT, RIGHT, NEXT_LINE, PREV_LINE,
        HORIZONTAL_ABS, VERTICAL_ABS
    );

{ Moves the cursor using the specified operation and number. }
procedure cursorMove(const op: CursorMoveOperation; const number: sizeint);

{ Moes the cursor to x;y coordinate within the viewport }
procedure cursorMove(const x, y: sizeint);

{$endregion}
