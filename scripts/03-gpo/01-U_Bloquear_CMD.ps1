<#
    Máquina : LIS-SRV01
    Lab 1   : Tarefa 10 · primeira GPO: bloquear a linha de comandos
    Ligada à OU Utilizadores (herdada pelos departamentos).
    Não afeta a OU Administradores nem o Administrator (contentor Users).
#>
#Requires -RunAsAdministrator
$cfg = Import-PowerShellDataFile "$PSScriptRoot\..\Config.psd1"
$alvo = "OU=Utilizadores,OU=$($cfg.RootOU),$($cfg.DomainDN)"

# Antes de criar, ver o que já existe.
Get-GPO -All | Format-Table DisplayName, GpoStatus, ModificationTime

if (-not (Get-GPO -Name 'U_Bloquear_CMD' -ErrorAction SilentlyContinue)) {
    New-GPO -Name 'U_Bloquear_CMD' -Comment 'Bloqueia o cmd; permite scripts (valor 2)' |
        New-GPLink -Target $alvo
}

# Valor 2 = bloqueia o cmd interativo, mas permite scripts de logon.
Set-GPRegistryValue -Name 'U_Bloquear_CMD' `
    -Key 'HKCU\Software\Policies\Microsoft\Windows\System' `
    -ValueName 'DisableCMD' -Type DWord -Value 2

# A parte de computador não é usada: desligá-la acelera o processamento.
(Get-GPO -Name 'U_Bloquear_CMD').GpoStatus = 'ComputerSettingsDisabled'

Get-GPO -Name 'U_Bloquear_CMD' | Select-Object DisplayName, GpoStatus
Get-GPInheritance -Target $alvo

# Verificação (depois de o LIS-PC001 estar no domínio), com sessão de marta.lopes no LIS-PC001:
#   cmd                     -> "The command prompt has been disabled by your administrator"
#   gpresult /r /scope user (no PowerShell, já que o cmd está bloqueado)
#                           -> U_Bloquear_CMD em Applied Group Policy Objects
