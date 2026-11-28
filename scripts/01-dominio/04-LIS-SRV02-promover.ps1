<#
    Máquina : LIS-SRV02
    Lab 1   : Tarefa 7 · promover a segundo controlador de domínio
#>
#Requires -RunAsAdministrator
$cfg = Import-PowerShellDataFile "$PSScriptRoot\..\Config.psd1"

Install-WindowsFeature AD-Domain-Services -IncludeManagementTools

Install-ADDSDomainController -DomainName $cfg.DomainName -InstallDns `
    -Credential (Get-Credential "$($cfg.NetBIOS)\Administrator") `
    -SafeModeAdministratorPassword (Read-Host 'Password DSRM' -AsSecureString)

# Depois do reinício: correr 05-DNS-cruzado.ps1 no LIS-SRV01 e no LIS-SRV02.
