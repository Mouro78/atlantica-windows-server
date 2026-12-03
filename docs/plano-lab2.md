# Plano do Laboratório 2 · Duas florestas e administração segura

Adaptação do guião do Laboratório 2 (Aula 2) ao cenário da Atlântica Logística. Os passos e a ordem são os do professor; mudam só os nomes.

## Correspondência de nomes

| Guião | Projeto | Nota |
| --- | --- | --- |
| `istec.pt` / `ISTEC` | `atlantica.pt` / `ATLANTICA` | domínio principal |
| DC01, DC02, PC01 | LIS-SRV01, LIS-SRV02, LIS-PC001 | |
| DC03 · 192.168.10.4 | **LUF-SRV01** · 192.168.10.4 | DC único da floresta parceira (Desktop Experience) |
| `istec-net.pt` / `ISTEC-NET` | `lusofrota.pt` / `LUSOFROTA` | Lusofrota, transportadora parceira (fictícia) |
| OU=ISTEC | OU=ATLANTICA | |
| ana.silva | marta.lopes | utilizadora de exemplo |
| adm0-ana.silva | adm0-marta.lopes | Domain Admins + Protected Users |
| GG_Suporte · carla.suporte | GG_Suporte · sofia.costa | delegação de reposição de passwords |
| João André · joao.andre · GG_Parceiros | Nuno Ferreira · nuno.ferreira@lusofrota.pt · GG_Parceiros | colaborador da Lusofrota |
| C_LAPS · lapsadmin | C_LAPS · lapsadmin | |

## Tarefas

| # | Fase | Tarefa | Máquina |
| --- | --- | --- | --- |
| 1 | A | Saúde de partida (baseline: replsummary, dcdiag, FSMO, w32tm) | LIS-SRV01 |
| 2 | A | Criar a VM LUF-SRV01 (2 GB, 2 vCPU, 60 GB, Desktop Experience) | VMware |
| 3 | A | Criar a floresta `lusofrota.pt` | LUF-SRV01 |
| 4 | A | Reencaminhadores DNS condicionais nos dois sentidos | LIS-SRV01 e LUF-SRV01 |
| 5 | A | Confiança de floresta bidirecional, autenticação seletiva do nosso lado | LIS-SRV01 |
| 6 | A | Utilizador da parceira entra no LIS-PC001 só com *Allowed to Authenticate* | LUF-SRV01, LIS-SRV01, LIS-PC001 |
| 7 | B | Conta adm0-marta.lopes em Protected Users (Kerberos sim, NTLM não) | LIS-SRV01, LIS-PC001 |
| 8 | B | Delegação ao GG_Suporte: só repor passwords e desbloquear contas | LIS-SRV01, LIS-PC001 |
| 9 | B | Auditar as delegações nas OU | LIS-SRV01 |
| 10 | B | Windows LAPS: esquema, permissões, GPO C_LAPS, leitura pelo suporte | LIS-SRV01, LIS-PC001 |
| 11 | C | Relatório *Active Directory Diagnostics* e contadores NTDS | LIS-SRV01 |
| 12 | C | Desligar o LIS-SRV02, ler o erro 1722, reparar e validar | LIS-SRV01 |
| 13 | C | Reciclagem do AD: apagar e restaurar um utilizador | LIS-SRV01 |
| — | — | Desafio final: um colega avaria a confiança (DNS, DC ou permissão) | todas |

## Extras opcionais da Aula 2

| Extra | O que fazer | Porquê |
| --- | --- | --- |
| **ntdsutil · partição de aplicação** (slide 43, "opcional no laboratório") | No LIS-SRV01: `ntdsutil` › `partition management` › `connections` › `connect to server LIS-SRV01.atlantica.pt` › `quit` › `list` › `create nc dc=AppAtlantica,dc=atlantica,dc=pt LIS-SRV01.atlantica.pt` › `list` (passa de 5 para 6 contextos). | Mostra as partições do AD e os contextos do ntdsutil. |
| **ntdsutil · IFM** | Gerar um *Install From Media* no LIS-SRV01 e usá-lo para promover o POR-SRV01 (Fase 6). | A filial não tem de replicar a base de dados inteira pela ligação entre sites. |

## Requisitos e cuidados

- **Lab 1 concluído** antes de começar (OU, utilizadores, LIS-PC001 no domínio com RSAT).
- **LIS-PC001 com Windows 11 24H2 ou posterior** (exigência do Windows LAPS). Confirmar com `winver`.
- O LIS-PC001 tem de estar dentro de `OU=Computadores` para a GPO C_LAPS se aplicar. Com o nosso `redircmp`, fica em `OU=Lisboa,OU=Computadores`, que herda a GPO.
- **RAM:** mais 2 GB para o LUF-SRV01. Se faltar, o guião permite desligar o LIS-SRV02 durante a fase A.
- **Snapshots:** um por tarefa no LUF-SRV01; `Lab2-final` em todas as VMs no fim. A Aula 2 lembra que, em produção, nunca se reverte um DC por snapshot.
- A **Reciclagem do AD** é irreversível (é o comportamento esperado).
- **PingCastle** (opcional no guião, incluído no projeto): ver a secção seguinte.

## Impacto no projeto

- **Decisão D9 revista:** contas por nível (`adm0-`, `adm1-`) em vez de `adm.*`, segundo o modelo de níveis da Aula 2.
- O **Windows LAPS** e a **delegação** passam de extra a tarefa do guião (requisito obrigatório "contas administrativas separadas + delegação").
- A floresta parceira e a confiança entram como componente novo da arquitetura e do relatório.

## Medir a segurança do AD (Aula 2, slide 29)

| Ferramenta | No projeto | Como e quando |
| --- | --- | --- |
| **PingCastle** | Sim | Correr no LIS-PC001 com uma conta do domínio **duas vezes**: no fim do Lab 1 (antes do endurecimento) e no fim do projeto. A descida da pontuação de risco prova o efeito do LAPS, do Protected Users, da delegação e das GPOs. Os relatórios HTML vão para `evidencias/`. |
| **Security baselines** (Security Compliance Toolkit) | Sim, parcial | Usar o **Policy Analyzer** para comparar as nossas GPOs com a baseline do Windows Server 2025 e do Windows 11, e importar uma baseline numa GPO de teste ligada à OU Servidores. Fica como evidência e justificação das GPOs. |
| **BloodHound CE** | Opcional | Mostra os caminhos de ataque até Domain Admin. Exige Docker e mais RAM. Só se sobrar tempo no fim; uma recolha antes e depois da delegação seria uma boa demonstração. |
| **Defender for Identity** | Não | Exige licenciamento Microsoft 365 E5. Fica referido no relatório como a solução de deteção em produção. |

Regra da aula: estas ferramentas só se usam em ambientes onde há autorização. O laboratório é o nosso e está isolado.
