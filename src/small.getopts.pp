unit small.getopts;

interface
{$I getopts.inc}

implementation

{$ifdef NO_PROG}
    {$I getopts/noprog.pp}
{$else}
    {$I getopts/impl.pp}
{$endif}

end.
