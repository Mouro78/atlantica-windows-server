# Atlântica Logística · Infraestrutura Windows Server 2025

Projeto da unidade curricular **Sistemas Operativos Servidor** (Pós-Graduação em Virtualização e Cloud Computing, ISTEC, 2026).

Infraestrutura de uma empresa fictícia de transportes, com sede em Lisboa e filiais no Porto, em Faro e em Évora, montada em VMware Workstation Pro e automatizada em PowerShell.

## O que está implementado

| Área | Serviços | Estado |
| --- | --- | --- |
| Identidade | AD DS `atlantica.pt`, 2 DCs na sede + 1 DC no Porto, nível funcional 2025 | Em curso |
| Organização | OU por departamento, grupos AGDLP, GPO | Em curso |
| Rede | OPNsense (router, firewall, relay DHCP), sites e sub-redes | Planeado |
| Endereçamento | DHCP com failover, DNS integrado no AD | Planeado |
| Ficheiros | Partilhas SMB, quotas e filtros FSRM, VSS | Planeado |
| Segurança | Contas administrativas separadas, delegação, JEA, Windows LAPS, gMSA | Planeado |

## Arquitetura

| VM | Site | Sistema | IP | Função |
| --- | --- | --- | --- | --- |
| ATL-FW01 | Entre sites | OPNsense | 192.168.10.254 · 192.168.20.254 | Router, firewall, relay DHCP |
| LIS-SRV01 | Lisboa | WS 2025 Desktop Experience | 192.168.10.1 | AD DS, DNS, DHCP principal |
| LIS-SRV02 | Lisboa | WS 2025 Server Core | 192.168.10.2 | AD DS, DNS, DHCP failover |
| LIS-SRV03 | Lisboa | WS 2025 Server Core | 192.168.10.5 | Ficheiros, FSRM, VSS |
| LIS-PC001 | Lisboa | Windows 11 Enterprise | 192.168.10.3 | Posto cliente, RSAT, WAC |
| POR-SRV01 | Porto | WS 2025 Server Core | 192.168.20.1 | AD DS e DNS da filial |

Detalhes e justificações em [docs/arquitetura.md](docs/arquitetura.md) e [docs/enderecamento.md](docs/enderecamento.md).

## Estrutura do repositório

```
docs/         arquitetura, endereçamento, registo de problemas
scripts/      PowerShell por área, pela ordem de execução
opnsense/     configuração do ATL-FW01 (sem segredos)
evidencias/   saídas de comandos e capturas, por fase
relatorio/    relatório do projeto
```

## Como usar os scripts

1. Copiar a pasta `scripts/` para cada VM (por exemplo, `C:\atlantica\scripts`).
2. Abrir o PowerShell como administrador e correr os scripts pela ordem do número, na máquina indicada no cabeçalho de cada um.
3. Os valores do domínio e dos IPs estão todos em [scripts/Config.psd1](scripts/Config.psd1).
4. Nenhuma password está guardada no repositório: os scripts pedem-nas com `Read-Host -AsSecureString`.

## Uso de IA

Este projeto usou o Claude (Anthropic) para apoio ao planeamento, à escrita de scripts e à revisão de texto. A execução, os testes e as evidências são do autor. Detalhes na declaração de IA do relatório.
