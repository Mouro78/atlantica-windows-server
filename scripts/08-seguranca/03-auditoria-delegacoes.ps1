<#
    Máquina : LIS-PC001 (como ATLANTICA\Administrator, com RSAT) ou LIS-SRV01
    Lab 2   : fecho da Tarefa 8 (adminCount) e Tarefa 9 (auditar delegações explícitas nas OU)
    Porquê  : uma delegação esquecida é um caminho para escalar privilégios. Esta auditoria lista
              quem tem direitos de escrita/criação/eliminação explícitos (não herdados) em cada OU,
              ignorando os grupos de sistema. O esperado é ver só o GG_Suporte na OU Utilizadores.
#>
#Requires -Modules ActiveDirectory

# T8 · a adm0 está protegida pelo AdminSDHolder (adminCount = 1); a sofia.costa não.
Get-ADUser -Filter "SamAccountName -eq 'adm0-marta.lopes' -or SamAccountName -eq 'sofia.costa'" -Properties adminCount |
    Format-Table Name, adminCount

# T9 · delegações explícitas nas OU
$ignorar = 'NT AUTHORITY\SYSTEM', 'NT AUTHORITY\SELF', 'BUILTIN\Administrators', 'ATLANTICA\Domain Admins',
           'ATLANTICA\Enterprise Admins', 'ENTERPRISE DOMAIN CONTROLLERS', 'BUILTIN\Account Operators',
           'BUILTIN\Print Operators'
Get-ADOrganizationalUnit -Filter * | ForEach-Object {
    $ou = $_
    (Get-Acl "AD:$($ou.DistinguishedName)").Access | Where-Object {
        -not $_.IsInherited -and $ignorar -notcontains $_.IdentityReference.Value -and
        $_.ActiveDirectoryRights -match 'Write|Create|Delete|Extended|GenericAll'
    } | Select-Object @{n='OU';e={$ou.Name}}, IdentityReference, AccessControlType, ActiveDirectoryRights
} | Format-Table -AutoSize

dsacls 'OU=Utilizadores,OU=ATLANTICA,DC=atlantica,DC=pt' | findstr /i suporte
