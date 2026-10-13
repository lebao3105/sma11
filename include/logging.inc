unit small.logging;
{< As the name suggests, logging functions.
   For now only stdout and stderr are used as output streams. }

{$mode objfpc} // for array of const
{$h+}
{$modeswitch class-}
{$modeswitch exceptions-}
{$scopedenums on}

interface

var
    { Print a new line after a small.logging function call. }
    doNewLine: bool = true;

    { Print the level of the small.logging function call.
      (info, debug etc) }
    doPrintHeader: bool = true;

procedure Debug(const message: string); overload;
procedure Debug(const message: string; args: array of const); overload;

procedure Info(const message: string); overload;
procedure Info(const message: string; args: array of const); overload;

procedure Warning(const message: string); overload;
procedure Warning(const message: string; args: array of const); overload;

procedure Error(const message: string); overload;
procedure Error(const message: string; args: array of const); overload;

{ Prints a fatal error, with OUT exitting the program.
  To also quit the program, use FatalAndTerminate. }
procedure Fatal(const message: string); overload;
procedure Fatal(const message: string; args: array of const); overload;

{ Same as Fatal, but halts the program with @param exit_code code. }
procedure FatalAndTerminate(const exit_code: int; const message: string); overload;
procedure FatalAndTerminate(const exit_code: int; const message: string; args: array of const); overload;
