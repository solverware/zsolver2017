unit module1;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, custommodule, StdCtrls, modules;

type
  //The module have to be inherited from the custom module class
  TfrmModule1 = class(TfrmCustomModule)
    Label1: TLabel;
    CheckBox1: TCheckBox;
    Label2: TLabel;
    Edit1: TEdit;
    procedure CheckBox1Click(Sender: TObject);
  private
    // Handler for Action1
    procedure DoAction1(Action: TBasicAction);
  protected
    // Register supported actions
    procedure RegisterActions; override;
  public
    // Update actions state
    procedure UpdateActionsState; override;
  end;

implementation

uses dmActions, CodeSiteLogging;

{$R *.dfm}

{ TfrmModule1 }

procedure TfrmModule1.RegisterActions;
begin
  CodeSite.EnterMethod('RegisterActions');
  inherited RegisterActions;
  // Register Action1 into the supported actions list 
  RegisterAction(AppActions.Action1, DoAction1);
  CodeSite.ExitMethod('RegisterActions');
end;

procedure TfrmModule1.UpdateActionsState;
begin
  CodeSite.EnterMethod('UpdateActionsState');
  inherited UpdateActionsState;
  // Made action1 enabled if the checkbox1 is unchecked
  AppActions.Action1.Enabled := not CheckBox1.Checked;
  CodeSite.Send('AppActions.Action1.Enabled', AppActions.Action1.Enabled);
  CodeSite.ExitMethod('UpdateActionsState');
end;

// Show the number Action1 has been performed in the Edit1
procedure TfrmModule1.DoAction1(Action: TBasicAction);
begin
  CodeSite.EnterMethod('DoAction1');
  Edit1.Text := IntToStr(StrToInt(Edit1.Text) + 1);
  CodeSite.ExitMethod('DoAction1');
end;

procedure TfrmModule1.CheckBox1Click(Sender: TObject);
begin
  CodeSite.EnterMethod('CheckBox1Click');
  UpdateActionsState;
  CodeSite.ExitMethod('CheckBox1Click');
end;

initialization
  // Register the class within our Application Framework
  ModuleInfoManager.RegisterModule('Module1', TfrmModule1, ModuleInfoManager.GetCategoryByName('Category 1'), 0);

end.
