# Plano do Laboratório 4 · DNS, servidor de ficheiros, FSRM, SMB e VSS

Adaptação do guião do Laboratório 4 (Aula 4, 17 dez) ao cenário da Atlântica Logística. Comandos originais em `LABORATÓRIO 4 - comandos.txt` (ficheiros do projeto). Cobre três requisitos obrigatórios: **DNS integrado no AD**, **partilhas com quotas FSRM** e **VSS**.

## Correspondência de nomes

| Guião | Projeto | Nota |
| --- | --- | --- |
| `istec.pt` / `ISTEC` / OU=ISTEC | `atlantica.pt` / `ATLANTICA` / OU=ATLANTICA | |
| DC01, DC02, PC01 | LIS-SRV01, LIS-SRV02, LIS-PC001 | |
| **FS01** · 192.168.10.5 | **LIS-SRV03** · 192.168.10.5 | 2 discos: 60 GB sistema + 20 GB dados |
| `D:\Dados\Docentes`, `D:\Dados\Direcao` | `D:\Dados\Operacoes`, `Direcao`, `Financeiro`, `Comercial` | uma pasta por departamento |
| `DL_Partilha_Docentes_RW` | `DL_Partilha_<Dep>_RW` e `_RO` | já criados no Lab 1 T9 |
| ana.silva (tem acesso) | **marta.lopes** (GG_Operacoes) | |
| carla.suporte (sem acesso) | **tiago.neves** (GG_Financeiro) | não depende do Lab 2 |
| — | **joana.reis** (GG_Direcao) | leitura em todas as pastas (DL_*_RO) |
| GPO `U_Unidades`, unidade P: | `U_Unidades`, unidade **P:** → pasta do departamento | item-level targeting por grupo |
| `\\istec.pt\dados` (extra DFS) | `\\atlantica.pt\dados` | opcional |

## Decisão a registar (D13)

O guião instala o FS01 com **Desktop Experience**. O plano inicial previa o LIS-SRV03 em Server Core. Proposta: seguir o guião (**Desktop Experience**). Razões: há menos tempo até à entrega; o *Effective Access* e as *Previous Versions* são pedidos como evidência e fazem-se na interface gráfica. O bónus "Server Core" já está coberto pelo LIS-SRV02.

## Tarefas

| # | Fase | Tarefa | Máquina | Nota para o projeto |
| --- | --- | --- | --- | --- |
| 1 | A | Saúde de partida | LIS-SRV01, LIS-PC001 | sem DHCP ainda: saltar a linha do failover se o Lab 3 não estiver feito |
| 2 | A | Zona inversa + atualizações seguras | LIS-SRV01 | **já existe** (P01, âmbito Forest): só `Set-DnsServerPrimaryZone -DynamicUpdate Secure` nas duas zonas e evidência |
| 3 | A | Aging + scavenging (só no LIS-SRV01) | LIS-SRV01 | |
| 4 | A | Diagnóstico DNS: `dcdiag /test:dns`, SRV, `nltest` | LIS-SRV01, LIS-PC001 | evidência do requisito "DNS integrado no AD" |
| 5 | B | Criar a VM LIS-SRV03 (2 GB, 2 vCPU, 60 GB + 20 GB, vTPM opcional) | VMware | |
| 6 | B | Rede, fuso, nome e domínio com `-OUPath OU=Servidores` | LIS-SRV03 | A e PTR registam-se sozinhos |
| 7 | B | Disco D: GPT, NTFS, clusters 4 KB | LIS-SRV03 | |
| 8 | B | Partilha `Dados` com ABE e NTFS por DL_ | LIS-SRV03, LIS-PC001 | **tabela AGDLP por pasta** para o relatório |
| 9 | B | GPO `U_Unidades`: P: só para quem tem a pasta | LIS-SRV01, LIS-PC001 | |
| 10 | C | Quota hard 100 MB com aviso aos 85 %, depois soft | LIS-SRV03, LIS-PC001 | evento SRMSVC 12325 |
| 11 | C | File screens: vídeo ativo; ransomware passivo | LIS-SRV03, LIS-PC001 | evento 8215 |
| 12 | C | SMB 3.1.1 assinado, depois cifrado | LIS-SRV03, LIS-PC001 | SMB 1 desligado |
| 13 | C | VSS + Previous Versions: apagar e recuperar `relatorio.txt` | LIS-SRV03, LIS-PC001 | |
| — | — | Desafio final: "não consigo abrir a P:" | todas | problema › diagnóstico › causa › solução |
| Extra | — | DFS namespace `\\atlantica.pt\dados` | LIS-SRV03 | recomendado pelo professor, se houver tempo |

Snapshot **Lab4-final** no fim.

## O que a Aula 4 diz que o relatório deve mostrar

- **Sede e filiais:** sites, sub-redes e replicação; um DC e um DNS por local, **ou a justificação de não ter** (o POR-SRV01 pode ficar como trabalho futuro, justificado).
- **DHCP e DNS:** failover, zona inversa, atualizações seguras e scavenging.
- **Ficheiros:** uma tabela AGDLP por pasta, quotas, file screens e cópias sombra.
- **Administração segura:** delegação, LAPS, JEA, contas separadas e SMB endurecido.
- **Testes e dificuldades:** problema › diagnóstico › causa › solução, com o servidor identificado.
- **Declaração de IA:** que ferramentas usaram e para quê ("usar não é problema; esconder é").
