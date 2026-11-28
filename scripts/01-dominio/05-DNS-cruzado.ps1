<#
    Máquina : LIS-SRV01 e LIS-SRV02 (correr em cada um)
    Lab 1   : Tarefa 7 · DNS cruzado: primeiro o parceiro, depois 127.0.0.1
#>
#Requires -RunAsAdministrator
$cfg = Import-PowerShellDataFile "$PSScriptRoot\..\Config.psd1"

$parceiro = switch ($env:COMPUTERNAME) {
    'LIS-SRV01'  { $cfg.Lisboa.SRV02 }
    'LIS-SRV02'  { $cfg.Lisboa.SRV01 }
    default { throw "Este script é só para o LIS-SRV01 e o LIS-SRV02 (estou em $env:COMPUTERNAME)." }
}

Set-DnsClientServerAddress -InterfaceAlias $cfg.InterfaceAlias `
    -ServerAddresses $parceiro, '127.0.0.1'

Get-DnsClientServerAddress -InterfaceAlias $cfg.InterfaceAlias -AddressFamily IPv4
