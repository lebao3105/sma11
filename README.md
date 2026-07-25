# SMA11

A new Pascal utility library built from Free Pascal's RTL and FCL.

## Features

### Array helpers
(unit: small.arr)
Do a specific task on each array item:

```pascal
{$modeswitch IMPLICITFUNCTIONSPECIALIZATION}
var arr: specialize ArrayOf<string> = ( 'hello', 'world' );
function onEachItem(it: string): boolean;
begin
    writeln('Array item: ' + it);
    exit(false); // Keep the loop continue
end;

function onEachItemIdx(const idx: sizeint; it: string): boolean;
begin
    writeln('Array item no. ' + IntToStr(idx) + ' : ' + it);
    exit(false);
end;

// Outputs
// hello
// world
ArrayForEach(arr, onEachItem);

ArrayAppend(arr, 'from');
ArrayAppend(arr, 'pascal!');

// Outputs
// Array item no. 0 : hello
// Array item no. 1 : world
// Array item no. 2 : from
// Array item no. 3 : pascal!
ArrayForEachIndex(arr, onEachItemIdx);
```

### Rust's TResult and TOptional
(unit: small.base)
```pascal
{$modeswitch result}

function doATask: specialize TResult<int, string>;
begin
    doSomething;
    if getLastError <> 0 then // something went wrong
        Result := specialize TResult<int, string>.Err(getLastErrorString)
    else
        Result := specialize TResult<int, string>.Ok(numberOfStuff);
end;

var t: specialize TResult<int, string>;
begin
    t := doATask;
    if t.IsError then
        halt(1);
    writeln('Succeed with value: ', t.GetOK);
end.
```

You can also do implicit assignments:

```pascal
{$modeswitch result}

function doATask: specialize TResult<int, string>;
begin
    doSomething;
    if getLastError <> 0 then // something went wrong
        Result := getLastErrorString // string
    else
        Result := numberOfStuff; // integer
end;
```

### Command-line parser
(unit: small.getopts)
It's a bit complicated, but this is how it works:

1. You create a `config.inc` file - which contains an array of positional arguments
2. The parser will `{$include}` that in compile-time
3. The parser parses the argument vector and does what it needs to do.

Detailed technical documents can be found [here](src/small.getopts.README.md).

[Commands-Collection](https://gitlab.com/lebao3105/Commands-collection) has a simple example.

### Wrapper of FCL's Regexpr
(unit: small.regex)

### Windows registry helpers
(unit: small.registry)

### Console helpers
(unit: small.console)

Can be configured to use [Windows Console](https://github.com/microsoft/terminal#the-windows-console-host)
API by *not* defining `USE_VT_SEQ`.
This adds c[small.getopts.help.pp](src/small.getopts.help.pp)ompatibility with older Windows / terminals without ANSI escape sequences.

Works without modifying console, which caused funny outputs.
(for example, try `uses`ing crt and raising an exception; then watch the traceback)

Currently, this can:
* Set console fore+background (but not resetting them to default)
* Check if stdout/stderr is redirected
* Clear the console
* Change cursor visibility

### Logging
(unit: small.logging)

* Colors are used
* Log levels are printed
* debug() is not available in Release builds
* Only prints stuff to stdout/stderr, so redirecting them manually maybe required for your needs
* Can not move the cursor to the next line

### Iterable file system path object
(unit: small.fs)

```pascal
{$COPERATORS ON} // required for +=, -= etc (not all known C operators are available here)

var p: TFSProperties;
    c: string;
begin
    // The folder contains:
    // test.cxx
    // a.out (executable by lebao3105 aka the owner)
    // test.o
    p := TFSProperties.Create('/Users/lebao3105/Projects/');
    // Iterate the path itself (for components). c in each step is:
    // /
    // Users
    // lebao3105
    // Projects
    for c in p do
        writeln(c);

    // Iterate the folder
    for c in p.GetDirEnumerator do
        with TFSProperties.Create(c) do begin
            writeln('Name: ' + Name); // test.cxx / a.out / test.o
            writeln('Root: ' + Root); // / (the system root itself)
            writeln('Extension: ' + Extension); // cxx / out / o (notice that dots are NOT presented)
            writeln('Is executable: ', HasPermission(OWNER, EXECUTE)); // false / true / false
        end;

    // Create a shell script in p named test.sh...
    // (currently this is not implemented)
    // ...then make it executable
    // (this is not implemented too)
    p.Path += 'test.sh';
    p.SetPermission(OWNER, EXECUTE);
    writeln('Is test.sh executable: ', p.HasPermission(OWNER, EXECUTE));
end.
```

### Keyboard-related functions
(unit: small.keyboard)

* Get keyboard input (character, shortcut)
* Creates a question
* Waits for a specific key press (shortcuts are not supported)

## Compatibility

### Compiler
* FPC: Fully compatible with 3.2.2 and Trunk
* Delphi: Unknown, and may even not compile
* Blaise: Not supported\*
* Unleashed FPC: Unknown, but should work\*\*

\* Blaise does not implement all features and compiler flags of FPC that this project uses.
\*\* This is a fork of FPC trunk. Most of its changes are put under a separate mode, which should not affect the build process.

### OS
* Windows: officially supports Windows 10+, may compile on older Windows
* ReactOS??
* POSIX-compilant UNIXes (Linux, BSD, macOS)

Other platforms that FPC support are not supported due to the lack of testers and workarounds (if any).

## Installation
Add a new Git module / copy-paste the project into your directory.
Then tell your compiler where to find sma11.

You can also use FPPkg / FPMake.

## Compiling

This is not available yet - but you can compile individual unit using FPC:

```bash
$ if ! [[ -d out ]]; then mkdir out; fi
$ fpc src/<name.pp> -Fusrc -Fiinclude -FUout @cc.cfg
```

## Pascal alternatives for C++ stuff

1. `<iostream>`'s std::cout and std::cerr -> FCL's iostream [unit](https://gitlab.com/freepascal.org/fpc/source/-/blob/main/packages/fcl-base/src/iostream.pp). It is, however, recommended to use write(ln) and read(ln) instead.
2. std::string, std::wstring -> Pascal string with helper functions from sysutils and strutils units.
3. std::begin(), std::end() -> does not exist in Pascal. You can just for-do on arrays:
```pascal
var arr: array of string;
    s: string;
begin
    arr := [...];
    // See? you don't even need to i(nteger), use arr[i]!
    for s in arr do writeln(s);
end.
```
