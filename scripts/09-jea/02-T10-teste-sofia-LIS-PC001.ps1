<#
    Máquina : LIS-PC001 com sessão iniciada como ATLANTICA\sofia.costa (PowerShell SEM elevação)
    Lab 3   : Tarefa 10 · a sofia entra no LIS-SRV01 pelo JEA e só faz o que deve
    Porquê  : cada bloco é um Invoke-Command separado e literal, porque a sessão JEA está em
              NoLanguage (sem variáveis nem ';'). O Select-Object da sessão JEA é limitado, por isso
              a formatação é feita do lado do PC. O guião faz o mesmo à mão com Enter-PSSession.
    Esperado: 1 Access denied · 2 whoami = winrm virtual users\winrm va_… · 3–5 funcionam ·
              6–8 recusados (ValidateSet / não reconhecido / NoLanguage)
#>
function Teste($n, $desc, [scriptblock]$sb, [switch]$SemEndpoint) {
    Write-Host "`n== $n. $desc"
    try {
        if ($SemEndpoint) { Invoke-Command -ComputerName LIS-SRV01 -ScriptBlock $sb -ErrorAction Stop }
        else { Invoke-Command -ComputerName LIS-SRV01 -ConfigurationName JEA_DHCP -ScriptBlock $sb -ErrorAction Stop }
    } catch { Write-Host "RECUSADO: $($_.Exception.Message.Split([Environment]::NewLine)[0])" -ForegroundColor Yellow }
}
"Utilizador: $(whoami)"
Teste 1 'Sem endpoint JEA (sessão normal)' { hostname } -SemEndpoint
Teste 2 'whoami dentro do JEA' { whoami }
Teste 3 'Concessões DHCP' { Get-DhcpServerv4Lease -ScopeId 192.168.10.0 } | Format-Table IPAddress, HostName, AddressState
Teste 4 'Estado do failover' { Get-DhcpServerv4Failover } | Format-Table Name, PartnerServer, Mode, State
Teste 5 'Reiniciar o DHCP (permitido)' { Restart-Service -Name DHCPServer }
Teste 5b 'Estado do serviço depois do reinício' { Get-Service -Name DHCPServer } | Format-Table Name, Status
Teste 6 'Reiniciar o NTDS (fora do ValidateSet)' { Restart-Service -Name NTDS }
Teste 7 'Desligar o servidor' { Stop-Computer }
Teste 8 'Usar uma variável (NoLanguage)' { $x = 1 }
"`n== Comandos disponíveis na sessão JEA"
Invoke-Command -ComputerName LIS-SRV01 -ConfigurationName JEA_DHCP -ScriptBlock { Get-Command } | Format-Wide Name -Column 3
