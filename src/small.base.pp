{$I base.inc}

resourcestring
	NOT_OK_RESULT    = 'Result is NOT OK!';
	NOT_ERROR_RESULT = 'Result IS fine!';
    NOT_IMPLEMENTED  = 'This feature is not implemented. Contact the developer.';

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
    IsOK := Kind = EResultKind.OK;
end;

fn TResult.IsError: bool; inline;
begin
    IsError := Kind = EResultKind.ERROR;
end;

constructor TResult.Ok(const val: T);
begin
	Value := val;
	Kind := EResultKind.OK;
end;

constructor TResult.Err(const val: E);
begin
	Error := val;
	Kind := EResultKind.ERROR;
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

generic retn ArrayAppend<T>(var arr: specialize TArray<T>; const val: T);
begin
	SetLength(arr, Length(arr) + 1);
	arr[High(arr)] := val;
end;

generic retn ArrayForEach<T>(arr: specialize TArray<T>; const func: specialize FArrayForEachCallback<T>);
var item: T;
begin
    for item in arr do
        if func(item) then break;
end;

generic retn ArrayForEachIndex<T>(arr: specialize TArray<T>; const func: specialize FArrayForEachIndexCallback<T>);
var i: qword;
begin
    for i := Low(arr) to High(arr) do
        if func(i, arr[i]) then break;
end;

retn TODO;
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
