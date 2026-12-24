unit Core.Turtle;

interface

uses
  System.SysUtils,
  System.Types,
  System.UITypes,
  System.UIConsts,
  System.Classes,
  System.Variants,
  System.Generics.Collections,
  FMX.Types,
  FMX.Graphics,
  FMX.Controls,
  FMX.Forms,
  FMX.Dialogs,
  FMX.StdCtrls,
  FMX.Objects,
  System.Skia,
  FMX.Skia,
  Aptus.Core,
  Aptus.Dynamic,
  Core.Command;

type
  TTurtle = class(TDynamicObject)
  private
    fCanvas: ISkCanvas;
    fPaint: ISkPaint;
    fHome: TPointF;
    fPosition: TPointF;
    fHeading: Single;
    fPenDown: boolean;
    fFontSize: Single;
    fBackground: TAlphaColor;
    fTypeface: ISkTypeface;

    class function ResolveColor(const aName: string): TAlphaColor; static;
  public
    { state }

    procedure Background(const aName: string);
    procedure Color(const aName: string) overload;
    procedure Color(const aRed, aGreen, aBlue: integer); overload;
    procedure Font(const aName: string);
    procedure FontSize(const aSize: Single);
    procedure Thickness(const aWidth: Single);

    { operations }

    procedure Circle(const aRadius: Single);
    procedure Clear;
    procedure PenDown;
    procedure PenUp;
    procedure Rectangle(const aWidth, aHeight: Single);
    procedure Text(const aValue: string);

    { movement }

    procedure Backwards(const aDistance: Single);
    procedure Forwards(const aDistance: Single);
    procedure Heading(const aDegrees: Single);
    procedure Home;
    procedure Left(const aDegrees: Single);
    procedure MoveTo(const aX, aY: Single);
    procedure Right(const aDegrees: Single);

    constructor Create(const aCanvas: ISkCanvas; const aDest: TRectF);
  end;

implementation

uses
  System.Math;

{ TTurtle }

{----------------------------------------------------------------------------------------------------------------------}
constructor TTurtle.Create(const aCanvas: ISkCanvas; const aDest: TRectF);
begin
  inherited Create;

  fCanvas   := aCanvas;
  fHome     := aDest.CenterPoint;
  fPosition := fHome;
  fHeading  := 0;
  fPenDown  := true;
  fFontSize := 16;
  fBackground := $FF151920;

  fPaint             := TSkPaint.Create;
  fPaint.Style       := TSkPaintStyle.Stroke;
  fPaint.Color       := $FFFFFFFF;
  fPaint.StrokeWidth := 1;
  fPaint.AntiAlias   := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TTurtle.Background(const aName: string);
begin
  fBackground := ResolveColor(aName);

  Clear;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TTurtle.Color(const aName: string);
begin
  fPaint.Color := ResolveColor(aName);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TTurtle.Color(const aRed, aGreen, aBlue: integer);
begin
  if not InRange(aRed, 0, 255) or
     not InRange(aGreen, 0, 255) or
     not InRange(aBlue, 0, 255) then
    raise EArgumentException.Create('RGB values must be between 0 and 255');

  fPaint.Color := TAlphaColor(
    $FF000000 or
    (Cardinal(aRed) shl 16) or
    (Cardinal(aGreen) shl 8) or
     Cardinal(aBlue));
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TTurtle.Font(const aName: string);
begin
  if SameText(aName, 'default') then
  begin
    fTypeface := nil;
    exit;
  end;

  var typeface := TSkTypeface.MakeFromName(aName, TSkFontStyle.Normal);

  if not Assigned(typeface) then
    raise EArgumentException.CreateFmt('Unable to load font "%s"', [aName]);

  fTypeface := typeface;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TTurtle.FontSize(const aSize: Single);
begin
  if IsNan(aSize) or IsInfinite(aSize) or (aSize <= 0) then
    raise EArgumentOutOfRangeException.Create('Font size must be a positive finite value');

  fFontSize := aSize;
end;

{----------------------------------------------------------------------------------------------------------------------}
class function TTurtle.ResolveColor(const aName: string): TAlphaColor;
begin
  var value: integer;

  if not IdentToAlphaColor('cla' + aName, value) then
    raise EArgumentException.CreateFmt('Unknown color "%s"', [aName]);

  Result := TAlphaColor(value);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TTurtle.Thickness(const aWidth: Single);
begin
  if IsNan(aWidth) or IsInfinite(aWidth) or (aWidth <= 0) then
    raise EArgumentOutOfRangeException.Create('Thickness must be a positive finite value');

  fPaint.StrokeWidth := aWidth;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TTurtle.Circle(const aRadius: Single);
begin
  if IsNan(aRadius) or IsInfinite(aRadius) or (aRadius <= 0) then
    raise EArgumentException.Create('Radius must be positive and finite');

  fCanvas.DrawCircle(fPosition.X, fPosition.Y, aRadius, fPaint);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TTurtle.Clear;
begin
  fCanvas.Clear(fBackground);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TTurtle.PenDown;
begin
  fPenDown := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TTurtle.PenUp;
begin
  fPenDown := false;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TTurtle.Rectangle(const aWidth, aHeight: Single);
begin
  if IsNan(aWidth) or IsInfinite(aWidth) or (aWidth <= 0) or
     IsNan(aHeight) or IsInfinite(aHeight) or (aHeight <= 0) then
    raise EArgumentException.Create('Dimensions must be positive and finite');

  fCanvas.DrawRect(RectF(fPosition.X, fPosition.Y, fPosition.X + aWidth, fPosition.Y + aHeight), fPaint);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TTurtle.Text(const aValue: string);
begin
  var font := TSkFont.Create(fTypeface, fFontSize);

  var paint : ISkPaint := TSkPaint.Create;

  paint.Color     := fPaint.Color;
  paint.Style     := TSkPaintStyle.Fill;
  paint.AntiAlias := true;

  fCanvas.DrawSimpleText(aValue, fPosition.X, fPosition.Y, font, paint);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TTurtle.Backwards(const aDistance: Single);
begin
  Forwards(-aDistance);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TTurtle.Forwards(const aDistance: Single);
begin
  var radians := DegToRad(fHeading);

  MoveTo(fPosition.X + Sin(radians) * aDistance, fPosition.Y - Cos(radians) * aDistance);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TTurtle.Heading(const aDegrees: Single);
begin
  fHeading := aDegrees;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TTurtle.Home;
begin
  MoveTo(fHome.X, fHome.Y);

  fHeading := 0;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TTurtle.Left(const aDegrees: Single);
begin
  fHeading := fHeading - aDegrees;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TTurtle.MoveTo(const aX, aY: Single);
begin
  var destination := PointF(aX, aY);

  if fPenDown then
    fCanvas.DrawLine(fPosition, destination, fPaint);

  fPosition := destination;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TTurtle.Right(const aDegrees: Single);
begin
  fHeading := fHeading + aDegrees;
end;

end.
