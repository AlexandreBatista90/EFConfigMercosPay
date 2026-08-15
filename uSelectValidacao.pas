unit uSelectValidacao;

interface

uses
  System.SysUtils, System.Classes, System.IOUtils,
  FireDAC.Comp.Client, FireDAC.Stan.Def, FireDAC.Stan.Async, FireDAC.DApt, FireDAC.Phys.ADS;

type
  TValidadorMercos = class
  public
    // Retorna True se puder prosseguir. Retorna False se a configuração estiver incompleta.
    class function ValidarConfiguracao(out MsgAviso: string): Boolean;
  end;

implementation

class function TValidadorMercos.ValidarConfiguracao(out MsgAviso: string): Boolean;
var
  DriverLink: TFDPhysADSDriverLink;
  ConexaoADS: TFDConnection;
  QuerySQL: TFDQuery;
  PastaRaiz: string;

begin
  Result := True;
  MsgAviso := '';

  PastaRaiz := ExtractFilePath(ParamStr(0));

  DriverLink := TFDPhysADSDriverLink.Create(nil);
  DriverLink.ShowDeleted := False;
  ConexaoADS := TFDConnection.Create(nil);
  QuerySQL := TFDQuery.Create(nil);
  try
    try

      // CONFIGURAÇÃO DA CONEXÃO VIA CÓDIGO
      DriverLink.ShowDeleted := False;
      ConexaoADS.Params.Clear;
      ConexaoADS.Params.Add('DriverID=ADS');
      ConexaoADS.Params.Add('Database=' + PastaRaiz);
      ConexaoADS.Params.Add('ServerTypes=Local');
      ConexaoADS.Params.Add('TableType=CDX');
      ConexaoADS.Params.Add('SharedMemory=False');
      ConexaoADS.Params.Add('AdsDeleted=Off');
      ConexaoADS.Params.Add('ShowDeleted=False');
      ConexaoADS.LoginPrompt := False;

      QuerySQL.Connection := ConexaoADS;
      QuerySQL.SQL.Clear;


      // SQL DE VALIDAÇÃO

      QuerySQL.SQL.Add('SELECT ''CONFIGURACAO_INCOMPLETA'' AS STATUS');
      QuerySQL.SQL.Add('FROM SYSTEM.IOTA');
      QuerySQL.SQL.Add('WHERE EXISTS (');
      QuerySQL.SQL.Add('    SELECT * FROM GRPIMPT WHERE CD_GRUPO = ''MPEDIDOS'' OR DS_GRUPO LIKE ''%MERCOS%''');
      QuerySQL.SQL.Add(')');
      QuerySQL.SQL.Add('AND EXISTS (');
      QuerySQL.SQL.Add('    SELECT * FROM CFGIMPT WHERE CD_IMPORT = ''MPIPED'' AND FL_ATIVO <> ''N''');
      QuerySQL.SQL.Add(')');
      QuerySQL.SQL.Add('AND (');
      QuerySQL.SQL.Add('    NOT EXISTS (SELECT * FROM CFGEXPT WHERE CD_EXPORT = ''MPETITVC'' AND FL_ATIVO <> ''N'')');
      QuerySQL.SQL.Add('    OR');
      QuerySQL.SQL.Add('    NOT EXISTS (SELECT * FROM CFGEXPT WHERE CD_EXPORT = ''MPETITBX'' AND FL_ATIVO <> ''N'')');
      QuerySQL.SQL.Add(');');

      ConexaoADS.Open;
      QuerySQL.Open;


      if not QuerySQL.IsEmpty then
      begin
        if QuerySQL.FieldByName('STATUS').AsString = 'CONFIGURACAO_INCOMPLETA' then
        begin
          Result := False;
          MsgAviso := 'ATENÇÃO! A configuração de títulos atualmente não está configurada ou está incompleta. ' +
                      'Passe as tabelas de configuração para análise e configuração, a fim de utilizar a integração com Mercos Pay!';
        end;
      end;

    except
      on E: Exception do
      begin
        Result := False;
        MsgAviso := 'Erro ao tentar ler validações no banco: ' + E.Message;
      end;
    end;
  finally
    QuerySQL.Free;
    ConexaoADS.Free;
    DriverLink.Free;
  end;
end;

end.
