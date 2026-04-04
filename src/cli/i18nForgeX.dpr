program i18nForgeX;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  System.SysUtils,
  CommandLine in 'CommandLine.pas',
  UProject in '..\core\UProject.pas',
  uHTMLProcessor in '..\core\uHTMLProcessor.pas',
  uMain in '..\core\uMain.pas',
  uXlsProcessor in '..\core\uXlsProcessor.pas',
  uTranslateProcessor in '..\core\uTranslateProcessor.pas',
  uJSonProcessor in '..\core\uJSonProcessor.pas',
  Common.Logging,
  UConsts in '..\core\UConsts.pas';

begin
  try
    if ( TCommandLine.GetInstance.Ok ) then
    begin
      var LProject := TProject.Open( TCommandLine.GetInstance.ProjectFile );
      if Assigned( LProject ) then
      begin
        var LMain := TMain.Create( LProject, TCommandLine.GetInstance.ModeExecution );

        try
          case TCommandLine.GetInstance.Action of
            actScan:
              begin
                LMain.Scan;
              end;

            actExportExcel:
              begin
                LMain.ExportExcel;
              end;

            actTranslate:
              begin
                LMain.Translate;
              end;

            actBuildJson:
              begin
                LMain.Generate;
              end;
          end;
        finally
          FreeAndNil( LMain );
        end;
      end;
    end;
  except
    on E: Exception do
    begin
      Writeln( E.ClassName, ': ', E.Message );

      ExitCode := 1;
    end;
  end;
end.

