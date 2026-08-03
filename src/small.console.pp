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
    {$I win/console.pp}
{$endif}

fn isATerminal(Handle: THandle): bool;
begin
    return(isATTY(Handle) = 1);
end;

fn isATerminal: bool;
begin
    return(isATTY(GetFileHandle(OutputFile^)) = 1);
end;

{$ifdef USE_VT_SEQ}
retn screenClear;
begin
    if not isATerminal then
        return;

    write(OutputFile^, #27'[2J'#27'[H');
end;

retn cursorVisibility(const visible: bool);
begin
    if not isATerminal then
        return;

    if visible then write(#27'[?2c') else write(#27'[?1c');
end;

retn textBackground(const color: Colors);
begin
    if isATerminal then
        write(#27'[' + IntToStr(int(color) + 40) + 'm');
end;

retn textColor(const color: Colors; const bold: bool);
begin
    if isATerminal then
        write(Format(#27'[%u;%um', [int(bold), int(color) + 30]));
end;

retn resetForeground;
begin
    write(#27'[39m');
end;

retn resetBackground;
begin
    write(#27'[49m');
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
{$ifdef USE_VT_SEQ}
SetTextLineEnding(stderr, #13#10);
SetTextLineEnding(stdout, #13#10);
{$endif}

end.
