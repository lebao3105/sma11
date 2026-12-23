program example;

uses
    small.keyboard;

var
    termChar: char;
    input: string;

begin
    writeln('Which character do you want to use?');
    writeln('It will be used to terminate this program.');
    write('Input: '); termChar := ReadKeyFromKeyboard;
    writeln;

    Confirmation('Are you sure? (the answer is ignored)');
    while input[1] <> termChar do
    begin
        input := ReadFromKeyboard;
        writeln('Input: ' + input);
    end;
end.
