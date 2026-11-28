<#
    Máquina : LIS-SRV01
    Lab 1   : Tarefa 5 · nova floresta atlantica.pt, nível funcional 2025
#>
#Requires -RunAsAdministrator
$cfg = Import-PowerShellDataFile "$PSScriptRoot\..\Config.psd1"

Install-WindowsFeature AD-Domain-Services -IncludeManagementTools

# A password do DSRM nunca fica em texto claro.
Install-ADDSForest -DomainName $cfg.DomainName `
    -DomainNetbiosName $cfg.NetBIOS `
    -ForestMode Win2025 -DomainMode Win2025 `
    -InstallDns `
    -SafeModeAdministratorPassword (Read-Host 'Password DSRM' -AsSecureString)

# O servidor reinicia sozinho. Depois correr scripts\testes\Test-Lab1.ps1 -Etapa Floresta
# e criar o snapshot LIS-SRV01-T5-floresta.
