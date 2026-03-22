unit uLang;

interface

uses
  System.Classes,
  System.JSON,
  System.IOUtils,
  System.SysUtils;

type
  TLang = class
  private
    FData: TJSONObject;
    class var FInstance: TLang;
  public
    constructor Create;
    destructor Destroy; override;

    class constructor Create;
    class destructor Destroy;

    class function GetInstance: TLang;

    procedure Load( aTranslation: string );
    function Translate( const aCle: string ): string;
    function TArray( const aCle: string ): TArray<string>;
  end;

implementation

{ TLang }

constructor TLang.Create;
begin
  FData := nil;
end;

class constructor TLang.Create;
begin
  FInstance := nil;
end;

class destructor TLang.Destroy;
begin
  if Assigned( FInstance ) then
  begin
    FreeAndNil( FInstance );
  end;
end;

destructor TLang.Destroy;
begin
  FreeAndNil( FData );
end;

class function TLang.GetInstance: TLang;
begin
  if not ( Assigned( FInstance ) ) then
  begin
    FInstance := TLang.Create;
  end;

  Result := FInstance;
end;

procedure TLang.Load( aTranslation: string );
begin
  FreeAndNil( FData );

  FData := TJSONObject.ParseJSONValue( aTranslation ) as TJSONObject;
end;

function TLang.Translate( const aCle: string ): string;
begin
  Result := aCle;

  if Assigned( FData ) and Assigned( FData.GetValue( aCle ) ) then
  begin
    Result := FData.GetValue( aCle ).Value;
  end;
end;

function TLang.TArray( const aCle: string ): TArray<string>;
begin
  Result := [ ];

  if Assigned( FData ) then
  begin
    var LArray := FData.GetValue( aCle ) as TJSONArray;

    if Assigned( LArray ) then
    begin
      SetLength( Result, LArray.Count );

      for var i := 0 to LArray.Count - 1 do
      begin
        Result[ i ] := LArray.Items[ i ].Value;
      end;
    end;
  end;
end;

end.

