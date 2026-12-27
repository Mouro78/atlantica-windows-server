<#
    Máquina : LIS-PC001 (como ATLANTICA\Administrator, com RSAT) ou LIS-SRV01
    Lab 2   : Tarefa 7 · conta de administração separada (adm0-) em Protected Users
    Porquê  : a conta do dia a dia (marta.lopes) não tem privilégios; a adm0- só serve para
              administrar o tier 0 (DCs). Protected Users proíbe NTLM, não guarda a password
              em cache e limita o TGT a 4 h sem renovação.
#>
#Requires -Modules ActiveDirectory

$dc   = 'DC=atlantica,DC=pt'
$nome = 'adm0-marta.lopes'
$ou   = "OU=Administradores,OU=ATLANTICA,$dc"

if (-not (Get-ADUser -Filter "SamAccountName -eq '$nome'")) {
    $pw = Read-Host "Password da $nome" -AsSecureString
    New-ADUser -Name $nome -SamAccountName $nome -UserPrincipalName "$nome@atlantica.pt" `
        -Path $ou -AccountPassword $pw -Enabled $true
}

Add-ADGroupMember 'Domain Admins'   -Members $nome
Add-ADGroupMember 'Protected Users' -Members $nome

Get-ADUser $nome -Properties MemberOf |
    Format-Table Name, DistinguishedName, MemberOf -Wrap
