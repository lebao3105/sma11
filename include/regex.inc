{< Helper functions for regular expressions.}
{$modeswitch result}
{$modeswitch defaultparameters}

uses
    small.base,
    regexpr
    ;

function RegexGetModifierStr: string;
// See modifiers in https://regex.sorokin.engineer/regular_expressions/#modifiers
procedure RegexSetModifiers(const modifiers: string);

function RegexGetMatches(const input: string): specialize TArray<string>;
function RegexHasMatches(const input: string): bool;
function RegexGetMatch(const idx: int = 0): string;

function RegexGetLastError: string;
function RegexGetLastErrorID: int;
function RegexGetLastCompileErrorPos: int;

function RegexGetExpr: string;
function RegexVerifyExpr: bool;
procedure RegexAppendExpr(const expr: string);
procedure RegexClearExpr;

resourcestring
	REGEX_FAILED	  = '%s: regular expression failed: %s';
	REGEX_FAILED_LOC  = '%s: regular expression failed at index %d : %s';
