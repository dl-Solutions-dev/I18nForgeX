unit UProject;

interface

uses
  System.Classes,
  System.SysUtils,
  System.Zip,
  FireDAC.Stan.Intf,
  //  FireDAC.Stan.Option,
  //  FireDAC.Stan.Param,
  //  FireDAC.Stan.Error,
  //  FireDAC.DatS,
  //  FireDAC.Phys.Intf,
  //  FireDAC.DApt.Intf,
  Data.DB,
  //  FireDAC.Comp.DataSet,
  FireDAC.Comp.Client;

type
  TProject = class
  private
    FLanguages: TArray<string>;
    FDefaultLanguage: string;
    FSourceFolder: string;
    FDictionnary: TFDMemTable;
    FFileName: string;
    FExcelFileName: string;
    FDeepLUrl: string;
    FDeepLKey: string;
    FDestinationFolder: string;
    FLogsFolder: string;
    FProjectName: string;

    procedure SetLanguages( const Value: TArray<string> );
    procedure SetDefaultLanguage( const Value: string );
    procedure SetSourceFolder( const Value: string );
    procedure SetDictionnary( const Value: TFDMemTable );
    procedure SetFileName( const Value: string );
    procedure SetExcelFileName( const Value: string );
    procedure SetDeepLKey( const Value: string );
    procedure SetDeepLUrl( const Value: string );
    procedure SetDestinationFolder(const Value: string);
    procedure SetLogsFolder(const Value: string);
    procedure SetProjectName(const Value: string);
  public
    constructor Create;
    destructor Destroy; override;

    class function Open( aFileName: string ): TProject;

    procedure AddLanguage( aLanguage: string );
    procedure SaveDictionnary;

    property ProjectName:string read FProjectName write SetProjectName;
    property Languages: TArray<string> read FLanguages write SetLanguages;
    property DefaultLanguage: string read FDefaultLanguage write SetDefaultLanguage;
    property LogsFolder:string read FLogsFolder write SetLogsFolder;
    property SourceFolder: string read FSourceFolder write SetSourceFolder;
    property DestinationFolder:string read FDestinationFolder write SetDestinationFolder;
    property Dictionnary: TFDMemTable read FDictionnary write SetDictionnary;
    property FileName: string read FFileName write SetFileName;
    property ExcelFileName: string read FExcelFileName write SetExcelFileName;
    property DeepLUrl: string read FDeepLUrl write SetDeepLUrl;
    property DeepLKey: string read FDeepLKey write SetDeepLKey;
  end;

implementation

uses
  System.JSON,
  System.Generics.Collections,
  FireDAC.Stan.StorageJSON;

const
  JSON_FILE: string = 'Config.json';
  DICTIONNARY_FILE: string = 'Dicionnary.dat';

function MemoryStreamToString( M: TMemoryStream ): string;
begin
  SetString( Result, PChar( M.Memory ), M.Size div SizeOf( Char ) );
end;

{ TProject }

procedure TProject.AddLanguage( aLanguage: string );
begin
  if not ( TArray.Contains<string>( FLanguages, aLanguage ) ) then
  begin
    SetLength( FLanguages, Length( FLanguages ) + 1 );
    FLanguages[ High( FLanguages ) ] := aLanguage;
  end;
end;

constructor TProject.Create;
begin
  SetLength( FLanguages, 0 );

  FDictionnary := TFDMemTable.Create( nil );
  FDictionnary.FieldDefs.Add( 'i18nTag', ftString, 500 );
  FDictionnary.FieldDefs.Add( 'Label', ftMemo );

  FDictionnary.CreateDataSet;
  FDictionnary.Open;
end;

destructor TProject.Destroy;
begin
  FreeAndNil( FDictionnary );

  inherited;
end;

class function TProject.Open( aFileName: string ): TProject;
var
  LLanguages: TJSONArray;
  LValue: string;
begin
  Result := TProject.Create;

  if FileExists( aFileName ) then
  begin
    Result.FileName := aFileName;

    var LZipFile := TZipFile.Create;
    var LStrings := TStringList.Create;

    var LZipHeader: TZipHeader;
    try
      LZipFile.Open( aFileName, TZipMode.zmRead );

      if ( LZipFile.IndexOf( JSON_FILE ) >= 0 ) then
      begin
        var LStream := TStream.Create;
        try
          LZipFile.Read( JSON_FILE, LStream, LZipHeader );

          LStream.Position := 0;
          LStrings.LoadFromStream( LStream );
        finally
          FreeAndNil( LStream );
        end;

        var LJSONObject := ( TJSONObject.ParseJSONValue( LStrings.Text ) as TJSONObject );
        try
          if not ( LJSONObject.TryGetValue<string>( 'defaultLanguage', LValue ) ) then
          begin
            LValue := 'en';
          end;
          Result.DefaultLanguage := LValue;

          if not ( LJSONObject.TryGetValue<string>( 'sourceFolder', LValue ) ) then
          begin
            LValue := '.';
          end;
          Result.SourceFolder := LValue;

          if not ( LJSONObject.TryGetValue<string>( 'outputFolder', LValue ) ) then
          begin
            LValue := '.';
          end;
          Result.DestinationFolder := LValue;

          if not ( LJSONObject.TryGetValue<string>( 'logsFolder', LValue ) ) then
          begin
            LValue := '.';
          end;
          Result.LogsFolder := LValue;

          if not ( LJSONObject.TryGetValue<string>( 'excelFile', LValue ) ) then
          begin
            LValue := '.';
          end;
          Result.ExcelFileName := LValue;

          if not ( LJSONObject.TryGetValue<string>( 'deeplhost', LValue ) ) then
          begin
            LValue := '.';
          end;
          Result.DeepLUrl := LValue;

          if not ( LJSONObject.TryGetValue<string>( 'deeplApiKey', LValue ) ) then
          begin
            LValue := '.';
          end;
          Result.DeepLKey := LValue;

          if LJSONObject.TryGetValue<TJSONArray>( 'languages', LLanguages ) then
          begin
            for var i := 0 to LLanguages.Count - 1 do
            begin
              Result.AddLanguage( LLanguages.Items[ i ].Value );
            end;
          end;
        finally
          LJSONObject.Free;
        end;
      end
      else
      begin
        raise Exception.Create( 'Fichier projet incorrect.' );
      end;

      if ( LZipFile.IndexOf( DICTIONNARY_FILE ) >= 0 ) then
      begin
        var LStream := TStream.Create;
        try
          LZipFile.Read( DICTIONNARY_FILE, LStream, LZipHeader );

          LStream.Position := 0;
          Result.Dictionnary.LoadFromStream( LStream, TFDStorageFormat.sfJSON );
        finally
          FreeAndNil( LStream );
        end;

        try

        finally
          FreeAndNil( LStream );
        end;
      end
      else
      begin

      end;
    finally
      FreeAndNil( LZipFile );
      FreeAndNil( LStrings );
    end;
  end;
end;

procedure TProject.SaveDictionnary;
var
  LStream: TStream;
begin
  var LZipFile := TZipFile.Create;

  var LZipHeader: TZipHeader;
  try
    LZipFile.Open( FFileName, TZipMode.zmReadWrite );

    if ( LZipFile.IndexOf( DICTIONNARY_FILE ) >= 0 ) then
    begin
      LZipFile.Delete( DICTIONNARY_FILE );
    end;

    LStream := TMemoryStream.Create;
    try
      FDictionnary.SaveToStream( LStream, TFDStorageFormat.sfJSON );

      LStream.Position := 0;

      LZipFile.Add( LStream, DICTIONNARY_FILE );
      LZipFile.Close;
    finally
      FreeAndNil( LStream );
    end;
  finally
    FreeAndNil( LZipFile );
  end;
end;

procedure TProject.SetDeepLKey( const Value: string );
begin
  FDeepLKey := Value;
end;

procedure TProject.SetDeepLUrl( const Value: string );
begin
  FDeepLUrl := Value;
end;

procedure TProject.SetDefaultLanguage( const Value: string );
begin
  FDefaultLanguage := Value;
end;

procedure TProject.SetDestinationFolder(const Value: string);
begin
  FDestinationFolder := Value;
end;

procedure TProject.SetDictionnary( const Value: TFDMemTable );
begin
  FDictionnary := Value;
end;

procedure TProject.SetExcelFileName( const Value: string );
begin
  FExcelFileName := Value;
end;

procedure TProject.SetFileName( const Value: string );
begin
  FFileName := Value;
end;

procedure TProject.SetLanguages( const Value: TArray<string> );
begin
  FLanguages := Value;
end;

procedure TProject.SetLogsFolder(const Value: string);
begin
  FLogsFolder := Value;
end;

procedure TProject.SetProjectName(const Value: string);
begin
  FProjectName := Value;
end;

procedure TProject.SetSourceFolder( const Value: string );
begin
  FSourceFolder := Value;
end;

end.

