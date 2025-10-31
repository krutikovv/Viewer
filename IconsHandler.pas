unit IconsHandler;

interface

uses
  Vcl.Graphics, Vcl.ImgList, Vcl.Buttons, Vcl.Controls, System.SysUtils,
  System.Classes;

type
  TIconsHandler = class
  private
    FIconsPath: string;
    function LoadBmp(const aFileName: string): TBitmap;
    function ResizeBmp(aBmp: TBitMap; aSize: Integer): TBitmap;
  public
    constructor Create(const aIconsPath: string);
    procedure AssignBmpToBbtn(const aBbtn: TBitBtn; const aIconName: string);
    procedure LoadIcons(const aBbtns: array of TBitBtn; const aIconNames: array of string);

    property IconsPath: string read FIconsPath write FIconsPath;
  end;

implementation

constructor TIconsHandler.Create(const aIconsPath: string);
begin
  FIconsPath := aIconsPath;
end;

function TIconsHandler.LoadBmp(const aFileName: string): TBitmap;
var
 tBmp: TBitmap;
begin
  Result := nil;
  if not FileExists(FIconsPath + aFileName) then
    Exit;

  Result := TBitmap.Create;
  try
    Result.LoadFromFile(FIconsPath + aFileName);
  except
    Result.Free;
    raise;
  end;
end;

function TIconsHandler.ResizeBmp(aBmp: TBitMap; aSize: Integer): TBitmap;
begin
  Result := TBitmap.Create;
  Result.Width := aSize;
  Result.Height := aSize;
  Result.Canvas.StretchDraw(Rect(0, 0, aSize, aSize), aBmp);
end;

procedure TIconsHandler.AssignBmpToBbtn(const aBbtn: TBitBtn; const aIconName: string);
var
  Bmp: TBitmap;
begin
  Bmp := LoadBmp(aIconName);
  Bmp := ResizeBmp(Bmp, 16);
  if Assigned(Bmp) then
  try
     aBbtn.Glyph := Bmp;
  finally
    Bmp.Free;
  end;
end;

procedure TIconsHandler.LoadIcons(const aBbtns: array of TBitBtn; const aIconNames: array of string);
var
  I: Integer;
begin
  for I := Low(aBbtns) to High(aBbtns) do
    AssignBmpToBbtn(aBbtns[I], aIconNames[I]);
end;

end.

