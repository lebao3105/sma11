{$modeswitch class}
{$modeswitch result}
{$modeswitch advancedrecords}

{$ifdef WINDOWS}
uses windows; // DWORD and SetLastError
{$endif}

type
	{ Record indicating result of an operation.
	  The result can be the expected type (T), or an exception (E). }
	generic TResult<T, E> = record
	private
		IsNotOK: bool; // lol
		Value: T;
		Error: E;

	public
		function IsError: bool; inline;
		function IsOK: bool; inline;

		{ If private.IsOK is false, throw an exception. }
		function GetOK: T; inline;

		{ If private.IsError is false, throw an exception. }
		function GetError: E; inline;

		{ Constructor. }
		constructor Ok(const val: T);
        class operator :=(val: T): specialize TResult<T, E>;
       	class operator Explicit(val: T): specialize TResult<T, E>;

		{ Constructor. }
		constructor Err(const val: E);
        class operator :=(val: E): specialize TResult<T, E>;
       	class operator Explicit(val: E): specialize TResult<T, E>;
	end;

	{ Record indicating result of an operation.
	  It can be the expected type (T) or empty. }
	generic TOptional<T> = record
	private
	    IsValueSet: bool;
		Value: T;

	public
		constructor Create(const v: T);

		{ Clears the TOptional.
		  Actually, the internal value is set to Default(T), that is,
		  the default value presentation of T. }
		procedure Clear;

		function HasValue: bool; inline;
    	class operator :=(right: specialize TOptional<T>) Res: T;
        class operator Explicit(right: specialize TOptional<T>) Res: T;
		class operator :=(val: T): specialize TOptional<T>;
       	class operator Explicit(val: T): specialize TOptional<T>;
	end;

{ Returns trueVal if val is true, falseVal otherwise.
  Fact: This exists in sysutils as well (just found it out)
  I'm a bit word-less. But as this is a very simple function, it's not
  worth calling sysutils.IfThen here.
  There are other overloads of IfThen in RTL. Should they remove all of that,
  and should system unit contain generics at all?
  Note: FPC 3.3.1 (on-development) has ternary operator. This is kept for backward compatibility. }
generic function IfThenElse<T>(val: bool; const trueVal, falseVal: T): T;

{ Converts val to a thousands-separated string. }
function BigNumberToSeparatedStr(const val: QWord): string;

{ Raises an exception telling the user that
  something is marked as TODO }
procedure TODO;

{ Raises an exception telling the user that
  something is not implemented. }
procedure NotImplemented;

{ Returns the errno. }
function GetLastErrno: longint;

{ Returns the last error, stringified. }
function GetLastStrErrno: string;

{ Sets the last error. }
procedure SetLastErrno(const val: {$ifdef WINDOWS}DWORD{$else}longint{$endif});

function IsTextFileModeMatches(var f: TextFile; const m: longint): bool;

function IsTextFileOpen(var f: TextFile): bool;

resourcestring
	NOT_OK_RESULT    = 'Result is NOT OK!';
	NOT_ERROR_RESULT = 'Result IS fine!';
    NOT_IMPLEMENTED  = 'This feature is not implemented and may not be.';
    MARKED_AS_TODO   = 'This feature may be implememted in the future. Please wait and/or check for new updates.';
