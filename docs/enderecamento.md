# Endereçamento, VMs e redes

## Sites e sub-redes

| Site AD | Local | Sub-rede | Gateway (GW01) | VMs |
| --- | --- | --- | --- | --- |
| LISBOA | Sede | 192.168.10.0/24 | 192.168.10.254 | DC01, DC02, FS01, PC01 |
| PORTO | Filial Norte | 192.168.20.0/24 | 192.168.20.254 | DC03 |
| FARO | Filial Sul | 192.168.30.0/24 | — | (só no AD) |
| EVORA | Filial Leste | 192.168.40.0/24 | — | (só no AD) |

## Máquinas virtuais

| VM | Sistema | IP | DNS | RAM | vCPU | Disco | Rede VMware |
| --- | --- | --- | --- | --- | --- | --- | --- |
| GW01 | OPNsense | WAN: DHCP (NAT) · 192.168.10.254 · 192.168.20.254 | — | 2 GB | 2 | 20 GB | NAT + LAN + LAN-PORTO |
| DC01 | WS 2025 Desktop Experience | 192.168.10.1 | 192.168.10.2 · 127.0.0.1 | 4 GB | 2 | 80 GB | LAN |
| DC02 | WS 2025 Server Core | 192.168.10.2 | 192.168.10.1 · 127.0.0.1 | 2 GB | 2 | 60 GB | LAN |
| FS01 | WS 2025 Server Core | 192.168.10.5 | 192.168.10.1 · 192.168.10.2 | 3 GB | 2 | 60 GB + 40 GB dados | LAN |
| PC01 | Windows 11 Enterprise | 192.168.10.3 | 192.168.10.1 · 192.168.10.2 | 4 GB | 2 | 80 GB | LAN (+ NAT temporária no Lab 1) |
| DC03 | WS 2025 Server Core | 192.168.20.1 | 192.168.10.1 · 127.0.0.1 | 2 GB | 2 | 60 GB | LAN-PORTO |

Total de RAM: cerca de 17 GB, num anfitrião com 32 GB.

## Redes no VMware Workstation Pro

| Rede | Tipo VMware | Uso |
| --- | --- | --- |
| LAN | LAN Segment | Rede da sede, isolada da rede real |
| LAN-PORTO | LAN Segment | Rede da filial do Porto |
| NAT | VMnet8 (NAT) | Só a placa WAN do GW01 (e a placa temporária do PC01 no Lab 1) |

## Requisitos de cada VM no VMware

- Firmware UEFI com Secure Boot (VM › Settings › Options › Advanced).
- PC01: o Windows 11 exige TPM, que no VMware obriga a encriptar a VM (VM › Settings › Options › Access Control › Encrypt).
- Um snapshot por tarefa, com o nome da tarefa (ex.: `DC01-T4-base`). Nos DCs, repor sempre os snapshots de todos em conjunto.
