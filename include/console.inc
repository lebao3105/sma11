unit small.console;
{< Console utilities.
   They are functions that can change console's fore/background, cursor visibility,
   clear the console, and more: most are stuff found in RTL's crt unit.
   However, all must be+are done in OutputFile, which should be pointer of one of the 2
   most-known outputs: stdout and stderr. If nothing changes, you can use write[ln] just fine.

   Obviously this unit uses escape sequences for certain tasks, but only if able to.
   One runtime check is done by isATerminal(OutputFile). Compile-time checks are done using the
   UST_VT_SEQ definition and the target platform. If USE_VT_SEQ is defined, escape sequences will be used.
   You generally don't need to care if your program targets UNIX.
   For Windows, only a limited range of Windows Command Prompt is able to handle escape sequences. To maximum
   platform compatibility, do not define USE_VT_SEQ and let small use Windows Console API.
}
{$modeswitch defaultparameters}
{$modeswitch result}

{$ifdef UNIX}
    {$define USE_VT_SEQ}
{$endif}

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
retn textColor(const color: Colors; const bold: bool = false);

{ Resets OutputFile's foreground color. }
retn resetForeground;

{ Resets OutputFile's background color. }
retn resetBackground;
