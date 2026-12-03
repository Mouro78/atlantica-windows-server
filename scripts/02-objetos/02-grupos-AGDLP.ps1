<#
    Máquina : LIS-SRV01
    Lab 1   : Tarefa 9 · grupos segundo AGDLP
              Contas -> Grupos Globais -> grupos Domain Local -> Permissões
    Só os grupos DL_ recebem permissões nas partilhas (Fase 5).
#>
#Requires -RunAsAdministrator
$cfg = Import-PowerShellDataFile "$PSScriptRoot\..\Config.psd1"
$ouGrupos = "OU=Grupos,OU=$($cfg.RootOU),$($cfg.DomainDN)"

function New-GrupoSeNaoExistir([string]$Nome, [string]$Ambito, [string]$Descricao) {
    if (-not (Get-ADGroup -Filter "Name -eq '$Nome'")) {
        New-ADGroup -Name $Nome -GroupScope $Ambito -GroupCategory Security `
            -Path $ouGrupos -Description $Descricao
        Write-Host "Criado: $Nome ($Ambito)"
    }
}

# Grupos globais: pessoas, por departamento ou função.
$departamentos = 'Direcao', 'Operacoes', 'Financeiro', 'Comercial'
foreach ($d in $departamentos) {
    New-GrupoSeNaoExistir "GG_$d" Global "Pessoas do departamento $d"
}
# O GG_Suporte (delegação) e as contas adm0-* criam-se no Lab 2 (tarefas 7 e 8).

# Grupos domain local: recursos (uma partilha por departamento, leitura e escrita).
foreach ($d in $departamentos) {
    New-GrupoSeNaoExistir "DL_Partilha_${d}_RW" DomainLocal "Modificar em \\LIS-SRV03\$d"
    New-GrupoSeNaoExistir "DL_Partilha_${d}_RO" DomainLocal "Ler em \\LIS-SRV03\$d"
}

# G -> DL: cada departamento escreve na sua partilha.
foreach ($d in $departamentos) {
    Add-ADGroupMember "DL_Partilha_${d}_RW" -Members "GG_$d"
}
# A Direção lê as partilhas dos outros departamentos.
foreach ($d in $departamentos | Where-Object { $_ -ne 'Direcao' }) {
    Add-ADGroupMember "DL_Partilha_${d}_RO" -Members 'GG_Direcao'
}

Get-ADGroup -SearchBase $ouGrupos -Filter * | Sort-Object Name |
    Format-Table Name, GroupScope -AutoSize
