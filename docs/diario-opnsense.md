# Diário · ATL-FW01 (OPNsense)

Notas de execução, para o Pedro usar ao escrever o relatório. Extra feito a 27 dez à noite (decisão D7: OPNsense em vez do GW01 com RRAS do guião do Lab 3). Substitui a placa NAT temporária do LIS-PC001 (Lab 1, T12).

## VM e instalação

- VM `ATL-FW01` em `D:\VMs\ATL-FW01` (fora do repositório): FreeBSD 15 64-bit, 2 vCPU, 2 GB RAM, disco 20 GB, ISO `OPNsense-26.7-dvd-amd64.iso`.
- Placas: **1.ª = NAT** (WAN), **2.ª = LAN Segment "LAN"** (LAN, a mesma dos DCs e do PC).
- Arranque em modo live › login `installer` › keymap › **Install (UFS)** (mais leve que ZFS com 2 GB e um disco; os snapshots do VMware fazem a proteção) › aviso de RAM (pede 3 GB para copiar o sistema live) › Proceed anyway, correu bem com 2 GB.
- Depois da instalação, o arranque pelo disco confirma-se por `Root file system: /dev/gpt/rootfs` (no modo live era `/dev/iso9660/...`).
- A password do root não foi aceite na consola (teclado PT no instalador, US no sistema): **P10**, resolvido em single user com `opnsense-shell password`.

## Interfaces (consola)

- De fábrica, o OPNsense pôs LAN = em0 e WAN = em1, ao contrário do VMware.
- Opção **1 (Assign interfaces)**: sem LAGG nem VLAN, **WAN = em0**, **LAN = em1**. Identificação pelos MAC: em0 `00:0c:29:14:48:c1` (1.ª placa, NAT), em1 `…48:cb`. Confirmação: a WAN recebeu por DHCP **192.168.32.133/24**, a rede NAT do VMware (a mesma onde a placa NAT do PC tinha tido a .132 na T12).
- Opção **2 (Set interface IP address)** na LAN: IP fixo **192.168.10.254/24** (o GW01 do guião), sem gateway, sem IPv6, **sem servidor DHCP** (o DHCP é dos DCs, Lab 3 com failover), HTTPS mantido.

## Assistente web (a partir do LIS-PC001)

- `Test-NetConnection 192.168.10.254 -Port 443` = True; consola em `https://192.168.10.254` (certificado autoassinado).
- General: hostname **ATL-FW01**, domínio **atlantica.pt**, fuso **Europe/Lisbon**, DNS da WAN (DHCP), Unbound ativo, DNSSEC desligado.
- WAN: DHCP; **Block RFC1918 desmarcado** (a "internet" do laboratório é a rede privada 192.168.32.0/24 do VMware); bogons bloqueados.
- LAN: o assistente voltou a propor **Configure DHCP server** marcado › desmarcado (valor por defeito que entraria em conflito com o DHCP dos DCs).
- Deployment type: Multiwan, registo automático DHCP/DNS e IPsec desligados (uma só WAN, sem DHCP na firewall, sem VPN).
- Password: mantida a da consola.

## Testes

| Teste (LIS-PC001 salvo indicação) | Resultado |
|---|---|
| `Get-NetAdapter` | só a placa **LAN** (sem NAT) |
| `tracert -d -h 4 1.1.1.1` | 1.º salto **192.168.10.254**, 2.º **192.168.32.2** (NAT do VMware); seguintes `*` porque o NAT do VMware não devolve ICMP TTL-exceeded |
| `Test-NetConnection 1.1.1.1 -Port 443` | **True**, origem 192.168.10.3 |
| `Resolve-DnsName www.microsoft.com` | resolve (CNAME edgekey/akamai, A/AAAA): PC › DNS dos DCs › internet pela firewall |
| LIS-SRV01: `Test-NetConnection 1.1.1.1 -Port 443` | **True**, origem 192.168.10.1 |

## Consequência: ativação dos DCs (fecha o P09)

- LIS-SRV01 `slmgr /ato` e LIS-SRV02 `cscript //nologo C:\Windows\System32\slmgr.vbs /ato` › "Product activated successfully".
- `slmgr /dlv`: **License Status: Licensed**, 180 dias.

## Evidências

`evidencias/fase2-opnsense-porto/`: `ATL-FW01-1` a `-4`, `ATL-FW01-P10-…`, `LIS-PC001-FW-1` a `-9`, `LIS-SRV01-FW-TNC-internet-443.png`. Ativação: `evidencias/fase1-lab1/LIS-SRV0x-P09-slmgr-ato-…`.

## Por fazer / trabalho futuro

- Snapshot `ATL-FW01-instalado` (e dos DCs/PC depois da ativação).
- Regras de firewall específicas (por agora, a regra de origem "LAN para qualquer destino" do OPNsense).
- Encaminhadores DNS dos DCs para a .254 (hoje usam root hints; funciona).
- Porto (LAN-PORTO, POR-SRV01, relay DHCP) e DNSSEC.
