# Guia da noite de 28 dez · DHCP com failover e DNS

Ordem pensada para ~4 h. Cada passo diz **onde** correr, **o que esperar** e **que evidência guardar**. Todos os scripts começam com:

```
Set-ExecutionPolicy -Scope Process Bypass -Force
& "\\vmware-host\Shared Folders\scripts\<pasta>\<script>.ps1"
```

Antes de começar: Pull no GitHub Desktop; LIS-SRV01, LIS-SRV02 e LIS-PC001 ligados; snapshot `Lab2-T8-sites` feito.

## 0 · Fecho do Lab 2 (5 min) · LIS-PC001 como Administrator

`08-seguranca\03-auditoria-delegacoes.ps1`

- Esperar: `adm0-marta.lopes` com **adminCount 1** e `sofia.costa` vazio; na auditoria, só o **GG_Suporte** na OU Utilizadores (mais o "Everyone Deny Delete" da proteção contra eliminação).
- Evidência: `LIS-PC001-T9-auditoria-delegacoes`.

## 1 · Lab 3 T1–T2 · saúde e auditoria remota (20 min) · LIS-SRV01

`05-dhcp\01-T1-T2-saude-auditoria-remota.ps1`

- Esperar: 0 falhas; GG_Suporte com sofia.costa; 5985 True; LIS-SRV02 com domínio atlantica.pt, fuso GMT Standard Time, IP .2 Manual, DNS nos DCs, hora a vir do LIS-SRV01, funções AD DS + DNS.
- Depois, à mão (não dá em script porque é interativo):
  ```
  Enter-PSSession -ComputerName LIS-SRV02
  hostname
  Exit-PSSession
  Enter-PSSession -ComputerName 192.168.10.2
  ```
  Pelo nome entra; pelo IP falha com erro de TrustedHosts (Kerberos precisa do nome; pelo IP seria NTLM). É de propósito.
- Evidência: `LIS-SRV01-L3-T1-T2-auditoria`, `LIS-SRV01-L3-T2-sessao-nome-vs-IP`. Os resultados enchem a tabela dos 10 pontos do relatório.
- (T3 SSH fica como trabalho futuro.)

## 2 · T4 · DHCP no LIS-SRV01 (20 min) · LIS-SRV01

`05-dhcp\02-T4-DHCP-LIS-SRV01.ps1` (pede a password da svc-dhcpdns: guarda-a, volta a ser pedida no passo 4)

- Esperar: `lis-srv01.atlantica.pt` autorizado; âmbito 192.168.10.0 **LAN-LISBOA**, .100–.200, 8 dias, Active; opções **3** (router .254, o ATL-FW01), **6** (DNS .1 e .2) e **15** (atlantica.pt); DnsCredential = svc-dhcpdns; a svc-dhcpdns sem grupos privilegiados, na OU ContasServico.
- Consola DHCP (dhcpmgmt.msc): ícone verde. Server Manager sem aviso amarelo.
- Evidência: `LIS-SRV01-L3-T4-DHCP-ambito`.

## 3 · T5 · PC passa a DHCP + reserva (20 min)

No **LIS-PC001** (Administrator, PowerShell Admin): `05-dhcp\03-T5-LIS-PC001-para-DHCP.ps1`
- Esperar no `ipconfig /all`: DHCP Enabled Yes; IP entre .100 e .200 (provavelmente **.100**); DHCP Server .1; DNS .1 e .2; Lease 8 dias; Default Gateway **192.168.10.254**; no fim, `TcpTestSucceeded True` para 1.1.1.1 (internet pelo ATL-FW01).
- Atenção: a sessão de rede cai por instantes; o WAC e as RSAT voltam a funcionar logo a seguir.

No **LIS-SRV01**: `05-dhcp\04-T5-reserva-PC001.ps1`
- Esperar: reserva com o IP e o MAC do PC, Type Both; `lis-pc001.atlantica.pt` resolve para o IP novo.
- Evidências: `LIS-PC001-L3-T5-ipconfig-DHCP`, `LIS-SRV01-L3-T5-reserva`.

## 4 · T6 · failover (20 min) · LIS-SRV01

`05-dhcp\05-T6-failover-LIS-SRV02.ps1` (pede a password da svc-dhcpdns e um **segredo partilhado**; inventa um forte, não fica guardado em lado nenhum)

- Esperar nos dois: **LIS-SRV01-LIS-SRV02**, LoadBalance, 50, 00:05:00, **State Normal**; no LIS-SRV02 o âmbito LAN-LISBOA e a reserva do PC.
- Evidência: `LIS-SRV01-L3-T6-failover-normal`.

## 5 · T7 · o LIS-SRV01 cai (30 min)

1. Shut Down Guest ao LIS-SRV01.
2. No **LIS-PC001** (Administrator): `ipconfig /release LAN`, `ipconfig /renew LAN`, `ipconfig /all` → **DHCP Server 192.168.10.2**, mesmo IP (reserva).
3. No **LIS-SRV02** (sconfig › 15): `Get-DhcpServerv4Failover | Select-Object Name, State` várias vezes, anotando a hora de cada estado: **CommunicationInterrupted** → (5 min) **PartnerDown**.
4. Ligar o LIS-SRV01; repetir no LIS-SRV02 até **Normal** (passa por Recover / RecoverWait).
- Evidências: `LIS-PC001-L3-T7-DHCP-pelo-SRV02`, `LIS-SRV02-L3-T7-estados-failover` (com as horas).

## 6 · T8 · replicação do âmbito (10 min) · LIS-SRV01

`05-dhcp\06-T8-replicacao-ambito.ps1`

- Esperar: passo 2 com **8.00:00:00** no LIS-SRV02; passo 4 com **1.00:00:00**.
- Evidência: `LIS-SRV01-L3-T8-replicacao-ambito`.

## 7 · DNS (Lab 4 T2–T4, 20 min) · LIS-SRV01

`06-dns\01-zonas-seguras-scavenging.ps1`

- Esperar: as duas zonas Primary, DS-integrated, **Secure**; a zona inversa também no LIS-SRV02; PTR do LIS-SRV01, LIS-SRV02 (e do PC, registado pelo DHCP); **AgingEnabled True** nas duas; **ScavengingState True no LIS-SRV01 e False no LIS-SRV02**; `passed test DNS`.
- No **LIS-PC001**: `ipconfig /registerdns`, `nslookup 192.168.10.1` (já não diz UNKNOWN), `Resolve-DnsName -Type SRV _ldap._tcp.dc._msdcs.atlantica.pt` (dois SRV), `nltest /dsgetdc:atlantica.pt` (DC e site LISBOA).
- Evidências: `LIS-SRV01-L4-DNS-zonas-scavenging`, `LIS-PC001-L4-DNS-PTR-SRV`.

## Fecho

Snapshot `Lab3-DHCP` nas três VMs. Se sobrar tempo: desafio final do Lab 3 (diagnóstico de DHCP avariado) ou começar a instalar o Windows no LIS-SRV03.
