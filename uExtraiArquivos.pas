unit uExtraiArquivos;

interface


uses
  Winapi.Windows, System.Classes, System.SysUtils, System.IOUtils;

type
  TExtratorArquivos = class
  private
    class procedure ExtrairRecurso(const IdentificadorRecurso, CaminhoDestino: string);
  public
    class function ExtrairTudo(out CaminhoPastaCriada: string; out MensagemErro: string): Boolean;
  end;

implementation

{ TExtratorArquivos }

class procedure TExtratorArquivos.ExtrairRecurso(const IdentificadorRecurso, CaminhoDestino: string);
var
  ResStream: TResourceStream;
  FileStream: TFileStream;
begin

  ResStream := TResourceStream.Create(HInstance, IdentificadorRecurso, RT_RCDATA);
  try
    FileStream := TFileStream.Create(CaminhoDestino, fmCreate);
    try
      FileStream.CopyFrom(ResStream, 0);
    finally
      FileStream.Free;
    end;
  finally
    ResStream.Free;
  end;
end;

class function TExtratorArquivos.ExtrairTudo(out CaminhoPastaCriada: string; out MensagemErro: string): Boolean;
var
  PastaRaiz: string;
  PastaDestino: string;
begin
  Result := False;
  MensagemErro := '';
  CaminhoPastaCriada := '';

  try
    PastaRaiz := ExtractFilePath(ParamStr(0));
    PastaDestino := TPath.Combine(PastaRaiz, 'CONFIG_MERCOS_PAY');

    if not TDirectory.Exists(PastaDestino) then
      TDirectory.CreateDirectory(PastaDestino);

    CaminhoPastaCriada := PastaDestino;

    // Extração das tabelas DBF e FPT
    ExtrairRecurso('DBF_CFGEXPT_MPAY', TPath.Combine(PastaDestino, 'CFGEXPT_MPAY.dbf'));
    ExtrairRecurso('FPT_CFGEXPT_MPAY', TPath.Combine(PastaDestino, 'CFGEXPT_MPAY.fpt'));

    ExtrairRecurso('DBF_CFGEXPTI_MPAY', TPath.Combine(PastaDestino, 'CFGEXPTI_MPAY.dbf'));

    ExtrairRecurso('DBF_CFGIMPT_MPAY', TPath.Combine(PastaDestino, 'CFGIMPT_MPAY.dbf'));
    ExtrairRecurso('FPT_CFGIMPT_MPAY', TPath.Combine(PastaDestino, 'CFGIMPT_MPAY.fpt'));

    ExtrairRecurso('DBF_CFGIMPTI_MPAY', TPath.Combine(PastaDestino, 'CFGIMPTI_MPAY.dbf'));

    Result := True;

  except
    on E: Exception do
    begin
      MensagemErro := 'Erro ao extrair arquivos na pasta: ' + E.Message;
    end;
  end;
end;

end.
