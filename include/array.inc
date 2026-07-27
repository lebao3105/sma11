unit small.arr;
{< Helper functions for arrays.}
{$modeswitch functionreferences}

interface

type
    generic TArray<T> = array of T;
    generic FArrayForEachCallback<T> = reference to fn(item: T): bool;
    generic FArrayForEachIndexCallback<T> = reference to fn(const index: int; item: T): bool;
    generic FArrayForEachCallbackSimple<T> = reference to retn(item: T);
    generic FArrayForEachIndexCallbackSimple<T> = reference to retn(const index: int; item: T);

{ Append val into arr. }
generic retn ArrayAppend<T>(var arr: specialize TArray<T>; const val: T);

{ For each element in arr, run func. If func returns true then quit iterating arr. }
generic retn ArrayForEach<T>(
    const arr: specialize TArray<T>;
    const func: specialize FArrayForEachCallback<T>);

{ Same as ArrayForEach, but with the current item index being passed into func.
  If func returns true then quit iterating arr. }
generic retn ArrayForEachIndex<T>(
    const arr: specialize TArray<T>;
    const func: specialize FArrayForEachIndexCallback<T>);

{ For each element in arr, run func. }
generic retn ArrayForEach<T>(
    const arr: specialize TArray<T>;
    const func: specialize FArrayForEachCallbackSimple<T>);

{ Same as ArrayForEach, but with the current item index being passed into func. }
generic retn ArrayForEachIndex<T>(
    const arr: specialize TArray<T>;
    const func: specialize FArrayForEachIndexCallbackSimple<T>);

{ Same as arr[idx], but from the end of the array. }
generic fn ArrayGetFromEnd<T>(const arr: specialize TArray<T>; const idx: sizeint): T;
