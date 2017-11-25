unit main;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Modules, Vcl.ExtCtrls, cxGraphics,
  cxControls, cxLookAndFeels, cxLookAndFeelPainters, dxSkinsCore, dxSkinBlack,
  dxSkinBlue, dxSkinBlueprint, dxSkinCaramel, dxSkinCoffee, dxSkinDarkRoom,
  dxSkinDarkSide, dxSkinDevExpressDarkStyle, dxSkinDevExpressStyle, dxSkinFoggy,
  dxSkinGlassOceans, dxSkinHighContrast, dxSkiniMaginary, dxSkinLilian,
  dxSkinLiquidSky, dxSkinLondonLiquidSky, dxSkinMcSkin, dxSkinMetropolis,
  dxSkinMetropolisDark, dxSkinMoneyTwins, dxSkinOffice2007Black,
  dxSkinOffice2007Blue, dxSkinOffice2007Green, dxSkinOffice2007Pink,
  dxSkinOffice2007Silver, dxSkinOffice2010Black, dxSkinOffice2010Blue,
  dxSkinOffice2010Silver, dxSkinOffice2013DarkGray, dxSkinOffice2013LightGray,
  dxSkinOffice2013White, dxSkinPumpkin, dxSkinSeven, dxSkinSevenClassic,
  dxSkinSharp, dxSkinSharpPlus, dxSkinSilver, dxSkinSpringTime, dxSkinStardust,
  dxSkinSummer2008, dxSkinTheAsphaltWorld, dxSkinsDefaultPainters,
  dxSkinValentine, dxSkinVS2010, dxSkinWhiteprint, dxSkinXmas2008Blue,
  cxCalendar, dxSkinsdxBarPainter, dxBar, cxClasses;

type
  TMainForm = class(TForm)
    pnlWorkingArea: TPanel;
    dxBarManager1: TdxBarManager;
    dxBarManager1Bar1: TdxBar;
    dxBarManager1Bar2: TdxBar;
    dxBarButton1: TdxBarButton;
    dxBarSubItem1: TdxBarSubItem;
    dxBarButton2: TdxBarButton;
    dxBarButton3: TdxBarButton;
    dxBarButton4: TdxBarButton;
    dxBarButton5: TdxBarButton;
    dxBarLargeButton1: TdxBarLargeButton;
    dxBarSubItem2: TdxBarSubItem;
    dxBarButton6: TdxBarButton;
    dxBarLargeButton2: TdxBarLargeButton;
    dxBarLargeButton3: TdxBarLargeButton;
    dxBarLargeButton4: TdxBarLargeButton;
    dxBarLargeButton5: TdxBarLargeButton;
    dxBarLargeButton6: TdxBarLargeButton;
    dxBarLargeButton7: TdxBarLargeButton;
    dxBarLargeButton8: TdxBarLargeButton;
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
    procedure RegisterModules;
    procedure ShowModule(AModuleInfo: TModuleInfo);
  public
    { Public declarations }
  end;

var
  MainForm: TMainForm;

implementation

{$R *.dfm}

uses dmActions;

procedure TMainForm.FormCreate(Sender: TObject);
begin
  RegisterModules;
  // Show the first module at start-up
  if ModuleInfoManager.Count > 0 then
  begin
    ShowModule(ModuleInfoManager[1]);
    //ModuleInfoManager[0].Module.RebindUI;
  end;
  Sleep(500);
  //SplashScreen1.SetFocusToForm(frmMain);
end;

procedure TMainForm.RegisterModules;
var
  I: Integer;
begin
  // Go through all categories
  for I := 0 to ModuleInfoManager.CategoryCount - 1 do
  begin
    // Add NavBar group
  end;

  // Go through all modules
  for I := 0 to ModuleInfoManager.Count - 1 do
  begin
  end;
end;

procedure TMainForm.ShowModule(AModuleInfo: TModuleInfo);
begin
  // Lock windows updates for the main window during showing the module
  LockWindowUpdate(handle);
  try
    ModuleInfoManager.ShowModule(AModuleInfo.Name, pnlWorkingArea);
  finally
    // Refresh the main window
    LockWindowUpdate(0);
    RedrawWindow(handle, nil, 0, RDW_ERASE or RDW_FRAME or RDW_INVALIDATE or
      RDW_ALLCHILDREN);
  end;
end;

end.
