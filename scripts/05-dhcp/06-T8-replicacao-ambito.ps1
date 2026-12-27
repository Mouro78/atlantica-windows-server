<#
    Máquina : LIS-SRV01
    Lab 3   : Tarefa 8 · as alterações ao âmbito NÃO se replicam sozinhas
    Porquê  : o failover sincroniza concessões, não a configuração. Uma mudança feita num servidor
              tem de ser replicada à mão (ou pela consola: Replicate Scope); senão, os parceiros
              ficam com regras diferentes e os clientes recebem respostas diferentes.
#>

$dom = 'atlantica.pt'
Write-Host '1. Concessão no LIS-SRV01: 8 dias -> 1 dia' -ForegroundColor Cyan
Set-DhcpServerv4Scope -ScopeId 192.168.10.0 -LeaseDuration 1.00:00:00
Write-Host '2. O LIS-SRV02 continua com 8 dias' -ForegroundColor Cyan
Get-DhcpServerv4Scope -ComputerName "lis-srv02.$dom" | Format-Table ScopeId, LeaseDuration
Write-Host '3. Replicar para o parceiro' -ForegroundColor Cyan
Invoke-DhcpServerv4FailoverReplication -ComputerName "lis-srv01.$dom" -ScopeId 192.168.10.0 -Force
Write-Host '4. Agora 1 dia nos dois' -ForegroundColor Cyan
Get-DhcpServerv4Scope -ComputerName "lis-srv02.$dom" | Format-Table ScopeId, LeaseDuration
