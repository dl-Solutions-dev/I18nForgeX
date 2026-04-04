unit UfrmMain;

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
    dlgSave: TSaveDialog;
    dlgOpen: TOpenDialog;
    SvgSettings: TSkSvg;
    SvgCancel: TSkSvg;
    SvgScan: TSkSvg;
    SvgArrow1: TSkSvg;
    SvgExcel: TSkSvg;
    SvgTranslate: TSkSvg;
    SvgJSON: TSkSvg;
    SvgArrow2: TSkSvg;
    SvgArrow3: TSkSvg;
    LblScan: TSkLabel;
    LblGenerateExcel: TSkLabel;
    LblTraduction: TSkLabel;
    LblGenerateJSon: TSkLabel;
    RctRunScan: TRectangle;
    LblRunScan: TLabel;
    RctRunExcel: TRectangle;
    LblRunExcel: TLabel;
    RctRunTranslate: TRectangle;
    LblRunTranslate: TLabel;
    RctRunJSon: TRectangle;
    LblRunJSon: TLabel;
    RctRunAll: TRectangle;
    LblRunAll: TLabel;
    SvgResultScan: TSkSvg;
    SvgResultExcel: TSkSvg;
    SvgResultTranslation: TSkSvg;
    SvgResultJSon: TSkSvg;

    procedure FormCreate( Sender: TObject );
    procedure LsbLanguagesClick( Sender: TObject );
    procedure RctRunAllClick( Sender: TObject );
    procedure RctRunExcelClick( Sender: TObject );
    procedure RctRunJSonClick( Sender: TObject );
    procedure RctRunMouseEnter( Sender: TObject );
    procedure RctRunMouseLeave( Sender: TObject );
    procedure RctRunScanClick( Sender: TObject );
    procedure RctRunTranslateClick( Sender: TObject );
    procedure SvgSaveProjectClick( Sender: TObject );
    procedure SvgAddClick( Sender: TObject );
    procedure SvgCancelClick( Sender: TObject );
    procedure SvgExitClick( Sender: TObject );
    procedure SvgLogsOutputClick( Sender: TObject );
    procedure SvgOpenClick( Sender: TObject );
    procedure SvgOpenHtmlFolderClick( Sender: TObject );
    procedure SvgOutputFolderClick( Sender: TObject );
    procedure SvgSettingsClick( Sender: TObject );
    procedure SvgXlsFolderClick( Sender: TObject );
  private
    { Déclarations privées }
    FLanguageCodes: TArray<string>;
    FNewProject: Boolean;
    FProject: TProject;

    procedure ChangeState( aState: Boolean );
    function SaisieOK: Boolean;

    procedure TranslateForm;
    procedure LoadParametersForm;
  public
    { Déclarations publiques }
  end;

var
  frmMain: TfrmMain;

implementation

{$R *.fmx}

uses
  System.JSON,
  System.Generics.Collections,
  uConfig,
  uLang,
  uMain,
  Common.Logging,
  UConsts;

procedure TfrmMain.ChangeState( aState: Boolean );
begin
  SvgSettings.Enabled := aState;

  RctRunScan.Enabled := aState;
  RctRunExcel.Enabled := aState;
  RctRunTranslate.Enabled := aState;
  RctRunJSon.Enabled := aState;
  RctRunAll.Enabled := aState;
end;

procedure TfrmMain.FormCreate( Sender: TObject );
begin
  FProject := nil;

  RctProjectParams.Width := 0;

  TranslateForm;

  ChangeState( False );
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

procedure TfrmMain.LoadParametersForm;
begin
  FProject.ProjectFileName := dlgOpen.FileName;

  EdtProjectName.Text := FProject.ProjectName;
  EdtHtmlFolder.Text := FProject.SourceFolder;

  for var j := 0 to LsbLanguages.Items.Count - 1 do
  begin
    LsbLanguages.ItemByIndex( j ).ItemData.Accessory := TListBoxItemData.TAccessory.aNone;
  end;

  for var i := 0 to High( FProject.Languages ) do
  begin
    for var j := 0 to LsbLanguages.Items.Count - 1 do
    begin
      if ( LsbLanguages.ItemByIndex( j ).TagString = FProject.Languages[ i ] ) then
      begin
        LsbLanguages.ItemByIndex( j ).ItemData.Accessory := TListBoxItemData.TAccessory.aCheckmark;
        LsbLanguages.ItemByIndex( j ).IsChecked := True;
      end;
    end;
  end;

  CbxDefaultLanguage.ItemIndex := TArray.IndexOf<string>( FLanguageCodes, FProject.DefaultLanguage );

  EdtXlsFolder.Text := FProject.ExcelFileName;
  EdtURL.Text := FProject.DeepLUrl;
  EdtAPIKey.Text := FProject.DeepLKey;
  EdtOutputFolder.Text := FProject.DestinationFolder;
  EdtLogsOutput.Text := FProject.LogsFolder;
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

procedure TfrmMain.RctRunAllClick( Sender: TObject );
begin
  RctRunScanClick( RctRunScan );
  RctRunExcelClick( RctRunExcel );
  RctRunTranslateClick( RctRunTranslate );
  RctRunJSonClick( RctRunJSon );
end;

procedure TfrmMain.RctRunExcelClick( Sender: TObject );
begin
  var LMain := TMain.Create( FProject.Clone, meCli );
  try
    if LMain.ExportExcel then
    begin
      SvgResultExcel.Svg.Source := CHECK_CIRCLE;
      SvgResultExcel.Svg.OverrideColor := TAlphaColors.Green;
    end
    else
    begin
      SvgResultExcel.Svg.Source := ERROR;
      SvgResultExcel.Svg.OverrideColor := TAlphaColors.Red;
    end;
  finally
    FreeAndNil( LMain );
  end;
end;

procedure TfrmMain.RctRunJSonClick( Sender: TObject );
begin
  var LMain := TMain.Create( FProject.Clone, meCli );
  try
    if LMain.Generate then
    begin
      SvgResultJSon.Svg.Source := CHECK_CIRCLE;
      SvgResultJSon.Svg.OverrideColor := TAlphaColors.Green;
    end
    else
    begin
      SvgResultJSon.Svg.Source := ERROR;
      SvgResultJSon.Svg.OverrideColor := TAlphaColors.Red;
    end;
  finally
    FreeAndNil( LMain );
  end;
end;

procedure TfrmMain.RctRunMouseEnter( Sender: TObject );
begin
  ( Sender as TRectangle ).Fill.Color := TAlphaColorRec.Cornflowerblue;
  ( ( Sender as TRectangle ).Children[ 0 ] as TLabel ).FontColor := TAlphaColors.White;
end;

procedure TfrmMain.RctRunMouseLeave( Sender: TObject );
begin
  ( Sender as TRectangle ).Fill.Color := TAlphaColorRec.White;
  ( ( Sender as TRectangle ).Children[ 0 ] as TLabel ).FontColor := TAlphaColors.Cornflowerblue;
end;

procedure TfrmMain.RctRunScanClick( Sender: TObject );
begin
  var LMain := TMain.Create( FProject.Clone, meCli );
  try
    if LMain.Scan then
    begin
      SvgResultScan.Svg.Source := CHECK_CIRCLE;
      SvgResultScan.Svg.OverrideColor := TAlphaColors.Green;
    end
    else
    begin
      SvgResultScan.Svg.Source := ERROR;
      SvgResultScan.Svg.OverrideColor := TAlphaColors.Red;
    end;
  finally
    FreeAndNil( LMain );
  end;
end;

procedure TfrmMain.RctRunTranslateClick( Sender: TObject );
begin
  var LMain := TMain.Create( FProject.Clone, meCli );
  try
    if LMain.Translate then
    begin
      SvgResultTranslation.Svg.Source := CHECK_CIRCLE;
      SvgResultTranslation.Svg.OverrideColor := TAlphaColors.Green;
    end
    else
    begin
      SvgResultTranslation.Svg.Source := ERROR;
      SvgResultTranslation.Svg.OverrideColor := TAlphaColors.Red;
    end;
  finally
    FreeAndNil( LMain );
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
  if SaisieOK and ( not ( FNewProject ) or dlgSave.Execute ) then
  begin
    if FNewProject then
    begin
      FreeAndNil( FProject );
      FProject := TProject.Create;
      FProject.ProjectFileName := dlgSave.FileName;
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

    FProject.SaveProject;

    StopTrace;

    InitializeTrace( trInformation, FProject.LogsFolder, 'i18nForceX', '', meCli );

    AniAppear.Inverse := True;
    AniAppear.Start;

    RctProjectParams.Visible := False;

    ChangeState( True );
  end;
end;

procedure TfrmMain.SvgAddClick( Sender: TObject );
begin
  FNewProject := True;

  RctProjectParams.Visible := True;

  AniAppear.Inverse := False;
  AniAppear.Start;
end;

procedure TfrmMain.SvgCancelClick( Sender: TObject );
begin
  if FNewProject then
  begin
    FreeAndNil( FProject );
  end;

  AniAppear.Inverse := True;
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

procedure TfrmMain.SvgOpenClick( Sender: TObject );
begin
  if dlgOpen.Execute then
  begin
    FNewProject := False;

    FProject := TProject.Open( dlgOpen.FileName );

    InitializeTrace( trInformation, FProject.LogsFolder, 'i18nForceX', '', meCli );

    LoadParametersForm;

    RctProjectParams.Visible := True;

    AniAppear.Inverse := False;
    AniAppear.Start;

    ChangeState( True );
  end;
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

procedure TfrmMain.SvgSettingsClick( Sender: TObject );
begin
  LoadParametersForm;

  RctProjectParams.Visible := True;

  AniAppear.Inverse := False;
  AniAppear.Start;
end;

procedure TfrmMain.SvgXlsFolderClick( Sender: TObject );
begin
  dlgOpen.InitialDir := EdtXlsFolder.Text;
  dlgOpen.DefaultExt := '.xlsx';
  dlgOpen.Filter := 'Fichiers Excel|*.xlsx';
  dlgOpen.FileName := '';

  if dlgOpen.Execute then
  begin
    EdtXlsFolder.Text := dlgOpen.FileName;
  end;
end;

end.

