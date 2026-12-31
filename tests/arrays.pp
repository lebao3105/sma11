unit arrays;

interface

uses TestClass, small.arr;

type TArraysTest = class(TCase)
private
    arr: specialize TArray<string>;
    str: string;

    procedure OnForEach(item: string);
    procedure OnForEachIdx(const index: sizeint; item: string);
    function OnTakeIf(const item: string): bool;
    function OnTakeIfIdx(const index: sizeint; const item: int): bool;

published
    procedure TestForEach;
    procedure TestTakeIf;
    procedure TestSorts;
    procedure TestRanges;
end;

implementation

uses sysutils, small.algorithms;

procedure TArraysTest.OnForEach(item: string);
begin
    // writeln(item);
end;

procedure TArraysTest.OnForEachIdx(const index: sizeint; item: string);
begin
    arr[index] := item.ToLower;
    if index < High(arr) then
        str += item + ' '
    else
        str += item;
end;

function TArraysTest.OnTakeIf(const item: string): bool;
begin
    return(item.Length = 1);
end;

function TArraysTest.OnTakeIfIdx(const index: sizeint; const item: int): bool;
begin
    return((index + item) mod 2 = 0);
end;

procedure TArraysTest.TestForEach;
begin
    str := '';
    arr := ['hELlo', 'woRlD', 'fRoM', 'PasCAL', '!'];

    specialize ArrayForEach<string>(arr, @OnForEach);
    specialize ArrayForEachIndex<string>(arr, @OnForEachIdx);
    CheckEquals(str, 'hELlo woRlD fRoM PasCAL !'); // FIXME: For real?
end;

procedure TArraysTest.TestTakeIf;
var iarr: specialize TArray<int>;
begin
    iarr := [2, 4, 6];
    CheckEquals((specialize ArrayTakeIf<string>(arr, @OnTakeIf))[0], '!');
    Check(specialize ArrayTakeIfIndex<int>([1, 2, 3, 4, 5, 6], @OnTakeIfIdx) = iarr);
end;

procedure TArraysTest.TestSorts;
var iarr, expected: specialize TArray<int>;
begin
    expected := [1, 2, 3, 4, 5, 6];

    iarr := [3, 5, 2, 6, 4, 1];
    specialize ArrayBubbleSort<int>(iarr);
    specialize CheckEquals<int>(iarr, expected, 'ArrayBubbleSort failed!');

    iarr := [3, 5, 2, 6, 4, 1];
    specialize ArrayInsertSort<int>(iarr);
    specialize CheckEquals<int>(iarr, expected, 'ArrayInsertSort failed!');
    
    iarr := [3, 5, 2, 6, 4, 1];
    specialize ArraySelectionSort<int>(iarr);
    specialize CheckEquals<int>(iarr, expected, 'ArraySelectionSort failed!');
end;

procedure TArraysTest.TestRanges;
var rg: specialize TRange<int>;
    i: int;
begin
    rg := specialize range<int>(0, 10, 2);
    
    Check(not (smallint(3) in rg), 'HALF-LIFE 3!???');
    for i in rg do begin
        Check((i >= 0) and (i <= 10), 'range failed: found a number outside the range');
        Check(i mod 2 = 0, Format('range failed: %d mod 2 must be 0', [i]));
    end;

    rg := specialize rangeExclusive<int>(0, 10, 2);
    Check(not (smallint(10) in rg), '10 must NOT in the range! (which is [0, 10-2=8])');
end;

end.
