unit Core.Command;

interface

uses
  System.SysUtils,
  Aptus.Core;

type
  ICommand = interface
    ['{D0BFF6B2-1901-4114-84A9-8BC94A2861C5}']

    function GetLineNumber: integer;
    function GetText: string;
    function GetName: string;
    function GetArgs: TArray<Variant>;
    function IsEmpty: boolean;

    property Name: string read GetName;
    property Args: TArray<Variant> read GetArgs;

    property LineNumber: integer read GetLineNumber;
    property Text: string read GetText;
  end;

  TCommand = class(TTransient, ICommand)
  strict private
    fLineNumber: integer;
    fText: string;
    fName: string;
    fArgs: TArray<Variant>;

    function GetLineNumber: integer;
    function GetText: string;
    function GetName: string;
    function GetArgs: TArray<Variant>;

    procedure Parse;

    class function StripComment(const aText: string): string; static;
  public
    property Name: string read GetName;
    property Args: TArray<Variant> read GetArgs;

    property LineNumber: integer read GetLineNumber;
    property Text: string read GetText;

    function IsEmpty: boolean; inline;

    constructor Create(const aLineNumber: integer; const aText: string);
  end;

implementation

uses
  System.Generics.Collections,
  Aptus.Conversions,
  Aptus.Text;

{ TCommand }

{----------------------------------------------------------------------------------------------------------------------}
constructor TCommand.Create(const aLineNumber: integer; const aText: string);
begin
  fLineNumber := aLineNumber;
  fText       := Trim(aText);

  Parse;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCommand.GetName: string;
begin
  Result := fName;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCommand.GetArgs: TArray<Variant>;
begin
  Result := fArgs;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCommand.GetLineNumber: integer;
begin
  Result := fLineNumber;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCommand.GetText: string;
begin
  Result := fText;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCommand.IsEmpty: boolean;
begin
  Result := fName.IsEmpty;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TCommand.Parse;
begin
  fName := '';
  fArgs := nil;

  var cursor := TTextCursor.From(StripComment(fText));

  cursor.SkipWhitespace;

  if cursor.AtEnd then exit;

  if cursor.Matches('"') then
    raise Exception.CreateFmt('Error on line %d - Invalid command name', [fLineNumber]);

  fName := cursor.ReadUntilWhitespace;

  var scope: TScope;
  var args := scope.Owns(TList<Variant>.Create);

  while not cursor.AtEnd do
  begin
    cursor.SkipWhitespace;

    if cursor.AtEnd then break;

    var token: string;

    if cursor.TryConsume('"') then
    begin
      token := cursor.ReadUntil('"');

      if not cursor.TryConsume('"') then
        raise Exception.CreateFmt('Error on line %d - Unterminated string', [fLineNumber]);

      if not cursor.AtEnd then
        if cursor.SkipWhitespace = 0 then
          raise Exception.CreateFmt('Error on line %d - Expected whitespace', [fLineNumber]);

      args.Add(token);
    end
    else
    begin
      token := cursor.ReadUntilWhitespace;

      var intValue: integer;
      var floatValue: Double;

      if TConvert.ToInt(token).TryGetValue(intValue) then
        args.Add(intValue)
      else if TConvert.ToDouble(token).TryGetValue(floatValue) then
        args.Add(floatValue)
      else
        args.Add(token);
    end;
  end;

  fArgs := args.ToArray;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TCommand.StripComment(const aText: string): string;
begin
  var cursor := TTextCursor.From(aText);
  var quoted := false;

  while not cursor.AtEnd do
  begin
    if not quoted then
      if cursor.Matches('--') then
        exit(cursor.Extract(0, cursor.Position));

    if cursor.Read = '"' then
      quoted := not quoted;
  end;

  Result := aText;
end;

end.
