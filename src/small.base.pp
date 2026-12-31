unit small.base;
interface

{$I base.inc}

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
    Result := Err(val);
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

constructor TOptional.Create(const v: T);
begin
    IsValueSet := true;
    Value := v;
end;

procedure TOptional.Clear;
begin
    IsValueSet := false;
    Value := Default(T);
end;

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
    {$if FPC_FULLVERSION >= 30301}
        {$hint There is ternary operator available.
               Unless you want to maintain FPC compatibility, use that.}
    {$endif}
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
    return(TTextRec(f).Mode = m);
end;

function IsTextFileOpen(var f: TextFile): bool;
begin
    return(not IsTextFileModeMatches(f, fmClosed));
end;

end.
