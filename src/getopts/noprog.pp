{ This file does not implement small.getopts, it instead
  throws runtime errors on accident usages. }
uses
    small.arr,
    small.console,
    small.logging
    ;

{$I help.pp}

procedure GetOpt;
begin
    FatalAndTerminate(1, NO_PROG_ON);
end;

function GetArgPairs: TArrayOfStringDynArray;
begin
    FatalAndTerminate(1, NO_PROG_ON);
end;
