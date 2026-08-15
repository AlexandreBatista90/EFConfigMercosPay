unit uVerificaArquivos;

interface

uses
  System.SysUtils, System.Classes, System.IOUtils;

type
  TValidadorArquivos = class
  private
    // Array (lista) com os nomes bases das tabelas
    const TABELAS_ALVO: array[0..5] of string = (
    'GRPEXPT',
    'CFGEXPT',
    'CFGEXPTI',
    'GRPIMPT',
    'CFGIMPT',
    'CFGIMPTI'
    );
    Extensoes: array[0..2] of string = ('.dbf', '.cdx', '.fpt');


    class function ArquivoExiste(const CaminhoCompleto: string): Boolean;
    class function ArquivoEmUso(const CaminhoCompleto: string): Boolean;
  public

    class function ValidarTudo(out MensagemErro: string): Boolean;
  end;

implementation

{ TValidadorArquivos }

class function TValidadorArquivos.ValidarTudo(out MensagemErro: string): Boolean;
var
  NomeBase: string;
  CaminhoDBF: string;
  PastaRaiz: string;
  Faltando, EmUso: string;
begin
  PastaRaiz := ExtractFilePath(ParamStr(0));
  Faltando := '';
  EmUso := '';

  // Laço de repetição
  for NomeBase in TABELAS_ALVO do
  begin
    // Monta o caminho completo
    CaminhoDBF := TPath.Combine(PastaRaiz, NomeBase + '.dbf');

    // 1. Testa se o .dbf existe na pasta
    if not ArquivoExiste(CaminhoDBF) then
    begin
      Faltando := Faltando + ' - ' + NomeBase + '.dbf' + sLineBreak;
    end
    else
    begin
      // 2. Se existe, testa se tem alguém usando
      if ArquivoEmUso(CaminhoDBF) then
        EmUso := EmUso + ' - ' + NomeBase + '.dbf' + sLineBreak;
    end;
  end;

  // msg de erro
  MensagemErro := '';

  if Faltando <> '' then
    MensagemErro := MensagemErro + 'As seguintes tabelas não foram encontradas na pasta:' + sLineBreak + Faltando + sLineBreak;

  if EmUso <> '' then
    MensagemErro := MensagemErro + 'As seguintes tabelas estão em uso (Feche o sistema principal):' + sLineBreak + EmUso;


  Result := (MensagemErro = '');
end;

class function TValidadorArquivos.ArquivoExiste(const CaminhoCompleto: string): Boolean;
begin

  Result := TFile.Exists(CaminhoCompleto);
end;

class function TValidadorArquivos.ArquivoEmUso(const CaminhoCompleto: string): Boolean;
var
  FileStream: TFileStream;
begin
  try

    FileStream := TFileStream.Create(CaminhoCompleto, fmOpenReadWrite or fmShareExclusive);


    FileStream.Free;
    Result := False;
  except

    on E: Exception do
      Result := True;
  end;
end;

end.
