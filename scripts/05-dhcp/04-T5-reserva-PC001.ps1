<#
    Máquina : LIS-SRV01
    Lab 3   : Tarefa 5 · a concessão do LIS-PC001 passa a reserva
    Porquê  : feita ANTES do failover, para ser copiada para o LIS-SRV02 quando a relação nascer.
#>

Get-DhcpServerv4Lease -ScopeId 192.168.10.0 | Format-Table IPAddress, HostName, ClientId, LeaseExpiryTime
Get-DhcpServerv4Lease -ScopeId 192.168.10.0 | Where-Object HostName -like 'lis-pc001*' | Add-DhcpServerv4Reservation
Get-DhcpServerv4Reservation -ScopeId 192.168.10.0 | Format-Table IPAddress, ClientId, Name, Type
Resolve-DnsName lis-pc001.atlantica.pt -Type A
