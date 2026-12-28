<#
    Máquina : LIS-SRV01 (gere o LIS-SRV02, Server Core, à distância)
    Lab 3   : Tarefa 6 · DHCP no LIS-SRV02 e relação de failover em load balance
    Porquê  : com failover, os dois servidores partilham o mesmo âmbito e sabem das concessões um
              do outro (porta TCP 647). Em load balance 50/50 respondem os dois; se um cair, o outro
              assume a totalidade. MCLT e transição automática de 5 min só no laboratório
              (em produção usa-se 1 h), para vermos os estados mudar em minutos.
    Segredos: a password da svc-dhcpdns e o segredo partilhado do failover são pedidos em execução.
#>

$dom = 'atlantica.pt'

Install-WindowsFeature DHCP -ComputerName LIS-SRV02 -IncludeManagementTools
if (-not (Get-DhcpServerInDC | Where-Object DnsName -eq "lis-srv02.$dom")) {
    Add-DhcpServerInDC -DnsName "lis-srv02.$dom" -IPAddress 192.168.10.2
}
Add-DhcpServerSecurityGroup -ComputerName "lis-srv02.$dom"
# P11: a autorização é gravada no AD do LIS-SRV01; o LIS-SRV02 consulta o AD dele. Replicar
# primeiro, senão o serviço arranca com IsAuthorized False e fica calado (volta a verificar só de hora a hora).
repadmin /syncall LIS-SRV01 /AdeP | Out-Null
Invoke-Command -ComputerName LIS-SRV02 { Restart-Service DHCPServer; (Get-DhcpServerSetting).IsAuthorized }

$pw   = Read-Host 'Password da conta svc-dhcpdns' -AsSecureString
$cred = [pscredential]::new('ATLANTICA\svc-dhcpdns', $pw)
Set-DhcpServerDnsCredential -Credential $cred -ComputerName "lis-srv02.$dom"

if (-not (Get-DhcpServerv4Failover -ComputerName "lis-srv01.$dom" -ErrorAction SilentlyContinue)) {
    $seg = Read-Host 'Segredo partilhado do failover' -AsSecureString
    $txt = [pscredential]::new('x', $seg).GetNetworkCredential().Password
    Add-DhcpServerv4Failover -ComputerName "lis-srv01.$dom" -PartnerServer "lis-srv02.$dom" `
        -Name 'LIS-SRV01-LIS-SRV02' -ScopeId 192.168.10.0 -LoadBalancePercent 50 `
        -MaxClientLeadTime 00:05:00 -AutoStateTransition $true -StateSwitchInterval 00:05:00 `
        -SharedSecret $txt
    Remove-Variable txt
}

# Verificação nos dois servidores
Get-DhcpServerv4Failover -ComputerName "lis-srv01.$dom" | Format-List Name, Mode, LoadBalancePercent, MaxClientLeadTime, State
Get-DhcpServerv4Failover -ComputerName "lis-srv02.$dom" | Format-List Name, Mode, State
Get-DhcpServerv4Scope -ComputerName "lis-srv02.$dom" | Format-Table ScopeId, Name, LeaseDuration, State
Get-DhcpServerv4Reservation -ComputerName "lis-srv02.$dom" -ScopeId 192.168.10.0 | Format-Table IPAddress, ClientId, Name
