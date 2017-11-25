unit AGA8;

interface

uses SysUtils, Math, Dialogs, CodeSiteLogging;

type
  TGas= record
    eps: double;
    sig: double;
    omg: double;  { accentric }
    MW: double;   { molecular weight }
    Tc: double;
    Pc: double;
    Vc: double;
    Zc: double;
    name: string[16];
  end;

type
  TRedlichKwong = class
    A: double;
    B: double;
    Tr: double;
    Pr: double;
    Z: double;
    F: double;
    FP: double;
    Z0,Z1: double;
    procedure calcA;
    procedure calcB;
    procedure calcFs;
    procedure solveForZ;
  end;

type
  TNX19 = class
    Z: double;
    Tf: double;
    Pg: double;
    Nco2: double;
    Nn2: double;
    Tadj: double;
    Padj: double;
    Gr: double; { sp. gravity }
    procedure calcTadj;
    procedure calcPadj;
  end;  
type
  TAGA8 = class
  public
    Z: double;
    Zb: double; { base compressibility }
    Zs: double; { supercompressibility factor }
    Tf: double; { flowing temperature}
    Pf: double; { flowing pressure }
    Tb: double; { base temperature }
    Pb: double; { base pressure }
    rho: double;  { mass density }
    rhoM: double; { molar density }

    { for reporting }
    rhoFm: double;  { @flowing condition, molar basis }
    rhoF: double;   { @flowing condition, mass basis }
    spV: double;    { specific volume }
    spVm: double;   { specific volume, molar basis }
    
    rhoMB: double;  { molar density, base conditions }
    
    B,C,D,E,G,H: double;  { virial terms }
    nRaw: array[1..20] of double;  { mole fractions; NOT normalized }
    n: array[1..20] of double;  { mole fractions; normalized }
    Lmix: double; { mixture's energy parameter }
    Tpr: double;  { mixture's pseudoreduced temperature }
    Tpc: double;  { mixture's pseudocritical temperature }
    Wmix: double; { mixture's acentric factor }
    MWmix: double;  { mixture molecular weight }
    F: double;      { function }
    Fprime: double; { derivative of function }

    { data members }
    Bij: array[1..20,1..20] of double;
    Tij: array[1..20,1..20] of double;
    U: array[1..20,1..20] of double;
    V: array[1..20,1..20] of double;
    W: array[1..20,1..20] of double;
    omg: array[1..20] of double;
    sig: array[1..20] of double;
    eps: array[1..20] of double;
    procedure showZ;
    procedure calcB;
    procedure calcC;
    procedure calcD;
    procedure calcE;
    procedure calcG;
    procedure calcH;
    procedure calcFunc;
    function calcFofX( xx: double): double;
    procedure calcFuncDeriv;
    procedure calcNextRhoM;
    procedure calcMW;
    procedure calcLmix;
    procedure calcWmix;
    procedure calcTpc;
    procedure calcTpr;
    procedure calcFirstRhoM;
    procedure calcSupercompressibilty;
    procedure Solve;
    procedure ClearData;

    function getRedlichKwongEstimate: double;
    function getTrFromKaysRule: double;
    function getPrFromKaysRule: double;
    function getPrFromPrauznitzGunn: double;
    
    function getGasName(i: Integer): string;
    function getWij( i,j: integer ): double;
    function getTij( i,j: Integer; Tf: double): double;
    function getVij( i,j: Integer ): double;
    function getUij( i, j: Integer ): double;
    function getBij( i,J: Integer ): double;

    procedure solveRegulaFalsi( X1, X2: double;var X: double; 
                                tol: double; maxIterations: Integer);

    function calcMoleFraction(comp,meth:Integer;GR,HV,CH4,N2,CO2:double):double;
    constructor Create; 
  end;



const
  A: array[1..27] of double =
  (
     0.25837,   7.04794, -19.53600, 
    14.43903,  -7.36355,  -0.18877,
     0.03392,  -0.28112,   2.62998,
     1.88315,  -7.15823,   0.05833,
    18.02809, -40.20412,  21.35631,
    14.15528,   2.03047,   9.96509,
     4.55053,   6.51706, -12.33577,
    -4.82222,  12.22885, -16.83781,
     0.55906,  18.25211,  11.79425
  );

const
  GAS: array[1..20] of TGas =
  (                                                                              
    ( eps:272.373; sig:0.798064; omg:0.0115; MW:16.04276;  Tc:343.1;  Pc:667.2;  Vc:1.589;  Zc:0.288; name:'Methane' ),
    ( eps:436.514; sig:0.910959; omg:0.0915; MW:30.06964;  Tc:549.7;  Pc:708.4;  Vc:2.374;  Zc:0.285; name:'Ethane' ),
    ( eps:528.651; sig:1.010207; omg:0.1520; MW:44.09652;  Tc:665.6;  Pc:615.8;  Vc:3.260;  Zc:0.281; name:'Propane' ),
    ( eps:607.766; sig:1.092139; omg:0.1957; MW:58.1234;   Tc:765.4;  Pc:551.1;  Vc:4.0836; Zc:0.274; name:'n-Butane' ),
    ( eps:583.324; sig:1.103425; omg:0.1760; MW:58.1234;   Tc:734.6;  Pc:529.1;  Vc:4.217;  Zc:0.283; name:'Isobutane' ),
                                                                                 
    ( eps:671.381; sig:1.170828; omg:0.2637; MW:72.15028;  Tc:845.3;  Pc:489.4;  Vc:4.856;  Zc:0.262; name:'n-Pentane' ),
    ( eps:658.080; sig:1.160552; omg:0.2270; MW:72.15028;  Tc:828.7;  Pc:490.9;  Vc:4.910;  Zc:0.271; name:'Isopentane' ),
    ( eps:725.117; sig:1.229673; omg:0.2988; MW:86.17716;  Tc:913.3;  Pc:430.6;  Vc:5.918;  Zc:0.260; name:'n-Hexane' ),
    ( eps:769.570; sig:1.292305; omg:0.3577; MW:100.20404; Tc:972.4;  Pc:396.8;  Vc:6.916;  Zc:0.263; name:'n-Heptane' ),
    ( eps:811.165; sig:1.352288; omg:0.4026; MW:114.23092; Tc:1023.8; Pc:360.1;  Vc:7.904;  Zc:0.259; name:'n-Octane' ),
                                                                                 
    ( eps:849.815; sig:1.404927; omg:0.4342; MW:128.25780; Tc:1070.3; Pc:335.1;  Vc:8.913;  Zc:0.260; name:'n-Nonane' ),
    ( eps:879.774; sig:1.444874; omg:0.4980; MW:142.28468; Tc:1111.7; Pc:305.7;  Vc:9.640;  Zc:0.247; name:'n-Decane' ),
    ( eps:434.820; sig:0.784121; omg:0.1923; MW:44.0098;   Tc:547.6;  Pc:1069.9; Vc:1.505;  Zc:0.274; name:'Carbon dioxide' ),
    ( eps:189.963; sig:0.780565; omg:0.0402; MW:28.01040;  Tc:239.2;  Pc:507.0;  Vc:1.494;  Zc:0.295; name:'Carbon monoxide' ),
    ( eps:  7.418; sig:0.663962; omg:0.0000; MW:4.002602;  Tc:9.34;   Pc:32.9;   Vc:0.917;  Zc:0.301; name:'Helium' ),
                                                                                 
    ( eps: 47.455; sig:0.692463; omg:0.0000; MW: 2.01588;  Tc:59.8;   Pc:188.1;  Vc:1.040;  Zc:0.305; name:'Hydrogen' ),
    ( eps:533.439; sig:0.795372; omg:0.1000; MW:34.08188;  Tc:671.8;  Pc:1269.2; Vc:1.613;  Zc:0.284; name:'Hydrogen sulfide' ),
    ( eps:180.386; sig:0.772480; omg:0.0404; MW:28.01348;  Tc:227.2;  Pc:492.3;  Vc:1.436;  Zc:0.290; name:'Nitrogen' ),
    ( eps:220.980; sig:0.721091; omg:0.0210; MW:31.9988;   Tc:278.3;  Pc:731.9;  Vc:1.175;  Zc:0.288; name:'Oxygen' ),
    ( eps:925.228; sig:0.658903; omg:0.3440; MW:18.01528;  Tc:1165.1; Pc:3197.9; Vc:0.895;  Zc:0.229; name:'Water' )
  );

const
  mfEst: array[1..9,1..5,1..6] of double = 
(
  ( 
    (  1.63289, -1.1458,         0.0,     0.0, -0.59633,  0.13596 ), //CH4
    (  1.64569, -1.0159,  -8.368E-05,     0.0, -0.73631, -0.07449 ),
    (  1.57921, -1.7003,  -3.560E-04,     0.0,      0.0,  1.02720 ),
    (  1.73734,     0.0, -7.3023E-04,     0.0,  -1.8295, -1.71810 ),
    (     0.0,      0.0,         0.0,     1.0,      0.0,      0.0 )
  ), 

  ( 
    ( -0.31521,  0.58160,        0.0,     0.0, -0.24416, -0.60593 ), //C2H6
    ( -0.32750,  0.45690, 8.0300E-05,     0.0, -0.10982, -0.40397 ),
    ( -0.32720,  0.35260, 1.3769E-04,     0.0,      0.0, -0.23790 ),
    ( -0.35947,      0.0, 3.6249E-04,     0.0,  0.37820,  0.33070 ),
    (  1.73468, -0.85995,        0.0, -1.2539, -0.98860, -0.42978 )
  ), 

  ( 
    ( -0.18262,  0.32360,        0.0,     0.0, -0.09545, -0.30510 ), //C3H8
    ( -0.18843,  0.26480, 3.7900E-05,     0.0, -0.03213, -0.20981 ),
    ( -0.19828,  0.23790, 6.2100E-05,     0.0,      0.0, -0.15790 ),
    ( -0.22030,      0.0, 2.1399E-04,     0.0,  0.25520,  0.22600 ),
    (  0.11444,  0.12969,        0.0, -0.1907, -0.22830, -0.30270 )
  ),

  ( 
    ( -0.05417,  0.09540,        0.0,     0.0, -0.02983, -0.08920 ), //nC4H10
    ( -0.05619,  0.07500, 1.3130E-05,     0.0, -0.00789, -0.05618 ),
    ( -0.06061,  0.06920, 2.0520E-05,     0.0,      0.0, -0.04300 ),
    ( -0.06702,      0.0, 6.4690E-05,     0.0,  0.07420,  0.06860 ),
    ( -0.21867,  0.21578,        0.0,  0.0977,  0.02132, -0.10984 )
  ),

  ( 
    ( -0.03223,  0.05790,        0.0,     0.0, -0.02846, -0.05581 ), //iC4H10
    ( -0.03245,  0.05570, 1.4200E-06,     0.0, -0.02609, -0.05224 ),
    ( -0.03237,  0.03090, 1.4990E-05,     0.0,      0.0, -0.01460 ),
    ( -0.03521,      0.0, 3.4710E-05,     0.0,  0.03310,  0.03530 ),
    ( -0.13919,  0.12532,        0.0,  0.0703,  0.02361, -0.05272 )
  ),

  ( 
    ( -0.02925,  0.05200,        0.0,     0.0, -0.02169, -0.04805 ), //SUM-C5H12
    ( -0.02958,  0.04860, 2.2000E-06,     0.0, -0.01802, -0.04252 ),
    ( -0.03174,  0.03220, 1.3240E-05,     0.0,      0.0, -0.01580 ),
    ( -0.03470,      0.0, 3.3770E-05,     0.0,  0.03450,  0.03610 ),
    ( -0.22604,  0.18802,        0.0,  0.1219,  0.05276, -0.06107 )
  ),

  ( 
    ( -0.01503,  0.02840,        0.0,     0.0, -0.02192, -0.02561 ), //SUM-C6H14
    ( -0.01690,  0.00940, 1.2200E-05,     0.0, -0.00152,  0.00506 ),
    ( -0.01579,  0.00730, 1.2300E-05,     0.0,      0.0,  0.00580 ),
    ( -0.01644,      0.0, 1.6940E-05,     0.0,  0.00780,  0.01750 ),
    ( -0.11818,  0.09655,        0.0,  0.0658,  0.02376, -0.02962 )
  ),
  
  ( 
    (      0.0,      0.0,        0.0,     0.0,      0.0,      0.0 ), //N2
    (      0.0,      0.0,        0.0,     0.0,      0.0,      0.0 ),
    (  0.08728,  0.92720, -5.9325E-4,     0.0,      0.0, -1.49840 ),
    (      0.0,      0.0,        0.0,     0.0,      0.0,      0.0 ),
    (      0.0,      0.0,        0.0,     0.0,      0.0,      0.0 )
  ),

  ( 
    ( -0.00291,  0.00440,        0.0,     0.0,  0.04479, -0.00480 ), //He
    (  0.01220,  0.16020, -1.0008E-4,     0.0, -0.12296, -0.25612 ),
    (  0.00235,  0.04680, -2.8300E-5,     0.0,      0.0, -0.07350 ),
    ( -0.00175,      0.0,  1.3500E-6,     0.0,  0.04980,  0.00170 ),
    ( -0.06180, -0.04167,        0.0, -0.0394,  0.02480,  0.00265 )
  )
);
        
const
  R0: double = 10.73164;
  
implementation

procedure TRedlichKwong.calcA;
begin
  A:= 0.42748*Pr/Power(Tr,2.5);
end;

procedure TRedlichKwong.calcB;
begin
  B:= 0.086647*Pr/Tr;
end;

procedure TRedlichKwong.calcFs;
var
  Z2,Z3: double;
  tmp: double;
begin
  Z2:= Z0*Z0;
  Z3:= Z2*Z0;
  tmp:= B*B+B-A;
  F:=Z3-Z2-tmp*Z0-A*B;
  FP:=3*Z2-2*Z0-tmp;
end;

procedure TRedlichKwong.solveForZ;
var
  zTmp: double;
  conv: double;
  newZ,oldZ: double;
  iteration: Integer;
begin
  conv:= 0.01;
  oldZ:= 1.0;
  Z0:= 1.0;
  newZ:= Z0;
  iteration:= 0;
  repeat
    Z0:= newZ;
    calcFs;
    newZ:= Z0 - F/FP;
    Inc(iteration);    
  until(Abs(Z0-newZ)<conv) or (iteration>=1);        
  Z:= newZ;
end;


procedure TNX19.calcTadj;
begin
  Tadj:= 226.29*(Tf+460)/(99.15+211.9*Gr-100*Nco2-168.1*Nn2);
end;

procedure TNX19.calcPadj;
begin
  Padj:= 156.47*Pg/(160.8-7.22*Gr+100*Nco2-39.2*Nn2);
end;

function TAGA8.getTij( i,j: Integer; Tf: double): double;
begin
  Result:= Tf/(W[i,j]*Sqrt(eps[i]*eps[j]));
end;

{ ******************************************************************************
function getWij( i,j: integer ): double;

NOTE:  one of the constituents must be METHANE, NITROGEN or CARBON DIOXIDE
1,13,18
W=1.0 for all interactions that do not include one of these consitutents

****************************************************************************** }
function TAGA8.getWij( i,j: integer ): double;
var
  k: Integer;
begin
  if ( (i<>1) and (i<>13) and (i<>18) and 
       (j<>1) and (j<>13) and (j<>18) ) then
  begin
    Result:= 1.0;
    Exit;
  end;
  if ( (i<>1) and (i<>13) and (i<>18) ) then
  begin
    k:= i;
    i:= j;
    j:= k;  //swaps the terms i and j
  end;
  case i of
    1:  begin { methane }
          case j of
            2:  Result:= 1.0015;
            3:  Result:= 0.9904;
            4:  Result:= 0.9795;
            5:  Result:= 0.9779;
            6:  Result:= 0.9695;
            7:  Result:= 0.9691;
            8:  Result:= 0.9561;
            9:  Result:= 0.9432;
            10: Result:= 0.9321;
            11: Result:= 0.9205;
            12: Result:= 0.9084;
            13: Result:= 0.9559;
            18: Result:= 0.9757;
            else
              Result:= 1.0;
           end;
        end;
    13: begin { carbon dioxide }
          case j of
            1:  Result:= 0.9559;
            2:  Result:= 0.9159;
            3:  Result:= 0.8935;
            4:  Result:= 0.8517;
            5:  Result:= 0.8454;
            6:  Result:= 0.8131;
            7:  Result:= 0.8115;
            8:  Result:= 0.7620;
            9:  Result:= 0.7124;
            10: Result:= 0.6698;
            11: Result:= 0.6252;
            12: Result:= 0.5786;
            18: Result:= 1.0096;
            else
              Result:= 1.0;
           end;
        end;
    18: begin { nitrogen }
          case j of
            1:  Result:= 0.9757;
            2:  Result:= 0.9707;
            3:  Result:= 0.9416;
            4:  Result:= 0.9297;
            5:  Result:= 0.9274;
            6:  Result:= 0.9161;
            7:  Result:= 0.9155;
            8:  Result:= 0.8981;
            9:  Result:= 0.8806;
            10: Result:= 0.8656;
            11: Result:= 0.8499;
            12: Result:= 0.8335;
            13: Result:= 1.0096;
            else
              Result:= 1.0;
           end;
        end;
  end;
end;


function TAGA8.getBij( i,j: Integer ): double;
var
  tmp,tmp2: double;
begin
  tmp:= A[1] + A[2]*Power(Tij[i,j],-0.5) + A[3]/Tij[i,j] + A[4]*Power(Tij[i,j],-1.5);
  tmp:= tmp+A[5]*IntPower(Tij[i,j],-2)+A[6]*Power(Tij[i,j],-2.5);
  tmp:= tmp+A[7]*Power(Tij[i,j],-3.5)+A[8]*IntPower(Tij[i,j],-4);
  tmp:= tmp+0.5*(omg[i]+omg[j])*(A[20]*Power(Tij[i,j],-0.5)+A[21]*IntPower(Tij[i,j],-2));
  tmp2:= Power(sig[i]*sig[j],1.5);
  Result:= tmp*tmp2;
end;



procedure TAGA8.showZ;
var
  i: Integer;
begin
  i:= 1;
  for i:= 1 to 20 do
  begin
  end;
end;

procedure TAGA8.calcB;
var
  i,j: Integer;
begin
  B:= 0;
  for i:= 1 to 20 do
    for j:= 1 to 20 do
      B:= B + n[i]*n[j]*Bij[i,j];
end;

procedure TAGA8.calcC;
var
  tmp: double;
begin
  tmp:= A[9]*Power(Tpr, -0.5)+A[10]*IntPower(Tpr,-2)+A[11]*Power(Tpr,-2.5)+A[12]*IntPower(Tpr,-5);
  tmp:= tmp+Wmix*(A[22]+A[23]*IntPower(Tpr,-2));
  C:= tmp*Lmix;
end;

procedure TAGA8.calcD;
var
  tmp: double;
begin
  tmp:= A[13]*Power(Tpr,-0.5)+A[14]/Tpr+A[15]*Power(Tpr,-1.5);
  tmp:= tmp+Wmix*(A[24]*IntPower(Tpr,-2)+A[25]*Power(Tpr,-2.5));
  D:= tmp*Power(Lmix,1.5);
end;

procedure TAGA8.calcE;
var
  tmp: double;
begin
  tmp:= A[16]/Tpr+A[17]*IntPower(Tpr,-3)+A[26]*Wmix/Tpr;
  E:= tmp*Power(Lmix,2.5);
end;

procedure TAGA8.calcG;
var
  tmp: double;
begin
  tmp:= A[18]*IntPower(Tpr,-3) + A[27]*Wmix*IntPower(Tpr,-3);
  G:= tmp*Lmix;
end;

procedure TAGA8.calcH;
begin
  H:= A[19]*Lmix; //fixed 6/20/03
end;

function TAGA8.getGasName(i: Integer): string;
begin
  Result:= Gas[i].name;
end;

procedure TAGA8.calcFunc;
var
  tmp: double;
begin
  tmp:= rhoM + B*Sqr(rhoM) + C*IntPower(rhoM,3);
  tmp:= tmp + D*IntPower(rhoM,4)+E*IntPower(rhoM,6);
  tmp:= tmp + G*IntPower(rhoM,3)*(1+H*Sqr(rhoM))*Exp(-H*Sqr(rhoM));
  F:= -Pf/(R0*Tf) + tmp;
end;

function TAGA8.calcFofX(xx: double): double;
var
  tmp: double;
begin
  tmp:= xx + B*Sqr(xx) + C*IntPower(xx,3);
  tmp:= tmp + D*IntPower(xx,4)+E*IntPower(xx,6);
  tmp:= tmp + G*IntPower(xx,3)*(1+H*Sqr(xx))*Exp(-H*Sqr(xx));
  F:= -Pf/(R0*Tf) + tmp;
  Result:= F;
end;

procedure TAGA8.calcFuncDeriv;
var
  tmp: double;
begin
  tmp:= 1+2*B*rhoM+3*C*Sqr(rhoM)+4*D*IntPower(rhoM,3)+6*E*IntPower(rhoM,5);    
  Fprime:= 
    tmp-G*Sqr(rhoM)*(2*H*H*IntPower(rhoM,4)-3*H*Sqr(rhoM)-3)*Exp(-H*Sqr(rhoM));
end;

procedure TAGA8.calcNextRhoM;
var
  tmp: double;
begin
//  solveRegulaFalsi( rhoM*0.4, rhoM*1.5, rhoM, 0.00001, 100 );
//    procedure solveRegulaFalsi( X1, X2: extended;var X: extended; 
//                                tol: extended; maxIterations: Integer);

  { ****** }
  calcFunc;
  calcFuncDeriv;
  tmp:= F/Fprime;
  rhoM:= rhoM - tmp;
end;

procedure TAGA8.calcMW;
var
  i: Integer;
begin
  MWmix:= 0;
  for i:= 1 to 20 do
    MWmix:= MWmix+GAS[i].MW*n[i];
end;

procedure TAGA8.calcLmix;
var
  i,j: Integer;
begin
  Lmix:= 0;
  for i:= 1 to 20 do
  begin
    for j:= 1 to 20 do
    begin
      Lmix:= Lmix+
     n[i]*n[j]*IntPower(sig[i],3)*IntPower(sig[j],3)*IntPower(V[i,j],6);
    end; 
  end;
end;

procedure TAGA8.calcWmix;
var
  i,j: Integer;
  tmp1,tmp2: double;
begin
  Wmix:= 0;
    for i:= 1 to 20 do
  begin
    for j:= 1 to 20 do
    begin
      if (n[i]>0) and (n[j]>0) then
      begin
        tmp1:= n[i]*n[j]*Power(eps[i],1.5)*Power(eps[j],1.5);
        tmp2:= (omg[i]+omg[j])*IntPower(U[i,j],3);
        Wmix:= Wmix + tmp1*tmp2;
      end;
    end;    
  end;    
  Wmix:= Wmix/(2*IntPower(Tpc,3));
end;

function TAGA8.getVij(i,j: Integer): double;
var
  k: Integer;
begin
  if ( (i<>1) and (i<>13) and (i<>18) and 
       (j<>1) and (j<>13) and (j<>18) ) then
  begin
    Result:= 1.0;
    Exit;
  end;
  if ( (i<>1) and (i<>13) and (i<>18) ) then
  begin
    k:= i;
    i:= j;
    j:= k;
  end;
  case i of
    1:  begin { methane }
          case j of
            2:  Result:= 0.9982;
            3:  Result:= 1.0041;
            4:  Result:= 1.0000;
            5:  Result:= 1.0000;
            6:  Result:= 0.9738;
            7:  Result:= 1.0000;
            8:  Result:= 0.9681;
            9:  Result:= 0.9793;
            10: Result:= 0.9790;
            11: Result:= 0.9790;
            12: Result:= 0.9789;
            13: Result:= 1.0253;
            18: Result:= 1.0166;
            else
              Result:= 1.0;
           end;
        end;
    13: begin { carbon dioxide }
          case j of
            1:  Result:= 1.0253;
            2:  Result:= 1.0159;
            3:  Result:= 1.0126;
            4:  Result:= 1.0000;
            5:  Result:= 1.0000;
            6:  Result:= 1.0000;
            7:  Result:= 1.0000;
            8:  Result:= 1.0000;
            9:  Result:= 1.0000;
            10: Result:= 1.0000;
            11: Result:= 1.0000;
            12: Result:= 1.0000;
            18: Result:= 1.0494;
            else
              Result:= 1.0;
           end;
        end;
    18: begin { nitrogen }
          case j of
            1:  Result:= 1.0166;
            2:  Result:= 1.0118;
            3:  Result:= 1.0000;
            4:  Result:= 1.0000;
            5:  Result:= 1.0000;
            6:  Result:= 1.0000;
            7:  Result:= 1.0000;
            8:  Result:= 1.0000;
            9:  Result:= 1.0000;
            10: Result:= 1.0000;
            11: Result:= 1.0000;
            12: Result:= 1.0000;
            13: Result:= 1.0494;
            else
              Result:= 1.0;
           end;
        end;
  end;
end;

function TAGA8.getUij( i, j: Integer ): double;
var
  k: Integer;
begin
  if ( (i<>1) and (i<>13) and (i<>18) and 
       (j<>1) and (j<>13) and (j<>18) ) then
  begin
    Result:= 1.0;
    Exit;
  end;
  if ( (i<>1) and (i<>13) and (i<>18) ) then
  begin
    k:= i;
    i:= j;
    j:= k;
  end;
  case i of
    1:  begin { methane }
          case j of
            2:  Result:= 1.0414;
            3:  Result:= 1.0014;
            4:  Result:= 1.0000;
            5:  Result:= 1.0000;
            6:  Result:= 1.0116;
            7:  Result:= 1.0000;
            8:  Result:= 1.1028;
            9:  Result:= 0.9913;
            10: Result:= 0.9673;
            11: Result:= 0.9433;
            12: Result:= 0.9193;
            13: Result:= 0.9642;
            18: Result:= 0.9555;
            else
              Result:= 1.0;
           end;
        end;
    13: begin { carbon dioxide }
          case j of
            1:  Result:= 0.9642;
            2:  Result:= 0.8614;
            3:  Result:= 0.7957;
            4:  Result:= 1.0000;
            5:  Result:= 1.0000;
            6:  Result:= 1.0000;
            7:  Result:= 1.0000;
            8:  Result:= 1.0000;
            9:  Result:= 1.0000;
            10: Result:= 1.0000;
            11: Result:= 1.0000;
            12: Result:= 1.0000;
            18: Result:= 1.0102;
            else
              Result:= 1.0;
           end;
        end;
    18: begin { nitrogen }
          case j of
            1:  Result:= 0.9555;
            2:  Result:= 1.0751;
            3:  Result:= 1.0000;
            4:  Result:= 1.0000;
            5:  Result:= 1.0000;
            6:  Result:= 1.0000;
            7:  Result:= 1.0000;
            8:  Result:= 1.0000;
            9:  Result:= 1.0000;
            10: Result:= 1.0000;
            11: Result:= 1.0000;
            12: Result:= 1.0000;
            13: Result:= 1.0102;
            else
              Result:= 1.0;
           end;
        end;
  end;
end;

procedure TAGA8.calcTpc;
var
  i,j: Integer;
  t1,t2,t3,t4: double;
begin
  Tpc:= 0;
  for i:= 1 to 20 do
  begin
    for j:= 1 to 20 do 
    begin
      if (n[i]>0) and (n[j]>0) then
      begin
        t1:= n[i]*n[j];  
        t2:= IntPower(sig[i],3)*IntPower(sig[j],3);
        t3:= Sqrt(eps[i])*Sqrt(eps[j]);
        t4:= IntPower(V[i,j],6);
        Tpc:= Tpc + t1*t2*t3*t4*U[i,j];
      end;
    end;  
  end;
  Tpc:= Tpc/Lmix;    
end;

procedure TAGA8.calcTpr;
begin
  Tpr:= Tf/Tpc;
end;

procedure TAGA8.calcFirstRhoM;
var
  tmpZ: double;
begin
  tmpZ:= getRedlichKwongEstimate;
  rhoM:= Pf*MWmix/(tmpZ*10.73164*Tf);
end;

procedure TAGA8.Solve;
var
  i,j: Integer;
  tmp: double;
  iteration: Integer;
  tmpT, tmpP: double;
begin
  for i:= 1 to 20 do
  begin
    for j:= 1 to 20 do
    begin
      U[i,j]:= getUij(i,j);
      V[i,j]:= getVij(i,j);
      W[i,j]:= getWij(i,j);
    end;
  end;
  for i:= 1 to 20 do
    for j:= 1 to 20 do
      Tij[i,j]:= getTij(i,j, Tf);

  for i:= 1 to 20 do
    for j:= 1 to 20 do
      Bij[i,j]:= getBij(i,j);

//getTrFromKaysRule;
      
  calcB;
  calcLmix;
  calcTpc;
  calcTpr;
  calcWmix;
  calcB;
  calcC;
  calcD;
  calcE;
  calcG;
  calcH;

  { Iterate here.... }
  calcFirstRhoM;
  iteration:= 0;
  repeat 
    tmp:= rhoM;
    calcNextRhoM;
    inc(iteration);
  until (Abs(rhoM-tmp)<0.000000001) or (iteration=25);

  { calculate density on a mass basis }
  rho:= rhoM*MWmix;
  Z:= Pf/(10.73164*Tf*rhoM);
  rhoFm:= rhoM;
  rhoF:= rhoM*MWmix;

  //The error occurs prior***********************************************

  { Calculate various densities, specific volumes, etc. }
  spV:= 1/rho;
  spVm:= 1/rhoM;
//    rhoFm: double;  { @flowing condition, molar basis }
//   rhoF: double;   { @flowing condition, mass basis }
//    spV: double;    { specific volume }
//    spVm: double;   { specific volume, molar basis }
//    rhoMB: double;  { molar density, base conditions }




  { next calculate BASE compressibility }
  tmpT:= Tf;
  Tf:= Tb;
  tmpP:= Pf;
  Pf:= Pb;
  for i:= 1 to 20 do
    for j:= 1 to 20 do
      Tij[i,j]:= getTij(i,j, Tf);
  for i:= 1 to 20 do
    for j:= 1 to 20 do
      Bij[i,j]:= getBij(i,j);
  calcB;
  calcLmix;
  calcTpc;
  calcTpr;
  calcWmix;

  calcB;
  calcC;
  calcD;
  calcE;
  calcG;
  calcH;

  { Iterate here.... }
  calcFirstRhoM;
  iteration:= 0;
  repeat 
    tmp:= rhoM;
    calcNextRhoM;
    inc(iteration);
  until (Abs(rhoM-tmp)<0.00001) or (iteration=25);

  { calculate density on a mass basis }
  rhoMB:= rhoM;
  rho:= rhoM*MWmix;
  
  Zb:= Pb/(10.73164*Tf*rhoMB);
  
  calcSupercompressibilty;
end;

procedure TAGA8.calcSupercompressibilty;
begin
  try
    Zs:= Sqrt(Zb/Z);
  except on e: EZeroDivide  do
    Zs:= 0;
  end;    
end;

constructor TAGA8.Create; 
var
  i,j: Integer;
begin
  inherited;
  { initialize variables }
  for i:= 1 to 20 do
  begin
    eps[i]:= GAS[i].eps;
    sig[i]:= GAS[i].sig;
    omg[i]:= GAS[i].omg;
    for j:= 1 to 20 do
    begin
      U[i,j]:= getUij(i,j);
      V[i,j]:= getVij(i,j);
      W[i,j]:= getWij(i,j);
    end;
  end;
  Tb:= 459.67+60;
  Pb:= 14.73;
end;

function TAGA8.calcMoleFraction(comp,meth:Integer;GR,HV,CH4,N2,CO2:double):double;
var
  a,b,c,d,e,f: double;
begin
  a:= mfEst[comp,meth,1];
  b:= mfEst[comp,meth,2];
  c:= mfEst[comp,meth,3];
  d:= mfEst[comp,meth,4];
  e:= mfEst[comp,meth,5];
  f:= mfEst[comp,meth,6];
  Result:= a + b*GR + c*HV + d*CH4 + e*N2 + f*CO2;
end;

procedure TAGA8.ClearData;
begin
  Z:= 0;
  Tf:= 0;
  Pf:= 0;
  rho:= 0;
  rhoM:= 0;
  B:= 0;
  C:= 0;
  D:= 0;
  E:= 0;
  G:= 0;
  H:= 0;
  FillChar(nRaw, 20*SizeOf(double), 0);
  FillChar(n, 20*SizeOf(double), 0);
  FillChar(Bij, 400*SizeOf(double), 0);
  FillChar(Tij, 400*SizeOf(double), 0);
end;

{ This procedure finds the root }
//TGetDataFunction = function(X: extended): extended;

procedure TAGA8.solveRegulaFalsi( X1, X2: double; 
                                  var X: double; 
                                      tol: double;
                                      maxIterations: Integer);
var
  f1,f2: double;
  xerr,xm,fm: double;
  iteration: Integer;
begin
  f1:= calcFofX(X1);
  f2:= calcFofX(X2);
  if ( f1*f2 > 0.0 ) then
  begin
    Exit;
  end;
  iteration:= 0;
  repeat
    xm:= X2-f2*(X2-X1)/(f2-f1);
    fm:= calcFofX(xm);
    xerr:= Abs(X2-X1)/2;
    if (fm*f1 > 0.0) then
    begin
      X1:= xm;
      f1:= fm;
    end
    else
    begin
      X2:= xm;
      f2:= fm;
    end;
    Inc(iteration);
  until(Abs(fm)<tol) or (iteration>=maxIterations);
  
  X:= xm;
end;

function TAGA8.getRedlichKwongEstimate: double;
var
  Tred, Pred: double;
  Ark, Brk: double;
  RK : TRedlichKwong;
  tmpZ: double;
begin
  { Need to estimate A and the B, but before we can do that, we need to get
    estimates of Pr and Tr for the mixture }
  RK:= TRedlichKwong.Create;
  RK.Tr:= getTrFromKaysRule;
  RK.Pr:= getPrFromPrauznitzGunn;
  
  
  RK.calcA;
  RK.calcB;
  RK.solveForZ;
  tmpZ:= RK.Z;
  RK.Free;
  Result:= tmpZ;
end;

function TAGA8.getTrFromKaysRule: double;
var
  Tcm: double;  
  i: Integer;
begin
  { n is the mole fraction.... }
  Tcm:= 0;
  for i:= 1 to 20 do
    Tcm:= Tcm + n[i]*Gas[i].Tc;
  Result:= Tf/Tcm;
end;

function TAGA8.getPrFromKaysRule: double;
var
  Pcm: double;  
  i: Integer;
begin
  { n is the mole fraction.... }
  Pcm:= 0;
  for i:= 1 to 20 do
    Pcm:= Pcm + n[i]*Gas[i].Pc;
  Result:= Pf/Pcm;
end;

function TAGA8.getPrFromPrauznitzGunn: double;
var
  i: Integer;
  num, denom: double;
  Pcm,Tcm: double;
begin
  { n is the mole fraction.... }
  num:= 0;
  denom:= 0;
  Tcm:= Tf/getTrFromKaysRule;
  for i:= 1 to 20 do
  begin
    num:= num + n[i]*Gas[i].Zc;
    denom:= denom + n[i]*Gas[i].Vc;
  end;
  Pcm:= num*R0*Tcm/denom;
  Result:= Pf/Pcm;
end;






end.
  