# Explorar a Aula 2 · exercícios além do laboratório

Ferramentas que a Aula 2 apresenta mas que o Laboratório 2 não pede. Fazem-se para aprender e para enriquecer o relatório. Cada exercício diz o risco e quando fazê-lo.

> **Regra de segurança:** antes de qualquer exercício marcado ⚠️, snapshot de **todos** os DCs ao mesmo tempo (`EXP-<nome>-antes`). No fim, ou se algo correr mal, repor **todos** em conjunto. Nunca só um.

## A · ntdsutil

| # | Contexto | Exercício | Risco | Quando |
| --- | --- | --- | --- | --- |
| A1 | `partition management` | Criar `DC=AppAtlantica,DC=atlantica,DC=pt`, listar (5 → 6 contextos), ver a partição no ADSI Edit e apagá-la. | Baixo | Depois do Lab 2 |
| A2 | `snapshot` + `dsamain` | Tirar um snapshot da base, apagar um utilizador de teste, montar o snapshot com o `dsamain` numa porta LDAP alternativa e ver no ADUC que o utilizador ainda lá está. Mostra que se pode consultar o AD "como estava ontem". | Baixo | Depois da Tarefa 13 do Lab 2 (Reciclagem), para comparar |
| A3 | `ifm` | Gerar o Install From Media no LIS-SRV01 e promover o POR-SRV01 a partir dele. | Baixo | Fase 6 (site do Porto) |
| A4 | `roles › seize` ⚠️ | Com o LIS-SRV01 desligado, tomar as cinco funções FSMO no LIS-SRV02. Comparar com a transferência da Tarefa 8 do Lab 1. Repor os snapshots no fim: o LIS-SRV01 não pode voltar a ligar-se depois de um seize. | Alto | No fim do projeto |
| A5 | `metadata cleanup` ⚠️ | Promover um DC temporário (Server Core, 2 GB), desligá-lo "para sempre" e removê-lo do AD: primeiro pelo ADUC (apagar o objeto do DC) e depois ver o que o ntdsutil mostra. Confirmar com `repadmin /replsummary` que deixou de aparecer. | Médio | No fim do projeto |
| A6 | `authoritative restore` ⚠️ | Instalar o Windows Server Backup, fazer `wbadmin start systemstatebackup` no LIS-SRV02, apagar uma OU de teste, arrancar em DSRM, restaurar o estado do sistema e marcar a OU como autoritativa com `ntdsutil` › `authoritative restore` › `restore subtree`. Comparar com a Reciclagem do AD. | Alto | No fim do projeto |

Comandos da aula (DC01 → LIS-SRV01):

```cmd
:: Install From Media
ntdsutil "ac in ntds" "ifm" "create sysvol full C:\IFM" q q

:: Snapshot da base
ntdsutil snapshot "ac i ntds" create "list all" q q
```

## B · Administração segura

| # | Tema | Exercício | Risco |
| --- | --- | --- | --- |
| B1 | AdminSDHolder | Listar os objetos com `adminCount=1` e ver a ACL modelo. Provar que a delegação do GG_Suporte não chega ao `adm0-marta.lopes`. | Baixo |
| B2 | PAM · pertença temporária | Ativar a *Privileged Access Management Feature* e pôr o `adm0-marta.lopes` no Schema Admins por 1 hora (`-MemberTimeToLive`). Confirmar que sai sozinho. ⚠️ A ativação é irreversível. | Médio |
| B3 | Remote Credential Guard | `mstsc /remoteGuard /v:LIS-SRV01` a partir do LIS-PC001: RDP sem enviar a password ao servidor. | Baixo |
| B4 | Silo de autenticação | Política e silo de nível 0 em modo de auditoria: contas adm0 só podem entrar nos DCs. | Médio |
| B5 | RC4 | Procurar os eventos 201 a 209 do KDC para ver se algum serviço ainda pede RC4. | Baixo |

## C · Medir

| # | Tema | Exercício |
| --- | --- | --- |
| C1 | Auditoria avançada | GPO `C_DC_Auditoria` na OU Domain Controllers e script que procura os eventos 4625, 4740, 4728, 4771, 4776 e 5136. |
| C2 | PingCastle | Relatório no fim do Lab 1 e no fim do projeto, para comparar a pontuação. |
| C3 | Security baselines | Policy Analyzer a comparar as nossas GPOs com a baseline da Microsoft. |
| C4 | `repadmin /showobjmeta` | Ver quem alterou cada atributo de um utilizador, e quando (por exemplo, depois do reset de password feito pelo suporte). |

Cada exercício feito entra no relatório com os outputs e, se algo correr mal, em `docs/problemas.md`.
