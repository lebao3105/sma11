unit small.algorithms;
{< Sort, search etc algorithms. To compare array items,
   comparison operators must be implemented. }
{$modeswitch result}

interface

{$region Sort}

{ Self-explanatory. Complexity: O(n^2) }
generic procedure ArrayBubbleSort<T>(arr: specialize TArray<T>);

{ Self-explanatory. Complexity: O(n^2) }
generic procedure ArrayInsertSort<T>(arr: specialize TArray<T>);

{ Self-explanatory. Complexity: O(n^2) }
generic procedure ArraySelectionSort<T>(arr: specialize TArray<T>);

{$endregion}