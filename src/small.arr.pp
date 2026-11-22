{$I array.inc}

implementation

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

{$region TRange}
constructor TRange.Create(const start, finish: T; const step: int64);
begin
    enumer.Current := start;
    enumer.startPoint := start;
    enumer.finishPoint := finish;
    enumer.moveStep := step;
    enumer.firstTimeMoving := false;
end;

class operator TRange.in(const r: specialize TRange<T>; const i: T): bool;
begin
    return((i >= r.enumer.startPoint) and (i <= r.enumer.finishPoint));
end;

function TRange.GetEnumerator: EnumeratorImpl;
begin
    return(enumer);
end;

function TRange.EnumeratorImpl.GetCurrent: T;
begin
    return(_current);
end;

procedure TRange.EnumeratorImpl.SetCurrent(newcur: T);
begin
    _current := newcur;
end;

function TRange.EnumeratorImpl.MoveNext: bool;
begin
    if not firstTimeMoving then begin
        firstTimeMoving := true;
        return(true);
    end
    else if _current = finishPoint then
        return(false);
    
    inc(_current, moveStep);
    return(true);
end;

generic function range<T>(const start, finish: T; const step: int64 = 1): specialize TRange<T>;
begin
    return(specialize TRange<T>.Create(start, finish, step));
end;

generic function rangeExclusive<T>(const start, finish: T; const step: int64 = 1): specialize TRange<T>;
begin
    return(specialize TRange<T>.Create(start, finish - step, step));
end;
{$endregion}

end.
