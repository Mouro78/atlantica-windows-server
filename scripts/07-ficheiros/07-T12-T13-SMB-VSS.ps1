<#
    Máquina : LIS-SRV03 (como ATLANTICA\Administrator, PowerShell como administrador)
    Lab 4   : Tarefas 12 e 13 · SMB endurecido e cópias sombra (VSS)
    Porquê  : - SMB 1 desligado (protocolo antigo, usado pelo WannaCry); clientes em SMB 3.1.1.
              - Cifrar a partilha Dados: o conteúdo dos ficheiros deixa de passar na rede em claro.
              - VSS: até 10 % do D: para cópias sombra; o utilizador recupera sozinho um ficheiro
                apagado (Previous Versions), sem abrir um pedido ao suporte.
    Ordem   : correr DEPOIS de a marta.lopes criar \\LIS-SRV03\Dados\Operacoes\relatorio.txt
#>
#Requires -RunAsAdministrator
'== SMB'
Get-SmbServerConfiguration | Format-List EnableSMB1Protocol, RequireSecuritySignature, EncryptData
Get-SmbSession | Format-Table ClientComputerName, ClientUserName, Dialect
Set-SmbShare -Name 'Dados' -EncryptData $true -Force
Get-SmbShare -Name 'Dados' | Format-List Name, EncryptData, FolderEnumerationMode

'== VSS'
vssadmin add shadowstorage /for=D: /on=D: /maxsize=10%
vssadmin create shadow /for=D:
vssadmin list shadows /for=D:
vssadmin list writers | Select-String 'Writer name|State|Last error' | Select-Object -First 12
