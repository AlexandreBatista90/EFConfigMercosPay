   program EFConfigMercosPay;

{$R *.dres}

uses
  Vcl.Forms,
  frmInicial in 'frmInicial.pas' {Config_Mercos_pay},
  Vcl.Themes,
  Vcl.Styles,
  uVerificaArquivos in 'uVerificaArquivos.pas',
  uExtraiArquivos in 'uExtraiArquivos.pas',
  uExecuta in 'uExecuta.pas',
  uSelectValidacao in 'uSelectValidacao.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := 'Config Mercos Pay';
  TStyleManager.TrySetStyle('Stellar');
  // Chamando a classe e a variável corretas do seu projeto
  Application.CreateForm(TConfig_Mercos_pay, Config_Mercos_pay);
  Application.Run;
end.
