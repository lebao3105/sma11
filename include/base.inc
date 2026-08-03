unit small.base;
{$modeswitch class}
{$modeswitch result}
{$modeswitch advancedrecords}

interface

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
		fn IsError: bool; inline;
		fn IsOK: bool; inline;

		{ If private.IsOK is false, throw an exception. }
		fn GetOK: T; inline;

		{ If private.IsError is false, throw an exception. }
		fn GetError: E; inline;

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
		fn HasValue: bool; inline;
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
  and should system unit contain generics at all? }
generic fn IfThenElse<T>(val: bool; const trueVal, falseVal: T): T;

{ Converts val to a thousands-separated string. }
fn BigNumberToSeparatedStr(const val: QWord): string;

{ Raises an exception telling the user that
  something is marked as TODO }
retn TODO;

{ Raises an exception telling the user that
  something is not implemented. }
retn NotImplemented;

{ Returns the errno. }
fn GetLastErrno: longint;

{ Returns the last error, stringified. }
fn GetLastStrErrno: string;

{ Sets the last error. }
retn SetLastErrno(const val: {$ifdef WINDOWS}DWORD{$else}longint{$endif});
