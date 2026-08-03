// Resource strings.
// FPC creates a JSON file in RSJ format, which is used to generate i18n template (.pot)
// which is used to generate i18n translation files (.po) which will be compiled into
// .mo files which are read by RTL's gettext unit in startup which basically replaces
// the texts inside the block by modified ones.
resourcestring
    GREETING_DES            = 'Use TEXT as the greeting message';
    TRADITIONAL_DES         = 'Use traditional greeting message';

    HELLO_WORLD             = 'Hello world!';
    HELLO_WORLD_TRADITIONAL = 'hello world!';

    PROGRAM_DESC            = 'Prints a friendly, customizable greeting.';
    PROGRAM_BONUS_HELP      = 'This is a sample program from Commands-Collection.';
