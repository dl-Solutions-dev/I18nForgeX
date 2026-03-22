unit uConfig;

interface

uses
  System.Classes,
  System.JSON,
  System.SysUtils;

type
  TConfig = class
  private
    FLanguageCode: string;
    FLanguagesList: string;

    class var FInstance: TConfig;

    function GetLanguagesList: string;
    function GetConfigFileName: string;
    procedure LoadConfig;
    procedure SetCodeLangue( const Value: string );
  public
    constructor Create;
    destructor Destroy; override;

    class constructor Create;
    class destructor Destroy;

    class function GetInstance: TConfig;

    property LanguageCode: string read FLanguageCode write SetCodeLangue;
    property LanguagesList: string read GetLanguagesList;
  end;

implementation

uses
  System.IOUtils,
  System.Zip;

const
  JSON_FILE: string = 'Config.json';
  DEFAULT_LANGUAGE: string = 'en';

  { TConfig }

class constructor TConfig.Create;
begin
  FInstance := nil;
end;

constructor TConfig.Create;
begin
  FLanguagesList := '';
end;

class destructor TConfig.Destroy;
begin
  if ( Assigned( FInstance ) ) then
  begin
    FreeAndNil( FInstance );
  end;
end;

destructor TConfig.Destroy;
begin
  FLanguagesList := '';
end;

function TConfig.GetConfigFileName: string;
begin
  Result := TPath.Combine(
    TPath.GetHomePath,
    'i18nForgeXManager'
    );

  // Créer le répertoire s'il n'existe pas
  if not TDirectory.Exists( Result ) then
    TDirectory.CreateDirectory( Result );

  Result := TPath.Combine( Result, 'config.i18x' );
end;

class function TConfig.GetInstance: TConfig;
begin
  if not ( Assigned( FInstance ) ) then
  begin
    FInstance := TConfig.Create;
    FInstance.LoadConfig;
  end;

  Result := FInstance;
end;

function TConfig.GetLanguagesList: string;
var
  LValue: string;
  LZipHeader: TZipHeader;
begin
  if ( FLanguagesList = '' ) then
  begin
    var LZipFile := TZipFile.Create;
    try
      LZipFile.Open( GetConfigFileName, TZipMode.zmRead );

      if ( LZipFile.IndexOf( 'lang/' + FLanguageCode + '.json' ) >= 0 ) then
      begin
        var LStream := TStream.Create;
        var lStrings := TStringList.Create;

        try
          LZipFile.Read( 'lang/' + FLanguageCode + '.json', LStream, LZipHeader );

          LStream.Position := 0;
          LStrings.LoadFromStream( LStream, TEncoding.UTF8 );
          FLanguagesList := lStrings.Text;
        finally
          FreeAndNil( LStream );
          FreeAndNil( lStrings );
        end;
      end;
    finally
      FreeAndNil( LZipFile );
    end;
  end;

  Result := FLanguagesList;
end;

procedure TConfig.LoadConfig;
var
  LValue: string;
  LZipHeader: TZipHeader;
begin
  var LStrings := TStringList.Create;
  var LZipFile := TZipFile.Create;
  try
    LZipFile.Open( GetConfigFileName, TZipMode.zmRead );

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
        if not ( LJSONObject.TryGetValue<string>( 'LanguageCode', LValue ) ) then
        begin
          LValue := 'en';
        end;

        FInstance.LanguageCode := LValue;
      finally
        LJSONObject.Free;
      end;
    end;
  finally
    FreeAndNil( LZipFile );
    FreeAndNil( LStrings );
  end;
end;

procedure TConfig.SetCodeLangue( const Value: string );
begin
  FLanguageCode := Value;
  FLanguagesList := '';
end;

end.

