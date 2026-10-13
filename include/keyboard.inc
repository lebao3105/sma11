unit small.keyboard;
{$mode objfpc}{$H+}
{$modeswitch class-}
{$modeswitch exceptions-}
{$modeswitch result}
{$modeswitch defaultparameters}

interface

type
    { Result of Confirmation() overloads. }
    ConfirmationResult = ( YES, NO, ALWAYS );

var
    { For Confirmation() and Question(), re-ask the question if
      the user input is not in the expected list of answers. }
    reAsk: bool = false;

    { For Confirmation() and Question(), hide the user input. }
    hideInput: bool = false;

    { For Confirmation() and Question(), tell the user that their
      input must (not) be case-sensitive. }
    caseSensitive: bool = false;

{ Wait until what, which defaults to NL, is pressed. }
procedure WaitForKeyPress(const what: char = #13);

{ Reads a key, or a shortcut, input. To only get key inputs,
  use ReadKeyFromKeyboard function.
  For shortcuts, ones like Ctrl, Alt and Shift are presented by
  their first character, e.g C for Ctrl. Parts of the shortcut
  are connected together by hyphens.
  Arrow keys are presented by their alphabet counterpart:
  w for Up, a for Left, d for Right, s for Down. }
function ReadFromKeyboard: string;

{ Reads a key input. To also get shortcuts and some aliases,
  use ReadFromKeyboard function. }
function ReadKeyFromKeyboard: char;

{ Asks for confirmation (yes/no/always question). }
function Confirmation(const message: string): ConfirmationResult; overload;

{ Overload. }
function Confirmation(const format: string; args: array of const): ConfirmationResult; overload;

{ Asks a question. }
function Question(const what: string; answers: array of string): string; overload;

{ Overload. }
function Question(const format: string; args: array of const; answers: array of string): string; overload;
