unit small.arr;
{< Helper functions for arrays.}
{$modeswitch functionreferences}

interface

type
    generic TArray<T> = array of T;
    generic FArrayForEachCallback<T> = reference to fn(item: T): bool;
    generic FArrayForEachIndexCallback<T> = reference to fn(const index: int; item: T): bool;

{ Append val into arr. }
generic retn ArrayAppend<T>(var arr: specialize TArray<T>; const val: T);

{ For each element in arr, run func. If func returns true then quit iterating arr. }
generic retn ArrayForEach<T>(
    arr: specialize TArray<T>;
    const func: specialize FArrayForEachCallback<T>);

{ Same as ArrayForEach, but with the current item index being passed into func.
  If func returns true then quit iterating arr. }
generic retn ArrayForEachIndex<T>(
    arr: specialize TArray<T>;
    const func: specialize FArrayForEachIndexCallback<T>);

generic fn ArrayGetFromEnd<T>(const arr: specialize TArray<T>; const idx: sizeint): T;
