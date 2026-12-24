unit Forms.Prompt;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs, FMX.Controls.Presentation, FMX.StdCtrls,
  Modules.Main, FMX.Objects, FMX.Effects, FMX.Layouts;

type
  TPromptForm = class(TForm)
    recYes: TRectangle;
    Label3: TLabel;
    recNo: TRectangle;
    Label4: TLabel;
    YesGlowEffect: TGlowEffect;
    NoGlowEffect: TGlowEffect;
    Layout1: TLayout;
    lblPrompt: TLabel;
    procedure recNoClick(Sender: TObject);
    procedure recNoMouseEnter(Sender: TObject);
    procedure recNoMouseLeave(Sender: TObject);
    procedure recYesClick(Sender: TObject);
    procedure recYesMouseEnter(Sender: TObject);
    procedure recYesMouseLeave(Sender: TObject);
  private
    procedure Initialise(const aTitle, aMessage: string);
  public
    class function Execute(const aTitle, aMessage: string): boolean;
  end;

implementation

uses
  Aptus.Core;

{$R *.fmx}

{ TPromptForm }

{----------------------------------------------------------------------------------------------------------------------}
procedure TPromptForm.Initialise(const aTitle, aMessage: string);
begin
  Caption := aTitle;
  lblPrompt.Text := aMessage;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TPromptForm.Execute(const aTitle, aMessage: string): boolean;
var
  scope: TScope;
begin
  var dlg := scope.Owns(TPromptForm.Create(nil));

  dlg.Initialise(aTitle, aMessage);

  Result := dlg.ShowModal = mrOk;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TPromptForm.recNoClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TPromptForm.recNoMouseEnter(Sender: TObject);
begin
  NoGlowEffect.Enabled := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TPromptForm.recNoMouseLeave(Sender: TObject);
begin
  NoGlowEffect.Enabled := false;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TPromptForm.recYesClick(Sender: TObject);
begin
  ModalResult := mrOk;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TPromptForm.recYesMouseEnter(Sender: TObject);
begin
  YesGlowEffect.Enabled := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TPromptForm.recYesMouseLeave(Sender: TObject);
begin
  YesGlowEffect.Enabled := False;
end;

end.
