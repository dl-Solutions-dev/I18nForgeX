unit uJSonProcessor;

interface

uses
  System.Classes,
  System.SysUtils;

type
  TJSonProcessor = class
  public
    procedure Generate( aLanguages: TArray<string>; aXlsFile, aOutputFolder: string );
  end;

implementation

uses
  System.JSON,
  System.IOUtils,
  Office4D.Excel;

{ TJSonProcessor }

procedure TJSonProcessor.Generate( aLanguages: TArray<string>; aXlsFile, aOutputFolder: string );
begin
  var LWorkbook := TExcelWorkbookFactory.Create;

  if FileExists( aXlsFile ) then
  begin
    LWorkbook.LoadFromFile( aXlsFile );

    for var i := 0 to High( aLanguages ) do
    begin
      var LDatasheet := LWorkbook.GetSheetByName( aLanguages[ i ] );

      var LJSon := TJSONObject.Create;
      try
        var j := 2;
        while ( LDatasheet.Cell[ 'A' + j.ToString ].AsString <> '' ) do
        begin
          LJSon.AddPair( LDatasheet.Cell[ 'A' + j.ToString ].AsString, LDatasheet.Cell[ 'B' + j.ToString ].AsString );

          Inc( j );
        end;

        ForceDirectories( aOutputFolder );

        TFile.WriteAllText( TPath.Combine( aOutputFolder, aLanguages[ i ] + '.json' ), LJSon.ToJSON, TEncoding.UTF8 );
      finally
        FreeAndNil( LJSon );
      end;
    end;
  end;
end;

end.

