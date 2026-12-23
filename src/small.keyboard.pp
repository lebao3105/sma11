unit small.keyboard;

interface
{$I keyboard.inc}

implementation

uses keyboard, sysutils, small.base;

resourcestring
    CASESENS = '(Case sensitive) ';
    ICASESENS = '(Not case-sensitive) ';

procedure WaitForKeyPress(const what: char);
begin
    repeat until ReadKeyFromKeyboard = what;
end;

function ReadFromKeyboard: string;
var K: TKeyEvent;
begin
    K := TranslateKeyEvent(GetKeyEvent);
    Result := GetKeyEventChar(K);

    case GetKeyEventCode(K) of
        kbdUp: Result := 'w';
        kbdDown: Result := 's';
        kbdLeft: Result := 'a';
        kbdRight: Result := 'd';
    otherwise if GetKeyEventShiftState(K) <> 0 then
            Result := ShiftStateToString(K, true) + '-' + Result;
    end;
end;

function ReadKeyFromKeyboard: char;
begin
    return(GetKeyEventChar(TranslateKeyEvent(GetKeyEvent)));
end;

function Confirmation(const message: string): ConfirmationResult; overload;
var ans: string;
begin
    ans := Question(message, [ 'y', 'n', 'a' ]);
    case ans of
        'y', 'Y': return(YES);
        'n', 'N': return(NO);
        'a', 'A': return(ALWAYS);
    otherwise return(NO);
    end;
end;

{ Overload. }
function Confirmation(const format: string; args: array of const): ConfirmationResult; overload;
begin
    return(Confirmation(sysutils.Format(format, args)));
end;

function Question(const what: string; answers: array of string): string; overload;
var found: bool; ans: string; lowered: string;
begin
    Result := '';
    write(what + ' [' + ''.Join('/', answers) + '] ' +
          specialize IfThenElse<string>(
              caseSensitive, CASESENS, ICASESENS
          ));
    readln(Result);

    if reAsk then begin
        lowered := LowerCase(Result);
        for ans in answers do
            if (ans = Result) or
               (caseSensitive and (lowered = LowerCase(ans)))
            then begin
                found := true;
                break;
            end;

        if not found then
            return(Question(what, answers));
    end;
end;

function Question(const format: string; args: array of const; answers: array of string): string; overload;
begin
    return(Question(sysutils.Format(format, args), answers));
end;

initialization

InitKeyboard;

finalization

DoneKeyboard;

end.
