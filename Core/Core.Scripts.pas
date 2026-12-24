unit Core.Scripts;

interface

type
  TScript = (scSpiral, scRosetta, scStar, scAptus);

  TScriptManager = class
  private
    class var
      fScripts: array[TScript] of string;

    class function ColorCommand(const aIndex: integer): string; static;

    class function Spiral: string; static;
    class function Rosette: string; static;
    class function Star: string; static;
    class function Aptus: string; static;
  public

    class constructor Create;
  end;

  function Script(const aScript: TScript): string; inline;

implementation

uses
  System.SysUtils,
  System.Classes,
  System.Math,
  Aptus.Core;

{ functions }

{----------------------------------------------------------------------------------------------------------------------}
function Script(const aScript: TScript): string;
begin
  Result := TScriptManager.fScripts[aScript];
end;

{ TScripts }

{----------------------------------------------------------------------------------------------------------------------}
class function TScriptManager.ColorCommand(const aIndex: integer): string;
const
  Colors: array[0..7] of string = (
    'color 50 220 255',
    'color 70 130 255',
    'color 150 100 255',
    'color 220 70 255',
    'color 255 70 150',
    'color 255 120 60',
    'color 255 210 50',
    'color 80 235 150'
  );
begin
  Result := Colors[aIndex mod Length(Colors)];
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TScriptManager.Spiral: string;
begin
  var scope: TScope;
  var script := scope.Owns(TStringList.Create);

  script.Add('-- Chromatic Spiral');
  script.Add('background black');
  script.Add('thickness 3');
  script.Add('');

  for var i := 0 to 71 do
  begin
    script.Add(ColorCommand(i));
    script.Add(Format('forwards %d', [8 + i * 2]));
    script.Add('right 91');
  end;

  Result := script.Text;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TScriptManager.Rosette: string;
begin
  var scope: TScope;
  var script := scope.Owns(TStringList.Create);

  script.Add('-- Geometric Rosette');
  script.Add('background black');
  script.Add('thickness 1.5');

  for var i := 0 to 23 do
  begin
    script.Add('');
    script.Add('penup');
    script.Add('home');
    script.Add(Format('heading %d', [i * 15]));
    script.Add(ColorCommand(i));
    script.Add('pendown');

    for var side := 1 to 4 do
    begin
      script.Add('forwards 100');
      script.Add('right 90');
    end;
  end;

  Result := script.Text;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TScriptManager.Star: string;
begin
  var scope: TScope;
  var script := scope.Owns(TStringList.Create);

  script.Add('-- Concentric Stars');
  script.Add('background black');
  script.Add('thickness 3');

  for var i := 0 to 3 do
  begin
    var radius := 135 - i * 30;
    var length := Round(2 * radius * Sin(DegToRad(72)));

    script.Add('');
    script.Add('penup');
    script.Add('home');
    script.Add(Format('forwards %d', [radius]));
    script.Add('heading 162');
    script.Add(ColorCommand(i * 2));
    script.Add('pendown');

    for var side := 1 to 5 do
    begin
      script.Add(Format('forwards %d', [length]));
      script.Add('right 144');
    end;
  end;

  Result := script.Text;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TScriptManager.Aptus: string;
begin
  var scope: TScope;
  var script := scope.Owns(TStringList.Create);

  script.Add('-- Aptus');
  script.Add('background black');
  script.Add('thickness 2');

  for var i := 0 to 11 do
  begin
    script.Add('');
    script.Add('penup');
    script.Add('home');
    script.Add(Format('heading %d', [i * 30]));
    script.Add('forwards 65');
    script.Add(ColorCommand(i));
    script.Add('circle 48');
  end;

  script.Add('');
  script.Add('-- Title');
  script.Add('penup');
  script.Add('home');
  script.Add('heading 270');
  script.Add('forwards 50');
  script.Add('heading 180');
  script.Add('forwards 148');
  script.Add('color white');
  script.Add('fontsize 32');
  script.Add('text "APTUS"');

  Result := script.Text;
end;

{----------------------------------------------------------------------------------------------------------------------}
class constructor TScriptManager.Create;
begin
  fScripts[scSpiral]  := Spiral;
  fScripts[scRosetta] := Rosette;
  fScripts[scStar]    := Star;
  fScripts[scAptus]   := Aptus;
end;

end.
