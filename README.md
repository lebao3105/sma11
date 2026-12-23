# SMA11

A new Pascal utility library built from Free Pascal's RTL and FCL.

> Note: It is advised to use the GitLab [source](https://gitlab.com/lebao3105/sma11).
> Normally changes will be available on both repositories, but as I do not use GitLab's repo mirror feature, sometimes changes arrive later (to GitHub) than expected.
> You also can't create issues and PRs, view releases on GitHub source.

## Features

### Array helpers
(unit: small.arr)

* Do a task on each array item
* Take array items that satisfy a predicate
* More and more...

Example [program](examples/array).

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

You can also do implicit assignments, although not recommended:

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

Example [program](examples/base).

### Command-line parser
(unit: small.getopts)
It's a bit complicated, but this is how it works:

1. You create a `config.inc` file - which contains an array of positional arguments
2. The parser will `{$include}` that in compile-time
3. The parser parses the argument vector and does what it needs to do.

Detailed technical documents can be found [here](src/getopts/README.md).

Example [program](examples/getopts).

### Wrapper of FCL's Regexpr
(unit: small.regex)

Example [program](examples/regex).

### Windows registry helpers
(unit: small.registry)

Example [program](examples/registry).

### Console helpers
(unit: small.console)

Can be configured to use [Windows Console](https://github.com/microsoft/terminal#the-windows-console-host) API by *not* defining `USE_VT_SEQ`.
This adds compatibility to older Windows / terminals without ANSI escape sequences.

Works without modifying console, which caused funny outputs.
(for example, try `uses`ing crt and raising an exception; then watch the traceback)

Currently, this can:
* Set console fore+background (but not resetting them to default)
* Check if stdout/stderr is redirected
* Clear the console
* Change cursor visibility

Example [program](examples/console).

### Logging
(unit: small.logging)

* Colors are used
* Log levels are printed
* debug() is not available in Release builds
* Only prints stuff to stdout/stderr, so redirecting them manually maybe required for your needs
* Can not move the cursor to the next line

No example program:)

### i18n helper
(unit: small.i18n)

Allows automatic load of localized strings in:
* Runtime I18N_LOC environment variable;
* If that's empty, use the **compile-time** LOC_PATH environment variable (NOT a {$define}!)

Both paths must contain the used file name, as they will NOT be filled in later. Besides, a `%s` is required
to put the language code. Example:

/usr/share/locale/sma11/%s/LC_MESSAGES/

will be changed to, with the system language being Vietnamese:

/usr/share/locale/sma11/vi_VN/LC_MESSAGES/

or

/usr/share/locale/sma11/vi/LC_MESSAGES/

To use this:
* Create the initial i18n.inc file with `resourcestring`s inside
* Make that file visible to the compiler's search path (-Fi flag)
* Add small.i18n to `uses`
* Give small.i18n paths to compiled i18n files
* Build
* Profit

### Iterable file system path object
(unit: small.fs)

Made to behave (sort of) the same as C++'s `std::file_system` classes.

Setup:
```pascal
var p: TFSProperties;
    c: string;

p := TFSProperties.Create('/Users/lebao3105/Projects/');
```

* Get path components:
```pascal
for c in p;
    writeln(c);

// Output:
// /
// Users
// lebao3105
// Projects
```

* Get file and folder names:
```pascal
// The folder contains:
// test.cxx
// a.out (executable by lebao3105 aka the owner)
// test.o
for c in p.GetDirEnumerator do
    writeln(c);
```

* Get attributes (size, owner, permissions etc)
* Set permissions

Example [program](examples/fs).

### Keyboard-related functions
(unit: small.keyboard)

* Get keyboard input (character, shortcut)
* Creates a question
* Waits for a specific key press (shortcuts are not supported)

No example:)

## Compatibility

### Compiler
* FPC: Fully compatible with 3.2.2 and Trunk
* Delphi: Unknown, and may even not compile
* Blaise: Not supported\*
* Unleashed FPC: Unknown, but should work\*2

\* Blaise implements a different Pascal
\*2 This is a fork of FPC trunk. Most of its changes are put under a separate mode, which should not affect the build process.

Unlike C++, Pascal does not have a proper language revision system.
And as sma11 targets stable compiler releases, some interesting language features will not be used anytime soon.

Examples of unused featues:
* Ternary operator: `v := if condition then trueValue else falseValue`. This replaces IfThenElse from RTL and sma11.
* Anonymous functions/procedures
* `case` / `try-except-else` statements: `v := case ... of ...;` / `v := try ... except ... else ...;`.

There are of course exceptions, for example function references.

### OS
* Windows: officially supports Windows 10+, may compile on older Windows
* ReactOS?? (Lazarus 4 works on it)
* POSIX-compilant UNIXes (Linux, BSD, macOS, iOS, Android)

Other platforms that FPC support are not supported due to the lack of testers and workarounds (if any).

## Use in your project

### The most simple way

1. Add a new Git submodule OR copy-paste the project into your directory.
2. Then tell your compiler where to find sma11 by adding 2 flags:
* -Fi\[sma11 source\]/include
* -Fu\[sma11 source\]/src
3. Also use required compiler options from [build-aux/cc.cfg](build-aux/cc.cfg) by adding `@[sma11 source]/build-aux/cc.cfg` flag
4. Some units have special features that can only be enabled/disabled by certain definitions. Check them out.

### XMake

XMake is mostly used for development purposes (i18n, docs, compiling), not for external usage.

To know what you can do and syntaxes, consult `xmake -h`.

### FPMake

Compile fpmake first:
```bash
$ fpc fpmake -Fusrc -Fiinclude @build-aux/cc.cfg
```

Usage:
```bash
$ ./fpmake [task] --globalunitpath=<FPC installation directory> [other options]
```

`[task]` and `[other options]` can be found in `./fpmake --help`.

To use in your project, add `sma11` to your target/project dependency list:
```pascal
var P: TPackage; T: TTarget;

...
// globally
P.Dependencies.Add('sma11');
...
// target-wise
T.Dependencies.Add('sma11');
```

Make sure that FPMake knows where sma11 is installed (as a FPMake package).

### PasBuild

Requires PasBuild 1.12.0+.

Check out the usage [documentation](https://github.com/graemeg/PasBuild/blob/master/docs/quick-start-guide.adoc).

## Pascal alternatives for C++ stuff

1. `std::cout`, `std::cin` and `std::cerr` -> FCL's iostream [unit](https://gitlab.com/freepascal.org/fpc/source/-/blob/main/packages/fcl-base/src/iostream.pp). It is, however, recommended to use write[ln] and read[ln] instead.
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
4. `std::file_system` -> sma11.fs unit, although sma11.fs does not intend to be a 1:1 clone, it is quite easy-to-use and in fact, built based on STL equivalent.
5. `std::vector` -> FCL's TList
6. `std::array` -> I don't know. small.arr works on arrays, but not array wrappers.
7. `std::regex` -> sma11.regex, which uses [regxpr](https://github.com/andgineer/TRegExpr) (bundled in FPC)
8. C++ 20 concepts -> `interface`s. Sounds weird, but sma11.fs actually implemented some interfaces for `for-do` without explicit implications.
9. GNU getopts and similiar libraries -> sma11.getopts
