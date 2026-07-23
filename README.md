# SMA11

A new Pascal utility library built from Free Pascal's RTL and FCL.

This includes:

* Array helpers
* Command-line parser
* Wrapper of FCL's Regexpr
* Windows registry helpers
* Console helpers
* Logging functions (only to stdout and stderr)
* `std::filesystem::path`-like path object and more

## Compatibility

* FPC: Fully compatible with 3.2.2 and Trunk
* Delphi: Unknown, and may even not compile
* Blaise: Not suported\*
* Unleashed FPC: Unknown, but should work\*\*

\* Blaise does not implement all features of FPC that this project uses.
\*\* This is a fork of FPC trunk. Most of its changes are put under a separate mode, which should not affect the build process.
