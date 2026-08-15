unit frmInicial;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ComCtrls, Vcl.Buttons,
  System.Threading,
  uVerificaArquivos, uExtraiArquivos, uExecuta, Vcl.StdCtrls, Vcl.ExtCtrls, System.Types,
  Vcl.GraphUtil, Vcl.Imaging.pngimage, uSelectValidacao;

type
  TConfig_Mercos_pay = class(TForm)
    btnConfigMPAY: TSpeedButton;
    ProgressBar1: TProgressBar;
    PaintBox1: TPaintBox;
    procedure FormCreate(Sender: TObject);
    procedure btnConfigMPAYClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);


    procedure PaintBox1Paint(Sender: TObject);

    procedure FormResize(Sender: TObject);
  private
    FTask: ITask;
  public
    { Public declarations }
  end;

var
  Config_Mercos_pay: TConfig_Mercos_pay;

implementation

{$R *.dfm}

procedure TConfig_Mercos_pay.FormCreate(Sender: TObject);
begin
  ProgressBar1.Visible := False;
  PaintBox1.OnPaint := PaintBox1Paint;
  PaintBox1.SendToBack;
end;

procedure TConfig_Mercos_pay.FormResize(Sender: TObject);
begin
  PaintBox1.Invalidate;
  // Centraliza o Botão horizontalmente
  if Assigned(btnConfigMPAY) then
    btnConfigMPAY.Left := (ClientWidth - btnConfigMPAY.Width) div 2;

    if Assigned(ProgressBar1) then
    ProgressBar1.Left := (ClientWidth - ProgressBar1.Width) div 2;
end;


procedure TConfig_Mercos_pay.PaintBox1Paint(Sender: TObject);
var
  CorTopo, CorBase: TColor;
  Retangulo: TRect;
begin
  if (PaintBox1.Width <= 0) or (PaintBox1.Height <= 0) then Exit;

  // Definindo as cores do degradê
CorTopo := RGB(250, 250, 250);
CorBase := RGB(170, 205, 245);

  Retangulo := PaintBox1.ClientRect;
  GradientFillCanvas(PaintBox1.Canvas, CorTopo, CorBase, Retangulo, gdVertical);
end;

procedure TConfig_Mercos_pay.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  if (FTask <> nil) and (FTask.Status = TTaskStatus.Running) then
  begin
    ShowMessage('A atualização está em andamento. Aguarde a conclusão para fechar o sistema.');
    Action := caNone;
  end;
end;

procedure TConfig_Mercos_pay.btnConfigMPAYClick(Sender: TObject);
begin
  btnConfigMPAY.Enabled := False;
  ProgressBar1.Visible := True;
  ProgressBar1.Position := 0;
  ProgressBar1.Max := 3;

  FTask := TTask.Run(
    procedure
    var
      MsgErro: string;
      PastaDestinoExtraida: string;
      OperacaoSucesso: Boolean;
      DetalheErro: string;
    begin
      OperacaoSucesso := False;
      DetalheErro := '';

      try
      if not TValidadorMercos.ValidarConfiguracao(MsgErro) then
          DetalheErro := MsgErro
        else
        begin
        if not TValidadorArquivos.ValidarTudo(MsgErro) then
          DetalheErro := 'Validação: ' + MsgErro
        else
        begin
          TThread.Synchronize(nil, procedure begin ProgressBar1.Position := 1; end);

          if not TExtratorArquivos.ExtrairTudo(PastaDestinoExtraida, MsgErro) then
            DetalheErro := 'Extração: ' + MsgErro
          else
          begin
            TThread.Synchronize(nil, procedure begin ProgressBar1.Position := 2; end);

            if not TExecutorBanco.ExecutarAtualizacao(MsgErro) then
              DetalheErro := 'Banco de Dados: ' + MsgErro
            else
            begin
              TThread.Synchronize(nil, procedure begin ProgressBar1.Position := 3; end);
              OperacaoSucesso := True;
            end;
          end;
        end;
      end;

      except
        on E: Exception do
          DetalheErro := 'Erro crítico não esperado: ' + E.Message;
      end;

      TThread.Synchronize(nil,
        procedure
        begin
          ProgressBar1.Visible := False;
          btnConfigMPAY.Enabled := True;

          if OperacaoSucesso then
            ShowMessage('Módulo Mercos Pay configurado com sucesso!')
          else
            ShowMessage('Atenção! A atualização falhou:' + sLineBreak + sLineBreak + DetalheErro);
        end
      );
    end
  );
end;

end.
