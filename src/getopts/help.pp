{$push}
    {$warn 5028 off} // Unused resourcestring
    {$warn 3177 off} // Uninitialized fields

resourcestring
    VERSION_STR         = 'Project version %s';
    TARGET_STR          = 'Built for %s OS on %s CPU using FPC %s';
    BUILD_DATE          = 'Built on %s';
    HELP_USAGE          = 'Show this help and exit';
    VERSION_USAGE       = 'Show the version of this program and exit';
    VERBOSE_USAGE       = 'Add verbosity';
    ARGPAIRS_USAGE      = 'Use pairs of arguments - check sma11-argument-pairs(7)';
    UNDOCUMENTED        = '[REDACTED]';

    OPT_NEED_VAL        = '%s requires a value';
    OPT_NO_VAL_NEEDED   = '%s does not require a value';
    OPT_UNKNOWN         = 'unrecognized option: %s';
    OPT_PAIR_NOT_ENOUGH = 'not enough item for a pair: %d required, got %d';
    OPT_PAIR_NO_SUPPORT = 'GetArgPairs() is called but the program does not support using it. Contact the developer.';
    NO_PROG_ON          = 'This program was compiled with NO_PROG defined. Contact the developer.';

{$define ARGA_VERBOSE :=
    (Long: 'verbose'; Kind: FLAG; Short: 'v'; Help: VERBOSE_USAGE)
}
{$define ARGA_USE_PAIRS :=
    (Long: 'use-pairs'; Kind: FLAG; Short: #0; Help: ARGPAIRS_USAGE)
}
{$define ARGA_SUFFIX :=
    (Long: 'help';    Kind: FLAG; Short: 'h'; Help: HELP_USAGE),
    (Long: 'version'; Kind: FLAG; Short: 'V'; Help: VERSION_USAGE),
    (Long: '';        Kind: FLAG; Short: #0; Help: '')
}

{$ifndef NO_PROG}
    {$I config.inc}
    {$if defined(ALLOW_PAIRS) and defined(PAIR_NUM)}
        {$if PAIR_NUM < 2}
            {$fatal PAIR_NUM is BELOW TWO!}
        {$endif}
    {$endif}
{$endif}

function TOption.IsEmpty: bool;
begin
    Result := (Short = #0) and (Long = '') and (Help = '');
end;

procedure TOption.WriteFullHelpMessage;
begin
    if IsEmpty then
        return;

    if Help = '' then
        Help := UNDOCUMENTED;

    if (Short <> '') or (Short <> #0) then
        write(OutputFile^, '-' + Short + ' ');

    if Long <> '' then
        write(OutputFile^, '--' + Long);

    if Kind <> FLAG then
    begin
        if Long <> '' then
            write(OutputFile^, '  ');

        if ValParam = '' then
            ValParam := 'VALUE';

        write(OutputFile^, ValParam);

        if defaultVal <> '' then
            write(OutputFile^, ' = ' + defaultVal);
    end;

    writeln(OutputFile^, CRNL + #9 + Help);
end;

procedure ShowHelp(to_stdout: bool);
{$ifndef NO_PROG}
    procedure onARGAIter(opt: TOption);
    begin
        opt.WriteFullHelpMessage;
    end;
begin
    if to_stdout then
        OutputFile := @stdout
    else
        OutputFile := @stderr;

    writeln(OutputFile^, PROGRAM_DESC);

    specialize ArrayForEach<TOption>(ARGA, @onARGAIter);

    {$ifdef HAS_BONUS_HELP}
    writeln(OutputFile^, PROGRAM_BONUS_HELP);
    {$endif}
end;
{$else}
begin
    FatalAndTerminate(1, NO_PROG_ON);
end;
{$endif}
