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

end.