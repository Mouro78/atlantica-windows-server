<#
    Máquina : DC01 (acabado de instalar)
    Lab 1   : Tarefa 4 · nome e IP fixo antes de promover
#>
#Requires -RunAsAdministrator
$cfg = Import-PowerShellDataFile "$PSScriptRoot\..\Config.psd1"

Get-NetAdapter | Format-Table Name, Status, MacAddress

New-NetIPAddress -InterfaceAlias $cfg.InterfaceAlias `
    -IPAddress $cfg.Lisboa.DC01 -PrefixLength $cfg.PrefixLength `
    -DefaultGateway $cfg.Lisboa.Gateway

# Antes de promover, o DC01 aponta para si próprio.
Set-DnsClientServerAddress -InterfaceAlias $cfg.InterfaceAlias `
    -ServerAddresses $cfg.Lisboa.DC01

# Verificação esperada depois do reinício:
#   ipconfig /all  -> 192.168.10.1 e DNS 192.168.10.1
#   hostname       -> DC01
# Depois: snapshot DC01-T4-base
Rename-Computer -NewName 'DC01' -Restart
