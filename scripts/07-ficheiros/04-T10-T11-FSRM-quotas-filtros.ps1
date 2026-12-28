<#
    Máquina : LIS-SRV03 (como ATLANTICA\Administrator, PowerShell como administrador)
    Lab 4   : Tarefas 10 e 11 · quota de 100 MB com aviso aos 85 % e filtros de ficheiros
    Porquê  : - Quota hard: o departamento não consegue encher o disco de todos.
              - Aviso aos 85 %: o administrador sabe antes de o problema acontecer (evento SRMSVC 12325).
              - File screen ATIVO (vídeo/áudio): bloqueia ficheiros que não são de trabalho.
              - File screen PASSIVO (nomes típicos de ransomware): não bloqueia, mas gera um alarme
                (evento de erro) — deteção precoce sem partir nada.
              - EventNotificationLimit 1 min só no laboratório (omissão 60 min), para ver os eventos já.
#>
#Requires -RunAsAdministrator
Install-WindowsFeature FS-Resource-Manager -IncludeManagementTools | Format-Table Success, RestartNeeded, FeatureResult
Set-FsrmSetting -EventNotificationLimit 1

$pasta = 'D:\Dados\Operacoes'

# --- Tarefa 10 · quota ---
if (-not (Get-FsrmQuota -Path $pasta -ErrorAction SilentlyContinue)) {
    $acao   = New-FsrmAction -Type Event -EventType Warning -Body '[Quota Path] está a [Quota Used Percent]% da quota.'
    $limiar = New-FsrmQuotaThreshold -Percentage 85 -Action $acao
    New-FsrmQuota -Path $pasta -Size 100MB -Threshold $limiar | Out-Null
}
Get-FsrmQuota -Path $pasta | Format-List Path, @{n='MB';e={$_.Size/1MB}}, Usage, SoftLimit

# --- Tarefa 11 · filtros de ficheiros ---
if (-not (Get-FsrmFileScreen -Path $pasta -ErrorAction SilentlyContinue)) {
    $aviso = New-FsrmAction -Type Event -EventType Warning -Body '[Source Io Owner] tentou gravar [Source File Path].'
    New-FsrmFileScreen -Path $pasta -IncludeGroup 'Audio and Video Files' -Notification $aviso -Active | Out-Null
}
if (-not (Get-FsrmFileGroup -Name 'Alarme ransomware' -ErrorAction SilentlyContinue)) {
    New-FsrmFileGroup -Name 'Alarme ransomware' -IncludePattern @('*.locky', '*.encrypted', '*DECRYPT*', '*RECOVER*FILES*') | Out-Null
}
if (-not (Get-FsrmFileScreen -Path 'D:\Dados' -ErrorAction SilentlyContinue)) {
    $alarme = New-FsrmAction -Type Event -EventType Error -Body 'Possível ransomware: [Source Io Owner] gravou [Source File Path].'
    New-FsrmFileScreen -Path 'D:\Dados' -IncludeGroup 'Alarme ransomware' -Notification $alarme -Active:$false | Out-Null
}
Get-FsrmFileScreen | Format-Table Path, IncludeGroup, Active
