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

    procedure MarkAsUnUsed( aLanguages: TArray<string> );
  public
    procedure Generate( aDictionnary: TFDMemTable; aXlsFile: string; aLanguages: TArray<string>; aDefaultLanguage: string );
  end;

implementation

{ TXlsProcessor }

uses
  UConsts,
  Common.Logging;

procedure TXlsProcessor.Generate( aDictionnary: TFDMemTable; aXlsFile: string;
  aLanguages: TArray<string>; aDefaultLanguage: string );
begin
  FWorkbook := TExcelWorkbookFactory.Create;

  if FileExists( aXlsFile ) then
  begin
    FWorkbook.LoadFromFile( aXlsFile );

    MarkAsUnUsed( aLanguages );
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
            AddTrace( trInformation, 'New translation : ' + LSheet.Cell[ 'A' + LLigne.ToString ].AsString );

            LSheet.Cell[ 'B' + LLigne.ToString ].AsString := aDictionnary.FieldByName( 'Label' ).AsString;
            LSheet.Cell[ 'C' + LLigne.ToString ].AsString := 'N';
          end
          else if ( LSheet.Cell[ 'B' + LLigne.ToString ].AsString <> aDictionnary.FieldByName( 'Label' ).AsString ) then
          begin
            AddTrace( trInformation, 'Update translation : ' + LSheet.Cell[ 'A' + LLigne.ToString ].AsString );

            LSheet.Cell[ 'B' + LLigne.ToString ].AsString := aDictionnary.FieldByName( 'Label' ).AsString;
            LSheet.Cell[ 'C' + LLigne.ToString ].AsString := 'U';
          end
          else
          begin
            LSheet.Cell[ 'C' + LLigne.ToString ].AsString := ' ';
          end;
        end;
      end
      else
      begin
        LSheet.Cell[ 'C' + LLigne.ToString ].AsString := ' ';
      end;
    end;

    aDictionnary.Next;
  end;

  var LSheet := FWorkbook.GetSheetByName( aDefaultLanguage );
  var LLigne := 2;
  var LNewValues: TArray<string>;
  var LUpdatedValues: TArray<string>;
  var LNotUsedValues: TArray<string>;

  while ( LSheet.Cell[ 'A' + LLigne.ToString ].AsString <> '' ) do
  begin
    if ( LSheet.Cell[ 'C' + LLigne.ToString ].AsString = NEW_VALUE ) then
    begin
      SetLength( LNewValues, Length( LNewValues ) + 1 );
      LNewValues[ High( LNewValues ) ] := LSheet.Cell[ 'A' + LLigne.ToString ].AsString;
    end;

    if ( LSheet.Cell[ 'C' + LLigne.ToString ].AsString = UPDATED_VALUE ) then
    begin
      SetLength( LUpdatedValues, Length( LUpdatedValues ) + 1 );
      LUpdatedValues[ High( LUpdatedValues ) ] := LSheet.Cell[ 'A' + LLigne.ToString ].AsString;
    end;

    if ( LSheet.Cell[ 'C' + LLigne.ToString ].AsString = NOT_USED ) then
    begin
      SetLength( LNotUsedValues, Length( LNotUsedValues ) + 1 );
      LNotUsedValues[ High( LNotUsedValues ) ] := LSheet.Cell[ 'A' + LLigne.ToString ].AsString;
    end;

    Inc( LLigne );
  end;

  AddTrace( trInformation, '' );
  AddTrace( trInformation, '--------------------' );
  AddTrace( trInformation, 'Summary' );
  AddTrace( trInformation, '' );

  if ( Length( LNewValues ) > 0 ) then
  begin
    AddTrace( trInformation, 'New values : ' );
    AddTrace( trInformation, '' );

    for var i := 0 to High( LNewValues ) do
    begin
      AddTrace( trInformation, '  ' + LNewValues[ i ] );
    end;
  end;

  AddTrace( trInformation, '' );

  if ( Length( LNewValues ) > 0 ) then
  begin
    AddTrace( trInformation, 'Updated values : ' );
    AddTrace( trInformation, '' );

    for var i := 0 to High( LUpdatedValues ) do
    begin
      AddTrace( trInformation, '  ' + LUpdatedValues[ i ] );
    end;
  end;

  AddTrace( trInformation, '' );

  if ( Length( LNotUsedValues ) > 0 ) then
  begin
    AddTrace( trInformation, 'Not used values : ' );
    AddTrace( trInformation, '' );

    for var i := 0 to High( LNotUsedValues ) do
    begin
      AddTrace( trInformation, '  ' + LNotUsedValues[ i ] );
    end;
  end;

  FWorkbook.SaveToFile( aXlsFile );
end;

procedure TXlsProcessor.MarkAsUnUsed( aLanguages: TArray<string> );
begin
  for var i := 0 to High( aLanguages ) do
  begin
    var LSheet := FWorkbook.GetSheetByName( aLanguages[ i ] );

    if ( Assigned( LSheet ) ) then
    begin
      var LLigne := 2;

      while ( LSheet.Cell[ 'A' + LLigne.ToString ].AsString <> '' ) do
      begin
        LSheet.Cell[ 'C' + LLigne.ToString ].AsString := NOT_USED;

        Inc( LLigne );
      end;
    end;
  end;
end;

end.

