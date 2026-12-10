# Plano do Laboratório 3 · Gestão remota, DHCP com failover e JEA

Adaptação do guião do Laboratório 3 (Aula 3, 10 dez) ao cenário da Atlântica Logística. Os passos e a ordem são os do professor; mudam só os nomes. Comandos originais em `LABORATÓRIO 3 - comandos.txt` (ficheiros do projeto).

## Pré-requisitos (do guião)

- **Lab 1 completo**, incluindo a Tarefa 12: o LIS-PC001 tem as placas renomeadas para **LAN** e **NAT** e o RSAT instalado (script `08-LIS-PC001-NAT-RSAT.ps1`).
- **Lab 2 completo**: o `GG_Suporte` existe e tem a `sofia.costa` (no guião, `carla.suporte`). Snapshot **Lab2-final** em LIS-SRV01, LIS-SRV02 e LIS-PC001.
- LUF-SRV01 desligado durante o Lab 3.
- LAN sem DHCP do hipervisor: o LAN Segment do VMware já cumpre.

Ordem de trabalho: **Lab 1 (T12 + desafio) → Lab 2 → Lab 3**.

## Correspondência de nomes

| Guião | Projeto | Nota |
| --- | --- | --- |
| `istec.pt` / `ISTEC` | `atlantica.pt` / `ATLANTICA` | |
| DC01, DC02, PC01 | LIS-SRV01, LIS-SRV02, LIS-PC001 | |
| DC03 (desligado) | LUF-SRV01 (desligado) | |
| carla.suporte | sofia.costa | membro do GG_Suporte (Lab 2) |
| Âmbito `LAN-ISTEC` | `LAN-LISBOA` | 192.168.10.100–200, 8 dias |
| Failover `DC01-DC02` | `LIS-SRV01-LIS-SRV02` | load balance 50/50, MCLT 5 min (só no laboratório) |
| Módulo `ISTEC-JEA` | `ATLANTICA-JEA` | role capability `OperadorDHCP` |
| Endpoint `JEA_DHCP` | `JEA_DHCP` | |
| `svc-dhcpdns` | `svc-dhcpdns` | conta sem privilégios, só para registos DNS |
| GW01 (extra, RRAS) | **ATL-FW01 (OPNsense)** | decisão D7; ver "Extra" abaixo |

## Tarefas

| # | Fase | Tarefa | Máquina |
| --- | --- | --- | --- |
| 1 | A | Saúde de partida: `repadmin /replsummary`, GG_Suporte, WinRM 5985 do LIS-SRV02, placas LAN e NAT do PC | LIS-SRV01, LIS-PC001 |
| 2 | A | Auditar a pós-instalação do LIS-SRV02 à distância (`Invoke-Command`): **tabela dos 10 pontos** para o relatório. Sessão interativa pelo nome funciona; pelo IP falha (NTLM/TrustedHosts) | LIS-SRV01 |
| 3 | A | SSH no LIS-SRV02: ativar à distância, corrigir a regra de firewall (vem só no perfil Private), entrar a partir do PC, **voltar a desativar** (DC = nível 0) | LIS-SRV01, LIS-PC001 |
| 4 | B | DHCP no LIS-SRV01: instalar, autorizar no AD, âmbito LAN-LISBOA com opções 006 e 015 (sem 003, de propósito); conta `svc-dhcpdns` | LIS-SRV01 |
| 5 | B | LIS-PC001 passa de IP fixo (.3) para DHCP; a concessão passa a **reserva** (antes do failover, para ser copiada) | LIS-PC001, LIS-SRV01 |
| 6 | B | DHCP no LIS-SRV02 (Core) à distância + `svc-dhcpdns` + relação de failover em load balance | LIS-SRV01 |
| 7 | B | Desligar o LIS-SRV01: o PC passa a ser servido pelo .2; anotar os estados CommunicationInterrupted → PartnerDown → Recover → Normal | LIS-PC001, LIS-SRV02 |
| 8 | B | Alterar a concessão (8 dias → 1 dia), provar que não replica sozinha, `Invoke-DhcpServerv4FailoverReplication` | LIS-SRV01 |
| 9 | C | JEA: módulo, `OperadorDHCP.psrc` (4 Get-Dhcp*, Restart-Service só DHCPServer, whoami), `JEA_DHCP.pssc`, registo, `Get-PSSessionCapability` | LIS-SRV01 |
| 10 | C | Testar como sofia.costa no PC (sem endpoint = Access denied; com endpoint = só o permitido; NTDS, Stop-Computer e `$x = 1` falham) e auditar a transcrição + ACL | LIS-PC001, LIS-SRV01 |
| — | — | Desafio final: um colega avaria o DHCP (âmbito inativo, opção 006, autorização ou porta 647) → problema › diagnóstico › causa › solução | todas |

Snapshot **Lab3-final** em todas as VMs no fim.

## Adaptações ao nosso cenário

- **Endereço do LIS-PC001:** a reserva tem de ficar dentro do intervalo do âmbito, por isso o PC deixa o .3 e fica com o primeiro endereço que receber (provavelmente .100). Atualizar `enderecamento.md` depois da Tarefa 5.
- **Segredos fora do repositório:** nos nossos scripts, a password da `svc-dhcpdns` e o `-SharedSecret` do failover são pedidos com `Read-Host -AsSecureString`, nunca escritos no código (o guião escreve "Failover-Lab3!" na linha de comando).
- **Hora:** mais de 1 minuto de diferença entre os parceiros interrompe o failover. O P04 (fuso do Pacífico) já está resolvido nos dois DCs; confirmar `w32tm` na Tarefa 2.
- **`svc-dhcpdns`:** criar na OU `Administradores`? Não: é uma conta de serviço, não de pessoa. Proposta: nova OU `OU=ContasServico,OU=ATLANTICA` (a confirmar como decisão D13).

## Extra opcional (GW01) no nosso projeto

O guião propõe um GW01 em Server Core com RRAS/NAT. No projeto, o papel de gateway é do **ATL-FW01 (OPNsense)**, decisão D7. Mapeamento:

| Extra do guião | No projeto |
| --- | --- |
| 1–3 · VM Core de raiz, placas LAN/WAN, nome e domínio com `-OUPath` | Mesmo exercício com o **LIS-SRV03** (servidor de ficheiros Core, .5), que é preciso para a Aula 4. Usar `Add-Computer -OUPath "OU=Servidores,OU=ATLANTICA,DC=atlantica,DC=pt"` |
| 4 · gerir à distância, inventário dos 3 servidores | `Invoke-Command -ComputerName LIS-SRV01,LIS-SRV02,LIS-SRV03` |
| 5 · NAT com RRAS | Substituído pelo OPNsense (justificar no relatório: firewall entre sites, relay DHCP para o Porto) |
| 6 · opção 003 = .254, desligar a placa NAT do PC | Igual, apontando para o ATL-FW01 (192.168.10.254) |

## Outros temas da Aula 3 para o projeto

- **Checklist de pós-instalação (10 pontos):** usar como tabela no relatório para cada servidor (nome, rede/DNS, hora, domínio/OU, atualizações, gestão remota, funções, baseline, ativação, monitorização).
- **OSConfig (baseline de segurança do WS2025):** o professor sugere para o projeto aplicá-la a **um servidor membro** e documentar o antes e o depois. Candidato: LIS-SRV03. Não aplicar nos DCs.
- **Windows Admin Center:** num posto de administração, nunca num DC (já previsto no LIS-PC001, Lab 1 T12). Manter a versão atualizada (CVE-2026-26119).
- **DHCP relay** para o Porto (192.168.20.0/24): um âmbito por sub-rede, relay no OPNsense apontando para os dois DCs. Fica para a fase dos sites.
- **Backup do DHCP:** `Export-DhcpServer` como evidência de cópia de segurança.
- **Registo de auditoria DHCP:** `C:\Windows\System32\dhcp\DhcpSrvLog-*.log`, útil no desafio final.
- Não aplicável no nosso ambiente: hotpatching e Azure Update Manager (precisam de Azure Arc), DHCP Guard (Hyper-V).

## A seguir: Aula 4

DNS integrado no AD (zonas, zonas inversas, envelhecimento e limpeza), servidores de ficheiros com FSRM e quotas, SMB, VSS e a integração de tudo.
