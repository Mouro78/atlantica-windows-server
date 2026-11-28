# Evidência · Lab 1 Tarefa 5 · LIS-SRV01 · 2026-11-28
# Script gerado pelo assistente "Active Directory Domain Services Configuration Wizard"
# (Review Options > View script). Equivale a scripts/01-dominio/02-LIS-SRV01-floresta.ps1.
# Nota: o assistente não mostra o -SafeModeAdministratorPassword; a password DSRM é pedida à parte.

#
# Windows PowerShell script for AD DS Deployment
#

Import-Module ADDSDeployment
Install-ADDSForest `
-CreateDnsDelegation:$false `
-DatabasePath "C:\WINDOWS\NTDS" `
-DomainMode "Win2025" `
-DomainName "atlantica.pt" `
-DomainNetbiosName "ATLANTICA" `
-ForestMode "Win2025" `
-InstallDns:$true `
-LogPath "C:\WINDOWS\NTDS" `
-NoRebootOnCompletion:$false `
-SysvolPath "C:\WINDOWS\SYSVOL" `
-Force:$true
