unit Forms.Main;

interface

uses
{$IFDEF MSWINDOWS}
  Winapi.Windows,
  Winapi.DwmApi,
  FMX.Platform.Win,
{$ENDIF}
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants, System.Generics.Collections,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs,
  FMX.Controls.Presentation, FMX.StdCtrls, FMX.Objects,
  Modules.Main, FMX.ImgList, Frames.Commands, Frames.Canvas, Forms.Prompt,
  Aptus.Core, Core.Command;

type
  TMainForm = class(TForm)
    MainToolBar: TToolBar;
    rectClient: TRectangle;
    MainStatusBar: TStatusBar;
    lblStatus: TLabel;
    sbNew: TSpeedButton;
    sbiNew: TGlyph;
    sbSave: TSpeedButton;
    sbiSave: TGlyph;
    sbOpen: TSpeedButton;
    sbiOpen: TGlyph;
    sbClear: TSpeedButton;
    sbiClear: TGlyph;
    sbRun: TSpeedButton;
    sbiRun: TGlyph;
    CommandsFrame: TCommandsFrame;
    CanvasFrame: TCanvasFrame;
    SaveDialog: TSaveDialog;
    OpenDialog: TOpenDialog;
    sbImage: TSpeedButton;
    sbiImage: TGlyph;
    sbSpiral: TSpeedButton;
    sbiSpiral: TGlyph;
    sbAptus: TSpeedButton;
    sbiAptus: TGlyph;
    sbStar: TSpeedButton;
    sbiStar: TGlyph;
    sbRosetta: TSpeedButton;
    sbiRosetta: TGlyph;
    procedure DemoClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure sbClearClick(Sender: TObject);
    procedure sbImageClick(Sender: TObject);
    procedure sbNewClick(Sender: TObject);
    procedure sbOpenClick(Sender: TObject);
    procedure sbRunClick(Sender: TObject);
    procedure sbSaveClick(Sender: TObject);
  private
    fFilename: string;

    function GetStatus: string;
    function SaveChanges: boolean;
    function CanStartSession: boolean;

    procedure SetStatus(const aValue: string);
    procedure InitialiseFormStyle;
    procedure Run;

    property Status: string read GetStatus write SetStatus;
  public
    { Public declarations }
  end;

var
  MainForm: TMainForm;

implementation

uses
  Core.Scripts,
  System.IOUtils;

{$R *.fmx}

{ TMainForm }

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.FormShow(Sender: TObject);
begin
  InitialiseFormStyle;

  Status := 'Welcome to Turtle.';
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.sbClearClick(Sender: TObject);
begin
  fFilename := '';

  CommandsFrame.Clear;
  CanvasFrame.Clear;

  Status := 'Ready.';
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.sbRunClick(Sender: TObject);
begin
  Run;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.sbNewClick(Sender: TObject);
begin
  if not CanStartSession then exit;

  fFilename := '';

  CommandsFrame.Clear;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.sbOpenClick(Sender: TObject);
begin
  if not CanStartSession then exit;
  if not OpenDialog.Execute then exit;

  var path := OpenDialog.FileName;
  var text := TFile.ReadAllText(path);

  CommandsFrame.Text := text;
  fFilename := path;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.sbSaveClick(Sender: TObject);
begin
  SaveChanges;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.sbImageClick(Sender: TObject);
begin
  var response := CanvasFrame.ExportImage;

  if response.IsOk then
    Status := 'Image saved to ' + response.Value
  else
    Status := response.Error;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.DemoClick(Sender: TObject);
begin
  if not CanStartSession then exit;

  var id := TSpeedButton(Sender).Tag;

  CommandsFrame.Text := Script(TScript(id));

  Run;
end;

{ private methods }

{----------------------------------------------------------------------------------------------------------------------}
function TMainForm.CanStartSession: boolean;
begin
  Result := true;

  if CommandsFrame.HasCommands then
    if TPromptForm.Execute('Save Changes?', 'Would you like to save your changes first?') then
      Result := SaveChanges;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.Run;
begin
  var cmdResult := CommandsFrame.Commands;
  var commands: TArray<ICommand>;

  if not cmdResult.TryGetValue(commands) then
  begin
    Status := cmdResult.Error;
    exit;
  end;

  var response := CanvasFrame.DrawCommands(commands);

  Status := if response.IsOk then 'Ready.' else response.Error;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TMainForm.SaveChanges: boolean;
begin
  if not TFile.Exists(fFilename) then
  begin
    SaveDialog.FileName := 'Untitled.txt';

    if not SaveDialog.Execute then exit(false);

    fFilename := SaveDialog.FileName;
  end;

  TFile.WriteAllText(fFilename, CommandsFrame.Text, TEncoding.UTF8);

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TMainForm.GetStatus: string;
begin
  Result := lblStatus.Text;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.SetStatus(const aValue: string);
begin
  lblStatus.Text := aValue;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.InitialiseFormStyle;
{$IFDEF MSWINDOWS}
const
  DWMWA_USE_IMMERSIVE_DARK_MODE = 20;
  DWMWA_CAPTION_COLOR = 35;
  DWMWA_TEXT_COLOR    = 36;
var
  wnd: HWND;
  colour: COLORREF;
  darkMode: BOOL;
{$ENDIF}
begin
{$IFDEF MSWINDOWS}
  wnd := WindowHandleToPlatform(Handle).Wnd;

  darkMode := True;
  DwmSetWindowAttribute(wnd, DWMWA_USE_IMMERSIVE_DARK_MODE, @darkMode, SizeOf(darkMode));

  colour := RGB(32, 32, 32);
  DwmSetWindowAttribute(wnd, DWMWA_CAPTION_COLOR, @colour, SizeOf(colour));

  colour := RGB(255, 255, 255);
  DwmSetWindowAttribute(wnd, DWMWA_TEXT_COLOR, @colour, SizeOf(colour));

  RedrawWindow(wnd, nil, 0, RDW_INVALIDATE or RDW_FRAME or RDW_UPDATENOW);

  rectClient.Fill.Color := $0DFFFFFF;

  lblStatus.StyledSettings := lblStatus.StyledSettings - [TStyledSetting.FontColor];
  lblStatus.TextSettings.FontColor := $FFC1CFE2; // $FF909BAD;
  {$ENDIF}
end;

end.
