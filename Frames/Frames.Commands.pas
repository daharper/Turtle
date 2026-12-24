unit Frames.Commands;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Graphics, FMX.Controls, FMX.Forms, FMX.Dialogs, FMX.StdCtrls, FMX.Objects, FMX.TextEditor,
  Aptus.Core, Core.Command;

type
  TCommandsFrame = class(TFrame)
    Rectangle1: TRectangle;
    Editor: TTextEditor;
  private
    function GetHasCommands: boolean;
    function GetText: string;

    procedure SetText(const aValue: string);
    procedure ConfigureHighlighting;
  protected
    procedure Loaded; override;
  public
    property Text: string read GetText write SetText;
    property HasCommands: boolean read GetHasCommands;

    function Commands: TResult<TArray<ICommand>>;

    procedure Clear;
  end;

implementation

{$R *.fmx}

{----------------------------------------------------------------------------------------------------------------------}
function TCommandsFrame.Commands: TResult<TArray<ICommand>>;
begin
  var line := 0;
  var count := Editor.Lines.Count;
  var commands : TArray<ICommand>;

  SetLength(commands, count);

  try
    while line < count do
    begin
      var text := Editor.Lines[line];
      var command : ICommand := TCommand.Create(line + 1, text);

      commands[line] := command;

      Inc(line);
    end;

    Result.SetOk(commands);
  except
    on e: Exception do
      Result.SetErr('Error on line %d - %s', [line + 1, e.Message]);
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TCommandsFrame.Loaded;
begin
  inherited;

  if not (csDesigning in ComponentState) then
    ConfigureHighlighting;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TCommandsFrame.Clear;
begin
  Editor.Text := '';
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCommandsFrame.GetHasCommands: boolean;
begin
  Result := (not Editor.IsEmpty) and (Length(GetText) > 0);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCommandsFrame.GetText: string;
begin
  Result := Trim(Editor.Text);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TCommandsFrame.SetText(const aValue: string);
begin
  Editor.Text := aValue;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TCommandsFrame.ConfigureHighlighting;
const
  TurtleRules = '''
    {
      "Highlighter": {
        "MainRules": {
          "Attributes": {"Element": "Editor"},
          "SubRules": {
            "Range": [{
              "Type": "LineComment",
              "Attributes": {"Element": "Comment"},
              "Properties": {"CloseOnEndOfLine": true},
              "TokenRange": {"Open": "--"}
            }, {
              "Type": "String",
              "Attributes": {"Element": "String"},
              "Properties": {"CloseOnEndOfLine": true},
              "TokenRange": {"Open": "\"", "Close": "\""},
              "SubRules": {
                "Range": [{
                  "Type": "String",
                  "Attributes": {"Element": "String"},
                  "Properties": {"CloseOnEndOfLine": true, "CloseOnTerm": true},
                  "TokenRange": {"Open": "\\\"", "Close": ""}
                }, {
                  "Type": "String",
                  "Attributes": {"Element": "String"},
                  "Properties": {"CloseOnEndOfLine": true, "CloseOnTerm": true},
                  "TokenRange": {"Open": "\\\\", "Close": ""}
                }]
              }
            }],
            "KeyList": [{
              "Type": "ReservedWord",
              "Attributes": {"Element": "ReservedWord"},
              "Words": [
                "background", "backwards", "circle", "clear", "color", "font", "fontsize", "forwards",
                "heading", "home", "left", "moveto", "pendown", "penup", "rectangle", "right",
                "text", "thickness"
              ]
            }]
          }
        }
      }
    }
    ''';

begin
  var scope: TScope;
  var rules := scope.Owns(TStringStream.Create(TurtleRules, TEncoding.UTF8));

  Editor.Highlighter.LoadFromStream(rules, 'Turtle');
end;

end.
