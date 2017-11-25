inherited frmZSolver: TfrmZSolver
  Width = 1039
  Height = 644
  ExplicitWidth = 1039
  ExplicitHeight = 644
  object Label1: TLabel
    Left = 88
    Top = 136
    Width = 449
    Height = 115
    AutoSize = False
    Caption = 'zSolver test'
    EllipsisPosition = epWordEllipsis
    Font.Charset = ANSI_CHARSET
    Font.Color = clWindowText
    Font.Height = -96
    Font.Name = 'Publica Sans'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object cxMaskEdit1: TcxMaskEdit
    Left = 64
    Top = 32
    Hint = ''
    ParentFont = False
    Properties.MaskKind = emkRegExpr
    Properties.EditMask = '[0]{0,1}(\.|[.]\d{1,2}){0,1}'
    Style.Font.Charset = ANSI_CHARSET
    Style.Font.Color = clWindowText
    Style.Font.Height = -27
    Style.Font.Name = 'Tekton Pro Ext'
    Style.Font.Style = [fsBold]
    Style.IsFontAssigned = True
    TabOrder = 0
    Width = 385
  end
  object cxMaskEdit2: TcxMaskEdit
    Left = 64
    Top = 79
    Hint = ''
    ParentFont = False
    Style.Font.Charset = ANSI_CHARSET
    Style.Font.Color = clWindowText
    Style.Font.Height = -27
    Style.Font.Name = 'Tekton Pro Ext'
    Style.Font.Style = [fsBold]
    Style.IsFontAssigned = True
    TabOrder = 1
    Width = 385
  end
  object Button1: TButton
    Left = 64
    Top = 280
    Width = 75
    Height = 25
    Caption = 'Button1'
    TabOrder = 2
    OnClick = Button1Click
  end
end
