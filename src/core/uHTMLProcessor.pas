unit uHTMLProcessor;

interface

uses
  System.Classes,
  System.SysUtils;

type
  THTMLProcessor = class
  public
    function ExtractAttributes( aSourceFile: string ): TStringList;
  end;

implementation

uses
  System.IOUtils,
  UHTMLparse;

{ THTMLProcessor }

function THTMLProcessor.ExtractAttributes( aSourceFile: string ): TStringList;
begin
  Result := TStringList.Create;

  var LDom := THTMLdom.Create( aSourceFile );
  try
    LDom.ParseHTMLstring;
    var LElements := THTMLelementList.Create;

    LDom.selectElements( 'data-i18n', '*', False, LElements );

    // Parcourir tous les éléments ayant data-i18n
    for var i := 0 to LElements.Count - 1 do
    begin
      if ( LElements[ i ].attributes.Values[ 'data-i18n' ] <> '' ) then
      begin
        Result.Values[ LElements[ i ].attributes.Values[ 'data-i18n' ] ] := LElements[ i ].children[ 0 ].ownText; // UTF8ToString( LElements[ i ].children[ 0 ].ownText );
      end;
    end;
  finally
    LDom.Free;
  end;
end;

end.

