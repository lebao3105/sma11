program tester;

uses
    small.i18n,
    small.getopts,

{$ifdef FPCTEST}
    TestRegistry,
    fpcunitreport,
    fpcunit,
    JUnitTestReport,
    LaTeXTestReport,
    PlainTestReport,
    XMLTestReport,
{$else}
    TextTestRunner,
    TestFramework,
    TestFrameworkIfaces,
{$endif}
    base,
    arrays,
    sysutils
    ;

type
    TTestCls = {$ifdef FPCTEST}TTestCaseClass{$else}ITestCase{$endif};

{$ifdef FPCTEST}
var resultWriter: TCustomResultsWriter;
    outFile: string;
{$endif}

procedure NameHandler(const name: string);
var suite: TTestCls;
begin
    case name of
        'all': begin
            NameHandler('base');
            NameHandler('arrays');
            return;
        end;
        'base': suite := TBaseTest{$ifndef FPCTEST}.Suite{$endif};
        'arrays': suite := TArraysTest{$ifndef FPCTEST}.Suite{$endif};
    end;
    RegisterTest(suite);
end;

procedure OptionHandler(const found: char);
begin
    case found of
        'n': NameHandler(OptArg);
        {$ifdef FPCTEST}
        'f': case OptArg.ToLower of
            '', 'junit': resultWriter := TJUnitResultsWriter.Create(nil);
            'xml': resultWriter := TXMLResultsWriter.Create(nil);
            'latex': resultWriter := TLaTeXResultsWriter.Create(nil);
            'plain': resultWriter := TPlainResultsWriter.Create(nil);
            else
                raise Exception.Create(
                    'Invalid argument - expected one of junit, xml, latex, plain.' +
                    ' (Not case-sensitive) - got ' + OptArg
                );
        end;
        'o': outFile := OptArg;
        {$endif}
    end;
end;

{$ifdef FPCTEST}
var result: TTestResult;
{$endif}

begin
    if ParamCount = 0 then
        NameHandler('all')
    else begin
        small.getopts.OptCharHandler := @OptionHandler;
        small.getopts.GetOpt;
    end;

    {$ifdef FPCTEST}
    if GetTestRegistry.CountTestCases = 0 then
        NameHandler('all');
    
    if not Assigned(resultWriter) then
        resultWriter := TJUnitResultsWriter.Create(nil);

    result := TTestResult.Create;
    resultWriter.FileName := outFile;
    result.AddListener(resultWriter);

    GetTestRegistry.Run(result);

    resultWriter.WriteResult(result);
    resultWriter.Free;

    result.Free;
    {$else}
    if Assigned(RegisteredTests) and (RegisteredTests.CountTestCases = 0) then
        NameHandler('all');
    RunRegisteredTests;
    {$endif}
end.
