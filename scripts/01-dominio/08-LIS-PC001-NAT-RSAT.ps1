<#
    Máquina : LIS-PC001
    Lab 1   : Tarefa 12 · placa NAT temporária, RSAT (o WAC instala-se à mão)
    Antes   : no VMware, acrescentar ao LIS-PC001 um 2.º Network Adapter em NAT.
    Fase 2  : quando o ATL-FW01 (OPNsense) existir, esta placa deixa de ser precisa.
#>
#Requires -RunAsAdministrator

Get-NetAdapter | Format-Table Name, Status, MacAddress
# Ethernet0 = LAN, Ethernet1 = NAT
Rename-NetAdapter -Name 'Ethernet0' -NewName 'LAN'
Rename-NetAdapter -Name 'Ethernet1' -NewName 'NAT'

# A LAN tem prioridade: o DNS dos DCs é consultado primeiro.
Set-NetIPInterface -InterfaceAlias 'LAN' -InterfaceMetric 10
Set-NetIPInterface -InterfaceAlias 'NAT' -InterfaceMetric 50

# O 192.168.10.254 ainda não existe: a internet sai pela NAT.
Remove-NetRoute -InterfaceAlias 'LAN' -DestinationPrefix '0.0.0.0/0' -Confirm:$false

Test-NetConnection www.microsoft.com -Port 443

# Só as RSAT necessárias.
'Rsat.ActiveDirectory*', 'Rsat.GroupPolicy*', 'Rsat.Dns*', 'Rsat.ServerManager*' | ForEach-Object {
    Get-WindowsCapability -Online -Name $_ | Add-WindowsCapability -Online
}

Write-Host @'
Agora, à mão:
  1. Instalar o Windows Admin Center (Administration Mode, Express setup, certificado autoassinado)
     e ligar o LIS-SRV01 e o LIS-SRV02 (Add > Servers > Search Active Directory).
  2. No VMware, desligar a placa NAT (desmarcar Connected).
  3. Repor a rota:  New-NetRoute -InterfaceAlias LAN -DestinationPrefix 0.0.0.0/0 -NextHop 192.168.10.254
  4. Confirmar:    nslookup atlantica.pt
'@
