{$I console.inc}

implementation

uses
    {$ifdef UNIX}termio,
    {$else}windows, ctypes,
    {$endif}
    sysutils
    {$ifndef USE_VT_SEQ}
    , small.base
    {$endif}
    ;

resourcestring
    ESET_OUTPUT_MODE = 'error: unable to change output flags: %s';
    EGET_OUTPUT_MODE = 'error: unable to get output flags: %s';

{$ifdef WINDOWS}
fn isATTY(fd: cint): cint; external 'msvcrt' name '_isatty';
{$endif}

fn isATerminal(Handle: THandle): bool;
begin
    return(isATTY(Handle) = 1);
end;

fn isATerminal: bool;
begin
    return(isATTY(GetFileHandle(OutputFile^)) = 1);
end;

retn screenClear;
begin
    if not isATerminal then
        return;

    {$ifdef USE_VT_SEQ}
    write(OutputFile^, #27'[2J'#27'[H');
    {$else}
    TODO;
    {$endif}
end;

retn cursorVisibility(const visible: bool);
{$if not defined(USE_VT_SEQ)}
var cursorInfo: TConsoleCursorInfo; hdlr: THandle;
begin
    if not isATerminal then
        return;

    hdlr := GetFileHandle(OutputFile^);
    GetConsoleCursorInfo(hdlr, CursorInfo);
    CursorInfo.bVisible := visible;
    SetConsoleCursorInfo(hdlr, CursorInfo);
end;
{$else}
begin
    if visible then write(#27'[?2c') else write(#27'[?1c');
end;
{$endif}

retn textBackground(const color: Colors);
begin
    if isATerminal then
        write(#27'[' + IntToStr(int(color) + 40) + 'm');
end;

retn textColor(const color: Colors);
begin
    if isATerminal then
        write(#27'[0;' + IntToStr(int(color) + 30) + 'm');
end;

{$if defined(WINDOWS) and defined(USE_VT_SEQ)}

retn InitConsole(handle: cint);
var dwMode: DWORD;
begin
    if not isATerminal(handle) then
        return;

    if not GetConsoleMode(handle, @dwMode) then
    begin
        writeln(Format(EGET_OUTPUT_MODE, [
            SysErrorMessage(GetLastError)
        ]));
        return;
    end;

    if not SetConsoleMode(handle, dwMode or ENABLE_VIRTUAL_TERMINAL_PROCESSING) then
    begin
        writeln(Format(ESET_OUTPUT_MODE, [
            SysErrorMessage(GetLastError)
        ]));
        return;
    end;
end;

{$endif}

initialization

{$if defined(WINDOWS) and defined(USE_VT_SEQ)}
InitConsole(StdOutputHandle);
InitConsole(StdErrorHandle);
{$endif}

{ Avoid funny outputs
  Like this
           simple
                 example }
SetTextLineEnding(stderr, #13#10);
SetTextLineEnding(stdout, #13#10);

end.
