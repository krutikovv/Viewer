unit Settings;

interface

uses
  System.IniFiles, System.SysUtils, Vcl.Forms, Vcl.ExtCtrls;

type
  TSettings = class
  private
    FForm: TForm;
    FIniFile: TIniFile;
    FLeftPanelWidth: Integer;
    FLastOpenList: string;
    FLastOpenTree: string;
    FIconsPath: string;
    FLastSaveTree: string;
    FDefaultFolderName: string;
    function GetIniPath: string;
  public
    constructor Create(aForm: TForm);
    destructor Destroy; override;
    procedure LoadFormState(Form: TForm);
    procedure SaveFormState(Form: TForm);
    procedure LoadSettings;
    procedure SaveSettings;
    property LeftPanelWidth: Integer read FLeftPanelWidth write FLeftPanelWidth;
    property LastOpenList: string read FLastOpenList write FLastOpenList;
    property LastOpenTree: string read FLastOpenTree write FLastOpenTree;
    property IconsPath: string read FIconsPath write FIconsPath;
    property LastSaveTree: string read FLastSaveTree write FLastSaveTree;
    property DefaultFolderName: string read FDefaultFolderName write FDefaultFolderName;
  end;

implementation

constructor TSettings.Create(aForm: TForm);
begin
  FForm := aForm;
  FIniFile := TIniFile.Create(GetIniPath);
  LoadSettings;
end;

destructor TSettings.Destroy;
begin
  SaveSettings;
  FIniFile.Free;
  inherited;
end;

function TSettings.GetIniPath: string;
begin
  result := ExtractFilePath(ParamStr(0)) + 'Settings\';
  ForceDirectories(result);
  result := result + 'settings.ini';
end;

procedure TSettings.LoadFormState(Form: TForm);
begin
  Form.Left := FIniFile.ReadInteger('Form', Form.Name + '_Left', Form.Left);
  Form.Top := FIniFile.ReadInteger('Form', Form.Name + '_Top', Form.Top);
  Form.Width := FIniFile.ReadInteger('Form', Form.Name + '_Width', Form.Width);
  Form.Height := FIniFile.ReadInteger('Form', Form.Name + '_Height', Form.Height);
  TSplitter(Form).Left := FIniFile.ReadInteger('Form', TSplitter(Form).Name + 'Left', TSplitter(Form).Left);
end;

procedure TSettings.SaveFormState(Form: TForm);
begin
  FIniFile.WriteInteger('Form', Form.Name + '_Left', Form.Left);
  FIniFile.WriteInteger('Form', Form.Name + '_Top', Form.Top);
  FIniFile.WriteInteger('Form', Form.Name + '_Width', Form.Width);
  FIniFile.WriteInteger('Form', Form.Name + '_Height', Form.Height);
  FIniFile.WriteInteger('Form', TSplitter(Form).Name + '_Left', TSplitter(Form).Left);
end;

procedure TSettings.LoadSettings;
begin
  LoadFormState(FForm);
  FLeftPanelWidth := FIniFile.ReadInteger('Layout', 'LeftPanelWidth', 300);
  FLastOpenList := FIniFile.ReadString('Paths', 'LastOpenList', 'C:\');
  FLastOpenTree := FIniFile.ReadString('Paths', 'LastOpenTree', 'C:\');
  FIconsPath := FIniFile.ReadString('Paths', 'IconsPath', ExtractFilePath(ParamStr(0)) + 'Icons\');
  FLastSaveTree := FIniFile.ReadString('Paths', 'LastSavePathTree', ExtractFilePath(ParamStr(0)) + 'Output\');
  FDefaultFolderName := FIniFile.ReadString('Default', 'DefaultFolderName', 'Новая папка');
end;

procedure TSettings.SaveSettings;
begin
  SaveFormState(FForm);
  FIniFile.WriteString('Paths', 'LastOpenList', FLastOpenList);
  FIniFile.WriteString('Paths', 'LastOpenTree', FLastOpenTree);
  FIniFile.WriteInteger('Layout', 'LeftPanelWidth', FLeftPanelWidth);
  FIniFile.WriteString('Paths', 'IconsPath', FIconsPath);
  FIniFile.WriteString('Paths', 'LastSavePathTree', FLastSaveTree);
  FIniFile.WriteString('Default', 'DefaultFolderName', FDefaultFolderName);
end;

end.

