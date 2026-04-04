unit uMain;

interface

uses
  System.Classes,
  System.SysUtils,
  Common.Logging,
  UProject;

type
  TMain = class
  private
    FProject: TProject;
  public
    constructor Create( aProject: TProject; aModeExecution: TModesExecution );
    destructor Destroy; override;

    function Scan: Boolean;
    function ExportExcel: Boolean;
    function Translate: Boolean;
    function Generate: Boolean;
  end;

implementation

{ TMain }

uses
  System.IOUtils,
  uHTMLProcessor,
  uXlsProcessor,
  uTranslateProcessor,
  uJSonProcessor;

constructor TMain.Create( aProject: TProject; aModeExecution: TModesExecution );
begin
  FProject := aProject;

//  InitializeTrace( trInformation, FProject.LogsFolder, 'i18nForceX', '', aModeExecution );
end;

destructor TMain.Destroy;
begin
  FreeAndNil( FProject );

  inherited;
end;

function TMain.ExportExcel: Boolean;
begin
  Result := True;

  StartGroupLog( 'Excel Exportation' );

  var LXlsProcessor := TXlsProcessor.Create;
  try
    LXlsProcessor.Generate( FProject.Dictionnary, FProject.ExcelFileName, FProject.Languages, FProject.DefaultLanguage );
    FreeAndNil( LXlsProcessor );
  except
    on e: Exception do
    begin
      Result := False;
      AddTrace( trErreur, 'Excel exportation error ' + e.Message );
      FreeAndNil( LXlsProcessor );
    end;
  end;

  EndGroupLog( 'Excel Exportation' );
end;

function TMain.Generate: Boolean;
begin
  Result := True;

  StartGroupLog( 'i18n Files generation' );

  var LJSonProcessor := TJSonProcessor.Create;
  try
    LJSonProcessor.Generate( FProject.Languages, FProject.ExcelFileName, FProject.DestinationFolder );

    FreeAndNil( LJSonProcessor );
  except
    on e: Exception do
    begin
      Result := False;
      AddTrace( trErreur, 'Generation error : ' + e.Message );
      FreeAndNil( LJSonProcessor );
    end;
  end;

  EndGroupLog( 'i18n Files generation' );
end;

function TMain.Scan: Boolean;
begin
  Result := True;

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
      FreeAndNil( LHTMLProcessor );
    except
      on e: Exception do
      begin
        Result := False;
        AddTrace( trErreur, 'Scan error : ' + e.Message );
        FreeAndNil( LHTMLProcessor );
      end;
    end;
  end;

  try
    FProject.Dictionnary.EmptyDataSet;

    for var i := 0 to LKeysList.Count - 1 do
    begin
      FProject.Dictionnary.AppendRecord( [ LKeysList.Names[ i ], LKeysList.ValueFromIndex[ i ] ] );
    end;

    FProject.SaveDictionnary;
  except
    on e: Exception do
    begin
      Result := False;
      AddTrace( trErreur, 'Create dictionnary error : ' + e.Message );
    end;
  end;

  EndGroupLog( 'HTML scan' );
end;

function TMain.Translate: Boolean;
begin
  Result := True;

  StartGroupLog( 'Translation' );

  var LTranslateProcessor := TTranslateProcessor.Create;
  try
    LTranslateProcessor.TranslateFile( FProject.ExcelFileName, FProject.Languages, FProject.DefaultLanguage, FProject.DeepLUrl,
      FProject.DeepLKey );

    FreeAndNil( LTranslateProcessor );
  except
    on e: Exception do
    begin
      Result := False;
      AddTrace( trErreur, 'Translation error ' + e.Message );
      FreeAndNil( LTranslateProcessor );
    end;
  end;

  EndGroupLog( 'Translation' );
end;

end.

