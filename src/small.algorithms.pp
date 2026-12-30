unit small.algorithms;

interface

{$I algo.inc}

implementation

generic procedure ArrayBubbleSort<T>(arr: specialize TArray<T>);
var temp: T;
    i, j: sizeint;
begin
    for i := 0 to high(arr) do
        for j := 0 to high(arr) - 1 do
            if arr[j] > arr[j + 1] then
            begin
                temp := arr[j];
                arr[j] := arr[j + 1];
                arr[j + 1] := temp;
            end;
end;

generic procedure ArrayInsertSort<T>(arr: specialize TArray<T>);
var i, j: sizeint;
    temp: T;
begin
    for i := 1 to high(arr) do
    begin
        j := i - 1;
        temp := arr[i];
        while ((j >= 0) and (temp < arr[j])) do
        begin
            arr[j + 1] := arr[j];
            dec(j);
        end;
        arr[j + 1] := temp;
    end;
end;

generic procedure ArraySelectionSort<T>(arr: specialize TArray<T>);
var i, j, min_pos: sizeint;
    temp: T;
begin
    for i := 0 to high(arr) - 1 do begin
        min_pos := i;
        for j := i + 1 to high(arr) do
            if arr[j] < arr[min_pos] then
                min_pos := j;
        temp := arr[i];
        arr[i] := arr[min_pos];
        arr[min_pos] := temp;
    end;
end;

{$region TRange}
constructor TRange.Create(const start, finish: T; const step: T);
begin
    with enumer do begin
        Current := start;
        startPoint := start;
        finishPoint := finish;
        moveStep := step;
        firstTimeMoving := false;
    end;
end;

class operator TRange.in(const i: T; const r: specialize TRange<T>): bool;
begin
    return((i >= r.enumer.startPoint) and (i <= r.enumer.finishPoint) and
           ((i - r.enumer.startPoint) mod r.enumer.moveStep = 0));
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
    if _current = finishPoint then
        return(false)
    else if not firstTimeMoving then
        firstTimeMoving := true
    else
        inc(_current, moveStep);

    return(true);
end;

generic function range<T>(const start, finish: T; const step: T): specialize TRange<T>;
begin
    return(specialize TRange<T>.Create(start, finish, step));
end;

generic function rangeExclusive<T>(const start, finish: T; const step: T): specialize TRange<T>;
begin
    return(specialize TRange<T>.Create(start, finish - step, step));
end;
{$endregion}

end.
