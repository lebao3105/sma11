const
    ARGA: array of TOption = (
        (Long: 'name';    Kind: FLAG_WITH_VAL; Short: 'n'; Help: NAME_DES),
        {$ifdef FPCTEST}
        (Long: 'format';  Kind: FLAG_WITH_VAL; Short: 'f'; Help: FORMAT_DES),
        (Long: 'output';  Kind: FLAG_WITH_VAL; Short: 'o'; Help: OUTPUT_DES),
        {$endif}
        ARGA_SUFFIX
    );
