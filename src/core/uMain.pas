unit uMain;

interface

uses
  System.Classes,
  System.SysUtils,
  UProject;

type
  TMain = class
  private
    FProject: TProject;
  public
    constructor Create;
    destructor Destroy; override;

    procedure Scan;
    procedure ExportExcel;
    procedure Translate;
    procedure Generate;
  end;

implementation

{ TMain }

uses
  System.IOUtils,
  CommandLine,
  uHTMLProcessor,
  uXlsProcessor,
  uTranslateProcessor,
  uJSonProcessor,
  common.Logging;

constructor TMain.Create;
begin
  FProject := TProject.Open( TCommandLine.GetInstance.ProjectFile );

  InitializeTrace( trInformation, FProject.LogsFolder, 'i18nForceX', '', TCommandLine.GetInstance.ModeExecution );
end;

destructor TMain.Destroy;
begin
  FreeAndNil( FProject );

  inherited;
end;

procedure TMain.ExportExcel;
begin
  StartGroupLog( 'Excel Exportation' );

  var LXlsProcessor := TXlsProcessor.Create;
  LXlsProcessor.Generate( FProject.Dictionnary, FProject.ExcelFileName, FProject.Languages, FProject.DefaultLanguage );

  EndGroupLog( 'Excel Exportation' );
end;

procedure TMain.Generate;
begin
  StartGroupLog( 'i18n Files generation' );

  var LJSonProcessor := TJSonProcessor.Create;
  LJSonProcessor.Generate( FProject.Languages, FProject.ExcelFileName, FProject.DestinationFolder );

  EndGroupLog( 'i18n Files generation' );
end;

procedure TMain.Scan;
begin
  StartGroupLog( 'HTML scan' );

  var LKeysList := TStringList.Create;

  var LFiles := TDirectory.GetFiles(
    FProject.SourceFolder,
    '*.html',
    TSearchOption.soAllDirectories
    );

  for var LFileName in LFiles do
  begin
    var LHTMLProcessor := THTMLProcessor.Create;
    try
      var LKeysInFile := LHTMLProcessor.ExtractAttributes( LFileName );
      LKeysList.AddStrings( LKeysInFile );
      FreeAndNil( LKeysInFile );
    finally
      FreeAndNil( LHTMLProcessor );
    end;
  end;

  FProject.Dictionnary.EmptyDataSet;

  for var i := 0 to LKeysList.Count - 1 do
  begin
    FProject.Dictionnary.AppendRecord( [ LKeysList.Names[ i ], LKeysList.ValueFromIndex[ i ] ] );
  end;

  FProject.SaveDictionnary;

  EndGroupLog( 'HTML scan' );
end;

procedure TMain.Translate;
begin
  StartGroupLog( 'Translation' );

  var LTranslateProcessor := TTranslateProcessor.Create;
  LTranslateProcessor.TranslateFile( FProject.ExcelFileName, FProject.Languages, FProject.DefaultLanguage, FProject.DeepLUrl,
    FProject.DeepLKey );

  EndGroupLog( 'Translation' );
end;

end.

