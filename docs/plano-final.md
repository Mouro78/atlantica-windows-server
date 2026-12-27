# Plano final · requisitos obrigatórios primeiro (27–31 dez)

Decisão de 27 dez: com 4 dias até à entrega, fazem-se primeiro as tarefas dos laboratórios que cobrem **requisitos obrigatórios**, depois os **bónus baratos**, e só no fim os extras. O relatório tem tempo reservado.

## Estado dos requisitos obrigatórios

| Requisito (programa) | Estado | Onde |
| --- | --- | --- |
| 2 DCs com replicação validada | ✅ feito | Lab 1 T5–T7, P07 (SYSVOL reparado) |
| OU + grupos AGDLP | ✅ feito | Lab 1 T9 |
| GPO verificada | ✅ feita | Lab 1 T10–T11 (`gpresult` da marta.lopes) |
| DNS integrado no AD | ✅ feito (falta evidência dedicada) | Lab 1 T5–T7 · `Get-DnsServerZone` |
| Contas administrativas separadas + delegação | ⏳ hoje (27) | Lab 2 T7 (adm0-marta.lopes) e T8 (GG_Suporte / sofia.costa) |
| DHCP com failover | ⏳ por fazer | Lab 3 T4–T8 |
| Partilhas com quotas FSRM + VSS | ⏳ por fazer | Lab 4 · LIS-SRV03 (docs/plano-lab4.md) |

## Bónus

| Bónus | Custo | Plano |
| --- | --- | --- |
| Sites e subnets das filiais | ~30 min, sem VMs novas | Sites LISBOA, PORTO, FARO, EVORA + subnets no AD |
| JEA | ~1 h (só LIS-SRV01 + LIS-PC001) | Lab 3 T9–T10, depois do DHCP |
| Server Core + automação PowerShell | ✅ já existe | LIS-SRV02 Core + scripts do repositório |

## Calendário (revisto 27 dez, 18h · entrega a 1 jan, por confirmar)

Disponibilidade: 28, 29 e 30 só a partir das 19h (~4 h por noite).

| Dia | Trabalho |
| --- | --- |
| Dom 27 | ✅ Lab 1 T12 + desafio final · **18h–20h30:** Lab 2 T7–T8 (adm0, delegação) + sites/subnets · se houver fôlego: começar a instalar o LIS-SRV03 (só o Windows) |
| Seg 28 (19h) | Lab 3: DHCP failover (T4–T8) + evidências DNS (zona inversa, segura, scavenging) |
| Ter 29 (19h) | LIS-SRV03: domínio, disco D:, partilhas AGDLP + ABE, quotas FSRM |
| Qua 30 (19h) | LIS-SRV03: file screens, VSS + Previous Versions, drive P: por GPO · JEA só se sobrar |
| Qui 31 | Relatório (Pedro escreve; Claude prepara de dia: estrutura, índice de evidências, checklist, declaração de IA) |
| Sex 1 | Revisão final e entrega |

Durante o dia (sem o Pedro) o Claude prepara os scripts da noite seguinte e o esqueleto do relatório, para as noites serem só executar e verificar.

## Só se sobrar tempo

Floresta parceira Lusofrota + trust (Lab 2 T1–T6), Windows LAPS (T10), diagnóstico e reciclagem do AD (T11–T13), SSH (Lab 3 T3), ATL-FW01 OPNsense, POR-SRV01, OSConfig.
No relatório, estes ficam como "trabalho futuro" com a arquitetura já desenhada.
