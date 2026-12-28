<#
    Máquina : LIS-PC001 (como ATLANTICA\Administrator, PowerShell como administrador)
    Lab 3   : Tarefa 5 · o PC deixa o IP fixo (.3) e passa a receber IP por DHCP
    Porquê  : num posto de trabalho o IP fixo não escala; com DHCP o PC recebe IP, DNS e domínio
              do servidor, e a seguir a concessão passa a reserva (fica sempre com o mesmo IP).
    Nota    : a rota fixa para a .254 (T12) é removida; o gateway passa a vir do DHCP (opção 003).
              O teste final prova que a internet continua a funcionar pelo ATL-FW01.
#>
#Requires -RunAsAdministrator

Remove-NetIPAddress -InterfaceAlias LAN -AddressFamily IPv4 -Confirm:$false
Remove-NetRoute -InterfaceAlias LAN -DestinationPrefix '0.0.0.0/0' -Confirm:$false -ErrorAction SilentlyContinue
Set-NetIPInterface -InterfaceAlias LAN -Dhcp Enabled
Set-DnsClientServerAddress -InterfaceAlias LAN -ResetServerAddresses

# DORA (Discover, Offer, Request, Ack) e registo do IP novo no DNS
ipconfig /renew LAN
ipconfig /registerdns
ipconfig /all
Test-NetConnection 1.1.1.1 -Port 443 | Select-Object RemoteAddress, SourceAddress, TcpTestSucceeded
