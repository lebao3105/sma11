unit testclass;

interface

uses
    {$ifdef FPCTEST}fpcunit
    {$else}TestFramework
    {$endif}
    ;

type
    TCase = class(TTestCase)
    protected
        // Will add more when needed
        function StringizeArray(const arr: array of int): string; overload;
        function StringizeArray(const arr: array of string): string; overload;
    public
        generic procedure CheckEquals<T>(const l, r: T; message: string); overload;
        generic procedure CheckEquals<T>(const l, r: array of T; message: string); overload;
    end;

implementation

uses sysutils;

function TCase.StringizeArray(const arr: array of int): string;
var i: int;
begin
    Result := '[ ';
    for i in arr do begin
        Result += IntToStr(i) + ' ';
    end;
    Result += ']';
end;

function TCase.StringizeArray(const arr: array of string): string;
var i: string;
begin
    Result := '[ ';
    for i in arr do begin
        Result += i + ' ';
    end;
    Result += ']';
end;

generic procedure TCase.CheckEquals<T>(const l, r: T; message: string);
begin
    {$ifdef FPCTEST}
    AssertEquals(message, r, l);
    {$else}
    inherited CheckEquals(message, l, r);
    {$endif}
end;

generic procedure TCase.CheckEquals<T>(const l, r: array of T; message: string);
begin
    CheckEquals(StringizeArray(l), StringizeArray(r), message);
end;

end.
