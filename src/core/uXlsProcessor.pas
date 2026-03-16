unit uXlsProcessor;

interface

uses
  System.Classes,
  System.SysUtils,
  FireDAC.Comp.Client,
  Data.DB,
  FireDAC.Stan.Intf,
  Office4D.Excel;

type
  TXlsProcessor = class
  private
    FWorkbook: IExcelWorkbook;
    FLanguages: TArray<string>;
    FDefaultLanguage: string;
  public
    procedure Generate( aDictionnary: TFDMemTable; aXlsFile: string; aLanguages: TArray<string>; aDefaultLanguage: string );
  end;

implementation

{ TXlsProcessor }

procedure TXlsProcessor.Generate( aDictionnary: TFDMemTable; aXlsFile: string;
  aLanguages: TArray<string>; aDefaultLanguage: string );
begin
  FWorkbook := TExcelWorkbookFactory.Create;

  if FileExists( aXlsFile ) then
  begin
    FWorkbook.LoadFromFile( aXlsFile );
  end;

  aDictionnary.IndexFieldNames := 'i18nTag';
  aDictionnary.First;

  while not ( aDictionnary.Eof ) do
  begin
    for var i := 0 to High( aLanguages ) do
    begin
      var LSheet := FWorkbook.GetSheetByName( aLanguages[ i ] );
      if not ( Assigned( LSheet ) ) then
      begin
        LSheet := FWorkbook.AddSheet( aLanguages[ i ] );
        LSheet.Cell[ 'A1' ].AsString := 'Key';
        LSheet.Cell[ 'B1' ].AsString := 'Value';
        LSheet.Cell[ 'C1' ].AsString := 'Status';
      end;

      var LLigne := 2;
      while ( LSheet.Cell[ 'A' + LLigne.ToString ].AsString <> '' ) and ( LSheet.Cell[ 'A' + LLigne.ToString ].AsString <>
        aDictionnary.FieldByName( 'i18nTag' ).AsString ) do
      begin
        Inc( LLigne );
      end;

      if ( LSheet.Cell[ 'A' + LLigne.ToString ].AsString = '' ) or ( aLanguages[ i ] = aDefaultLanguage ) then
      begin
        LSheet.Cell[ 'A' + LLigne.ToString ].AsString := aDictionnary.FieldByName( 'i18nTag' ).AsString;

        if ( aLanguages[ i ] = aDefaultLanguage ) then
        begin
          if ( LSheet.Cell[ 'B' + LLigne.ToString ].AsString = '' ) then
          begin
            LSheet.Cell[ 'B' + LLigne.ToString ].AsString := aDictionnary.FieldByName( 'Label' ).AsString;
            LSheet.Cell[ 'C' + LLigne.ToString ].AsString := 'N'
          end
          else if ( LSheet.Cell[ 'B' + LLigne.ToString ].AsString <> aDictionnary.FieldByName( 'Label' ).AsString ) then
          begin
            LSheet.Cell[ 'B' + LLigne.ToString ].AsString := aDictionnary.FieldByName( 'Label' ).AsString;
            LSheet.Cell[ 'C' + LLigne.ToString ].AsString := 'U'
          end;
        end;
      end;
    end;

    aDictionnary.Next;
  end;

  FWorkbook.SaveToFile( aXlsFile );
end;

end.

