unit Main;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants,
  System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.Buttons, Vcl.ImgList, Vcl.Imaging.pngimage, Vcl.ComCtrls,
  NodeType, Vcl.Menus, Vcl.ExtCtrls, Settings, IconsHandler, Vcl.ToolWin,
  System.StrUtils, System.Generics.Collections, System.Types,
  System.RegularExpressions, Vcl.ActnMan, Vcl.ActnCtrls;

type
  TfmMain = class(TForm)
    dlgOpenList: TOpenDialog;
    pmList: TPopupMenu;
    pmTree: TPopupMenu;
    NAddToTree: TMenuItem;
    NDeleteFromTree: TMenuItem;
    splListTree: TSplitter;
    pnlLeft: TPanel;
    lb1: TListBox;
    pnlRight: TPanel;
    tv1: TTreeView;
    StatusBar: TStatusBar;
    dlgSaveTree: TSaveDialog;
    N1: TMenuItem;
    N2: TMenuItem;
    MainMenu: TMainMenu;
    N3: TMenuItem;
    nbtnOpenList: TMenuItem;
    nbtnSaveTree: TMenuItem;
    nbtnSaveAsTree: TMenuItem;
    ilIcons: TImageList;
    ilTree: TImageList;
    dlgOpenTree: TOpenDialog;
    nbtnOpenTree: TMenuItem;
    pnlBetween: TPanel;
    bbtnFromTreeToList: TBitBtn;
    bbtnFromListToTree: TBitBtn;
    ctrlbr2: TControlBar;
    edtOpenTree: TEdit;
    bbtnSaveAsTreeToFile: TBitBtn;
    bbtnOpenTree: TBitBtn;
    bbtnSaveTreeToFile: TBitBtn;
    bbtnDelete: TBitBtn;
    bbtnAdd: TBitBtn;
    ctrlbr1: TControlBar;
    bbtnOpenList: TBitBtn;
    edtOpenList: TEdit;
    pnl1: TPanel;
    procedure FormCreate(Sender: TObject);
    procedure bbtnOpenListClick(Sender: TObject);
    procedure tv1DblClick(Sender: TObject);
    procedure tv1Edited(Sender: TObject; Node: TTreeNode; var S: string);
    procedure tv1MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BeforeDelete(Node: TTreeNode);
    procedure tv1DragOver(Sender, Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean);
    procedure tv1EndDrag(Sender, Target: TObject; X, Y: Integer);
    procedure tv1DragDrop(Sender, Source: TObject; X, Y: Integer);
    procedure bbtnSaveTreeToFileClick(Sender: TObject);
    procedure bbtnFromListToTreeClick(Sender: TObject);
    procedure bbtnFromTreeToListClick(Sender: TObject);
    procedure lb1MouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure tv1MouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure NAddToTreeClick(Sender: TObject);
    procedure NDeleteFromTreeClick(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure bbtnAddClick(Sender: TObject);
    procedure bbtnDeleteClick(Sender: TObject);
    procedure bbtnSaveAsTreeToFileClick(Sender: TObject);
    procedure N1Click(Sender: TObject);
    procedure N2Click(Sender: TObject);
    procedure nbtnOpenListClick(Sender: TObject);
    procedure nbtnSaveTreeClick(Sender: TObject);
    procedure nbtnSaveAsTreeClick(Sender: TObject);
    procedure lb1MouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure bbtnOpenTreeClick(Sender: TObject);
    procedure tv1Editing(Sender: TObject; Node: TTreeNode; var AllowEdit: Boolean);
    procedure lb1DblClick(Sender: TObject);
    procedure nbtnOpenTreeClick(Sender: TObject);
    procedure lb1KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure tv1KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    FSettings: TSettings;
    FIconsHandler: TIconsHandler;
    function CheckForUniqueName(Tree: TTreeView; Name: string): boolean;
    function CheckForUniqueName2(Tree: TTreeView; SourceNode, TargetNode: TTreeNode): boolean;
    function GetUniqueIndexByDefaultName(Node: TTreeNode; BaseName: string): string;
    procedure AddUniqueNode(TreeView: TTreeView; ParentNode: TTreeNode; BaseName: string);
    procedure MoveFromListToTree(ListBox: TListBox; TreeView: TTreeView);
    procedure MoveFromTreeToList(TreeView: TTreeView; ListBox: TListBox);
    procedure MoveFromTreeToTree(TreeView: TTreeView; SourceNode, TargetNode: TTreeNode);
    procedure OpenTreeFromFile(TreeView: TTreeView; const FileName: string);
    procedure SaveTreeToFile(TreeView: TTreeView; const FileName: string);
    procedure AssignIconsFromImageList();
    { Private declarations }
  public
    property Settings: TSettings read FSettings write FSettings;
    property IconsHandler: TIconsHandler read FIconsHandler write FIconsHandler;
    { Public declarations }
  end;

var
  fmMain: TfmMain;

implementation

{$R *.dfm}

function TfmMain.CheckForUniqueName(Tree: TTreeView; Name: string): boolean;
var
  Node: TTreeNode;
  Count: Integer;
begin
  Result := True;

  Node := nil;

  if Assigned(Tree.Selected) then
    Node := Tree.Selected
  else
    Exit;

  if Node.Level = 0 then
    Node := Tree.Items.GetFirstNode
  else
    Node := Tree.Selected.Parent;

  while Node <> nil do
  begin
    if Name = Node.Text then
    begin
      Result := False;
      Break;
    end;
    Node := Node.getNextSibling;
  end;
end;

function TfmMain.CheckForUniqueName2(Tree: TTreeView; SourceNode, TargetNode: TTreeNode): boolean;
var
  Node: TTreeNode;
  Count: Integer;
begin
  Result := True;

  Node := nil;

//  if Assigned(Tree.Selected) then
//    Node := TargetNode
//  else
//    Exit;

//  if TargetNode.Level = 0 then
//    Node := Tree.Items.GetFirstNode
//  else
  Node := TargetNode.getFirstChild;

  if not Assigned(Node) then
    Exit;

  while Node <> nil do
  begin
    if SourceNode.Text = Node.Text then
    begin
      Result := False;
      Break;
    end;
    Node := Node.getNextSibling;
  end;
end;

function TfmMain.GetUniqueIndexByDefaultName(Node: TTreeNode; BaseName: string): string;
var
  Index: Integer;
  UsedIndexes: TList<Integer>;
  RegEx: TRegEx;
  Match: TMatch;
  BrothersCount: Integer;
begin
  Index := 0;
  BrothersCount := 0;
  UsedIndexes := TList<Integer>.Create;
  try
    RegEx := TRegEx.Create(BaseName + '\s*\((\d+)\)');

    UsedIndexes.Add(0);
    UsedIndexes.Add(1);

    while Node <> nil do
    begin
      Match := RegEx.Match(Node.Text);
      if Match.Success then
        UsedIndexes.Add(StrToInt(Match.Groups[1].Value));
      Node := Node.getNextSibling;
      Inc(BrothersCount);
    end;

    while UsedIndexes.IndexOf(Index) >= 0 do
      Inc(Index);

    if BrothersCount = 0 then
      Result := BaseName
    else
      Result := BaseName + ' (' + IntToStr(Index) + ')';

  finally
    UsedIndexes.Free;
  end;
end;

procedure TfmMain.AddUniqueNode(TreeView: TTreeView; ParentNode: TTreeNode; BaseName: string);
var
  NewNode: TTreeNode;
  NewName: string;
  Node: TTreeNode;
begin
  if Assigned(ParentNode) then
    if Assigned(ParentNode.Data) then
      if TNodeData(ParentNode.Data).NodeType = ntFilm then
        Exit;

  if Assigned(ParentNode) then
    Node := ParentNode.GetFirstChild
  else
    Node := TreeView.Items.GetFirstNode;

  NewName := GetUniqueIndexByDefaultName(Node, BaseName);

  if Assigned(ParentNode) then
  begin
    NewNode := TreeView.Items.AddChild(ParentNode, NewName)
  end
  else
  begin
    NewNode := TreeView.Items.Add(ParentNode, NewName);
  end;

  if Assigned(NewNode) then
    with NewNode do
    begin
      Data := TNodeData.Create(ntFolder);
      ImageIndex := 0;
      SelectedIndex := 0;
    end;

  if Assigned(ParentNode) then
    ParentNode.Expanded := True;
end;

procedure TfmMain.bbtnAddClick(Sender: TObject);
begin
  AddUniqueNode(tv1, tv1.Selected, Settings.DefaultFolderName);
end;

procedure TfmMain.MoveFromTreeToList(TreeView: TTreeView; ListBox: TListBox);
var
  I: integer;
begin
  for I := TreeView.SelectionCount - 1 downto 0 do
  begin
    if Assigned(TreeView.Selections[I]) then
      if Assigned(TreeView.Selections[I].Data) then
        if TreeView.Selections[I].Selected then
        begin
          if TNodeData(TreeView.Selections[I].Data).NodeType = ntFilm then
            ListBox.Items.Add(TreeView.Selections[I].Text)
          else if TNodeData(TreeView.Selections[I].Data).NodeType = ntFolder then
            BeforeDelete(TreeView.Selections[I]);

          TreeView.Selections[I].Delete;
        end;
  end;
end;

procedure TfmMain.bbtnDeleteClick(Sender: TObject);
begin
  MoveFromTreeToList(tv1, lb1);
end;

procedure TfmMain.MoveFromTreeToTree(TreeView: TTreeView; SourceNode, TargetNode: TTreeNode);
begin
  if Assigned(SourceNode) and Assigned(TargetNode) then
    if CheckForUniqueName2(TreeView, SourceNode, TargetNode) then
    begin
      SourceNode.MoveTo(TargetNode, naAddChild);
      SourceNode.Expand(True);
    end
    else
      ShowMessage('Каталог с таким именем уже существует');
end;

procedure TfmMain.MoveFromListToTree(ListBox: TListBox; TreeView: TTreeView);
var
  curTV, nextNode: TTreeNode;
  tNode: TNodeData;
  I: Integer;
  BufList: TStringList;
begin
  if not Assigned(TreeView.Selected) then
  begin
    ShowMessage('Выделите целевой каталог в дереве');
    Exit;
  end;

  curTV := TreeView.Selected;
  tNode := nil;

  if not Assigned(curTV) then
    Exit;

  if Assigned(curTV.Data) then
    tNode := TNodeData(curTV.Data);

  if Assigned(tNode) then
    if tNode.NodeType = ntFolder then
    begin
      try
        BufList := TStringList.Create();

        ListBox.Items.BeginUpdate;
        tv1.Items.BeginUpdate;

        for I := 0 to ListBox.Items.Count - 1 do
          if ListBox.Selected[I] then
            BufList.Add(ListBox.Items[I]);

        for I := ListBox.Items.Count - 1 downto 0 do
          if ListBox.Selected[I] then
            ListBox.Items.Delete(I);

        for I := 0 to BufList.Count - 1 do
        begin
          nextNode := tv1.Items.AddChild(curTV, BufList[I]);
          nextNode.Data := TNodeData.Create(ntFilm);
          nextNode.ImageIndex := 1;
          nextNode.SelectedIndex := 1;
          curTV.Expand(False);
        end;
      finally
        ListBox.Items.EndUpdate;
        tv1.Items.EndUpdate;
        BufList.Free();
      end;
    end;
end;

procedure TfmMain.bbtnFromListToTreeClick(Sender: TObject);
begin
  MoveFromListToTree(lb1, tv1);
end;

procedure TfmMain.bbtnFromTreeToListClick(Sender: TObject);
begin
  bbtnDelete.Click;
end;

procedure TfmMain.bbtnOpenListClick(Sender: TObject);
begin
  if dlgOpenList.Execute then
  begin
    lb1.Items.LoadFromFile(dlgOpenList.FileName);
    Settings.LastOpenList := dlgOpenList.FileName;
    edtOpenList.Text := dlgOpenList.FileName;
  end;
end;

procedure TfmMain.bbtnSaveAsTreeToFileClick(Sender: TObject);
begin
  with dlgSaveTree do
  begin
    InitialDir := Settings.LastSaveTree;
    Filter := 'Текстовые файлы (*.txt)|*.txt|Все файлы (*.*)|*.*|Без расширения|*.*';
    FilterIndex := 1;
    DefaultExt := 'txt';
    if Execute then
    begin
      SaveTreeToFile(tv1, FileName);
      Settings.LastSaveTree := dlgSaveTree.FileName;
    end;
  end;
end;

procedure TfmMain.bbtnSaveTreeToFileClick(Sender: TObject);
begin
  if FileExists(Settings.LastSaveTree) then
    SaveTreeToFile(tv1, Settings.LastSaveTree)
  else
    ShowMessage('Путь не найден');
end;

procedure TfmMain.OpenTreeFromFile(TreeView: TTreeView; const FileName: string);
var
  FilmList: TStringList;
  Delimiter: string[1];
  PathInParts: TStringDynArray;
  PathsDictionary: TDictionary<string, TTreeNode>;
  tmpS: string;
  I, J: Integer;
  tNode, ParentNode: TTreeNode;
begin
  try
    PathsDictionary := TDictionary<string, TTreeNode>.Create;
    FilmList := TStringList.Create;
    FilmList.LoadFromFile(FileName);
    Delimiter := '\';

    TreeView.Items.BeginUpdate;
    TreeView.Items.Clear;

    for I := 0 to FilmList.Count - 1 do
    begin
      PathInParts := SplitString(FilmList[I], Delimiter);
      ParentNode := nil;
      tmpS := '';

      for J := Low(PathInParts) to High(PathInParts) do
      begin
        if tmpS = '' then
          tmpS := PathInParts[J]
        else
          tmpS := tmpS + Delimiter + PathInParts[J];

        if not PathsDictionary.TryGetValue(tmpS, tNode) then
        begin
          //создаем новый узел
          if ParentNode = nil then
            tNode := TreeView.Items.Add(nil, PathInParts[J])
          else
            tNode := TreeView.Items.AddChild(ParentNode, PathInParts[J]);

          if J < High(PathInParts) then
          begin
            //каталог
            tNode.Data := TNodeData.Create(ntFolder);
            tNode.ImageIndex := 0;
            tNode.SelectedIndex := 0;
          end
          else
          begin
            //фильм
            tNode.Data := TNodeData.Create(ntFilm);
            tNode.ImageIndex := 1;
            tNode.SelectedIndex := 1;
          end;

          //добавляем в словарь
          PathsDictionary.Add(tmpS, tNode);
        end;

        ParentNode := tNode;
      end;
    end;

    TreeView.FullExpand;
  finally
    TreeView.Items.EndUpdate;
    PathsDictionary.Free;
    FilmList.Free;
  end;
end;

procedure TfmMain.SaveTreeToFile(TreeView: TTreeView; const FileName: string);
var
  PathsList: TStringList;
  i: Integer;

  procedure ProcessNode(Node: TTreeNode; const CurrentPath: string);
  var
    ChildNode: TTreeNode;
    NewPath: string;
  begin
    if not Assigned(Node) then
      Exit;

    if Assigned(Node.Data) then
    begin
      case TNodeData(Node.Data).NodeType of
        ntFolder:
          begin
            NewPath := CurrentPath + Node.Text + '\';

            ChildNode := Node.getFirstChild;
            while ChildNode <> nil do
            begin
              ProcessNode(ChildNode, NewPath);
              ChildNode := ChildNode.GetNextSibling;
            end;
          end;

        ntFilm:
          begin
            PathsList.Add(CurrentPath + Node.Text);
          end;
      end;
    end;
  end;

begin
  if TreeView.Items.Count < 0 then
    Exit;

  PathsList := TStringList.Create;
  try
    for i := 0 to tv1.Items.Count - 1 do
    begin
      if tv1.Items[i].Parent = nil then
        ProcessNode(tv1.Items[i], '');
    end;

    PathsList.SaveToFile(FileName);
    ShowMessage('Сохранено записей: ' + IntToStr(PathsList.Count));
  finally
    PathsList.Free;
  end;
end;

procedure TfmMain.BeforeDelete(Node: TTreeNode);
var
  ChildNode: TTreeNode;
begin
  if not Assigned(Node) then
    Exit;

  ChildNode := Node.getFirstChild;

  while ChildNode <> nil do
  begin
    if TNodeData(ChildNode.Data).NodeType = ntFilm then
      lb1.Items.Add(ChildNode.Text)
    else if TNodeData(ChildNode.Data).NodeType = ntFolder then
      BeforeDelete(ChildNode);

    ChildNode := ChildNode.getNextSibling;
  end;
end;

procedure TfmMain.bbtnOpenTreeClick(Sender: TObject);
begin
  if dlgOpenTree.Execute then
  begin
    tv1.Items.Clear;
    OpenTreeFromFile(tv1, dlgOpenTree.FileName);
    Settings.LastOpenTree := dlgOpenTree.FileName;
    edtOpenTree.Text := dlgOpenTree.FileName;
  end;
end;

procedure TfmMain.FormCreate(Sender: TObject);
begin
  Settings := TSettings.Create(Self);

  if FileExists(Settings.LastOpenList) then
    lb1.Items.LoadFromFile(Settings.LastOpenList);

  edtOpenList.Text := Settings.LastOpenList;

//  IconsHandler := TIconsHandler.Create(Settings.IconsPath);
//  IconsHandler.LoadIcons([bbtnOpen, bbtnFromListToTree, bbtnFromTreeToList, bbtnSaveTreeToFile, bbtnAdd, bbtnDelete, bbtnSaveAsTreeToFile],
//  ['OpenFolder.bmp', 'ToRight.bmp', 'ToLeft.bmp', 'Save.bmp', 'Add.bmp', 'Delete.bmp', 'SaveAs.bmp']);

  AssignIconsFromImageList();

  tv1.Images := ilTree;

  lb1.DragMode := dmAutomatic;
  tv1.DragMode := dmAutomatic;

  StatusBar.SimpleText := ' ';

  fmMain.Caption := 'Viewer 1.1';
end;

procedure TfmMain.FormDestroy(Sender: TObject);
begin
  Settings.Destroy;
end;

procedure TfmMain.FormResize(Sender: TObject);
var
  l: Integer;
begin
  pnlLeft.ClientWidth := (fmMain.ClientWidth - splListTree.ClientWidth - pnlBetween.ClientWidth) div 2 - 2;
  splListTree.Left := pnlLeft.ClientWidth + splListTree.Width div 2;
  pnlRight.ClientWidth := pnlLeft.ClientWidth + splListTree.ClientWidth;
  l := 2;
  bbtnFromListToTree.Top := (pnlBetween.Height - l) div 2 - bbtnFromListToTree.Height;
  bbtnFromTreeToList.Top := (pnlBetween.Height + l) div 2;
end;

procedure TfmMain.lb1DblClick(Sender: TObject);
begin
  MoveFromListToTree(lb1, tv1);
end;

procedure TfmMain.lb1KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  case Key of
    VK_TAB:
      tv1.SetFocus;
    VK_F6:
      MoveFromListToTree(lb1, tv1);
  end;
end;

procedure TfmMain.lb1MouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if ssLeft in Shift then
    if lb1.ItemIndex >= 0 then
    begin
      lb1.BeginDrag(False);
    end;
end;

procedure TfmMain.lb1MouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
begin
  if Button = mbRight then
  begin
    P := lb1.ClientToScreen(Point(X, Y));
    pmList.Popup(P.X, P.Y);
  end;
end;

procedure TfmMain.NDeleteFromTreeClick(Sender: TObject);
begin
  bbtnDelete.Click;
end;

procedure TfmMain.N1Click(Sender: TObject);
begin
  bbtnAdd.Click;
end;

procedure TfmMain.N2Click(Sender: TObject);
begin
  bbtnDelete.Click;
end;

procedure TfmMain.nbtnOpenListClick(Sender: TObject);
begin
  bbtnOpenList.Click;
end;

procedure TfmMain.nbtnSaveTreeClick(Sender: TObject);
begin
  bbtnSaveTreeToFile.Click;
end;

procedure TfmMain.nbtnSaveAsTreeClick(Sender: TObject);
begin
  bbtnSaveAsTreeToFile.Click;
end;

procedure TfmMain.nbtnOpenTreeClick(Sender: TObject);
begin
  bbtnOpenTree.Click;
end;

procedure TfmMain.NAddToTreeClick(Sender: TObject);
begin
  bbtnFromListToTree.Click;
end;

procedure TfmMain.tv1DblClick(Sender: TObject);
begin
  if Assigned(tv1.Selected) then
//    tv1.Selected.EditText;
    bbtnDelete.Click;
end;

procedure TfmMain.tv1DragDrop(Sender, Source: TObject; X, Y: Integer);
begin
  if Sender = Source then
  begin
    MoveFromTreeToTree(tv1, tv1.Selected, tv1.GetNodeAt(X, Y));
  end
  else
  begin
    tv1.Selected := tv1.GetNodeAt(X, Y);
    MoveFromListToTree(lb1, tv1);
  end;
end;

procedure TfmMain.tv1DragOver(Sender, Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean);
var
  tNode: TTreeNode;
begin
  tNode := tv1.GetNodeAt(X, Y);
  Accept := (Sender = tv1) and ((Source = lb1) or (Source = tv1)) and Assigned(tNode) and Assigned(tNode.Data);
  Accept := Accept and (TObject(tNode.Data) is TNodeData) and (TNodeData(tNode.Data).NodeType = ntFolder);
end;

procedure TfmMain.tv1Edited(Sender: TObject; Node: TTreeNode; var S: string);
var
  tS: string;
begin
  tS := Node.Text;
  if not CheckForUniqueName(tv1, S) then
  begin
    ShowMessage('Имя не уникально');
    S := tS;
    tv1.SetFocus;
    Node.EditText;
    Exit;
  end;
end;

procedure TfmMain.tv1Editing(Sender: TObject; Node: TTreeNode; var AllowEdit: Boolean);
begin
//
end;

procedure TfmMain.tv1EndDrag(Sender, Target: TObject; X, Y: Integer);
begin
  Screen.Cursor := crDefault;
end;

procedure TfmMain.tv1KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  case Key of
    VK_TAB:
      lb1.SetFocus;
    VK_F6:
      MoveFromTreeToList(tv1, lb1);
    VK_F7:
      AddUniqueNode(tv1, tv1.Selected, Settings.DefaultFolderName);
  end;
end;

procedure TfmMain.tv1MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Node: TTreeNode;
begin
  Node := tv1.GetNodeAt(X, Y);
  if Node = nil then
    tv1.Selected := nil;
end;

procedure TfmMain.tv1MouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
begin
  if Button = mbRight then
  begin
    P := tv1.ClientToScreen(Point(X, Y));
    pmTree.Popup(P.X, P.Y);
  end;
end;

procedure TfmMain.AssignIconsFromImageList();
begin
  with ilIcons do
  begin
    GetBitmap(0, bbtnAdd.Glyph);
    GetBitmap(1, bbtnDelete.Glyph);
    GetBitmap(2, bbtnOpenList.Glyph);
    GetBitmap(3, bbtnSaveTreeToFile.Glyph);
    GetBitmap(4, bbtnSaveAsTreeToFile.Glyph);
    GetBitmap(5, bbtnFromTreeToList.Glyph);
    GetBitmap(6, bbtnFromListToTree.Glyph);
    GetBitmap(2, bbtnOpenTree.Glyph);
  end;
end;

end.

