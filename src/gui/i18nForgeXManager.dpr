program i18nForgeXManager;

uses
  System.StartUpCopy,
  FMX.Forms,
  FMX.Skia,
  UfrmMain in 'UfrmMain.pas' {frmMain},
  uConfig in '..\core\uConfig.pas',
  UProject in '..\core\UProject.pas',
  UConsts in '..\core\UConsts.pas',
  uHTMLProcessor in '..\core\uHTMLProcessor.pas',
  uJSonProcessor in '..\core\uJSonProcessor.pas',
  uLang in '..\core\uLang.pas',
  uMain in '..\core\uMain.pas',
  uXlsProcessor in '..\core\uXlsProcessor.pas',
  uTranslateProcessor in '..\core\uTranslateProcessor.pas';

{$R *.res}

begin
  GlobalUseSkia := True;
  Application.Initialize;
  Application.CreateForm(TfrmMain, frmMain);
  Application.Run;
end.
