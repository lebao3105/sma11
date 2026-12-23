{< Helper functions for regular expressions.
More percisely, this is a wrapper of TRegexpr class, which is
included in FPC installations.
Documentation of it is here: https://regex.sorokin.engineer/regular_expressions.}
{$modeswitch result}

uses
    small.arr,
    regexpr
    ;

function RegexGetModifierStr: string;
procedure RegexSetModifiers(const modifiers: string);

function RegexGetMatches(const input: string): specialize TArray<string>;
function RegexHasMatches(const input: string): bool;
function RegexGetMatch(const idx: int): string;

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
