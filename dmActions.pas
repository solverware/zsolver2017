unit dmActions;

interface

uses
  SysUtils, Classes, AppEvnts, XPStyleActnCtrls, ActnList, ActnMan,
  System.Actions, Vcl.ImgList, Vcl.Controls, cxGraphics;//, Vcl.StdActns;

type
  TdmAppActions = class(TDataModule)
    ActionManager: TActionManager;
    Action1: TAction;
    Action2: TAction;
    Action3: TAction;
    PrintPreviewAction: TAction;
    hotImages: TcxImageList;
    procedure ActionManagerExecute(Action: TBasicAction;
      var Handled: Boolean);
  private
    function GetActionCount: Integer;
    function GetAction(Index: Integer): TBasicAction;
    // VCL actions disabled UI controls if there is no events assigned to them
    // The easiest solution to avoid this is to assign the dummy event
    procedure DoFakeVCLAction(Sender: TObject);
    procedure FakeVCLActions;
  public
    constructor Create(AOwner: TComponent); override;
    // return the action count
    property ActionCount: Integer read GetActionCount;
    property Actions[Index: Integer]: TBasicAction read GetAction;
  end;

var
  dmAppActions: TdmAppActions;

// returns the global instance of Actions class
function AppActions: TdmAppActions;

implementation

uses Forms, Modules, CodeSiteLogging;


{$R *.dfm}

// returns the global instance of Actions class
function AppActions: TdmAppActions;
begin
  if(dmAppActions = nil) then
    dmAppActions := TdmAppActions.Create(Application);
  Result := dmAppActions;
end;

{ TdmAppActions }
constructor TdmAppActions.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FakeVCLActions;
end;

procedure TdmAppActions.FakeVCLActions;
var
  I: Integer;
begin
  CodeSite.EnterMethod('FakeVCLActions');
  for I := 0 to ActionCount - 1 do
  begin
    Actions[I].OnExecute := DoFakeVCLAction;
    CodeSite.Send('Actions[i].Name', Actions[i].Name);
  end;
  CodeSite.ExitMethod('FakeVCLActions');
end;

procedure TdmAppActions.DoFakeVCLAction(Sender: TObject);
begin
  //do nothing
  CodeSite.EnterMethod('DoFakeVCLAction');
  CodeSite.ExitMethod('DoFakeVCLAction');
end;

function TdmAppActions.GetActionCount: Integer;
begin
  CodeSite.EnterMethod('GetActionCount');
  Result := ActionManager.ActionCount;
  CodeSite.Send('ActionCount', Result);
  CodeSite.ExitMethod('GetActionCount');
end;

function TdmAppActions.GetAction(Index: Integer): TBasicAction;
begin
  CodeSite.EnterMethod('GetAction');
  Result := ActionManager.Actions[Index];
  CodeSite.ExitMethod('GetAction');
end;

// Handler for Execute event of ActionManager component
procedure TdmAppActions.ActionManagerExecute(Action: TBasicAction;
  var Handled: Boolean);
begin
  // Call the ExecuteAction method of the currently showing module
  if (ModuleInfoManager.ActiveModuleInfo <> nil) then
    Handled := ModuleInfoManager.ActiveModuleInfo.Module.ExecuteAction(Action);
end;

end.
