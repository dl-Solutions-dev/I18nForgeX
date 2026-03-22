unit uTranslateProcessor;

interface

uses
  System.Classes,
  System.SysUtils;

type
  TTranslateProcessor = class
  private
    FUrl: string;

    function Traduire( const aTexte, aLangSource, aLangCible,
      aApiKey: string ): string;
  public
    procedure TranslateFile( aXlsFile: string; aLanguages: TArray<string>; aDefaultLanguage, aAPIHost, aAPIKey: string );
  end;

implementation

uses
  System.Net.HttpClient,
  System.Net.URLClient,
  System.JSON,
  Office4D.Excel,
  Common.Logging,
  UConsts;

{ TTranslateProcessor }

function TTranslateProcessor.Traduire( const aTexte, aLangSource, aLangCible, aApiKey: string ): string;
var
  LResponse: IHTTPResponse;
begin
  Result := '';

  var LClient := THTTPClient.Create;
  var LParams := TStringList.Create;
  try
    // URL selon ton abonnement :
    // Free  : https://api-free.deepl.com/v2/translate
    // Pro   : https://api.deepl.com/v2/translate
    LClient.ContentType := 'application/x-www-form-urlencoded';
    LClient.CustomHeaders[ 'Authorization' ] := 'DeepL-Auth-Key ' + aApiKey;

    LParams.Add( 'text=' + aTexte );
    LParams.Add( 'source_lang=' + aLangSource ); // ex: 'FR'
    LParams.Add( 'target_lang=' + aLangCible ); // ex: 'EN'

    LResponse := LClient.Post(
      FUrl,
      LParams
      );

    if LResponse.StatusCode = 200 then
    begin
      var LJSON := TJSONObject.ParseJSONValue( LResponse.ContentAsString ) as TJSONObject;
      try
        var LTranslations := LJSON.GetValue<TJSONArray>( 'translations' );
        if LTranslations.Count > 0 then
          Result := LTranslations.Items[ 0 ].GetValue<string>( 'text' );
      finally
        LJSON.Free;
      end;
    end
    else
      raise Exception.CreateFmt( 'Erreur API DeepL : %d - %s',
        [ LResponse.StatusCode, LResponse.ContentAsString ] );
  finally
    LClient.Free;
    LParams.Free;
  end;
end;

procedure TTranslateProcessor.TranslateFile( aXlsFile: string;
  aLanguages: TArray<string>; aDefaultLanguage, aAPIHost, aAPIKey: string );
begin
  FUrl := aAPIHost;

  var LWorkbook := TExcelWorkbookFactory.Create;

  if FileExists( aXlsFile ) then
  begin
    LWorkbook.LoadFromFile( aXlsFile );

    var LDefaultLanguageSheet := LWorkbook.GetSheetByName( aDefaultLanguage );

    for var i := 0 to High( aLanguages ) do
    begin
      if ( aLanguages[ i ] <> aDefaultLanguage ) then
      begin
        AddTrace( trInformation, 'Translation for language ' + aLanguages[ i ] );

        var LTranslateSheet := LWorkbook.GetSheetByName( aLanguages[ i ] );

        var j := 2;
        while ( LTranslateSheet.Cell[ 'A' + j.ToString ].AsString <> '' ) do
        begin
          if ( LDefaultLanguageSheet.Cell[ 'C' + j.ToString ].AsString <> 'T' ) and ( LTranslateSheet.Cell[ 'C' + j.ToString
            ].AsString <> 'B' ) and ( LTranslateSheet.Cell[ 'C' + j.ToString ].AsString <> NOT_USED ) then
          begin
            LTranslateSheet.Cell[ 'B' + j.ToString ].AsString := Traduire(
              LDefaultLanguageSheet.Cell[ 'b' + j.ToString ].AsString,
              aDefaultLanguage,
              aLanguages[ i ],
              aAPIKey );

            LTranslateSheet.Cell[ 'C' + j.ToString ].AsString := 'T';

            AddTrace( trInformation, LTranslateSheet.Cell[ 'A' + j.ToString ].AsString + ' -> ' + LTranslateSheet.Cell[ 'B' +
              j.ToString ].AsString )
          end;
          Inc( j );
        end;
      end;
    end;

    var j := 2;
    while ( LDefaultLanguageSheet.Cell[ 'A' + j.ToString ].AsString <> '' ) do
    begin
      LDefaultLanguageSheet.Cell[ 'C' + j.ToString ].AsString := 'T';

      inc( j );
    end;

    LWorkbook.SaveToFile( aXlsFile );
  end
  else
  begin
    raise Exception.Create( 'Fichier non trouvé ' + aXlsFile );
  end;
end;

end.

