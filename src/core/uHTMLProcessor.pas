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
  UHTMLparse,
  Common.Logging;

{ THTMLProcessor }

function THTMLProcessor.ExtractAttributes( aSourceFile: string ): TStringList;
begin
  AddTrace( trInformation, 'Attributes extraction for file ' + aSourceFile );

  Result := TStringList.Create;

  var LDom := THTMLdom.Create( aSourceFile );
  try
    LDom.ParseHTMLstring;
    var LElements := THTMLelementList.Create;

    LDom.selectElements( 'data-i18n', '*', False, LElements );

    var LCount := 0;

    // Parcourir tous les éléments ayant data-i18n
    for var i := 0 to LElements.Count - 1 do
    begin
      if ( THTMLelement( LElements[ i ] ).attributes.Values[ 'data-i18n' ] <> '' ) then
      begin
        AddTrace( trInformation, THTMLelement( LElements[ i ] ).attributes.Values[ 'data-i18n' ] + ' -> ' + THTMLelement(
          LElements[ i ] ).children[ 0 ].ownText);

        Inc( LCount );

        Result.Values[ THTMLelement( LElements[ i ] ).attributes.Values[ 'data-i18n' ] ] := THTMLelement( LElements[ i ]
          ).children[ 0 ].ownText;
        // UTF8ToString( LElements[ i ].children[ 0 ].ownText );
      end;
    end;

    AddTrace( trInformation, 'Nb éléments extraits : ' + LCount.ToString );
  finally
    LDom.Free;
  end;
end;

end.

