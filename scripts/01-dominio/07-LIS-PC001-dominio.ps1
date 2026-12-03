<#
    Máquina : LIS-PC001 (Windows 11, sessão como administrador local)
    Lab 1   : Tarefa 11 · rede, nome e adesão ao domínio
#>
#Requires -RunAsAdministrator
$cfg = Import-PowerShellDataFile "$PSScriptRoot\..\Config.psd1"

# Fuso horário de Lisboa antes de tudo (ver P04).
Set-TimeZone -Id $cfg.TimeZone

New-NetIPAddress -InterfaceAlias $cfg.InterfaceAlias `
    -IPAddress $cfg.Lisboa.PC001 -PrefixLength $cfg.PrefixLength `
    -DefaultGateway $cfg.Lisboa.Gateway

Set-DnsClientServerAddress -InterfaceAlias $cfg.InterfaceAlias `
    -ServerAddresses $cfg.Lisboa.SRV01, $cfg.Lisboa.SRV02

Add-Computer -DomainName $cfg.DomainName -NewName 'LIS-PC001' `
    -Credential "$($cfg.NetBIOS)\Administrator" -Restart

# Depois: o LIS-PC001 deve aparecer em OU=Lisboa,OU=Computadores (graças ao redircmp).
# Snapshot LIS-PC001-T11-dominio.
