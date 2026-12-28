<#
    Máquina : LIS-SRV03 acabado de instalar (Administrator local, PowerShell como administrador)
    Lab 4   : Tarefa 6 · rede, fuso, nome e adesão ao domínio já na OU Servidores
    Porquê  : - IP fixo .5: um servidor de ficheiros tem de estar sempre no mesmo sítio.
              - DNS = os dois DCs (nunca a firewall): é o DNS do AD que sabe onde está o domínio.
              - Fuso de Lisboa antes de aderir (P04): o Kerberos recusa relógios desfasados > 5 min.
              - -OUPath: o computador nasce na OU Servidores (GPO de servidores), e não em Computers.
    Segredos: a password do ATLANTICA\Administrator é pedida pelo Add-Computer, nunca escrita.
#>
#Requires -RunAsAdministrator

$placa = (Get-NetAdapter | Where-Object Status -eq 'Up' | Select-Object -First 1).Name
"Placa usada: $placa"

Set-TimeZone -Id 'GMT Standard Time'
if (-not (Get-NetIPAddress -InterfaceAlias $placa -IPAddress 192.168.10.5 -ErrorAction SilentlyContinue)) {
    New-NetIPAddress -InterfaceAlias $placa -IPAddress 192.168.10.5 -PrefixLength 24 -DefaultGateway 192.168.10.254 | Out-Null
}
Set-DnsClientServerAddress -InterfaceAlias $placa -ServerAddresses 192.168.10.1, 192.168.10.2

# Antes de aderir: o domínio resolve e o DC responde
Resolve-DnsName lis-srv01.atlantica.pt | Format-Table Name, IPAddress
Test-NetConnection 192.168.10.1 -Port 389 | Select-Object RemoteAddress, RemotePort, TcpTestSucceeded

Add-Computer -DomainName atlantica.pt -NewName LIS-SRV03 `
    -OUPath 'OU=Servidores,OU=ATLANTICA,DC=atlantica,DC=pt' `
    -Credential 'ATLANTICA\Administrator' -Restart
