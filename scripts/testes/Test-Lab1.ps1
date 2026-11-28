<#
    Máquina : LIS-SRV01 (ou LIS-PC001 com RSAT)
    Lab 1   : recolhe as evidências pedidas no guião e guarda-as num ficheiro
              com o servidor e a hora identificados, para o relatório.

    Uso: .\Test-Lab1.ps1                 -> todas as verificações
         .\Test-Lab1.ps1 -Etapa Floresta -> só a parte da floresta (depois da Tarefa 5)
#>
param(
    [ValidateSet('Tudo', 'Floresta', 'Replicacao', 'FSMO', 'Objetos', 'GPO')]
    [string]$Etapa = 'Tudo'
)
$cfg   = Import-PowerShellDataFile "$PSScriptRoot\..\Config.psd1"
$pasta = Join-Path $PSScriptRoot '..\..\evidencias\fase1-lab1'
New-Item -ItemType Directory -Force -Path $pasta | Out-Null
$ficheiro = Join-Path $pasta ("{0}-{1}-{2:yyyyMMdd-HHmm}.txt" -f $env:COMPUTERNAME, $Etapa, (Get-Date))

function Secao([string]$Titulo, [scriptblock]$Bloco) {
    "`n===== $Titulo · $env:COMPUTERNAME · $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') =====" |
        Tee-Object -FilePath $ficheiro -Append
    & $Bloco 2>&1 | Out-String -Width 200 | Tee-Object -FilePath $ficheiro -Append
}

if ($Etapa -in 'Tudo', 'Floresta') {
    Secao 'Floresta e domínio' {
        Get-ADForest | Select-Object Name, ForestMode, SchemaMaster
        Get-ADDomain | Select-Object DNSRoot, DomainMode, PDCEmulator
    }
    Secao 'Serviços do AD' { Get-Service ADWS, KDC, Netlogon, DNS | Select-Object Name, Status }
    Secao 'Resolução do domínio' { Resolve-DnsName $cfg.DomainName }
    Secao 'dcdiag /q (vazio = sem erros)' { dcdiag /q }
}

if ($Etapa -in 'Tudo', 'Replicacao') {
    Secao 'Controladores de domínio' {
        Get-ADDomainController -Filter * | Select-Object Name, IPv4Address, IsGlobalCatalog, Site
    }
    Secao 'repadmin /replsummary' { repadmin /replsummary }
    Secao 'Teste de replicação: objeto criado no LIS-SRV01 lido no LIS-SRV02' {
        New-ADUser -Name 'teste.replicacao' -Server LIS-SRV01
        Start-Sleep -Seconds 15
        Get-ADUser 'teste.replicacao' -Server LIS-SRV02 | Select-Object Name, DistinguishedName
        Remove-ADUser 'teste.replicacao' -Server LIS-SRV01 -Confirm:$false
    }
}

if ($Etapa -in 'Tudo', 'FSMO') {
    Secao 'netdom query fsmo' { netdom query fsmo }
}

if ($Etapa -in 'Tudo', 'Objetos') {
    $raiz = "OU=$($cfg.RootOU),$($cfg.DomainDN)"
    Secao 'Estrutura de OU' {
        Get-ADOrganizationalUnit -SearchBase $raiz -Filter * | Sort-Object DistinguishedName |
            Select-Object DistinguishedName
    }
    Secao 'AGDLP: membros efetivos de DL_Partilha_Operacoes_RW' {
        Get-ADGroupMember 'DL_Partilha_Operacoes_RW' -Recursive | Select-Object SamAccountName
    }
    Secao 'Onde está o LIS-PC001' { Get-ADComputer LIS-PC001 | Select-Object DistinguishedName }
}

if ($Etapa -in 'Tudo', 'GPO') {
    Secao 'GPO U_Bloquear_CMD' {
        Get-GPO -Name 'U_Bloquear_CMD' | Select-Object DisplayName, GpoStatus
        Get-GPInheritance -Target "OU=Utilizadores,OU=$($cfg.RootOU),$($cfg.DomainDN)"
    }
}

Write-Host "`nEvidências guardadas em: $ficheiro" -ForegroundColor Green
