{$ifdef USE_VT_SEQ}

procedure InitConsole(handle: cint);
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

procedure InitDefaultColors;
const
    predefinedHKEYs: array [0..1] of HKEY = (
        HKEY_LOCAL_MACHINE, HKEY_CURRENT_USER
    );
var
    rkey: HKEY; k: int;
begin
    for k := 0 to high(predefinedHKEYs) do
        if RegOpenKey(predefinedHKEYs[k], 'Software\Microsoft\Command Processor', @rkey) = 0 then
        begin
            { unused return value } RegGetDWORD(rkey, 'DefaultColor', wDefaultColor);
            RegCloseKey(rkey);
        end;
end;

function ForeColorCraft(const color: Colors; const bold: bool): int;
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

function BackColorCraft(const color: Colors{; const bold: bool}): int;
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

{$push}{$warn 5057 off} // "un"initialized variables

procedure setBckInternal(bit: int);
var hdlr: THandle;
    info: TConsoleScreenBufferInfo;
begin
    if not isATerminal then return;

    hdlr := GetStdHandle(hOutput);
    GetConsoleScreenBufferInfo(hdlr, info);
    SetConsoleTextAttribute(hdlr, (info.wAttributes and $000F) or bit);
end;

procedure setFrgInternal(bit: int);
var hdlr: THandle;
    info: TConsoleScreenBufferInfo;
begin
    if not isATerminal then return;

    hdlr := GetStdHandle(hOutput);
    GetConsoleScreenBufferInfo(hdlr, info);
    SetConsoleTextAttribute(hdlr, (info.wAttributes and $00F0) or bit);
end;

procedure textBackground(const color: Colors);
begin
    setBckInternal(BackColorCraft(color));
end;

procedure textColor(const color: Colors; const bold: bool);
begin
    setFrgInternal(ForeColorCraft(color, bold));
end;

procedure screenClear;
begin
    if not isATerminal then
        return;
    TODO;
end;

procedure resetForeground;
begin
    setFrgInternal((wDefaultColor shr 4) and $f);
end;

procedure resetBackground;
begin
    setBckInternal(wDefaultColor and $f);
end;

procedure cursorVisibility(const visible: bool);
var cursorInfo: TConsoleCursorInfo; hdlr: THandle;
begin
    if not isATerminal then return;

    hdlr := GetStdHandle(hOutput);
    GetConsoleCursorInfo(hdlr, CursorInfo);
    CursorInfo.bVisible := visible;
    SetConsoleCursorInfo(hdlr, CursorInfo);
end;

procedure cursorBlinking(const enable: bool);
begin
    TODO;
end;

procedure cursorMove(const op: CursorMoveOperation; const number: sizeint);
var bufferInfo: TConsoleScreenBufferInfo; hdlr: THandle;
begin
    hdlr := GetStdHandle(hOutput);
    GetConsoleScreenBufferInfo(hdlr, bufferInfo);
    case op of
        CursorMoveOperation.UP: bufferInfo.dwCursorPosition.y -= number;
        CursorMoveOperation.DOWN: bufferInfo.dwCursorPosition.y += number;
        CursorMoveOperation.LEFT: bufferInfo.dwCursorPosition.x -= number;
        CursorMoveOperation.RIGHT: bufferInfo.dwCursorPosition.x += number;
        // TODO: Need a demo
        // CursorMoveOperation.NEXT_LINE: inc(bufferInfo.dwCursorPosition.y);
        // CursorMoveOperation.PREV_LINE: dec(bufferInfo.dwCursorPosition.x);
        // CursorMoveOperation.HORIZONTAL_ABS: bufferInfo.dwCursorPosition.x -= number;
        // CursorMoveOperation.LEFT: bufferInfo.dwCursorPosition.x -= number;
        otherwise TODO;
    end;
    SetConsoleCursorPosition(hdlr, bufferInfo.dwCursorPosition);
end;

procedure cursorMove(const x, y: sizeint);
var hdlr: THandle; coordinate: COORD;
begin
    hdlr := GetStdHandle(hOutput);
    coordinate.x := x; coordinate.y := y;
    SetConsoleCursorPosition(hdlr, coordinate);
end;
{$endif}
