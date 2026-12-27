<#
    Máquina : LIS-PC001 (como ATLANTICA\Administrator, com RSAT) ou LIS-SRV01
    Bónus   : sites e sub-redes das filiais (programa, slide 13 · Aula 4)
    Porquê  : sem sub-redes associadas a sites, um cliente não sabe qual é o DC "mais perto"
              (o gpresult mostrava "Site Name: N/A"). Com sites, cada filial autentica-se
              primeiro no DC do seu site e a replicação entre sites passa a ser agendada
              pelos site links (custo e intervalo), em vez de imediata.
    Decisão : D10. Só Lisboa tem DCs. PORTO (POR-SRV01) fica como trabalho futuro; FARO e
              EVORA ficam só no AD e autenticam-se em Lisboa através do site link.
#>
#Requires -Modules ActiveDirectory

# 1. O site criado pela promoção passa a chamar-se LISBOA (os dois DCs já lá estão).
$padrao = Get-ADReplicationSite -Filter "Name -eq 'Default-First-Site-Name'"
if ($padrao) { Get-ADObject $padrao.DistinguishedName | Rename-ADObject -NewName 'LISBOA' }

# 2. Sites das filiais.
'PORTO', 'FARO', 'EVORA' | ForEach-Object {
    if (-not (Get-ADReplicationSite -Filter "Name -eq '$_'")) {
        New-ADReplicationSite -Name $_ -Description "Filial $_"
    }
}

# 3. Sub-redes -> site (enderecamento.md).
$subredes = [ordered]@{
    '192.168.10.0/24' = 'LISBOA'   # sede
    '192.168.20.0/24' = 'PORTO'    # filial Norte
    '192.168.30.0/24' = 'FARO'     # filial Sul
    '192.168.40.0/24' = 'EVORA'    # filial Leste
}
foreach ($s in $subredes.Keys) {
    if (-not (Get-ADReplicationSubnet -Filter "Name -eq '$s'")) {
        New-ADReplicationSubnet -Name $s -Site $subredes[$s] -Location $subredes[$s]
    }
}

# 4. Site links em estrela a partir da sede: custo 100, replicação a cada 15 min.
'PORTO', 'FARO', 'EVORA' | ForEach-Object {
    $nome = "LISBOA-$_"
    if (-not (Get-ADReplicationSiteLink -Filter "Name -eq '$nome'")) {
        New-ADReplicationSiteLink -Name $nome -SitesIncluded 'LISBOA', $_ `
            -Cost 100 -ReplicationFrequencyInMinutes 15 -InterSiteTransportProtocol IP
    }
}

# Verificação
Get-ADReplicationSite -Filter * | Sort-Object Name | Format-Table Name, Description
Get-ADReplicationSubnet -Filter * | Sort-Object Name |
    Format-Table Name, @{n='Site';e={($_.Site -split ',')[0] -replace 'CN='}}
Get-ADReplicationSiteLink -Filter * | Sort-Object Name |
    Format-Table Name, Cost, ReplicationFrequencyInMinutes, @{n='Sites';e={($_.SitesIncluded | ForEach-Object { ($_ -split ',')[0] -replace 'CN=' }) -join ', '}}
Get-ADDomainController -Filter * | Format-Table Name, Site, IPv4Address
