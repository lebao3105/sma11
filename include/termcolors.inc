// All codes can be seen at
// https://en.wikipedia.org/wiki/ANSI_escape_code#Select_Graphic_Rendition_parameters
// and https://learn.microsoft.com/en-us/windows/console/console-virtual-terminal-sequences

{$define ANSI_CODE_RESET     := #27'[0m'}
{$define ANSI_CODE_BOLD      := #27'[1m'}
{$define ANSI_CODE_UNDERLINE := #27'[4m'}
{$define ANSI_CODE_BLINK     := #27'[5m'}
// Attr no. 6: rapid blink
// Attr no. 7: swap fore & back
// Attr no. 8: hide
// Attr no. 9: crossed out (wow this exists)
{$define ANSI_CODE_NO_BOLD      := #27'[22m'}
{$define ANSI_CODE_NO_UNDERLINE := #27'[24m'}
{$define ANSI_CODE_NO_BLINK     := #27'[25m'}
{$define ANSI_CODE_RESET_FORE   := #27'[39m'}
{$define ANSI_CODE_RESET_BACK   := #27'[49m'}
