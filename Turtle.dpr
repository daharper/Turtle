program Turtle;

uses
  System.StartUpCopy,
  FMX.Forms,
  FMX.Skia,
  Forms.Main in 'Forms\Forms.Main.pas' {MainForm},
  Aptus.Core in 'Aptus\Aptus.Core.pas',
  Aptus.Dynamic in 'Aptus\Aptus.Dynamic.pas',
  Aptus.Reflection in 'Aptus\Aptus.Reflection.pas',
  Aptus.Text in 'Aptus\Aptus.Text.pas',
  Aptus.Conversions in 'Aptus\Aptus.Conversions.pas',
  Modules.Main in 'Modules\Modules.Main.pas' {MainModule: TDataModule},
  Frames.Commands in 'Frames\Frames.Commands.pas' {CommandsFrame: TFrame},
  Frames.Canvas in 'Frames\Frames.Canvas.pas' {CanvasFrame: TFrame},
  Core.Command in 'Core\Core.Command.pas',
  Forms.Prompt in 'Forms\Forms.Prompt.pas' {PromptForm},
  Core.Turtle in 'Core\Core.Turtle.pas',
  Core.Scripts in 'Core\Core.Scripts.pas';

{$R *.res}

begin
  GlobalUseSkia := True;
  Application.Initialize;
  Application.CreateForm(TMainModule, MainModule);
  Application.CreateForm(TMainForm, MainForm);
  Application.Run;
end.
