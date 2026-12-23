unit small.i18n;
{
    Simple Pascal unit that simply includes an application's
    i18n.inc file for you know, localizations.

    This is done to make sure all application-specific strings
    are not put inside any shared units, like getopts, while
    (still) being able to accessed everywhere.

    You can define I18N_LATER to, obviously, load strings later
    at a point of your (recommended) program startup. At this case,
    LoadResourceStrings procedure will be made available.
    Due to Pascal's program initialization routine, debugging lines
    are only shown if I18N_LATER is used.
    There is no need to merge multiple .po files
    into one, since msgfmt accepts more than one file.

    Multi-line strings are allowed.
}

{$modeswitch MultiLineStrings}

interface

{$push}{$warn 5028 off} // Unused resourcestring
{$I i18n.inc}

{$ifdef I18N_LATER}
procedure LoadResourceStrings(path: string);
{$endif}

implementation

uses gettext, sysutils, small.logging;

var where_to_read: string;

procedure LoadResourceStrings(path: string);
begin
    {$ifdef I18N_LATER}
    if path.IsEmpty then
        Debug('Received an empty path for i18n. Using the default language.')
    else
        Debug('.mo path for i18n: %s', [ where_to_read ]);
    {$endif}
    TranslateResourceStrings(where_to_read);
end;

{$ifndef I18N_LATER}
initialization
    where_to_read := GetEnvironmentVariable('I18N_LOC');
    if where_to_read = '' then
        where_to_read := {$I %LOC_PATH%};
    LoadResourceStrings(where_to_read);
{$endif}

end.
