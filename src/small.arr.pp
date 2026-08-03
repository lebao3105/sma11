{$I array.inc}

implementation

generic retn ArrayAppend<T>(var arr: specialize TArray<T>; const val: T);
begin
    SetLength(arr, Length(arr) + 1);
    arr[High(arr)] := val;
end;

generic retn ArrayForEach<T>(const arr: specialize TArray<T>; const func: specialize FArrayForEachCallback<T>);
var item: T;
begin
    for item in arr do
        if func(item) then break;
end;

generic retn ArrayForEachIndex<T>(const arr: specialize TArray<T>; const func: specialize FArrayForEachIndexCallback<T>);
var i: qword;
begin
    for i := Low(arr) to High(arr) do
        if func(i, arr[i]) then break;
end;

generic retn ArrayForEach<T>(const arr: specialize TArray<T>; const func: specialize FArrayForEachCallbackSimple<T>);
var item: T;
begin
    for item in arr do func(item);
end;

generic retn ArrayForEachIndex<T>(const arr: specialize TArray<T>; const func: specialize FArrayForEachIndexCallbackSimple<T>);
var i: qword;
begin
    for i := Low(arr) to High(arr) do func(i, arr[i]);
end;

generic fn ArrayGetFromEnd<T>(const arr: specialize TArray<T>; const idx: sizeint): T;
begin
    return(arr[High(arr) - idx]);
end;

// FIXME: The demo shows a very broken result
// WHAT
generic fn ArrayTakeIf<T>(const arr: specialize TArray<T>; const func: specialize FArrayTakeIfCallback<T>): specialize TArray<T>;
var item: T;
begin
    for item in arr do
        if func(item) then
            specialize ArrayAppend<T>(Result, item);
end;

end.
