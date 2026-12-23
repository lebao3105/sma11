unit small.logging;

interface
{$I logging.inc}

implementation

uses
    sysutils, // Format
    small.console
    ;

resourcestring
    SINFO         = 'info:';
    {$if defined(DEBUG) or defined(NO_PROG)}
    SDEBUG        = 'debug:';
    {$endif}
    SWARNING      = 'warning:';
    SERROR        = 'error:';
    SFATAL        = 'fatal:';
    SCONFIRM      = 'confirm:';

procedure Logging_Internal(color: Colors; level, message: string); overload;
begin
    if doPrintHeader then begin
        TextColor(color, true);
        write(level + ' ');
        resetForeground;
    end;
    write(message);
    if doNewLine then write(CRNL);
end;

// Debug

procedure Debug(const message: string); overload;
begin
{$ifdef DEBUG}
    Logging_Internal(PURPLE, SDEBUG, message);
{$endif}
end;

procedure Debug(const message: string; args: array of const); overload;
begin
    Debug(Format(message, args));
end;

// Info

procedure Info(const message: string); overload;
begin
    Logging_Internal(Blue, SINFO, message);
end;

procedure Info(const message: string; args: array of const); overload;
begin
    Info(Format(message, args));
end;

// Warning

procedure Warning(const message: string); overload;
begin
    Logging_Internal(Yellow, SWARNING, message);
end;

procedure Warning(const message: string; args: array of const); overload;
begin
    Warning(Format(message, args));
end;

// Error

procedure Error(const message: string); overload;
begin
    Logging_Internal(Red, SERROR, message);
end;

procedure Error(const message: string; args: array of const); overload;
begin
    Error(Format(message, args));
end;

// Fatal

procedure Fatal(const message: string); overload;
begin
    Logging_Internal(Red, SFATAL, message);
end;

procedure Fatal(const message: string; args: array of const); overload;
begin
    Fatal(Format(message, args));
end;

// FatalAndTerminate

procedure FatalAndTerminate(const exit_code: int; const message: string); overload;
begin
    Fatal(message);
    Halt(exit_code);
end;

procedure FatalAndTerminate(const exit_code: int; const message: string; args: array of const); overload;
begin
    FatalAndTerminate(exit_code, Format(message, args));
end;

end.
