unit Frames.Canvas;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants, System.Generics.Collections,
  FMX.Types, FMX.Graphics, FMX.Controls, FMX.Forms, FMX.Dialogs, FMX.StdCtrls, FMX.Objects, System.Skia, FMX.Skia,
  Aptus.Core, Aptus.Dynamic, Core.Command, Core.Turtle;

type
  TCanvasFrame = class(TFrame)
    Rectangle1: TRectangle;
    SkiaPaintBox: TSkPaintBox;
    ExportDialog: TSaveDialog;

    procedure SkiaPaintBoxDraw(
      ASender: TObject;
      const ACanvas: ISkCanvas;
      const ADest: TRectF;
      const AOpacity: Single);
  private
    fImage: ISkImage;
  public
    procedure Clear;

    function ExportImage: TResult<string>;
    function DrawCommands(const aCommands: TArray<ICommand>): TStatus;
  end;

implementation

uses
  System.Math;

{$R *.fmx}

{----------------------------------------------------------------------------------------------------------------------}
procedure TCanvasFrame.Clear;
begin
  fImage := nil;
  SkiaPaintBox.Redraw;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCanvasFrame.DrawCommands(const aCommands: TArray<ICommand>): TStatus;
begin
  try
    if Length(aCommands) = 0 then
    begin
      Clear;
      exit(TStatus.Ok);
    end;

    var w := Max(1, Ceil(SkiaPaintBox.Width));
    var h := Max(1, Ceil(SkiaPaintBox.Height));

    var surface := TSkSurface.MakeRaster(w, h);

    if not Assigned(surface) then
      exit(TStatus.Err('Unable to create drawing surface'));

    surface.Canvas.Clear($FF151920);

    var turtle := TTurtle.Create(surface.Canvas, RectF(0, 0, w, h)).AsDynamic;

    for var command in aCommands do
    begin
      if command.IsEmpty then continue;

      try
        TDynamicDispatch.Invoke(turtle, TDynamicInvocation.Create(command.Name, ivMethod, command.Args));
      except
        on e: Exception do
          exit(TStatus.Err('Error on line %d - %s', [command.LineNumber, e.Message]));
      end;
    end;

    var image := surface.MakeImageSnapshot;

    if not Assigned(image) then
      exit(TStatus.Err('Unable to create drawing image'));

    fImage := image;

    SkiaPaintBox.Redraw;

    Result.SetOk;
  except
    on E: Exception do
    begin
      Result.SetErr(E.Message);
    end;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TCanvasFrame.ExportImage: TResult<string>;
begin
  if not Assigned(fImage) then
    exit(TResult<string>.Err('Unable to export an empty image.'));

  ExportDialog.FileName := 'Untitled.png';

  if not ExportDialog.Execute then
    exit(TResult<string>.Ok('Ready.'));

  var filename := ExportDialog.FileName;

  try
    if fImage.EncodeToFile(filename, TSkEncodedImageFormat.PNG, 100) then
      Result.SetOk(filename)
    else
      Result.SetErr('Unable to export image.');
  except
    on e: Exception do
      Result.SetErr('Error exporting image: ' + e.Message);
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TCanvasFrame.SkiaPaintBoxDraw(
    ASender: TObject;
    const ACanvas: ISkCanvas;
    const ADest: TRectF;
    const AOpacity: Single);
begin
  ACanvas.Clear($FF151920);

  if Assigned(fImage) then
    ACanvas.DrawImage(fImage, ADest.Left, ADest.Top);
end;

end.
