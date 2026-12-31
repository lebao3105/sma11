program example;
{
    One of the most simple programs ever.
    Made for new sma11 contributors, but it also works for
    UNIX-new comers!
}

uses
    small.getopts, // argument parser
    small.i18n
    ;

var
    greeting_msg : string = HELLO_WORLD;

procedure OptionHandler(const found: char);
begin
    // OptArg is the value of the nearest flag.
    case found of
        'g': greeting_msg := OptArg;
        't': greeting_msg := HELLO_WORLD_TRADITIONAL;
        // Other flags like --help and --version are handled by
        // getopts itself. Nothing else to do here.
    end;
end;

begin // Main program block
    small.getopts.OptCharHandler := @OptionHandler;
    small.getopts.GetOpt;

    writeln(greeting_msg);
end. // Notice the dot
