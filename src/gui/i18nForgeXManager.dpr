program i18nForgeXManager;

uses
  System.StartUpCopy,
  FMX.Forms,
  FMX.Skia,
  UMain in 'UMain.pas' {frmMain},
  uLang in '..\core\uLang.pas',
  uConfig in '..\core\uConfig.pas',
  UProject in '..\core\UProject.pas';

{$R *.res}

begin
  GlobalUseSkia := True;
  Application.Initialize;
  Application.CreateForm(TfrmMain, frmMain);
  Application.Run;
end.
