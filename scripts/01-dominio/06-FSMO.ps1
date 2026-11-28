<#
    Máquina : LIS-SRV01
    Lab 1   : Tarefa 8 · onde estão as cinco funções FSMO; exercício com o PDC
#>
#Requires -RunAsAdministrator

netdom query fsmo
Get-ADForest | Select-Object SchemaMaster, DomainNamingMaster
Get-ADDomain | Select-Object PDCEmulator, RIDMaster, InfrastructureMaster

# Exercício: transferir o PDC Emulator para o LIS-SRV02 e devolver ao LIS-SRV01.
# Transferir (Move) exige os dois DCs online. Seize só se o detentor nunca voltar.
Move-ADDirectoryServerOperationMasterRole -Identity 'LIS-SRV02' -OperationMasterRole PDCEmulator -Confirm:$false
netdom query fsmo
Move-ADDirectoryServerOperationMasterRole -Identity 'LIS-SRV01' -OperationMasterRole PDCEmulator -Confirm:$false
netdom query fsmo
