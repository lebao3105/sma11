{$I base.inc}

resourcestring
	NOT_OK_RESULT    = 'Result is NOT OK!';
	NOT_ERROR_RESULT = 'Result IS fine!';
    NOT_IMPLEMENTED  = 'This feature is not implemented and may not be.';
    MARKED_AS_TODO   = 'This feature may be implememted in the future. Please wait and/or check for new updates.';

implementation

uses
    {$ifdef UNIX}baseunix,{$endif} // fpseterrno
    sysutils // Format, GetLastOSError, SysErrorMessage
    ;

function BigNumberToSeparatedStr(const val: QWord): string;
begin
    // https://www.tweaking4all.com/
    //      forum/
    //        delphi-lazarus-free-pascal/
    //          lazarus-format-integer-or-int64-with-thousands-separator/
    return(Format('%.0n', [ val + 0.0 ]));
end;

{ TResult }

function TResult.IsOK: bool; inline;
begin
    IsOK := not IsNotOK;
end;

function TResult.IsError: bool; inline;
begin
    IsError := IsNotOK;
end;

constructor TResult.Ok(const val: T);
begin
	Value := val;
	IsNotOK := false;
end;

constructor TResult.Err(const val: E);
begin
	Error := val;
	IsNotOK := true;
end;

class operator TResult.:=(val: T): specialize TResult<T, E>;
begin
    Result := Ok(val);
end;

class operator TResult.Explicit(val: T): specialize TResult<T, E>;
begin
    Result := val;
end;

class operator TResult.:=(val: E): specialize TResult<T, E>;
begin
    Result := Ok(val);
end;

class operator TResult.Explicit(val: E): specialize TResult<T, E>;
begin
    Result := val;
end;

function TResult.GetOK: T; inline;
begin
    if IsOK then
        GetOK := Value
    else
        raise Exception.Create(NOT_OK_RESULT);
end;

function TResult.GetError: E; inline;
begin
    if IsError then
        GetError := Error
    else
        raise Exception.Create(NOT_ERROR_RESULT);
end;

{ TOptional }

function TOptional.HasValue: bool; inline;
begin
    HasValue := IsValueSet;
end;

class operator TOptional.:=(right: specialize TOptional<T>) Res: T;
begin
    Res := right.Value;
end;

class operator TOptional.Explicit(right: specialize TOptional<T>) Res: T;
begin
    Res := right;
end;

class operator TOptional.:=(val: T): specialize TOptional<T>;
begin
    Result.Value := val;
    Result.IsValueSet := true;
end;

class operator TOptional.Explicit(val: T): specialize TOptional<T>;
begin
    Result := val;
end;

{ ... }

generic function IfThenElse<T>(val: bool; const trueVal, falseVal: T): T;
begin
    if val then
        Result := trueVal
    else
        Result := falseVal;
end;

procedure TODO;
begin
    raise Exception.Create(MARKED_AS_TODO);
end;

procedure NotImplemented;
begin
    raise Exception.Create(NOT_IMPLEMENTED);
end;

function GetLastErrno: longint; inline;
begin
    GetLastErrno := GetLastOSError;
end;

function GetLastStrErrno: string; inline;
begin
    GetLastStrErrno := SysErrorMessage(GetLastErrno);
end;

procedure SetLastErrno(const val: {$ifdef WINDOWS}DWORD{$else}longint{$endif});
begin
    {$ifdef WINDOWS}windows.SetLastError(val);
    {$else}FPSetErrno(val);{$endif}
end;

function IsTextFileModeMatches(var f: TextFile; const m: longint): bool;
begin
    return(TTextRec(Output).Mode = m);
end;

function IsTextFileOpen(var f: TextFile): bool;
begin
    return(not IsTextFileModeMatches(f, fmClosed));
end;

end.
