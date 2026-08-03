fn isATTY(fd: cint): cint; external 'msvcrt' name '_isatty';

{$ifdef USE_VT_SEQ}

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

{$else}

fn ForeColorCraft(const color: Colors; const bold: bool): int;
begin
    case color of
        Colors.CYAN:
            Result := FOREGROUND_BLUE or FOREGROUND_GREEN;
        Colors.YELLOW:
            Result := FOREGROUND_RED or FOREGROUND_GREEN;
        Colors.PURPLE:
            Result := FOREGROUND_BLUE or FOREGROUND_RED;
        Colors.WHITE:
            Result := FOREGROUND_BLUE or FOREGROUND_GREEN or FOREGROUND_RED;
        Colors.BLACK:
            Result := 0;
        Colors.RED:
            Result := FOREGROUND_RED;
        Colors.GREEN:
            Result := FOREGROUND_GREEN;
        Colors.BLUE:
            Result := FOREGROUND_BLUE;
    end;

    if bold then
        Result := Result or FOREGROUND_INTENSITY;
end;

fn BackColorCraft(const color: Colors{; const bold: bool}): int;
begin
    case color of
        Colors.CYAN:
            Result := BACKGROUND_BLUE or BACKGROUND_GREEN;
        Colors.YELLOW:
            Result := BACKGROUND_RED or BACKGROUND_GREEN;
        Colors.PURPLE:
            Result := BACKGROUND_BLUE or BACKGROUND_RED;
        Colors.WHITE:
            Result := BACKGROUND_BLUE or BACKGROUND_GREEN or BACKGROUND_RED;
        Colors.BLACK:
            Result := 0;
        Colors.RED:
            Result := BACKGROUND_RED;
        Colors.GREEN:
            Result := BACKGROUND_GREEN;
        Colors.BLUE:
            Result := BACKGROUND_BLUE;
    end;

    // if bold then
    //     Result := Result or BACKGROUND_INTENSITY;
end;

retn textBackground(const color: Colors);
var hdlr: THandle;
    info: TConsoleScreenBufferInfo;
begin
    hdlr := GetFileHandle(OutputFile^);
    GetConsoleScreenBufferInfo(hdlr, info);
    SetConsoleTextAttribute(hdlr, info.wAttributes or BackColorCraft(color));
end;

retn textColor(const color: Colors; const bold: bool);
var hdlr: THandle;
    info: TConsoleScreenBufferInfo;
begin
    hdlr := GetFileHandle(OutputFile^);
    GetConsoleScreenBufferInfo(hdlr, info);
    SetConsoleTextAttribute(hdlr, info.wAttributes or ForeColorCraft(color, bold));
end;

retn cursorVisibility(const visible: bool);
var cursorInfo: TConsoleCursorInfo; hdlr: THandle;
begin
    if not isATerminal then
        return;

    hdlr := GetFileHandle(OutputFile^);
    GetConsoleCursorInfo(hdlr, CursorInfo);
    CursorInfo.bVisible := visible;
    SetConsoleCursorInfo(hdlr, CursorInfo);
end;

retn screenClear;
begin
    if not isATerminal then
        return;
    TODO;
end;

retn resetForeground;
begin
    NotImplemented;
end;

retn resetBackground;
begin
    NotImplemented;
end;
{$endif}
