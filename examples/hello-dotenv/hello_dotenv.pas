program hello_dotenv;

{$mode objfpc}{$H+}{$J-}

uses
  DotEnv;

var
  Env: TDotEnv;
begin
  Env := TDotEnv.Create;
  try
    Env.LoadRequired('.env');

    Env.ValidateSchemaRequired([
      TDotEnvSchemaItem.Create('APP_NAME'),
      TDotEnvSchemaItem.Create('APP_PORT', dvkInteger),
      TDotEnvSchemaItem.Create('APP_DEBUG', dvkBoolean)
    ]);

    WriteLn('Hello from ', Env.GetRequired('APP_NAME'), '!');
    WriteLn('Port: ', Env.GetIntRequired('APP_PORT'));
    WriteLn('Debug: ', Env.GetBoolRequired('APP_DEBUG'));
  except
    on E: EDotEnvException do
    begin
      WriteLn(StdErr, E.Message);
      Halt(1);
    end;
  end;
end.
