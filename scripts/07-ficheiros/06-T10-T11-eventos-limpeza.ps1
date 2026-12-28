<#
    Máquina : LIS-SRV03 (administrador), DEPOIS do teste da marta.lopes
    Lab 4   : Tarefas 10 e 11 · eventos do FSRM, quota soft e limpeza
#>
#Requires -RunAsAdministrator
$pasta = 'D:\Dados\Operacoes'
'== Eventos do FSRM (12325 = quota; 8215 = filtro de ficheiros)'
Get-WinEvent -LogName Application -MaxEvents 50 | Where-Object ProviderName -eq 'SRMSVC' |
    Format-List TimeCreated, Id, LevelDisplayName, Message

'== Hard -> soft: passa a só avisar'
Set-FsrmQuota -Path $pasta -SoftLimit
Get-FsrmQuota -Path $pasta | Format-List Path, SoftLimit, Usage
'== Volta a hard e limpa os ficheiros de teste'
Set-FsrmQuota -Path $pasta -SoftLimit:$false
Remove-Item "$pasta\v*.bin", "$pasta\LEIA_DECRYPT_FILES.txt" -ErrorAction SilentlyContinue
Get-FsrmQuota -Path $pasta | Format-List Path, SoftLimit, Usage
