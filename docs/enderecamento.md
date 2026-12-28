# Endereçamento, VMs e redes

## Sites e sub-redes

| Site AD | Local | Sub-rede | Gateway (ATL-FW01) | VMs |
| --- | --- | --- | --- | --- |
| LISBOA | Sede | 192.168.10.0/24 | 192.168.10.254 | LIS-SRV01, LIS-SRV02, LIS-SRV03, LIS-PC001 |
| PORTO | Filial Norte | 192.168.20.0/24 | 192.168.20.254 | POR-SRV01 |
| FARO | Filial Sul | 192.168.30.0/24 | — | (só no AD) |
| EVORA | Filial Leste | 192.168.40.0/24 | — | (só no AD) |

## Máquinas virtuais

| VM | Sistema | IP | DNS | RAM | vCPU | Disco | Rede VMware |
| --- | --- | --- | --- | --- | --- | --- | --- |
| ATL-FW01 | OPNsense | WAN: DHCP (NAT) · 192.168.10.254 · 192.168.20.254 | — | 2 GB | 2 | 20 GB | NAT + LAN + LAN-PORTO |
| LIS-SRV01 | WS 2025 Desktop Experience | 192.168.10.1 | 192.168.10.2 · 127.0.0.1 | 4 GB | 2 | 80 GB | LAN |
| LIS-SRV02 | WS 2025 Server Core | 192.168.10.2 | 192.168.10.1 · 127.0.0.1 | 2 GB | 2 | 60 GB | LAN |
| LUF-SRV01 | WS 2025 Desktop Experience (floresta `lusofrota.pt`) | 192.168.10.4 | 127.0.0.1 | 2 GB | 2 | 60 GB | LAN |
| LIS-SRV03 | WS 2025 Standard (Desktop Experience) | 192.168.10.5 | 192.168.10.1 · 192.168.10.2 | 2 GB | 2 | 60 GB + 20 GB dados (D:) | LAN |
| LIS-PC001 | Windows 11 Enterprise | 192.168.10.100 (reserva DHCP; .3 fixo até ao Lab 3) | 192.168.10.1 · 192.168.10.2 | 4 GB | 2 | 80 GB | LAN (+ NAT temporária no Lab 1) |
| POR-SRV01 | WS 2025 Server Core | 192.168.20.1 | 192.168.10.1 · 127.0.0.1 | 2 GB | 2 | 60 GB | LAN-PORTO |

Total de RAM: cerca de 19 GB, num anfitrião com 32 GB.

## Redes no VMware Workstation Pro

| Rede | Tipo VMware | Uso |
| --- | --- | --- |
| LAN | LAN Segment | Rede da sede, isolada da rede real |
| LAN-PORTO | LAN Segment | Rede da filial do Porto |
| NAT | VMnet8 (NAT) | Só a placa WAN do ATL-FW01 (e a placa temporária do LIS-PC001 no Lab 1) |

## Requisitos de cada VM no VMware

- Firmware UEFI com Secure Boot (VM › Settings › Options › Advanced).
- LIS-PC001: o Windows 11 exige TPM, que no VMware obriga a encriptar a VM (VM › Settings › Options › Access Control › Encrypt).
- Um snapshot por tarefa, com o nome da tarefa (ex.: `LIS-SRV01-T4-base`). Nos DCs, repor sempre os snapshots de todos em conjunto.
