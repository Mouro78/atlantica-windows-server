# ATL-FW01 · OPNsense

Fase 2. Aqui ficam os passos de instalação, as interfaces, as regras de firewall entre sites e o relay DHCP.

| Interface | Rede VMware | IP |
| --- | --- | --- |
| WAN | NAT (VMnet8) | DHCP |
| LAN | LAN Segment `LAN` | 192.168.10.254/24 |
| OPT1 (PORTO) | LAN Segment `LAN-PORTO` | 192.168.20.254/24 |

Antes de guardar aqui um `config.xml` exportado, retirar hashes de passwords, chaves e certificados.
