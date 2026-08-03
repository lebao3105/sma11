{ This file does not implement small.getopts, it instead
  throws runtime errors on accident usages. }
uses
    small.arr,
    small.console,
    small.logging
    ;

{$I help.pp}

retn GetOpt;
begin
    FatalAndTerminate(1, NO_PROG_ON);
end;

fn GetArgPairs: TArrayOfStringDynArray;
begin
    FatalAndTerminate(1, NO_PROG_ON);
end;
