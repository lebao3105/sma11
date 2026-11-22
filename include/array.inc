unit small.arr;
{< Helper functions for arrays.}
{$if FPC_FULLVERSION >= 30301}
    {$modeswitch functionreferences}
    {$define HAS_FN_REFERENCES}
{$endif}
{$modeswitch result}
{$modeswitch advancedrecords}
{$modeswitch defaultparameters}
{$modeswitch class}

interface

type
    generic TArray<T> = array of T;
    generic FArrayForEachCallback<T> = {$ifdef HAS_FN_REFERENCES}reference to{$endif} function(item: T): bool;
    generic FArrayForEachIndexCallback<T> = {$ifdef HAS_FN_REFERENCES}reference to{$endif} function(const index: sizeint; item: T): bool;
    generic FArrayForEachCallbackSimple<T> = {$ifdef HAS_FN_REFERENCES}reference to{$endif} procedure(item: T);
    generic FArrayForEachIndexCallbackSimple<T> = {$ifdef HAS_FN_REFERENCES}reference to{$endif} procedure(const index: sizeint; item: T);
    generic FArrayTakeIfCallback<T> = {$ifdef HAS_FN_REFERENCES}reference to{$endif} function(const item: T): bool;

{ Append val into arr. }
generic procedure ArrayAppend<T>(var arr: specialize TArray<T>; const val: T);

{ For each element in arr, run func. If func returns true then quit iterating arr. }
generic procedure ArrayForEach<T>(
    const arr: specialize TArray<T>;
    const func: specialize FArrayForEachCallback<T>);

{ Same as ArrayForEach, but with the current item index being passed into func.
  If func returns true then quit iterating arr. }
generic procedure ArrayForEachIndex<T>(
    const arr: specialize TArray<T>;
    const func: specialize FArrayForEachIndexCallback<T>);

{ For each element in arr, run func. Since func is a procedure, you CAN'T quit iterating
  at all, unless you use something like exceptions, halt() or exit().
  There is another overload that allows you to conditionally halt the iteration. }
generic procedure ArrayForEach<T>(
    const arr: specialize TArray<T>;
    const func: specialize FArrayForEachCallbackSimple<T>);

{ Same as ArrayForEach, but with the current item index being passed into func. }
generic procedure ArrayForEachIndex<T>(
    const arr: specialize TArray<T>;
    const func: specialize FArrayForEachIndexCallbackSimple<T>);

{ Same as arr[idx], but from the end of the array. }
generic function ArrayGetFromEnd<T>(const arr: specialize TArray<T>; const idx: sizeint): T;

{ Creates an array of T with items from arr that satisfies func. }
generic function ArrayTakeIf<T>(const arr: specialize TArray<T>; const func: specialize FArrayTakeIfCallback<T>): specialize TArray<T>;

type
    generic TRange<T> = record
    private
        type
            EnumeratorImpl = record
            private
                _current: T;
                firstTimeMoving: bool;
            
            public
                startPoint, finishPoint: T;
                moveStep: int64;

                function GetCurrent: T;
                procedure SetCurrent(newcur: T);
                function MoveNext: bool;

                property Current: T read GetCurrent write SetCurrent;
            end;

    private
        enumer: EnumeratorImpl;

    public
        constructor Create(const start, finish: T; const step: int64 = 1);
        class operator in(const r: specialize TRange<T>; const i: T): bool;
        function GetEnumerator: EnumeratorImpl;
    end;

// Normally constructs TRange<T>.
generic function range<T>(const start, finish: T; const step: int64 = 1): specialize TRange<T>;

// Constructs TRange<T> that goes from start to finish - step.
generic function rangeExclusive<T>(const start, finish: T; const step: int64 = 1): specialize TRange<T>;
