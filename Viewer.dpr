program Viewer;

uses
  Vcl.Forms,
  Main in 'Main.pas' {Form1},
  NodeType in 'NodeType.pas',
  Settings in 'Settings.pas',
  IconsHandler in 'IconsHandler.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TfmMain, fmMain);
  Application.Run;
end.
