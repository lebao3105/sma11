{$I console.inc}

implementation

uses
    {$ifdef UNIX}termio,
    {$else}
    small.arr, small.registry,
    windows, ctypes,
    {$endif}
    sysutils,
    small.base
    ;

{$ifndef USE_VT_SEQ}
    {$warn 5028 off} // unused resourcestring
{$endif}
resourcestring
    ESET_OUTPUT_MODE = 'error: unable to change output flags: %s';
    EGET_OUTPUT_MODE = 'error: unable to get output flags: %s';

{$ifdef WINDOWS}

var
    wDefaultColor: longWORD; // BOTH foreground and background!
    hOutput: THandle = STD_OUTPUT_HANDLE;

{$I win/console.pp}

var
    OutputFile: ^Text = @stdout;

procedure setUseStdErr(const v: bool);
begin
    if v then begin
        OutputFile := @stderr;
        {$ifdef WINDOWS}
        hOutput := STD_OUTPUT_HANDLE;
        {$endif}
        return;
    end;

    OutputFile := @stdout;
    {$ifdef WINDOWS}
    hOutput := STD_ERROR_HANDLE;
    {$endif}
end;

function isATerminal(Handle: THandle): bool;
var mode: DWORD;
begin
    return((GetFileType(handle) = FILE_TYPE_CHAR) and GetConsoleMode(handle, @mode));
end;

function isATerminal: bool;
begin
    return(isATerminal(GetStdHandle(hOutput)));
end;

{$else}

function isATerminal(Handle: THandle): bool;
begin
    return(isATTY(Handle) = 1);
end;

function isATerminal: bool;
begin
    return(isATTY(GetFileHandle(OutputFile^)) = 1);
end;

{$endif}

{$ifdef USE_VT_SEQ}
procedure screenClear;
begin
    if isATerminal then
        write(OutputFile^, #27'[2J'#27'[H');
end;

procedure textBackground(const color: Colors);
begin
    if isATerminal then
        write(OutputFile^, #27'[' + IntToStr(int(color) + 40) + 'm');
end;

procedure textColor(const color: Colors; const bold: bool);
begin
    if isATerminal then
        write(OutputFile^, Format(#27'[%u;%um', [int(bold), int(color) + 30]));
end;

procedure resetForeground;
begin
    write(OutputFile^, #27'[39m');
end;

procedure resetBackground;
begin
    write(OutputFile^, #27'[49m');
end;

procedure cursorVisibility(const visible: bool);
begin
    if isATerminal then
        write(OutputFile^, specialize IfThenElse<string>(visible, #27'[?2c', #27'[?1c'));
end;

procedure cursorBlinking(const enable: bool);
begin
    if isATerminal then
        write(OutputFile^, specialize IfThenElse<string>(enable, #27'[?12h', #27'[?12l'));
end;

procedure cursorMove(const op: CursorMoveOperation; const number: sizeint);
var str: string;
begin
    if not isATerminal then return;
    str := #27'[' + IntToStr(number);
    case op of
        CursorMoveOperation.UP: write(OutputFile^, str + 'A');
        CursorMoveOperation.DOWN: write(OutputFile^, str + 'B');
        CursorMoveOperation.RIGHT: write(OutputFile^, str + 'C');
        CursorMoveOperation.LEFT: write(OutputFile^, str + 'D');
        CursorMoveOperation.NEXT_LINE: write(OutputFile^, str + 'E');
        CursorMoveOperation.PREV_LINE: write(OutputFile^, str + 'F');
        CursorMoveOperation.HORIZONTAL_ABS: write(OutputFile^, str + 'G');
        CursorMoveOperation.VERTICAL_ABS: write(OutputFile^, str + 'd');
    end;
end;

procedure cursorMove(const x, y: sizeint);
begin
    if not isATerminal then return;
    write(OutputFile^, Format(#27'[%d;%dH', y, x));
end;

{$endif}

initialization

{$ifdef WINDOWS}

{$ifdef USE_VT_SEQ}
InitConsole(StdOutputHandle);
InitConsole(StdErrorHandle);
{$else}
InitDefaultColors;
{$endif}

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
