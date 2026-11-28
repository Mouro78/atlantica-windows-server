<#
    Máquina : DC01
    Lab 1   : Tarefa 8 · onde estão as cinco funções FSMO; exercício com o PDC
#>
#Requires -RunAsAdministrator

netdom query fsmo
Get-ADForest | Select-Object SchemaMaster, DomainNamingMaster
Get-ADDomain | Select-Object PDCEmulator, RIDMaster, InfrastructureMaster

# Exercício: transferir o PDC Emulator para o DC02 e devolver ao DC01.
# Transferir (Move) exige os dois DCs online. Seize só se o detentor nunca voltar.
Move-ADDirectoryServerOperationMasterRole -Identity 'DC02' -OperationMasterRole PDCEmulator -Confirm:$false
netdom query fsmo
Move-ADDirectoryServerOperationMasterRole -Identity 'DC01' -OperationMasterRole PDCEmulator -Confirm:$false
netdom query fsmo
