{< Helper functions for arrays.}
{$if FPC_FULLVERSION >= 30301}
    {$modeswitch functionreferences}
    {$define HAS_FN_REFERENCES}
{$endif}
{$modeswitch result}
{$modeswitch advancedRecords}
{$modeswitch defaultparameters}

type
    generic TArray<T> = array of T;

    generic FArrayForEachCallback<T> = {$ifdef HAS_FN_REFERENCES}reference to{$endif} function(item: T): bool;
    generic FArrayForEachIndexCallback<T> = {$ifdef HAS_FN_REFERENCES}reference to{$endif} function(const index: sizeint; item: T): bool;
    generic FArrayForEachCallbackSimple<T> = {$ifdef HAS_FN_REFERENCES}reference to{$endif} procedure(item: T);
    generic FArrayForEachIndexCallbackSimple<T> = {$ifdef HAS_FN_REFERENCES}reference to{$endif} procedure(const index: sizeint; item: T);

    generic FArrayTakeIfCallback<T> = {$ifdef HAS_FN_REFERENCES}reference to{$endif} function(const item: T): bool;
    generic FArrayTakeIfIndexCallback<T> = {$ifdef HAS_FN_REFERENCES}reference to{$endif} function(const index: sizeint; const item: T): bool;

    {
        IEnumerator implementation for raw arrays, used in structures.
        Example:
        ```pascal
        record
        private
            items: array of string;
        public
            function GetEnumerator: specialize TArrayEnumerator<string>;
            begin
                Result := specialize TArrayEnumerator<string>.Create(items);
            end;
        end;

        ...
        for item in myRecord do
            writeln(item);
        ```

        It is also able to iterate using a custom step.
    }
    generic TArrayEnumerator<T> = record
    private
        content: array of T;
        idx: sizeint;
        step: uint8;
        function GetCurrent: T;

    public
        constructor Create(const arr: specialize TArray<T>; const st: int8 = 1);
        constructor Create(const arr: specialize TArray<T>; const reverse: bool);
        function GetCurrentIndex: sizeint;
        function MoveNext: bool;
        procedure Reset;

        property Current: T read GetCurrent;
    end;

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
generic function ArrayTakeIf<T>(
    const arr: specialize TArray<T>;
    const func: specialize FArrayTakeIfCallback<T>
): specialize TArray<T>;

generic function ArrayTakeIfIndex<T>(
    const arr: specialize TArray<T>;
    const func: specialize FArrayTakeIfIndexCallback<T>
): specialize TArray<T>;
