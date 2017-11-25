unit AGA8Solver;

interface

uses ISO12213_2;

const NMAX = 21;

type

  TAGA8Solver = class(TObject)
  private
    FX: array[1..NMAX] of double;
    FXnorm: array[1..NMAX] of double;
    function GetX(I: Integer): Double;
    function GetXnorm(I: Integer): Double;
    procedure SetX(I: Integer; Value: Double);
    procedure SetXnorm(I: Integer; Value: Double);
  public
    function CalcMW: Double;
    procedure NormalizeMoleFractions;
    property X[I: Integer]: Double read GetX write SetX;
    property Xnorm[I: Integer]: Double read GetXnorm write SetXnorm;
  end;

implementation

{
********************************* TAGA8Solver **********************************
}
function TAGA8Solver.CalcMW: Double;
var
  MWx: Double;
  I: Integer;
begin
  NormalizeMoleFractions;
  for I:= 1 to NMAX do
    MWx:= MWx + Xnorm[I]*MW[I];
  Result:= MWx;
end;

function TAGA8Solver.GetX(I: Integer): Double;
begin
  if(I<=NMAX) then
    Result:= FX[I];
end;

function TAGA8Solver.GetXnorm(I: Integer): Double;
begin
  if(I<=NMAX) then
    Result:= FXnorm[I];
end;

procedure TAGA8Solver.NormalizeMoleFractions;
var
  Sum: Double;
  I: Integer;
begin
  Sum:= 0;
  for I:= 1 to NMAX do
    Sum:= Sum + X[I];
  for I:= 1 to NMAX do
    Xnorm[I] := X[I]/Sum;
end;

procedure TAGA8Solver.SetX(I: Integer; Value: Double);
begin
  if(I<=NMAX) then
    FX[I]:= Value;
end;

procedure TAGA8Solver.SetXnorm(I: Integer; Value: Double);
begin
  if(I<=NMAX) then
    FXnorm[I]:= Value;
end;


end.
