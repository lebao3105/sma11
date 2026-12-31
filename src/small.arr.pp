unit small.arr;

interface

{$I array.inc}

resourcestring
    E_ZERO_STEP = 'Iteration step must be non-zero';

implementation

constructor TArrayEnumerator.Create(const arr: specialize TArray<T>; const st: int8 = 1);
begin
    content := arr;
    idx := Low(arr);
    assert(st <> 0, E_ZERO_STEP);
    step := st;
end;

constructor TArrayEnumerator.Create(const arr: specialize TArray<T>; const reverse: bool);
begin
    if reverse then
        Create(arr, -1)
    else
        Create(arr, 1);
end;

function TArrayEnumerator.GetCurrent: T;
begin
    Result := content[idx];
end;

function TArrayEnumerator.GetCurrentIndex: sizeint;
begin
    Result := idx;
end;

function TArrayEnumerator.MoveNext: bool;
begin
    inc(idx, step);
    Result := (idx <= High(content)) and (idx >= Low(content));
end;

procedure TArrayEnumerator.Reset;
begin
    idx := Low(content);
end;

generic procedure ArrayAppend<T>(var arr: specialize TArray<T>; const val: T);
begin
    SetLength(arr, Length(arr) + 1);
    arr[High(arr)] := val;
end;

generic procedure ArrayForEach<T>(const arr: specialize TArray<T>; const func: specialize FArrayForEachCallback<T>);
var item: T;
begin
    for item in arr do
        if func(item) then break;
end;

generic procedure ArrayForEachIndex<T>(const arr: specialize TArray<T>; const func: specialize FArrayForEachIndexCallback<T>);
var i: qword;
begin
    for i := Low(arr) to High(arr) do
        if func(i, arr[i]) then break;
end;

generic procedure ArrayForEach<T>(const arr: specialize TArray<T>; const func: specialize FArrayForEachCallbackSimple<T>);
var item: T;
begin
    for item in arr do func(item);
end;

generic procedure ArrayForEachIndex<T>(const arr: specialize TArray<T>; const func: specialize FArrayForEachIndexCallbackSimple<T>);
var i: qword;
begin
    for i := Low(arr) to High(arr) do func(i, arr[i]);
end;

generic function ArrayGetFromEnd<T>(const arr: specialize TArray<T>; const idx: sizeint): T;
begin
    return(arr[High(arr) - idx]);
end;

generic function ArrayTakeIf<T>(const arr: specialize TArray<T>; const func: specialize FArrayTakeIfCallback<T>): specialize TArray<T>;
var item: T;
begin
    SetLength(Result, 0);
    for item in arr do
        if func(item) then
            specialize ArrayAppend<T>(Result, item);
end;

generic function ArrayTakeIfIndex<T>(const arr: specialize TArray<T>; const func: specialize FArrayTakeIfIndexCallback<T>): specialize TArray<T>;
var i: sizeint;
begin
    for i := Low(arr) to High(arr) do
        if func(i, arr[i]) then
            specialize ArrayAppend<T>(Result, arr[i]);
end;

end.
