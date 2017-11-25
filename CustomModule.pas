unit CustomModule;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, ActnList;

type
  TActionNotification = procedure(Action: TBasicAction) of object;

  TfrmCustomModule = class(TFrame)
  private
    // The list of supported actions
    FSupportedActionList: TList;
    FOnDestroy: TNotifyEvent;

    // Returns the event handler for the action
    function GetNotificationByAction(Action: TBasicAction): TActionNotification;
  protected
    FEnterAsTab : Boolean;
    // Register the supported action
    procedure RegisterAction(const Action: TBasicAction; ANotification: TActionNotification);
    // The successor classes have to overriden this method to register supported actions
    procedure RegisterActions; virtual;
    procedure CMChildKey(var Message: TCMChildKey); message CM_CHILDKEY;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    // Override the base TFrame ExecuteAction behaviour
    function ExecuteAction(Action: TBasicAction): Boolean; override;

    // Returns True if the module supports the action
    function IsActionSupported(Action: TBasicAction): Boolean;
    // Make all supported actions visible and un-supported actions invisible on module activation
    procedure UpdateActionsVisibility; virtual;
    // Updates actions state
    procedure UpdateActionsState; virtual;
    property OnDestroy: TNotifyEvent read FOnDestroy write FOnDestroy;
  end;

  TfrmCustomModuleClass = class of TfrmCustomModule;

implementation

uses dmActions;

{$R *.dfm}

type
  PActionRegisterRecord = ^TActionRegisterRecord;
  TActionRegisterRecord = record
    Action: TBasicAction;
    Notification: TActionNotification;
  end;

{ TfrmCustomModule }

constructor TfrmCustomModule.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FSupportedActionList := TList.Create;
  RegisterActions;
end;

destructor TfrmCustomModule.Destroy;
var
  I: Integer;
begin
  if Assigned(OnDestroy) then
    OnDestroy(self);
  for I := 0 to FSupportedActionList.Count - 1 do
    Dispose(PActionRegisterRecord(FSupportedActionList[I]));
  FSupportedActionList.Free;
  inherited;
end;

procedure TfrmCustomModule.CMChildKey(var Message: TCMChildKey);
begin
  if (FEnterAsTab=false) then
    Exit;
  
  if Message.CharCode = VK_RETURN then begin
    SelectNext(Screen.ActiveControl, not Bool(GetKeyState(VK_SHIFT) and $80), True);
    Message.Result := 1;
  end else
    inherited;
end;

procedure TfrmCustomModule.RegisterAction(const Action: TBasicAction; ANotification: TActionNotification);
var
  ARecord: PActionRegisterRecord;
begin
  New(ARecord);
  ARecord^.Action := Action;
  ARecord^.Notification := ANotification;
  FSupportedActionList.Add(ARecord)
end;

function TfrmCustomModule.GetNotificationByAction(Action: TBasicAction): TActionNotification;
var
  I: Integer;
begin
  Result := nil;
  for I := 0 to FSupportedActionList.Count - 1 do
    if PActionRegisterRecord(FSupportedActionList[I])^.Action = Action then
    begin
       Result := PActionRegisterRecord(FSupportedActionList[I])^.Notification;
       break;
    end;
end;

procedure TfrmCustomModule.RegisterActions;
begin
end;

function TfrmCustomModule.ExecuteAction(Action: TBasicAction): Boolean;
var
  ANotification: TActionNotification;
begin
  ANotification := GetNotificationByAction(Action);
  Result := Assigned(ANotification);
  if Result then
    ANotification(Action);
  UpdateActionsState;
end;

function TfrmCustomModule.IsActionSupported(Action: TBasicAction): Boolean;
begin
  Result := Assigned(GetNotificationByAction(Action));
end;

procedure TfrmCustomModule.UpdateActionsState;
begin
end;

procedure TfrmCustomModule.UpdateActionsVisibility;
var
  I: Integer;
  Action: TBasicAction;
begin
  for I := 0 to AppActions.ActionCount - 1 do
  begin
    Action := AppActions.Actions[I];
    if Action is TCustomAction then
      TCustomAction(Action).Visible := IsActionSupported(Action);
  end;
end;

end.
