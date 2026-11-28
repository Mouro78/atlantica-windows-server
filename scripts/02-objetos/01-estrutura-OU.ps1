<#
    Máquina : LIS-SRV01
    Lab 1   : Tarefa 9 · estrutura de OU da Atlântica Logística
    Pode correr-se mais de uma vez: só cria o que falta.
#>
#Requires -RunAsAdministrator
$cfg  = Import-PowerShellDataFile "$PSScriptRoot\..\Config.psd1"
$dc   = $cfg.DomainDN
$raiz = "OU=$($cfg.RootOU),$dc"

function New-OUSeNaoExistir([string]$Nome, [string]$Caminho) {
    $dn = "OU=$Nome,$Caminho"
    if (-not (Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$dn'")) {
        New-ADOrganizationalUnit -Name $Nome -Path $Caminho
        Write-Host "Criada: $dn"
    } else {
        Write-Host "Já existe: $dn"
    }
}

New-OUSeNaoExistir $cfg.RootOU $dc

'Utilizadores', 'Administradores', 'Computadores', 'Servidores', 'Grupos' |
    ForEach-Object { New-OUSeNaoExistir $_ $raiz }

'Direcao', 'Operacoes', 'Financeiro', 'Comercial' |
    ForEach-Object { New-OUSeNaoExistir $_ "OU=Utilizadores,$raiz" }

'Lisboa', 'Porto' |
    ForEach-Object { New-OUSeNaoExistir $_ "OU=Computadores,$raiz" }

# Computadores novos deixam de cair no contentor Computers (que não aceita GPO).
redircmp "OU=Lisboa,OU=Computadores,$raiz"

Get-ADOrganizationalUnit -SearchBase $raiz -Filter * |
    Sort-Object DistinguishedName |
    Format-Table Name, DistinguishedName -AutoSize
