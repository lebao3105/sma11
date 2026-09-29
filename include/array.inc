unit small.arr;
{< Helper functions for arrays.}
{$if FPC_FULLVERSION >= 30301}
    {$modeswitch functionreferences}
    {$define HAS_FN_REFERENCES}
{$endif}
{$modeswitch result}

interface

type
    generic TArray<T> = array of T;
    generic FArrayForEachCallback<T> = {$ifdef HAS_FN_REFERENCES}reference to{$endif} fn(item: T): bool;
    generic FArrayForEachIndexCallback<T> = {$ifdef HAS_FN_REFERENCES}reference to{$endif} fn(const index: sizeint; item: T): bool;
    generic FArrayForEachCallbackSimple<T> = {$ifdef HAS_FN_REFERENCES}reference to{$endif} retn(item: T);
    generic FArrayForEachIndexCallbackSimple<T> = {$ifdef HAS_FN_REFERENCES}reference to{$endif} retn(const index: sizeint; item: T);
    generic FArrayTakeIfCallback<T> = {$ifdef HAS_FN_REFERENCES}reference to{$endif} fn(const item: T): bool;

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

{ Creates an array of T with items from arr that satisfies func. }
generic fn ArrayTakeIf<T>(const arr: specialize TArray<T>; const func: specialize FArrayTakeIfCallback<T>): specialize TArray<T>;

{ Self-explanatory. Comparison operators must be implemented for instances of T. }
generic retn ArrayBubbleSort<T>(arr: specialize TArray<T>);

{ Self-explanatory. Comparison operators must be implemented for instances of T. }
generic retn ArrayInsertSort<T>(arr: specialize TArray<T>);
