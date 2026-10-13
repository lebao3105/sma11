program example;
{$modeswitch results}

uses small.base;

                                        // v error message
type TDivResult = specialize TResult<real, string>;
                                   //^ division result
var input: integer;

function TryDividing: TDivResult;
begin
    // You can also use implicit contructions like this:
    // Result := 1 / input; // Same as TDivResult.Ok(1/ result)
    Result := specialize IfThenElse<TDivResult>(
        // This is intentional as:
        // 1 div 0 = compile time error
        // 1 / 0 = +Inf surrounded by...whitespaces??? NO exceptions!
        input = 0,
        // If the condition above is true
        TDivResult.Err('Division by zero spotted'),
        // If the condition above is false
        TDivResult.Ok(1 / input)
    );
end;

var r: TDivResult;

begin
    writeln('Q: What is x in 1 div x? Must be an integer!');
    write('A: ');
    readln(input);

    r := TryDividing;
    if r.IsOK then // the division succeed
        writeln('Result: ', r.GetOK)
    else // or not
        writeln('Error: ', r.getError);
end.
