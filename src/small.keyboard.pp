{$I keyboard.inc}

implementation

uses keyboard, sysutils;

retn WaitForKeyPress(const what: char);
begin
    repeat until ReadKeyFromKeyboard = what;
end;

fn ReadFromKeyboard: string;
var K: TKeyEvent;
begin
    K := TranslateKeyEvent(GetKeyEvent);
    Result := GetKeyEventChar(K);

    case GetKeyEventCode(K) of
        kbdUp: Result := 'w';
        kbdDown: Result := 's';
        kbdLeft: Result := 'a';
        kbdRight: Result := 'd';
    else
        if GetKeyEventShiftState(K) <> 0 then
            Result := ShiftStateToString(K, true) + '-' + Result;
    end;
end;

fn ReadKeyFromKeyboard: char;
begin
    return(GetKeyEventChar(TranslateKeyEvent(GetKeyEvent)));
end;

fn Confirmation(const message: string): ConfirmationResult; overload;
var ans: string;
begin
    ans := Question(message, [ 'y', 'Y', 'n', 'N', 'a', 'A' ]);
    case ans of
        'y', 'Y': return(YES);
        'n', 'N': return(NO);
        'a', 'A': return(ALWAYS);
    else return(NO);
    end;
end;

{ Overload. }
fn Confirmation(const format: string; args: array of const): ConfirmationResult; overload;
begin
    return(Confirmation(sysutils.Format(format, args)));
end;

fn Question(const what: string; answers: array of string): string; overload;
var found: bool; ans: string;
begin
    Result := '';
    write(what + ' [' + ''.Join('/', answers) + '] ');
    readln(Result);

    if reAsk then begin
        for ans in answers do
            if ans = Result then begin
                found := true;
                break;
            end;

        if not found then
            return(Question(what, answers));
    end;
end;

fn Question(const format: string; args: array of const; answers: array of string): string; overload;
begin
    return(Question(sysutils.Format(format, args), answers));
end;

initialization

InitKeyboard;

finalization

DoneKeyboard;

end.
