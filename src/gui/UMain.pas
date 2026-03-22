unit UMain;

interface

uses
  System.SysUtils,
  System.Types,
  System.UITypes,
  System.Classes,
  System.Variants,
  FMX.Types,
  FMX.Controls,
  FMX.Forms,
  FMX.Graphics,
  FMX.Dialogs,
  FMX.Controls.Presentation,
  FMX.StdCtrls,
  FMX.Objects,
  System.Skia,
  FMX.Skia,
  FMX.Layouts,
  FMX.Edit,
  FMX.Ani,
  FMX.ListBox,
  uProject;

type
  TfrmMain = class( TForm )
    RctMain: TRectangle;
    RctSideBar: TRectangle;
    RctMask: TRectangle;
    SvgExit: TSkSvg;
    LytButtons: TLayout;
    SvgAdd: TSkSvg;
    SvgOpen: TSkSvg;
    RctProjectParams: TRectangle;
    LblProjectName: TLabel;
    EdtProjectName: TEdit;
    AniAppear: TFloatAnimation;
    LblHtmlSource: TLabel;
    LytHtmlFolder: TLayout;
    SvgOpenHtmlFolder: TSkSvg;
    EdtHtmlFolder: TEdit;
    RctHtmlFolder: TRectangle;
    LblLangues: TLabel;
    LsbLanguages: TListBox;
    LblDefaultLanguage: TLabel;
    CbxDefaultLanguage: TComboBox;
    LblXlsDestination: TLabel;
    LytXlsFolder: TLayout;
    EdtXlsFolder: TEdit;
    RctXlsFolder: TRectangle;
    SvgXlsFolder: TSkSvg;
    LblDeepL: TLabel;
    LblUrlDeepL: TLabel;
    EdtURL: TEdit;
    LblAPIKey: TLabel;
    EdtAPIKey: TEdit;
    LblOutputFolder: TLabel;
    LytOutputFolder: TLayout;
    EdtOutputFolder: TEdit;
    RctOutputFolder: TRectangle;
    SvgOutputFolder: TSkSvg;
    LblLogsFolder: TLabel;
    LytLogsOutput: TLayout;
    EdtLogsOutput: TEdit;
    RctLogsOutput: TRectangle;
    SvgLogsOutput: TSkSvg;
    LytBottomProject: TLayout;
    SvgSaveProject: TSkSvg;

    procedure Button1Click( Sender: TObject );
    procedure FormCreate( Sender: TObject );
    procedure LsbLanguagesClick( Sender: TObject );
    procedure SvgSaveProjectClick( Sender: TObject );
    procedure SvgAddClick( Sender: TObject );
    procedure SvgExitClick( Sender: TObject );
    procedure SvgLogsOutputClick( Sender: TObject );
    procedure SvgOpenHtmlFolderClick( Sender: TObject );
    procedure SvgOutputFolderClick( Sender: TObject );
    procedure SvgXlsFolderClick( Sender: TObject );
  private
    { Déclarations privées }
    FLanguageCodes: TArray<string>;
    FNewProject: Boolean;
    FProject: TProject;

    function SaisieOK: Boolean;

    procedure TranslateForm;
  public
    { Déclarations publiques }
  end;

var
  frmMain: TfrmMain;

implementation

{$R *.fmx}

uses
  System.JSON,
  uConfig,
  uLang;

procedure TfrmMain.Button1Click( Sender: TObject );
begin
  AniAppear.Inverse := True;
  AniAppear.Start;
end;

procedure TfrmMain.FormCreate( Sender: TObject );
begin
  FProject := nil;

  RctProjectParams.Width := 0;

  TranslateForm;
end;

procedure TfrmMain.TranslateForm;
begin
  LsbLanguages.Clear;
  CbxDefaultLanguage.Items.Clear;

  FLanguageCodes := [ ];

  var LTranslation := TConfig.GetInstance.LanguagesList;

  TLang.GetInstance.Load( LTranslation );

  LblProjectName.Text := TLang.GetInstance.Translate( 'LblProjectName' );
  LblHtmlSource.Text := TLang.GetInstance.Translate( 'LblHtmlSource' );
  LblLangues.Text := TLang.GetInstance.Translate( 'LblLangues' );
  LblDefaultLanguage.Text := TLang.GetInstance.Translate( 'LblDefaultLanguage' );
  LblXlsDestination.Text := TLang.GetInstance.Translate( 'LblXlsDestination' );
  LblDeepL.Text := TLang.GetInstance.Translate( 'LblDeepL' );
  LblUrlDeepL.Text := TLang.GetInstance.Translate( 'LblUrlDeepL' );
  LblAPIKey.Text := TLang.GetInstance.Translate( 'LblAPIKey' );
  LblOutputFolder.Text := TLang.GetInstance.Translate( 'LblOutputFolder' );
  LblLogsFolder.Text := TLang.GetInstance.Translate( 'LblLogsFolder' );

  var LJSon := TJSONObject.ParseJSONValue( LTranslation ) as TJSONObject;
  try
    var LLanguagesList := LJSon.GetValue<TJSONArray>( 'LsbLanguages' );

    if Assigned( LLanguagesList ) then
    begin
      for var LLanguage in LLanguagesList do
      begin
        var LItem := TListBoxItem.Create( LsbLanguages );
        LItem.Parent := LsbLanguages;

        var LPair := ( LLanguage as TJSONObject ).Pairs[ 0 ];
        LItem.ItemData.Text := LPair.JsonValue.Value;
        LItem.TagString := LPair.JsonString.Value;

        LItem.OnClick := LsbLanguagesClick;

        CbxDefaultLanguage.Items.Add( LPair.JsonValue.Value );
        FLanguageCodes := FLanguageCodes + [ LPair.JsonString.Value ];
      end;
    end;
  finally
    FreeAndNil( LJSon );
  end;
end;

procedure TfrmMain.LsbLanguagesClick( Sender: TObject );
begin
  if ( ( sender as TListBoxItem ).ItemData.Accessory = TListBoxItemData.TAccessory.aNone ) then
  begin
    ( sender as TListBoxItem ).ItemData.Accessory := TListBoxItemData.TAccessory.aCheckmark;
    ( sender as TListBoxItem ).IsChecked := True;
  end
  else
  begin
    ( sender as TListBoxItem ).ItemData.Accessory := TListBoxItemData.TAccessory.aNone;
    ( sender as TListBoxItem ).IsChecked := False;
  end;
end;

function TfrmMain.SaisieOK: Boolean;
begin
  Result := True;

  if ( EdtProjectName.Text.Trim = '' ) then
  begin
    MessageDlg( TLang.GetInstance.Translate( 'ErrProjectNameMandatory' ), TMsgDlgType.mtError, [ TMsgDlgBtn.mbOK ], 0 );
    EdtProjectName.SetFocus;

    Exit;
  end;
end;

procedure TfrmMain.SvgSaveProjectClick( Sender: TObject );
begin
  if SaisieOK then
  begin
    if FNewProject then
    begin
      FreeAndNil( FProject );
      FProject := TProject.Create;
    end;

    FProject.ProjectName := EdtProjectName.Text;
    FProject.SourceFolder := EdtHtmlFolder.Text;

    FProject.Languages := [ ];

    for var i := 0 to LsbLanguages.Items.Count - 1 do
    begin
      if LsbLanguages.ItemByIndex( i ).IsChecked then
      begin
        FProject.Languages := FProject.Languages + [ LsbLanguages.ItemByIndex( i ).TagString ];
      end;
    end;

    if ( CbxDefaultLanguage.ItemIndex > -1 ) then
    begin
      FProject.DefaultLanguage := FLanguageCodes[ CbxDefaultLanguage.ItemIndex ];
    end;

    FProject.ExcelFileName := EdtXlsFolder.Text;
    FProject.DeepLUrl := EdtURL.Text;
    FProject.DeepLKey := EdtAPIKey.Text;
    FProject.DestinationFolder := EdtOutputFolder.Text;
    FProject.LogsFolder := EdtLogsOutput.Text;
  end;
end;

procedure TfrmMain.SvgAddClick( Sender: TObject );
begin
  FNewProject := True;

  AniAppear.Inverse := False;
  AniAppear.Start;
end;

procedure TfrmMain.SvgExitClick( Sender: TObject );
begin
  Application.Terminate;
end;

procedure TfrmMain.SvgLogsOutputClick( Sender: TObject );
var
  LDirectory: string;
begin
  SelectDirectory( LblLogsFolder.Text, '', LDirectory );

  EdtLogsOutput.Text := LDirectory;
end;

procedure TfrmMain.SvgOpenHtmlFolderClick( Sender: TObject );
var
  LDirectory: string;
begin
  SelectDirectory( LblHtmlSource.Text, '', LDirectory );

  EdtHtmlFolder.Text := LDirectory;
end;

procedure TfrmMain.SvgOutputFolderClick( Sender: TObject );
var
  LDirectory: string;
begin
  SelectDirectory( LblOutputFolder.Text, '', LDirectory );

  EdtOutputFolder.Text := LDirectory;
end;

procedure TfrmMain.SvgXlsFolderClick( Sender: TObject );
var
  LDirectory: string;
begin
  SelectDirectory( LblXlsDestination.Text, '', LDirectory );

  EdtXlsFolder.Text := LDirectory;
end;

end.

