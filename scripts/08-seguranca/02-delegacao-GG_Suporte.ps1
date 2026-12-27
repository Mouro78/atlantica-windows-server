<#
    Máquina : LIS-PC001 (como ATLANTICA\Administrator, com RSAT) ou LIS-SRV01
    Lab 2   : Tarefa 8 · delegação: o suporte repõe passwords e desbloqueia contas, e só isso
    Porquê  : princípio do menor privilégio. A permissão é dada ao GRUPO GG_Suporte (nunca à
              pessoa) e só na OU Utilizadores da ATLANTICA (não no contentor Users nem nos admins).
#>
#Requires -Modules ActiveDirectory

$dc  = 'DC=atlantica,DC=pt'
$ouG = "OU=Grupos,OU=ATLANTICA,$dc"
$ouU = "OU=Utilizadores,OU=ATLANTICA,$dc"

if (-not (Get-ADGroup -Filter "Name -eq 'GG_Suporte'")) {
    New-ADGroup GG_Suporte -GroupScope Global -GroupCategory Security -Path $ouG `
        -Description 'Suporte de 1.ª linha: repor passwords e desbloquear contas'
}
if (-not (Get-ADUser -Filter "SamAccountName -eq 'sofia.costa'")) {
    $pw = Read-Host 'Password da sofia.costa' -AsSecureString
    New-ADUser -Name 'Sofia Costa' -SamAccountName sofia.costa -UserPrincipalName sofia.costa@atlantica.pt `
        -Path $ouU -AccountPassword $pw -Enabled $true -Title 'Técnica de suporte'
}
Add-ADGroupMember GG_Suporte -Members sofia.costa

# Delegação (o mesmo que o assistente "Delegate Control"), herdada só por objetos user:
#   CA   Reset Password  -> repor a password sem saber a antiga
#   RPWP pwdLastSet      -> obrigar a mudar a password no próximo login
#   RPWP lockoutTime     -> desbloquear a conta
dsacls $ouU /I:S /G 'ATLANTICA\GG_Suporte:CA;Reset Password;user'
 | Out-Null
dsacls $ouU /I:S /G 'ATLANTICA\GG_Suporte:RPWP;pwdLastSet;user'
 | Out-Null
dsacls $ouU /I:S /G 'ATLANTICA\GG_Suporte:RPWP;lockoutTime;user'
 | Out-Null

Write-Host "`nPermissões da GG_Suporte na OU Utilizadores:" -ForegroundColor Cyan
dsacls $ouU | Select-String -Pattern 'Suporte'
