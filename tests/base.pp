unit base;

interface

uses TestClass;

type
    TBaseTest = class(TCase)
    published
        procedure TestResult;
        procedure TestOptional;
    end;

    TUserType = class
        Value: string;

        constructor Create(v: string);
    end;

    PUserType = ^TUserType;

implementation

uses small.base, sysutils;

constructor TUserType.Create(v: string);
begin
    Value := v;
end;

procedure TBaseTest.TestResult;
var RNumberic: specialize TResult<int, string>;
    num: int;
begin
    RNumberic := 1 + 1;
    Check(RNumberic.IsOK, NOT_OK_RESULT);
    CheckEquals(RNumberic.GetOK, 2);

    try
        num := 0;
        RNumberic := 1 div num;
    except on E: Exception do
        begin
            RNumberic := E.Message;
            Check(RNumberic.IsError);
            CheckEquals(RNumberic.GetError, E.Message);
        end;
    end;
end;

procedure TBaseTest.TestOptional;
var OString: specialize TOptional<TUserType>;
    str: string;
begin
    OString := Default(specialize TOptional<TUserType>);
    Check(not OString.HasValue, 'OString should have nothing right now');

    OString := TUserType.Create('This is a string');
    Check(OString.HasValue, 'OString should contain a string right now');
    str := TUserType(OString).Value;
    CheckEquals(str, 'This is a string');

    OString.Clear;
    Check(not OString.HasValue, 'OString''s content should be removed by now');
end;

end.
