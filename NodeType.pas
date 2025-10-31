unit NodeType;

interface

//ntFolder - каталог, созданный оператором
//ntFilm - фильм, перенесенный в каталог из списка
type
  TNodeType = (ntFolder, ntFilm);

  TNodeData = class
  private
    FType: TNodeType;
  public
    constructor Create(ANodeType: TNodeType);
    property NodeType: TNodeType read FType write FType;
  end;

implementation

constructor TNodeData.Create(ANodeType: TNodeType);
begin
  inherited Create;
  FType := ANodeType;
end;

end.
