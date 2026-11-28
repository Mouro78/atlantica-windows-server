<#
    Máquina : LIS-SRV01 (depois do reinício da promoção, como ATLANTICA\Administrator)
    Lab 1   : Tarefa 5 · acertos ao DNS depois da promoção (ver docs/problemas.md, P01)
    A promoção põe o DNS da placa em 127.0.0.1 e ::1. O nslookup pergunta primeiro ao ::1
    e, sem zona inversa, mostra o servidor como "UnKnown".
#>
#Requires -RunAsAdministrator
$cfg = Import-PowerShellDataFile "$PSScriptRoot\..\Config.psd1"

Get-DnsClientServerAddress -InterfaceAlias $cfg.InterfaceAlias

# DNS IPv4: o próprio IP e depois o loopback (o parceiro LIS-SRV02 entra no 05-DNS-cruzado.ps1).
Set-DnsClientServerAddress -InterfaceAlias $cfg.InterfaceAlias `
    -ServerAddresses $cfg.Lisboa.SRV01, '127.0.0.1'

# Sem DNS IPv6 (a rede do laboratório é só IPv4).
netsh interface ipv6 delete dnsservers $cfg.InterfaceAlias all

# Zona inversa da sede, integrada no AD e replicada para toda a floresta.
if (-not (Get-DnsServerZone -Name '10.168.192.in-addr.arpa' -ErrorAction SilentlyContinue)) {
    Add-DnsServerPrimaryZone -NetworkId $cfg.Lisboa.Subnet -ReplicationScope Forest
}
ipconfig /registerdns

Start-Sleep -Seconds 10
Get-DnsClientServerAddress -InterfaceAlias $cfg.InterfaceAlias
nslookup $cfg.DomainName
Resolve-DnsName $cfg.DomainName
