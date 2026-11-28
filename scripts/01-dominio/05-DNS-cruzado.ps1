<#
    Máquina : DC01 e DC02 (correr em cada um)
    Lab 1   : Tarefa 7 · DNS cruzado: primeiro o parceiro, depois 127.0.0.1
#>
#Requires -RunAsAdministrator
$cfg = Import-PowerShellDataFile "$PSScriptRoot\..\Config.psd1"

$parceiro = switch ($env:COMPUTERNAME) {
    'DC01'  { $cfg.Lisboa.DC02 }
    'DC02'  { $cfg.Lisboa.DC01 }
    default { throw "Este script é só para o DC01 e o DC02 (estou em $env:COMPUTERNAME)." }
}

Set-DnsClientServerAddress -InterfaceAlias $cfg.InterfaceAlias `
    -ServerAddresses $parceiro, '127.0.0.1'

Get-DnsClientServerAddress -InterfaceAlias $cfg.InterfaceAlias -AddressFamily IPv4
