<#
    Máquina : LIS-SRV02 (Server Core; opção 15 do sconfig abre o PowerShell)
    Lab 1   : Tarefa 6 · IP fixo, DNS no LIS-SRV01 e adesão ao domínio como membro
#>
#Requires -RunAsAdministrator
$cfg = Import-PowerShellDataFile "$PSScriptRoot\..\Config.psd1"

# Fuso horário de Lisboa antes de tudo (ver P04).
Set-TimeZone -Id $cfg.TimeZone

New-NetIPAddress -InterfaceAlias $cfg.InterfaceAlias `
    -IPAddress $cfg.Lisboa.SRV02 -PrefixLength $cfg.PrefixLength `
    -DefaultGateway $cfg.Lisboa.Gateway

# Por agora só o LIS-SRV01 conhece o domínio.
Set-DnsClientServerAddress -InterfaceAlias $cfg.InterfaceAlias `
    -ServerAddresses $cfg.Lisboa.SRV01

# Antes de aderir: o LIS-SRV01 responde e o domínio resolve.
Test-NetConnection $cfg.Lisboa.SRV01
Resolve-DnsName $cfg.DomainName

Add-Computer -DomainName $cfg.DomainName -NewName 'LIS-SRV02' `
    -Credential "$($cfg.NetBIOS)\Administrator" -Restart
