<#
    Máquina : LIS-SRV01 (como ATLANTICA\Administrator, PowerShell como administrador)
    Lab 3   : Tarefa 9 · JEA · módulo, role capability OperadorDHCP e endpoint JEA_DHCP
    Porquê  : - O GG_Suporte (sofia.costa) precisa de ver o DHCP e de o reiniciar, mas não deve ser
                administrador do DC. O JEA dá-lhe só esses comandos (menor privilégio).
              - Role capability (.psrc) = O QUE se pode fazer. Fica dentro de um módulo para o
                PowerShell a encontrar pelo nome (OperadorDHCP).
              - Os Get-Dhcp* são FUNÇÕES (não cmdlets), por isso vão em VisibleFunctions.
              - Restart-Service só com -Name DHCPServer (ValidateSet): não dá para reiniciar o NTDS.
              - Session configuration (.pssc) = QUEM entra e COMO: RestrictedRemoteServer (NoLanguage,
                sem variáveis nem scripts), conta virtual temporária (a sofia nunca recebe direitos) e
                transcrição de tudo o que faz.
    Atenção : num DC, a conta virtual tem direitos de Domain Admins. Por isso a lista de comandos é curta
              e cada parâmetro perigoso fica limitado.
#>
#Requires -RunAsAdministrator
hostname

$m = "$env:ProgramFiles\WindowsPowerShell\Modules\Atlantica-JEA"
New-Item -ItemType Directory -Path "$m\RoleCapabilities" -Force | Out-Null
New-Item -ItemType File -Path "$m\Atlantica-JEA.psm1" -Force | Out-Null
New-ModuleManifest -Path "$m\Atlantica-JEA.psd1" -RootModule 'Atlantica-JEA.psm1'

New-PSRoleCapabilityFile -Path "$m\RoleCapabilities\OperadorDHCP.psrc" -ModulesToImport DhcpServer `
    -VisibleFunctions 'Get-DhcpServerv4Scope', 'Get-DhcpServerv4ScopeStatistics', 'Get-DhcpServerv4Lease', 'Get-DhcpServerv4Failover' `
    -VisibleCmdlets 'Get-Service', @{ Name = 'Restart-Service'; Parameters = @{ Name = 'Name'; ValidateSet = 'DHCPServer' } } `
    -VisibleExternalCommands 'C:\Windows\System32\whoami.exe'

'== As definições ativas do OperadorDHCP.psrc'
Get-Content "$m\RoleCapabilities\OperadorDHCP.psrc" | Select-String '^\s*(ModulesToImport|VisibleFunctions|VisibleCmdlets|VisibleExternalCommands)'

New-Item -ItemType Directory -Path C:\JEA -Force | Out-Null
New-PSSessionConfigurationFile -Path C:\JEA\JEA_DHCP.pssc -SessionType RestrictedRemoteServer -RunAsVirtualAccount `
    -TranscriptDirectory C:\ProgramData\JEAConfiguration\Transcripts `
    -RoleDefinitions @{ 'ATLANTICA\GG_Suporte' = @{ RoleCapabilities = 'OperadorDHCP' } }
"Ficheiro .pssc válido: $(Test-PSSessionConfigurationFile -Path C:\JEA\JEA_DHCP.pssc)"

'== A registar o endpoint (o WinRM reinicia; é normal a janela parar uns segundos)'
Register-PSSessionConfiguration -Name JEA_DHCP -Path C:\JEA\JEA_DHCP.pssc -Force | Out-Null

# P13: a pasta das transcrições herdava Read/Write para BUILTIN\Users (num DC inclui todos os utilizadores
# do domínio): quem é auditado podia apagar o rasto. Fica só SYSTEM e Administrators.
$t = 'C:\ProgramData\JEAConfiguration\Transcripts'
New-Item -ItemType Directory -Path $t -Force | Out-Null
icacls $t /inheritance:r /grant:r 'SYSTEM:(OI)(CI)F' 'BUILTIN\Administrators:(OI)(CI)F' | Out-Null

'== Quem pode entrar'
Get-PSSessionConfiguration -Name JEA_DHCP | Format-List Name, Permission
'== O que a sofia.costa vai poder fazer (sem ser ela)'
Get-PSSessionCapability -ConfigurationName JEA_DHCP -Username 'ATLANTICA\sofia.costa' |
    Sort-Object CommandType, Name | Format-Table CommandType, Name -AutoSize
