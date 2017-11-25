inherited frmModule1: TfrmModule1
  Color = clGreen
  ParentColor = False
  object Label1: TLabel
    Left = 40
    Top = 40
    Width = 43
    Height = 13
    Caption = 'Module 1'
  end
  object Label2: TLabel
    Left = 40
    Top = 96
    Width = 128
    Height = 13
    Caption = 'Action1 has been perform:'
  end
  object CheckBox1: TCheckBox
    Left = 39
    Top = 72
    Width = 154
    Height = 17
    Caption = 'Disable Action1'
    TabOrder = 0
    OnClick = CheckBox1Click
  end
  object Edit1: TEdit
    Left = 200
    Top = 90
    Width = 97
    Height = 21
    Color = clBtnFace
    Enabled = False
    TabOrder = 1
    Text = '0'
  end
end
