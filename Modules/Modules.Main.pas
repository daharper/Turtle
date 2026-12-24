unit Modules.Main;

interface

uses
  System.SysUtils, System.Classes, FMX.Types, FMX.Controls, System.ImageList, FMX.ImgList;

type
  TMainModule = class(TDataModule)
    MainStyleBook: TStyleBook;
    ilMain: TImageList;
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  MainModule: TMainModule;

implementation

{%CLASSGROUP 'FMX.Controls.TControl'}

{$R *.dfm}

end.
