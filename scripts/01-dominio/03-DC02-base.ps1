<#
    Máquina : DC02 (Server Core; opção 15 do sconfig abre o PowerShell)
    Lab 1   : Tarefa 6 · IP fixo, DNS no DC01 e adesão ao domínio como membro
#>
#Requires -RunAsAdministrator
$cfg = Import-PowerShellDataFile "$PSScriptRoot\..\Config.psd1"

New-NetIPAddress -InterfaceAlias $cfg.InterfaceAlias `
    -IPAddress $cfg.Lisboa.DC02 -PrefixLength $cfg.PrefixLength `
    -DefaultGateway $cfg.Lisboa.Gateway

# Por agora só o DC01 conhece o domínio.
Set-DnsClientServerAddress -InterfaceAlias $cfg.InterfaceAlias `
    -ServerAddresses $cfg.Lisboa.DC01

# Antes de aderir: o DC01 responde e o domínio resolve.
Test-NetConnection $cfg.Lisboa.DC01
Resolve-DnsName $cfg.DomainName

Add-Computer -DomainName $cfg.DomainName -NewName 'DC02' `
    -Credential "$($cfg.NetBIOS)\Administrator" -Restart
