<#
    Máquina : LIS-SRV01 (acabado de instalar)
    Lab 1   : Tarefa 4 · nome e IP fixo antes de promover
#>
#Requires -RunAsAdministrator
$cfg = Import-PowerShellDataFile "$PSScriptRoot\..\Config.psd1"

# Fuso horário de Lisboa antes de tudo (ver P04).
Set-TimeZone -Id $cfg.TimeZone

Get-NetAdapter | Format-Table Name, Status, MacAddress

New-NetIPAddress -InterfaceAlias $cfg.InterfaceAlias `
    -IPAddress $cfg.Lisboa.SRV01 -PrefixLength $cfg.PrefixLength `
    -DefaultGateway $cfg.Lisboa.Gateway

# Antes de promover, o LIS-SRV01 aponta para si próprio.
Set-DnsClientServerAddress -InterfaceAlias $cfg.InterfaceAlias `
    -ServerAddresses $cfg.Lisboa.SRV01

# Verificação esperada depois do reinício:
#   ipconfig /all  -> 192.168.10.1 e DNS 192.168.10.1
#   hostname       -> LIS-SRV01
# Depois: snapshot LIS-SRV01-T4-base
Rename-Computer -NewName 'LIS-SRV01' -Restart
