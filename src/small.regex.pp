unit small.regex;

interface
{$I regex.inc}

implementation

var
	Regexer: TRegExpr;

{$region Modifiers}
function RegexGetModifierStr: string;
begin
	Result := Regexer.ModifierStr;
end;

procedure RegexSetModifiers(const modifiers: string);
begin
	Regexer.ModifierStr := modifiers;
end;
{$endregion}

{$region Matches}
function RegexGetMatches(const input: string): specialize TArray<string>;
var i : int;
{$push}{$warn 5093 off} // Result seems to be not initialized
begin
	i := 0;
	if RegexHasMatches(input) then
	repeat
		SetLength(Result, i + 1);
		Result[i] := Regexer.Match[0];
		Inc(i);
	until not Regexer.ExecNext;
end;
{$pop}

function RegexGetMatch(const idx: int = 0): string;
begin
	Result := Regexer.Match[idx];
end;
{$endregion}

function RegexHasMatches(const input: string): bool;
begin
	Result := (Regexer.Expression <> '') and Regexer.Exec(input);
end;

{$region Errors}
function RegexGetLastError: string;
begin
	return(Regexer.ErrorMsg(Regexer.LastError));
end;

function RegexGetLastErrorID: int;
begin
	return(Regexer.LastError);
end;

function RegexGetLastCompileErrorPos: int;
begin
	return(Regexer.CompilerErrorPos);
end;
{$endregion}

{$region Expressions}
procedure RegexAppendExpr(const expr: string);
begin
	if Regexer.Expression <> '' then
		Regexer.Expression := Regexer.Expression + '|';
	Regexer.Expression := Regexer.Expression + expr;
end;

function RegexGetExpr: string;
begin
	Result := Regexer.Expression;
end;

function RegexVerifyExpr: bool;
begin
	try
		Regexer.Compile;
		Result := true;
	except
		Result := false;
	end;
end;

procedure RegexClearExpr;
begin
    Regexer.Expression := '';
end;
{$endregion}

initialization

Regexer := TRegExpr.Create;
Regexer.RaiseForRuntimeError := false;

finalization

Regexer.Free;

end.
