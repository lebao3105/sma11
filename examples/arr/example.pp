program example;

uses small.arr, small.algorithms, sysutils;

procedure AFE(character: char);
begin
    writeln(character);
end;

procedure AFEI(const idx: sizeint; character: char);
begin
    writeln(Format('%u. %s', [idx, character]));
end;

function ATI(const character: char): bool;
begin
    return(ord(character) >= 97);
end;

function ATIC(character: char): bool;
begin
    if character = 'e' then return(true);
    writeln(character);
    return(false);
end;

var arr: specialize TArray<char>;
    ch: smallint;

begin
    arr := ['a', 'b', 'c', 'd', 'e', 'f']; // don't know that literal array exists? Now you know!
    writeln('Note: Not all overloads are shown in this example.');
    writeln('Most functions here have their own Index variant: with that ' +
            'you can know the index of the item being passed to the callback.');
    writeln('This program only demo that feature ONCE. For more, read the docs:ntm:');

    writeln('ArrayForEach(), showing the original array:');
    specialize ArrayForEach<char>(arr, @AFE); // using writeln directly failed to work

    writeln('ArrayForEachIndex(), showing the original array + each item index:');
    specialize ArrayForEachIndex<char>(arr, @AFEI);

    writeln('ArrayTakeIf(), take items whose ASCII value >= 97 (97 = ' + char(97) + ').' + LineEnding +
            'Then ArrayForEach() will read the result and will stop reading if the item is ' +
            'the literal character e:');
    // The iteration *only* terminates if ATIC returns true.
    specialize ArrayForEach<char>(
        specialize ArrayTakeIf<char>(arr, @ATI),
        @ATIC
    );

    writeln('Range from A to I (inclusive):');
    for ch in specialize range<smallint>(ord('A'), ord('I'), 1) do
        writeln(char(ch));
end.
