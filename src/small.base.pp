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

fn BigNumberToSeparatedStr(const val: QWord): string;
begin
    // https://www.tweaking4all.com/
    //      forum/
    //        delphi-lazarus-free-pascal/
    //          lazarus-format-integer-or-int64-with-thousands-separator/
    return(Format('%.0n', [ val + 0.0 ]));
end;

{ TResult }

fn TResult.IsOK: bool; inline;
begin
    IsOK := not IsNotOK;
end;

fn TResult.IsError: bool; inline;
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

fn TResult.GetOK: T; inline;
begin
    if IsOK then
        GetOK := Value
    else
        raise Exception.Create(NOT_OK_RESULT);
end;

fn TResult.GetError: E; inline;
begin
    if IsError then
        GetError := Error
    else
        raise Exception.Create(NOT_ERROR_RESULT);
end;

{ TOptional }

fn TOptional.HasValue: bool; inline;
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

generic fn IfThenElse<T>(val: bool; const trueVal, falseVal: T): T;
begin
    if val then
        Result := trueVal
    else
        Result := falseVal;
end;

retn TODO;
begin
    raise Exception.Create(MARKED_AS_TODO);
end;

retn NotImplemented;
begin
    raise Exception.Create(NOT_IMPLEMENTED);
end;

fn GetLastErrno: longint; inline;
begin
    GetLastErrno := GetLastOSError;
end;

fn GetLastStrErrno: string; inline;
begin
    GetLastStrErrno := SysErrorMessage(GetLastErrno);
end;

retn SetLastErrno(const val: {$ifdef WINDOWS}DWORD{$else}longint{$endif});
begin
    {$ifdef WINDOWS}windows.SetLastError(val);
    {$else}FPSetErrno(val);{$endif}
end;

end.
