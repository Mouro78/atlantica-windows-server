<#
    Máquina : LIS-SRV01 (administrador), DEPOIS do teste da sofia
    Lab 3   : Tarefa 10 · auditar · tudo o que a sofia fez ficou registado
    Porquê  : a transcrição mostra quem (sofia.costa), como quem correu (conta virtual) e o que tentou,
              incluindo os comandos recusados. A pasta não pode dar acesso a Users nem ao GG_Suporte:
              quem é auditado não pode apagar o rasto.
#>
#Requires -RunAsAdministrator
$t = 'C:\ProgramData\JEAConfiguration\Transcripts'
Get-ChildItem $t | Sort-Object LastWriteTime | Format-Table Name, LastWriteTime
'== Última transcrição (início)'
Get-ChildItem $t | Sort-Object LastWriteTime | Select-Object -Last 1 | Get-Content | Select-Object -First 25
'== Quem pode ler as transcrições'
(Get-Acl $t).Access | Format-Table IdentityReference, FileSystemRights, AccessControlType -AutoSize
# Para retirar o endpoint (NÃO correr): Unregister-PSSessionConfiguration -Name JEA_DHCP
