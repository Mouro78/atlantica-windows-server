<#
    Máquina : LIS-SRV01
    Lab 1   : Tarefa 9 · utilizadores fictícios a partir de utilizadores.csv
    A password inicial é pedida uma vez e tem de ser mudada no primeiro login.
#>
#Requires -RunAsAdministrator
$cfg  = Import-PowerShellDataFile "$PSScriptRoot\..\Config.psd1"
$raiz = "OU=$($cfg.RootOU),$($cfg.DomainDN)"
$pwd0 = Read-Host 'Password inicial dos utilizadores' -AsSecureString

Import-Csv "$PSScriptRoot\utilizadores.csv" | ForEach-Object {
    $ou = if ($_.OU -eq 'Administradores') { "OU=Administradores,$raiz" }
          else { "OU=$($_.OU),OU=Utilizadores,$raiz" }

    if (-not (Get-ADUser -Filter "SamAccountName -eq '$($_.Login)'")) {
        $nomeVisivel = if ($_.Login -like 'adm*-*') { "$($_.Nome) $($_.Apelido) (admin)" }
                       else { "$($_.Nome) $($_.Apelido)" }
        New-ADUser -Name $nomeVisivel `
            -GivenName $_.Nome -Surname $_.Apelido `
            -SamAccountName $_.Login `
            -UserPrincipalName "$($_.Login)@$($cfg.DomainName)" `
            -Department $_.Departamento `
            -Path $ou -Enabled $true `
            -AccountPassword $pwd0 -ChangePasswordAtLogon $true
        Write-Host "Criado: $($_.Login)"
    }
    Add-ADGroupMember $_.Grupo -Members $_.Login
}

# Verificação AGDLP: quem chega, por grupos, à partilha das Operações?
Get-ADGroupMember 'DL_Partilha_Operacoes_RW' -Recursive | Select-Object SamAccountName
