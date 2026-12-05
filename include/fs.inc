unit small.fs;
{<
    File system-related tasks:
    * Iterate directories
    * stat() an entity (a file / folder / etc)
}
{$modeswitch class}
{$modeswitch out}
{$modeswitch result}
{$modeswitch properties}
{$modeSwitch advancedRecords}
{$modeswitch defaultparameters}
// {$scopedenums on}

interface

uses
{$ifdef UNIX}
    baseunix
{$else}
    windows
{$endif}
    ;

const
    { File read permission flag. }
    SEEK = 1 shl 0;

    { File write permission flag. }
    MODIFY = 1 shl 1;

    { File execute permission flag. }
    EXECUTE = 1 shl 2;

type
    EPermissionScope = ( OWNER = 0, GROUP, OTHERS );

	{ Enum of file system entity types. }
	EFSEntityKind = (
	    NormalFile = 0,
		Folder,
		Symlink,
		Pipe,
	    Socket,
		Block,
		CharDev,
		Door,
	    StatFailure,
        Unknown
	);

	{ Path component enumerator.
	  Components are extracted using 2 most
	  well-known separators: slash and backslash.
	  Implements IEnumerator, although not explicitly tell the compiler so.
	  In most cases you do not need to directly use this. Do a for-loop on
	  TFSProperties instead. However if you don't want to waste time getting
	  informations about the path, TPathEnumerator has a constructor for you:
	  ```pascal
	  var i: TPathEnumerator;
	  i := TPathEnumerator.Create('/mnt/whatever/path/that/you/want');
	  while i.MoveNext do
	      writeln(i.GetCurrent);
	  ```
	  You also can:
	  ```pascal
	  writeln(i[1]); // prints 'mnt'
	  ``` }
   	TPathEnumerator = record//(TInterfacedObject, IEnumerator)
   	private
        splits: array of string;
        idx: sizeint;
        function GetComponent(const i: sizeint): string;
        function GetSz: sizeint;

   	public
   	    constructor Create(const path: string);
        class operator in(const s: TPathEnumerator; const component: string): bool;

        function GetCurrent: string;
        function MoveNext: bool;
        procedure Update(const path: string);
   	    procedure Reset;

        property Components[index: sizeint]: string read GetComponent; default;
        property Current: string read GetCurrent;
        property NumberOfComponents: sizeint read GetSz;
   	end;

    { Directory iterator. }
   	TDirEnumerator = class//(TInterfacedObject, IEnumerator)
   	private
        {$ifdef UNIX}
        dir: pDIR;
        entry: pDirent;
        {$else}
        hFind: HANDLE;
        dFind: WIN32_FIND_DATA;
       	{$endif}
        target: string;

   	public
   	    constructor Create(path: string);
        destructor Destroy; override;
        function GetCurrent: string;
        function MoveNext: bool;
   	    procedure Reset;

        property Current: string read GetCurrent;
   	end;

	{ Represents a file system entity. }
	TFSProperties = class//(TInterfacedObject, IEnumerable)
	private
        type IteratorWrapper = record
        private
            it: TDirEnumerator;

        public
            procedure Recreate(const target: string);
            function GetEnumerator: TDirEnumerator;
        end;

	private
        target: string;
        perms: array[0..2] of byte;
        sz: qword;
        lat, lmt: TDateTime;
        kd: EFSEntityKind;
        gid, uid: cardinal;
        symlinktarget: string;
        dirIterator: IteratorWrapper;
        pathIterator: TPathEnumerator;
        {$ifdef WINDOWS}
        dwAttrs: DWORD;
        {$endif}

        function GetPath: string;
        procedure SetPath(const p: string; const repopulate: bool = true);

        function GetName: string;
        function GetRoot: string;
        function GetParentPath: string;
        function GetFileExt: string;

	public
	    constructor Create(const p: string; const populateData: bool = true);
        destructor Destroy; override;
	    procedure PopulateFSInfo;

		{ Obvious. }
		property Path: string read GetPath write SetPath;

        // TODO: Modifiable path components
        // Ones below are properties. That is intentional,
        // as setters will be available later.

        { The last component of the path, including file extension if any. }
        property Name: string read GetName;

        { The root directory - available if the path is absolute. }
        property Root: string read GetRoot;

        { Obvious - the trailing separator is included. }
        property Parent: string read GetParentPath;

        { The file extension, NOT including the leading dot. }
        property Extension: string read GetFileExt;

        { Returns whether the path has leading dots (./ and ../).
          If strict is true, check for dots across the path. }
        function IsAbsolute(const strict: bool = false): bool;

        { Obvious. }
        function IsHidden: bool;

        {$ifdef WINDOWS}
        { File attributes. Possible values can be obtained here:
          https://learn.microsoft.com/en-us/windows/win32/fileio/file-attribute-constants }
        function Attributes: DWORD;
        {$endif}

		{ Obvious. }
	    function HasPermission(const scope: EPermissionScope; const flag: byte): bool;

	    { Obvious. }
		procedure SetPermission(const scope: EPermissionScope; const flag: byte);

		{ Obvious. }
	    function Size: qword;

		{ Self-explanatory, converted to Pascal's DateTime.
		  This is not, however, converted to a local time. }
	    function LastAccessTime: TDateTime;

		{ Self-explanatory, converted to Pascal's DateTime.
          This is not, however, converted to a local time. }
	    function LastModifyTime: TDateTime;

		{ What this entity is: a file, a symlink, a dir etc. }
	    function Kind: EFSEntityKind;

		{ If the entity is a symlink and this is empty,
		  consider the entity to be a broken symlink. }
		function SymlinkPointsTo: string;

	    function GroupID: cardinal;
		function UserID: cardinal;

		function GetEnumerator: TPathEnumerator;
		function GetDirEnumerator: IteratorWrapper;

		// Below are ones that are left unimplemented, intentionally or not
		// for reasons like simplicity / usage counts
		// SetUserID_OnExec, SetGroupID_OnExec, Sticky: bool;
	    // HardLinkCount: cardinal;
	end;

{ Returns the absolute path name that points to file_name, with no
  . and .. and symlinks being involved. Returns a pointer to the
  buffer containing the generated pathname upon successful operation.
  Otherwise, errno will be set and the result is Nil. }
{$ifdef UNIX}
function RealPath(const file_name: pchar; resolved_name: pchar): pchar; external 'libc' name 'realpath';
{$endif}

{ Gets the type of the entity. }
function GetFSEntityType(const p: string): EFSEntityKind;

{ Converts system.IOResult to a localized string. If IOResult is 0, returns an empty string.
  This requires IOChecks to be turned off using. }
function IOResultToString: string;

resourcestring
  // DOS Errors
  ERR_FILE_NOT_FOUND         = 'file not found';
  ERR_PATH_NOT_FOUND         = 'path not found';
  ERR_TOO_MANY_OPEN_FILES    = 'too many open files';
  ERR_ACCESS_DENIED          = 'access denied';
  ERR_INVALID_FILE_HANDLE    = 'invalid file handle';
  ERR_INVALID_FILE_ACCESS    = 'invalid file-access mode';
  ERR_INVALID_DISK_NUMBER    = 'invalid disk number';
  ERR_CANNOT_REMOVE_DIR      = 'cannot remove current directory';
  ERR_CANNOT_RENAME_VOLUMES  = 'cannot rename across volumes';

  // I/O Errors
  ERR_DISK_READ              = 'error when reading from disk';
  ERR_DISK_WRITE             = 'error when writing to disk';
  ERR_FILE_NOT_ASSIGNED      = 'file not assigned';
  ERR_FILE_NOT_OPEN          = 'file not open';
  ERR_FILE_NOT_OPEN_INPUT    = 'file not opened for input';
  ERR_FILE_NOT_OPEN_OUTPUT   = 'file not opened for output';
  ERR_INVALID_NUMBER         = 'invalid number';

  // Fatal Errors
  ERR_WRITE_PROTECTED        = 'disk is write protected';
  ERR_UNKNOWN_DEVICE         = 'unknown device';
  ERR_DRIVE_NOT_READY        = 'drive not ready';
  ERR_UNKNOWN_COMMAND        = 'unknown command';
  ERR_CRC_CHECK_FAILED       = 'cRC check failed';
  ERR_INVALID_DRIVE          = 'invalid drive specified';
  ERR_SEEK_ERROR             = 'seek error on disk';
  ERR_INVALID_MEDIA_TYPE     = 'invalid media type';
  ERR_SECTOR_NOT_FOUND       = 'sector not found';
  ERR_PRINTER_OUT_OF_PAPER   = 'printer out of paper';
  ERR_DEVICE_WRITE           = 'error when writing to device';
  ERR_DEVICE_READ            = 'error when reading from device';
  ERR_HARDWARE_FAILURE       = 'hardware failure';

  // Default fallback
  ERR_UNKNOWN_IO_RESULT      = 'unknown I/O error (Code %d)';
