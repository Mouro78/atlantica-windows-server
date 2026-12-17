<#
    Máquina : LIS-SRV01 (PowerShell como administrador do domínio)
    Problema: P07 · depois de uma falha de energia, o SYSVOL dos dois DCs ficou em
              "initial sync" (DfsrReplicatedFolderInfo.State = 2, evento DFSR 4612 nos dois).
              Cada DC espera pelo outro e nenhum avança.
    Solução : sincronização AUTORITATIVA do SYSVOL a partir do LIS-SRV01 (D4)
              e NÃO autoritativa no LIS-SRV02 (D2). Procedimento da Microsoft
              "How to force authoritative and non-authoritative synchronization
              for DFSR-replicated SYSVOL", com Set-ADObject em vez do ADSI Edit.
    Antes   : snapshots dos DOIS DCs. Confirmar que o LIS-SRV01 tem as GPO certas.
#>
#Requires -RunAsAdministrator
$cfg = Import-PowerShellDataFile "$PSScriptRoot\..\Config.psd1"
$dc  = $cfg.DomainDN

function Get-SubscricaoSysvol ($Servidor) {
    "CN=SYSVOL Subscription,CN=Domain System Volume,CN=DFSR-LocalSettings,CN=$Servidor,OU=Domain Controllers,$dc"
}
$srv01 = Get-SubscricaoSysvol 'LIS-SRV01'   # fonte autoritativa
$srv02 = Get-SubscricaoSysvol 'LIS-SRV02'

function Show-Estado {
    Get-CimInstance -Namespace root\microsoftdfs -ClassName DfsrReplicatedFolderInfo `
        -ComputerName LIS-SRV01, LIS-SRV02 |
        Format-Table PSComputerName, ReplicatedFolderName, State   # 2 = initial sync, 4 = Normal
}
function Show-Eventos ($Servidor, [int[]]$Ids) {
    # Invoke-Command (WinRM) e não Get-WinEvent -ComputerName (RPC, bloqueado pela firewall).
    Invoke-Command -ComputerName $Servidor -ArgumentList (,$Ids) -ScriptBlock {
        param($Ids) Get-WinEvent -LogName 'DFS Replication' -MaxEvents 20 | Where-Object Id -in $Ids } |
        Format-Table @{n='Servidor';e={$Servidor}}, TimeCreated, Id, LevelDisplayName -AutoSize
}

Write-Host "`n== Estado inicial ==" -ForegroundColor Cyan
Show-Estado

# 1. Desligar o SYSVOL nos dois e marcar o LIS-SRV01 como autoritativo
Write-Host "== 1. msDFSR-Enabled=FALSE nos dois; msDFSR-Options=1 no LIS-SRV01 ==" -ForegroundColor Cyan
Set-ADObject $srv01 -Server LIS-SRV01 -Replace @{ 'msDFSR-Enabled' = $false; 'msDFSR-Options' = 1 }
Set-ADObject $srv02 -Server LIS-SRV01 -Replace @{ 'msDFSR-Enabled' = $false }
repadmin /syncall LIS-SRV01 /AdeP | Select-Object -Last 3

# 2. Reiniciar o DFSR nos dois: devem registar o evento 4114 (SYSVOL deixa de replicar)
Write-Host "== 2. Reiniciar o DFSR (esperado: 4114 nos dois) ==" -ForegroundColor Cyan
Restart-Service DFSR
Invoke-Command -ComputerName LIS-SRV02 -ScriptBlock { Restart-Service DFSR }
Start-Sleep -Seconds 30
Show-Eventos LIS-SRV01 4114
Show-Eventos LIS-SRV02 4114
Read-Host 'Aparece o 4114 nos dois? Enter para continuar (Ctrl+C para parar)'

# 3. Voltar a ligar no LIS-SRV01: inicializa como autoritativo (evento 4602)
Write-Host "== 3. msDFSR-Enabled=TRUE no LIS-SRV01 (esperado: 4602) ==" -ForegroundColor Cyan
Set-ADObject $srv01 -Server LIS-SRV01 -Replace @{ 'msDFSR-Enabled' = $true }
repadmin /syncall LIS-SRV01 /AdeP | Select-Object -Last 3
Restart-Service DFSR            # obriga o DFSR a ler já a configuração do AD
Start-Sleep -Seconds 30
Show-Eventos LIS-SRV01 4602
Read-Host 'Aparece o 4602 no LIS-SRV01? Enter para continuar'

# 4. Voltar a ligar no LIS-SRV02: sincroniza a partir do LIS-SRV01 (4614 e depois 4604)
Write-Host "== 4. msDFSR-Enabled=TRUE no LIS-SRV02 (esperado: 4614 e 4604) ==" -ForegroundColor Cyan
Set-ADObject $srv02 -Server LIS-SRV01 -Replace @{ 'msDFSR-Enabled' = $true }
repadmin /syncall LIS-SRV01 /AdeP | Select-Object -Last 3
Invoke-Command -ComputerName LIS-SRV02 -ScriptBlock { Restart-Service DFSR }
Start-Sleep -Seconds 60
Show-Eventos LIS-SRV02 4614, 4604

Write-Host "`n== Estado final (esperado: 4 nos dois) ==" -ForegroundColor Cyan
Show-Estado
Write-Host 'Confirmar também: net share (SYSVOL e NETLOGON) nos dois e dcdiag /test:sysvolcheck /test:advertising' -ForegroundColor Yellow
