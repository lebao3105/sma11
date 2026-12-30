{< Sort, search etc algorithms. To compare array items,
   comparison operators must be implemented. }
{$modeswitch result}
{$modeswitch advancedrecords}
{$modeswitch class}

uses small.arr;

{$region Sort}

{ Self-explanatory. Complexity: O(n^2).
  Items are put in ascending order. }
generic procedure ArrayBubbleSort<T>(arr: specialize TArray<T>);

{ Self-explanatory. Complexity: O(n^2).
  Items are put in ascending order. }
generic procedure ArrayInsertSort<T>(arr: specialize TArray<T>);

{ Self-explanatory. Complexity: O(n^2).
  Items are put in ascending order. }
generic procedure ArraySelectionSort<T>(arr: specialize TArray<T>);

{$endregion}

{$region Ranges}
type
    { Python-like range object.
      For easy usage, check range() and rangeExclusive(). }
    generic TRange<T> = record
    private type
        EnumeratorImpl = record
        private
            _current: T;
            firstTimeMoving: bool;

        public
            startPoint, finishPoint, moveStep: T;

            function GetCurrent: T;
            procedure SetCurrent(newcur: T);
            function MoveNext: bool;

            property Current: T read GetCurrent write SetCurrent;
        end;

    private
        enumer: EnumeratorImpl;

    public
        { Constructor. }
        constructor Create(const start, finish: T; const step: T);

        { Checks if i is in the range, step-aware. }
        class operator in(const i: T; const r: specialize TRange<T>): bool;
        function GetEnumerator: EnumeratorImpl;
    end;

// Normally constructs TRange<T>.
generic function range<T>(const start, finish: T; const step: T): specialize TRange<T>;

// Constructs TRange<T> that goes from start to finish - step.
generic function rangeExclusive<T>(const start, finish: T; const step: T): specialize TRange<T>;
{$endregion}
