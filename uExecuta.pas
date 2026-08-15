unit uExecuta;

interface

uses
  System.SysUtils, System.Classes, System.IOUtils, System.Zip, System.Types,
  FireDAC.Comp.Client, FireDAC.Stan.Def, FireDAC.Stan.Async,
  FireDAC.DApt, FireDAC.Phys.ADS, Data.DB, FireDAC.Stan.Param,
  FireDAC.Comp.Script, FireDAC.Comp.ScriptCommands;

type
  TExecutorBanco = class
  private
    class procedure FazerBackupZimp(const PastaRaiz: string);
  public
    class function ExecutarAtualizacao(out MsgErro: string): Boolean;
  end;

implementation

{ TExecutorBanco }

class procedure TExecutorBanco.FazerBackupZimp(const PastaRaiz: string);
var
  ZipFile: TZipFile;
  Tabelas: array[0..7] of string; // Array das tabelas
  Tabela, NomeArquivo, NomeZip: string;
begin
  Tabelas[0] := 'GRPEXPT';
  Tabelas[1] := 'CFGEXPT';
  Tabelas[2] := 'CFGEXPTI';
  Tabelas[3] := 'GRPIMPT';
  Tabelas[4] := 'CFGIMPT';
  Tabelas[5] := 'CFGIMPTI';
  Tabelas[6] := 'PERSARQ';
  Tabelas[7] := 'LOGINTOS';

  // Monta o nome do arquivo ZIP
  NomeZip := TPath.Combine(PastaRaiz, 'BKCONFIG_MERCOS_PAY_' + FormatDateTime('ddmmyyyy_hhnnss', Now) + '.ZIP');

  ZipFile := TZipFile.Create;
  try
    ZipFile.Open(NomeZip, zmWrite);

    for Tabela in Tabelas do
    begin
      for NomeArquivo in TDirectory.GetFiles(PastaRaiz, Tabela + '.*') do
      begin
        ZipFile.Add(NomeArquivo, TPath.GetFileName(NomeArquivo));
      end;
    end;

    ZipFile.Close;
  finally
    ZipFile.Free;
  end;
end;

class function TExecutorBanco.ExecutarAtualizacao(out MsgErro: string): Boolean;
var
  DriverLink: TFDPhysADSDriverLink;
  ConexaoADS: TFDConnection;
  ScriptSQL: TFDScript;
  PastaRaiz: string;
begin
  Result := False;
  MsgErro := '';
  PastaRaiz := ExtractFilePath(ParamStr(0));

  // ETAPA 1: BACKUP

  try
    // cópia de segurança
    FazerBackupZimp(PastaRaiz);
  except
    on E: Exception do
    begin
      MsgErro := 'Falha ao criar o arquivo ZIP de backup: ' + sLineBreak + E.Message;
      Exit;
    end;
  end;

  // ETAPA 2: CONFIGURAÇÃO DA CONEXÃO VIA CÓDIGO

  DriverLink := TFDPhysADSDriverLink.Create(nil);
  ConexaoADS := TFDConnection.Create(nil);
  ScriptSQL := TFDScript.Create(nil);

  try
    try
      // Oculta os registros deletados
      DriverLink.ShowDeleted := False;

      ConexaoADS.Params.Clear;
      ConexaoADS.Params.Add('DriverID=ADS');
      ConexaoADS.Params.Add('Database=' + PastaRaiz);
      ConexaoADS.Params.Add('ServerTypes=Local');
      ConexaoADS.Params.Add('TableType=CDX');
      ConexaoADS.Params.Add('SharedMemory=False');
      ConexaoADS.Params.Add('AdsDeleted=Off');
      ConexaoADS.LoginPrompt := False;

      ScriptSQL.Connection := ConexaoADS;


      // ETAPA 3: SCRIPTS

      ScriptSQL.SQLScripts.Clear;

      with ScriptSQL.SQLScripts.Add do
      begin
        SQL.Clear;

        // 3.1 - INSERT: CFGIMPT
        SQL.Add('INSERT INTO CFGIMPT');
        SQL.Add('   (CD_GRUPO, CD_IMPORT, DS_IMPORT, NM_ARQORI, NM_TABDEST, DF_FORMDT,');
        SQL.Add('    DF_FORMDTH, DF_CHAVE, NM_INDTABD, NM_CHAVEEX, NM_CAMPDTE, NM_CPFE,');
        SQL.Add('    NM_CNPJE, FL_SEMACEN, TX_SQL, TX_SQLALT, TX_FILTRO, FL_ATIVO,');
        SQL.Add('    FL_INTAUT, NM_LISTA, NM_OBJETO)');
        SQL.Add('SELECT');
        SQL.Add('    C.CD_GRUPO, C.CD_IMPORT, C.DS_IMPORT, C.NM_ARQORI, C.NM_TABDEST, C.DF_FORMDT,');
        SQL.Add('    C.DF_FORMDTH, C.DF_CHAVE, C.NM_INDTABD, C.NM_CHAVEEX, C.NM_CAMPDTE, C.NM_CPFE,');
        SQL.Add('    C.NM_CNPJE, C.FL_SEMACEN, C.TX_SQL, C.TX_SQLALT, C.TX_FILTRO, C.FL_ATIVO,');
        SQL.Add('    C.FL_INTAUT, C.NM_LISTA, C.NM_OBJETO');
        SQL.Add('FROM ".\CONFIG_MERCOS_PAY\CFGIMPT_MPAY" C');
        SQL.Add('WHERE NOT EXISTS (');
        SQL.Add('    SELECT 1 FROM CFGIMPT T');
        SQL.Add('    WHERE T.CD_GRUPO = C.CD_GRUPO AND T.CD_IMPORT = C.CD_IMPORT');
        SQL.Add(');');

        // 3.2 - INSERT: CFGIMPTI
        SQL.Add('INSERT INTO CFGIMPTI');
        SQL.Add('   (CD_IMPORT, NM_CAMPOD, NR_ORDDADO, NM_CAMPOEX, TP_CAMPOEX, NR_POSINI,');
        SQL.Add('    TM_DADO, FL_ATUDADO, TP_DADO, NR_CASASDC, VL_LITERAL, FL_CAMPREL,');
        SQL.Add('    NM_TABREL, NM_CAMPREL, NM_INDREL, NM_CAMPALT, NM_INDALT, NM_CAMPORI,');
        SQL.Add('    NM_LISTA, NM_CHLISTA, VL_CHLISTA, DF_PREFIXO)');
        SQL.Add('SELECT');
        SQL.Add('    C.CD_IMPORT, C.NM_CAMPOD, C.NR_ORDDADO, C.NM_CAMPOEX, C.TP_CAMPOEX, C.NR_POSINI,');
        SQL.Add('    C.TM_DADO, C.FL_ATUDADO, C.TP_DADO, C.NR_CASASDC, C.VL_LITERAL, C.FL_CAMPREL,');
        SQL.Add('    C.NM_TABREL, C.NM_CAMPREL, C.NM_INDREL, C.NM_CAMPALT, C.NM_INDALT, C.NM_CAMPORI,');
        SQL.Add('    C.NM_LISTA, C.NM_CHLISTA, C.VL_CHLISTA, C.DF_PREFIXO');
        SQL.Add('FROM ".\CONFIG_MERCOS_PAY\CFGIMPTI_MPAY" C');
        SQL.Add('WHERE NOT EXISTS (');
        SQL.Add('    SELECT 1 FROM CFGIMPTI T');
        SQL.Add('    WHERE T.CD_IMPORT = C.CD_IMPORT AND T.NM_CAMPOD = C.NM_CAMPOD');
        SQL.Add(');');


        // 3.3 - UPDATE: CFGEXPT
        SQL.Add('UPDATE CFGEXPT');
        SQL.Add('SET DF_CONDEXP = RTRIM(DF_CONDEXP) + ' + QuotedStr(' AND FL_CANCEL<>''S'' AND NR_TOKEN='''''));
        SQL.Add('WHERE CD_EXPORT = ''MPETITVC''');
        SQL.Add('  AND DF_CONDEXP NOT LIKE ' + QuotedStr('%NR_TOKEN=''''%') + ';');

        // 4. LOGINTOS
        SQL.Add('INSERT INTO LOGINTOS');
        SQL.Add('   (DT_OPERAC, DT_FIMOPER, HR_INIOPER, HR_FIMOPER, CD_OPERAC, CD_LOJA,');
        SQL.Add('    NM_USUARIO, FL_OPAUTOM, DT_PERINI, DT_PERFIN, TX_DETOPER, FL_OPSUCES)');
        SQL.Add('SELECT');
        SQL.Add('    CURDATE(), CURDATE(), ''0001'', ''0010'', ''MPIPMPAY'', LOJA.CD_LOJA,');
        SQL.Add('    ''MESTRE'', ''N'', CURDATE(), CURDATE(), ''CONFIG MERCOS PAY ADICIONADO'', ''S''');
        SQL.Add('FROM');
        SQL.Add('    (SELECT COALESCE(MAX(DT_PERFIN), CONVERT(''1900-01-01'', SQL_DATE)) AS ULTDATA FROM LOGINTOS WHERE FL_OPSUCES = ''S'') DATA,');
        SQL.Add('    (SELECT TOP 1 CD_LOJA FROM LOGINTOS WHERE CD_LOJA <> '''') LOJA;');

        // 5. PERSARQ
        SQL.Add('INSERT INTO PERSARQ (NM_ARQFIS, TP_OPERAC, NM_CAMPFIS, TP_CAMPO, TM_CAMPO, NM_CAMPLOG, DS_CAMPO, DF_PICKLIS)');
        SQL.Add('SELECT ''RECEBTO'', ''I'', ''ID_TRANSAC'', ''A'', 30, ''ID PAGAMENTO E NR DA TRANSAÇÃO'', ''ID Pagamento e Transacao Mercos Pay'', ''''');
        SQL.Add('FROM system.iota');
        SQL.Add('WHERE NOT EXISTS (SELECT * FROM PERSARQ WHERE NM_ARQFIS = ''RECEBTO'' AND TP_OPERAC = ''I'' AND NM_CAMPFIS = ''ID_TRANSAC'');');

        SQL.Add('INSERT INTO PERSARQ (NM_ARQFIS, TP_OPERAC, NM_CAMPFIS, TP_CAMPO, TM_CAMPO, NM_CAMPLOG, DS_CAMPO, DF_PICKLIS)');
        SQL.Add('SELECT ''RECEBTO'', ''I'', ''NR_TOKEN'', ''A'', 40, ''TOKEN DO PAGAMENTO'', ''Token dos pagamentos relativos ao Pedido'', ''''');
        SQL.Add('FROM system.iota');
        SQL.Add('WHERE NOT EXISTS (SELECT * FROM PERSARQ WHERE NM_ARQFIS = ''RECEBTO'' AND TP_OPERAC = ''I'' AND NM_CAMPFIS = ''NR_TOKEN'');');


        SQL.Add('INSERT INTO PERSARQ (NM_ARQFIS, TP_OPERAC, NM_CAMPFIS, TP_CAMPO, TM_CAMPO, NM_CAMPLOG, DS_CAMPO, DF_PICKLIS)');
        SQL.Add('SELECT ''FORMPAG'', ''I'', ''FORMPGMP'', ''A'', 10, ''Pagto no Mercos Pay/Asaas'', ''Forma de pagamento registrada pelo Mercos Pay / Asaas'',');
        SQL.Add(QuotedStr(#13#10 + 'BOLETO' + #13#10 + 'CREDIT' + #13#10 + 'PIX'));
        SQL.Add('FROM system.iota');
        SQL.Add('WHERE NOT EXISTS (SELECT * FROM PERSARQ WHERE NM_ARQFIS = ''FORMPAG'' AND TP_OPERAC = ''I'' AND NM_CAMPFIS = ''FORMPGMP'');');

        // 6. PARÂMETROS
        SQL.Add('UPDATE S_PARAM SET PCCARPCART = ''T'';');
      end;


      // ETAPA 4: EXECUÇÃO EM LOTE

      ConexaoADS.Open;
      ScriptSQL.ExecuteAll;

      Result := True;
    except
      on E: Exception do
      begin
        Result := False;
        MsgErro := E.Message;
      end;
    end;
  finally
    ScriptSQL.Free;
    ConexaoADS.Free;
    DriverLink.Free; // Libera o motor da memória
  end;
end;

end.
