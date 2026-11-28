<#
    Máquina : PC01 (Windows 11, sessão como administrador local)
    Lab 1   : Tarefa 11 · rede, nome e adesão ao domínio
#>
#Requires -RunAsAdministrator
$cfg = Import-PowerShellDataFile "$PSScriptRoot\..\Config.psd1"

New-NetIPAddress -InterfaceAlias $cfg.InterfaceAlias `
    -IPAddress $cfg.Lisboa.PC01 -PrefixLength $cfg.PrefixLength `
    -DefaultGateway $cfg.Lisboa.Gateway

Set-DnsClientServerAddress -InterfaceAlias $cfg.InterfaceAlias `
    -ServerAddresses $cfg.Lisboa.DC01, $cfg.Lisboa.DC02

Add-Computer -DomainName $cfg.DomainName -NewName 'PC01' `
    -Credential "$($cfg.NetBIOS)\Administrator" -Restart

# Depois: o PC01 deve aparecer em OU=Lisboa,OU=Computadores (graças ao redircmp).
# Snapshot PC01-T11-dominio.
