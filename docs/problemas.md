# Registo de problemas

Cada problema encontrado é registado aqui no momento em que acontece. Este registo alimenta a secção de dificuldades do relatório (10% da avaliação).

Formato: **problema → diagnóstico → causa → solução**, com o servidor identificado e os comandos usados.

## Modelo

### P00 · Título curto

- **Data e máquina:** AAAA-MM-DD · DC0X
- **Problema:** o que se observou (mensagem de erro exata).
- **Diagnóstico:** comandos usados e o que mostraram.
- **Causa:** a razão encontrada.
- **Solução:** o que se fez e como se confirmou que ficou resolvido.
- **Evidência:** `evidencias/faseX/ficheiro`

---

<!-- Novos problemas a partir daqui, o mais recente em cima. -->

### P01 · nslookup responde "Server: UnKnown, Address ::1" depois da promoção

- **Data e máquina:** 2026-11-28 · LIS-SRV01
- **Problema:** depois de promover o LIS-SRV01 a primeiro DC da floresta `atlantica.pt`, o `nslookup atlantica.pt` dava "DNS request timed out", servidor "UnKnown" no endereço `::1` e nenhum endereço na resposta.
- **Diagnóstico:** `Get-DnsClientServerAddress -InterfaceAlias Ethernet0` mostrou IPv4 `{127.0.0.1}` e IPv6 `{::1}`. A promoção tinha substituído o DNS configurado na Tarefa 4 (192.168.10.1) pelos endereços de loopback, e o `nslookup` consulta primeiro o servidor IPv6. Não havia zona inversa para 192.168.10.0/24.
- **Causa:** (1) o assistente de promoção configura o cliente DNS para loopback IPv4 e IPv6; (2) sem zona inversa, o `nslookup` não consegue traduzir o IP do servidor DNS num nome ("UnKnown").
- **Solução:**
  ```powershell
  Set-DnsClientServerAddress -InterfaceAlias Ethernet0 -ServerAddresses 192.168.10.1,127.0.0.1
  netsh interface ipv6 delete dnsservers "Ethernet0" all
  Add-DnsServerPrimaryZone -NetworkId "192.168.10.0/24" -ReplicationScope Forest
  ipconfig /registerdns
  ```
  Confirmação: `nslookup atlantica.pt` responde `Server: LIS-SRV01.atlantica.pt` / `Address: 192.168.10.1`, e `Resolve-DnsName atlantica.pt` devolve o registo A 192.168.10.1. Os passos ficaram automatizados em `scripts/01-dominio/02b-LIS-SRV01-pos-promocao.ps1`.
- **Evidência:** `evidencias/fase1-lab1/LIS-SRV01-T5-P01-dns.txt`
