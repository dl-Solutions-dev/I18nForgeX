unit CommandLine;

interface

uses
  System.Classes,
  System.SysUtils,
  Common.Logging;

type
  TActions = ( actNone, actScan, actExportExcel, actTranslate, actBuildJson );

  TCommandLine = class
  private
    FProjectFile: string;
    FErrors: TArray<string>;
    FAction: TActions;
    FModeExecution: TModesExecution;

    class var FInstance: TCommandLine;

    function FindSwitch( aSwitch: string; out aValue: string ): Boolean;

    procedure Help;
    procedure AddError( aError: string );
  public
    constructor Create;
    destructor Destroy; override;

    class constructor Create;
    class destructor Destroy;

    class function GetInstance: TCommandLine;

    function Ok: Boolean;

    property ProjectFile: string read FProjectFile;
    property Action: TActions read FAction;
    property ModeExecution: TModesExecution read FModeExecution;
  end;

implementation

{ TCommandLine }

constructor TCommandLine.Create;
var
  LValue: string;
begin
  var LShowHelp := False;
  SetLength( FErrors, 0 );

  if FindSwitch( '--help', LValue ) then
  begin
    Help;

    Exit;
  end;

  if not ( FindSwitch( '-p', FProjectFile ) ) then
  begin
    AddError( 'Missing parameter : -p (project file)' );

    LShowHelp := True;
  end;

  FAction := actNone;

  if FindSwitch( '--scan', LValue ) then
  begin
    FAction := actScan;
  end;

  if FindSwitch( '--Export-Excel', LValue ) then
  begin
    FAction := actExportExcel;
  end;

  if FindSwitch( '--Tranlate', LValue ) then
  begin
    FAction := actTranslate;
  end;

  if FindSwitch( '--Build-JSon', LValue ) then
  begin
    FAction := actBuildJson;
  end;

  if ( FAction = actNone ) then
  begin
    AddError( 'missing action name' );

    LShowHelp := True;
  end;

  FModeExecution := meCli;

  if FindSwitch( '--ci', LValue ) then
  begin
    FModeExecution := meCiCd
  end;

  if LShowHelp then
  begin
    Help;
  end;
end;

procedure TCommandLine.AddError( aError: string );
begin
  SetLength( FErrors, Length( FErrors ) + 1 );
  FErrors[ High( FErrors ) ] := aError;
end;

class constructor TCommandLine.Create;
begin
  FInstance := nil;
end;

destructor TCommandLine.Destroy;
begin
  if ( Assigned( FInstance ) ) then
  begin
    FreeAndNil( FInstance );
  end;
end;

class destructor TCommandLine.Destroy;
begin

end;

function TCommandLine.FindSwitch( aSwitch: string; out aValue: string ): Boolean;
begin
  Result := False;

  for var i := 1 to ParamCount do
  begin
    if ( CompareText( ParamStr( i ), aSwitch ) = 0 ) then
    begin
      if ( i < ParamCount ) and ( ParamStr( i + 1 )[ 1 ] <> '-' ) then
      begin
        aValue := ParamStr( i + 1 );
      end;

      Exit( True );
    end;
  end;
end;

class function TCommandLine.GetInstance: TCommandLine;
begin
  if not ( Assigned( FInstance ) ) then
  begin
    FInstance := TCommandLine.Create;
  end;

  Result := FInstance;
end;

procedure TCommandLine.Help;
begin

end;

function TCommandLine.Ok: Boolean;
begin
  Exit( Length( FErrors ) = 0 );
end;

end.

