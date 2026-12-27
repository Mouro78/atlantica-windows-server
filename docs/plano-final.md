# Plano final · requisitos obrigatórios primeiro (27–31 dez)

Decisão de 27 dez: com 4 dias até à entrega, fazem-se primeiro as tarefas dos laboratórios que cobrem **requisitos obrigatórios**, depois os **bónus baratos**, e só no fim os extras. O relatório tem tempo reservado.

## Estado dos requisitos obrigatórios

| Requisito (programa) | Estado | Onde |
| --- | --- | --- |
| 2 DCs com replicação validada | ✅ feito | Lab 1 T5–T7, P07 (SYSVOL reparado) |
| OU + grupos AGDLP | ✅ feito | Lab 1 T9 |
| GPO verificada | ✅ feita | Lab 1 T10–T11 (`gpresult` da marta.lopes) |
| DNS integrado no AD | ✅ feito (falta evidência dedicada) | Lab 1 T5–T7 · `Get-DnsServerZone` |
| Contas administrativas separadas + delegação | ⏳ por fazer | Lab 2 T7 (adm0-marta.lopes) e T8 (GG_Suporte / sofia.costa) |
| DHCP com failover | ⏳ por fazer | Lab 3 T4–T8 |
| Partilhas com quotas FSRM + VSS | ⏳ por fazer | Aula 4 · LIS-SRV03 (PDF do Lab 4 em falta) |

## Bónus

| Bónus | Custo | Plano |
| --- | --- | --- |
| Sites e subnets das filiais | ~30 min, sem VMs novas | Sites LISBOA, PORTO, FARO, EVORA + subnets no AD |
| JEA | ~1 h (só LIS-SRV01 + LIS-PC001) | Lab 3 T9–T10, depois do DHCP |
| Server Core + automação PowerShell | ✅ já existe | LIS-SRV02 Core + scripts do repositório |

## Calendário

| Dia | Trabalho |
| --- | --- |
| Dom 27 | Lab 1 T12 (NAT, RSAT, WAC) + desafio final · snapshot Lab1-final · Lab 2 T7–T8 (adm0, delegação) |
| Seg 28 | Lab 3 T1–T2 (auditoria remota, tabela dos 10 pontos) e T4–T8 (DHCP failover) · evidência DNS · sites/subnets |
| Ter 29 | LIS-SRV03 (Core) · partilhas AGDLP · quotas FSRM · VSS · JEA se houver tempo |
| Qua 30 | Relatório (Pedro escreve; Claude prepara índice de evidências, checklist e declaração de IA, e revê) |
| Qui 31 | Revisão final e entrega · margem para imprevistos |

## Só se sobrar tempo

Floresta parceira Lusofrota + trust (Lab 2 T1–T6), Windows LAPS (T10), diagnóstico e reciclagem do AD (T11–T13), SSH (Lab 3 T3), ATL-FW01 OPNsense, POR-SRV01, OSConfig.
No relatório, estes ficam como "trabalho futuro" com a arquitetura já desenhada.
