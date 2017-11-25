program zSolver;

uses
  Vcl.Forms,
  main in 'views\main.pas' {MainForm},
  AGA8 in 'models\AGA8.pas',
  CustomModule in 'CustomModule.pas' {frmCustomModule: TFrame},
  dmActions in 'dmActions.pas' {dmAppActions: TDataModule},
  module1 in 'module1.pas' {frmModule1: TFrame},
  Modules in 'Modules.pas',
  zSolverModule in 'zSolverModule.pas' {frmZSolver: TFrame},
  ISO12213_2 in 'models\ISO12213_2.pas',
  AGA8Solver in 'models\AGA8Solver.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TMainForm, MainForm);
  Application.CreateForm(TdmAppActions, dmAppActions);
  Application.Run;
end.
