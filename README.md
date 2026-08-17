# Inclusão - Módulo Mercos Pay

Este projeto é uma ferramenta desktop desenvolvida em **Delphi (VCL)** com o objetivo principal de automatizar, agilizar e padronizar a configuração de bases de dados locais para a integração com o módulo financeiro Mercos Pay. 

Além de ser uma solução prática para otimizar o tempo da equipe de suporte técnico, este projeto também serviu como aprendizado, onde foram aplicados conceitos de arquitetura de software, programação defensiva e manipulação segura de dados.

##  Objetivos do Projeto
* **Agilidade Operacional:** Reduzir drasticamente o tempo gasto por técnicos na injeção manual de scripts SQL, dicionários de dados e configurações de exportação/importação no ERP dos clientes.
* **Segurança e Prevenção de Erros:** Eliminar o risco de falhas humanas (como esquecer de configurar uma variável) e proteger o banco de dados do cliente garantindo que a base não esteja em uso concorrente durante a reestruturação.
> Garantir também que o instalador possa ser executado múltiplas vezes no mesmo cliente sem duplicar registros ou sobrescrever parametrizações exclusivas que o cliente já possua.

##  Métodos e Aprendizados Aplicados
Durante o desenvolvimento desta aplicação, foram implementadas técnicas e boas práticas da programação em Object Pascal/Delphi.

* **Banco de Dados (FireDAC & Advantage Database Server):** 
  * Configuração de conexões locais seguras via código (`ServerTypes=Local`, `SharedMemory=False`), dispensando a necessidade de componentes visuais amarrados à interface.
  * Uso massivo da cláusula `WHERE NOT EXISTS` para garantir inserções seguras.
  * Tratamento inteligente de `UPDATES` com concatenação de strings para adicionar regras ao banco de dados sem apagar as configurações pré-existentes do usuário.
  * O sistema varre as pastas e compacta estritamente as tabelas estruturais alvo e suas extensões físicas (`.dbf`, `.cdx`, `.fpt`) antes de qualquer alteração de dados, garantindo um "Rollback" limpo em caso de falha.
* **Arquitetura de Software:**
  * Desacoplamento de código: Separação clara de responsabilidades utilizando Units específicas para Validação de Regras de Negócio (`uSelectValidacao`), Execução de Banco de Dados (`uExecuta`) e Tratamento de Arquivos/Backup.

##  Tecnologias Utilizadas
* **Linguagem:** Delphi / Object Pascal
* **Framework UI:** VCL (Visual Component Library)
* **Acesso a Dados:** FireDAC (FireDAC.Comp.Script)
* **Banco de Dados:** Advantage Database Server (Arquivos Locais DBF/CDX)

---

### Telas do Sistema

<img width="309" height="202" alt="image" src="https://github.com/user-attachments/assets/e438f3d0-a01e-42fb-b00a-e116ffd5e050" />
<img width="308" height="200" alt="image" src="https://github.com/user-attachments/assets/2592349c-207c-4922-86e6-aa56a46a0ab0" />
<img width="727" height="203" alt="image" src="https://github.com/user-attachments/assets/04ed154f-fca3-4b6c-913e-59c410f08150" />



