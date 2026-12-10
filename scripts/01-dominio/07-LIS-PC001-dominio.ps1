<#
    Máquina : LIS-PC001 (Windows 11, sessão como administrador local)
    Lab 1   : Tarefa 11 · rede, nome e adesão ao domínio
#>
#Requires -RunAsAdministrator
$cfg = Import-PowerShellDataFile "$PSScriptRoot\..\Config.psd1"

# Fuso horário de Lisboa antes de tudo (ver P04).
Set-TimeZone -Id $cfg.TimeZone

# Só cria o IP se ainda não existir (o script pode ser corrido mais do que uma vez).
if (-not (Get-NetIPAddress -InterfaceAlias $cfg.InterfaceAlias -IPAddress $cfg.Lisboa.PC001 -ErrorAction SilentlyContinue)) {
    New-NetIPAddress -InterfaceAlias $cfg.InterfaceAlias `
        -IPAddress $cfg.Lisboa.PC001 -PrefixLength $cfg.PrefixLength `
        -DefaultGateway $cfg.Lisboa.Gateway
}

Set-DnsClientServerAddress -InterfaceAlias $cfg.InterfaceAlias `
    -ServerAddresses $cfg.Lisboa.SRV01, $cfg.Lisboa.SRV02

# Esperar que o IP saia do estado 'Tentative' (deteção de IP duplicado) - ver P06.
$limite = (Get-Date).AddSeconds(30)
while ((Get-NetIPAddress -InterfaceAlias $cfg.InterfaceAlias -AddressFamily IPv4 -IPAddress $cfg.Lisboa.PC001).AddressState -ne 'Preferred') {
    if ((Get-Date) -gt $limite) { throw "O IP $($cfg.Lisboa.PC001) não ficou 'Preferred' (IP duplicado?)." }
    Start-Sleep -Seconds 2
}

# Confirmar que um DC do domínio é encontrado via DNS antes de aderir.
Resolve-DnsName "_ldap._tcp.dc._msdcs.$($cfg.DomainName)" -Type SRV -ErrorAction Stop | Out-Null

Add-Computer -DomainName $cfg.DomainName -NewName 'LIS-PC001' `
    -Credential "$($cfg.NetBIOS)\Administrator" -Restart

# Depois: o LIS-PC001 deve aparecer em OU=Lisboa,OU=Computadores (graças ao redircmp).
# Snapshot LIS-PC001-T11-dominio.
