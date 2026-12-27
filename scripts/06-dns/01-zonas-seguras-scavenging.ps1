<#
    Máquina : LIS-SRV01
    Lab 4   : Tarefas 2 a 4 · zona inversa segura, aging/scavenging e diagnóstico do DNS
    Porquê  : - Atualizações "Secure": só computadores autenticados no domínio registam nomes
                (impede um intruso de criar ou sequestrar registos).
              - Zona inversa: nslookup deixa de dizer "UNKNOWN" e os logs passam a mostrar nomes.
                Já existe desde o P01 (âmbito Forest); aqui só se torna segura.
              - Aging/scavenging: registos de máquinas que desapareceram são limpos ao fim de
                7+7 dias. Scavenging só num servidor (LIS-SRV01), para haver um único "limpador".
#>

$zona = 'atlantica.pt'
$inv  = '10.168.192.in-addr.arpa'

Set-DnsServerPrimaryZone -Name $zona -DynamicUpdate Secure
if (Get-DnsServerZone -Name $inv -ErrorAction SilentlyContinue) {
    Set-DnsServerPrimaryZone -Name $inv -DynamicUpdate Secure
} else {
    Add-DnsServerPrimaryZone -NetworkId '192.168.10.0/24' -ReplicationScope Domain -DynamicUpdate Secure
}
Get-DnsServerZone | Format-Table ZoneName, ZoneType, IsDsIntegrated, ReplicationScope, DynamicUpdate
Get-DnsServerZone -ComputerName LIS-SRV02 -Name $inv | Format-Table ZoneName, ReplicationScope, DynamicUpdate

# PTR dos DCs
Invoke-Command -ComputerName LIS-SRV01, LIS-SRV02 { ipconfig /registerdns }
Start-Sleep -Seconds 10
Get-DnsServerResourceRecord -ZoneName $inv -RRType Ptr | Format-Table HostName, @{n='Nome';e={$_.RecordData.PtrDomainName}}

# Aging nas duas zonas, scavenging só no LIS-SRV01
Set-DnsServerZoneAging -Name $zona -Aging $true -NoRefreshInterval 7.00:00:00 -RefreshInterval 7.00:00:00
Set-DnsServerZoneAging -Name $inv  -Aging $true -NoRefreshInterval 7.00:00:00 -RefreshInterval 7.00:00:00
Set-DnsServerScavenging -ScavengingState $true -ScavengingInterval 7.00:00:00
Get-DnsServerZoneAging -Name $zona | Format-List ZoneName, AgingEnabled, NoRefreshInterval, RefreshInterval
Get-DnsServerZoneAging -Name $inv  | Format-List ZoneName, AgingEnabled
Get-DnsServerScavenging | Format-List ScavengingState, ScavengingInterval
Get-DnsServerScavenging -ComputerName LIS-SRV02 | Format-List ScavengingState

# Diagnóstico
New-Item C:\Temp -ItemType Directory -Force | Out-Null
dcdiag /test:dns /v /s:LIS-SRV01 > C:\Temp\dcdiag-dns.txt
Select-String -Path C:\Temp\dcdiag-dns.txt -Pattern 'passed test|failed test'
