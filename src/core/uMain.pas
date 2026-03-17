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
  uTranslateProcessor, uJSonProcessor;

constructor TMain.Create;
begin
  FProject := TProject.Open( TCommandLine.GetInstance.ProjectFile );
end;

destructor TMain.Destroy;
begin
  FreeAndNil( FProject );

  inherited;
end;

procedure TMain.ExportExcel;
begin
  var LXlsProcessor := TXlsProcessor.Create;
  LXlsProcessor.Generate( FProject.Dictionnary, FProject.ExcelFileName, FProject.Languages, FProject.DefaultLanguage );
end;

procedure TMain.Generate;
begin
  var LJSonProcessor:=TJSonProcessor.Create;
  LJSonProcessor.Generate(FProject.Languages, FProject.ExcelFileName, FProject.DestinationFolder)
end;

procedure TMain.Scan;
begin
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
end;

procedure TMain.Translate;
begin
  var LTranslateProcessor := TTranslateProcessor.Create;
  LTranslateProcessor.TranslateFile( FProject.ExcelFileName, FProject.Languages, FProject.DefaultLanguage, FProject.DeepLUrl,
    FProject.DeepLKey );
end;

end.

