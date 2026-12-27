<#
    Máquina : LIS-SRV01 (como ATLANTICA\Administrator)
    Lab 3   : Tarefa 1 (saúde de partida) e Tarefa 2 (auditar a pós-instalação do LIS-SRV02 à distância)
    Porquê  : medir antes de mudar. Se algo falhar depois do DHCP, sabemos que já estava bem antes.
              A auditoria remota (WinRM, porta 5985) é a forma de gerir um Server Core sem lhe tocar,
              e os resultados enchem a "tabela dos 10 pontos" de pós-instalação do relatório.
#>

Write-Host '== Tarefa 1 · saúde de partida ==' -ForegroundColor Cyan
repadmin /replsummary
Get-ADGroupMember GG_Suporte | Select-Object SamAccountName
Test-NetConnection LIS-SRV02 -Port 5985 | Select-Object ComputerName, RemotePort, TcpTestSucceeded

Write-Host '== Tarefa 2 · LIS-SRV02 auditado à distância ==' -ForegroundColor Cyan
# 1-2 · Identidade e fuso
Invoke-Command -ComputerName LIS-SRV02 { Get-ComputerInfo -Property CsName, CsDomain, WindowsProductName } |
    Format-List CsName, CsDomain, WindowsProductName
Invoke-Command -ComputerName LIS-SRV02 { Get-TimeZone } | Format-List Id, PSComputerName
# 3-4 · Rede e DNS
Invoke-Command -ComputerName LIS-SRV02 { Get-NetIPAddress -AddressFamily IPv4 | Select-Object InterfaceAlias, IPAddress, PrefixOrigin } |
    Format-Table InterfaceAlias, IPAddress, PrefixOrigin
Invoke-Command -ComputerName LIS-SRV02 { Get-DnsClientServerAddress -AddressFamily IPv4 | Select-Object InterfaceAlias, ServerAddresses } |
    Format-Table InterfaceAlias, ServerAddresses
# 5 · Hora (deve vir do LIS-SRV01, o PDC Emulator)
Invoke-Command -ComputerName LIS-SRV02 { w32tm /query /source }
# 6 · Funções instaladas
Invoke-Command -ComputerName LIS-SRV02 { Get-WindowsFeature | Where-Object Installed | Select-Object Name } |
    Format-Table Name
# 7 · Última atualização, nos dois DCs ao mesmo tempo
Invoke-Command -ComputerName LIS-SRV01, LIS-SRV02 { Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 1 HotFixID, InstalledOn } |
    Format-Table PSComputerName, HotFixID, InstalledOn
# 8 · Gestão remota
Test-WSMan LIS-SRV02
