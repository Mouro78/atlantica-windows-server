<#
    Máquina : LIS-SRV03 (como ATLANTICA\Administrator, PowerShell como administrador)
    Lab 4   : Tarefas 7 e 8 · disco D: de dados e partilha Dados com AGDLP e ABE
    Porquê  : - D: separado do sistema: quotas, cópias sombra e backups tratam só os dados.
              - GPT + NTFS com clusters de 4 KB (o tamanho que o FSRM e o VSS esperam).
              - Raiz D:\Dados sem herança do disco: só SYSTEM e Administrators têm controlo total;
                os utilizadores autenticados só LISTAM a raiz (não criam nada lá).
              - Uma pasta por departamento; permissões NTFS dadas aos grupos DL_ (AGDLP):
                Contas -> GG_<Dep> -> DL_Partilha_<Dep>_RW/RO -> permissão na pasta.
              - Partilha larga (Change para Authenticated Users) e o controlo fino no NTFS:
                a permissão efetiva é a mais restritiva das duas.
              - ABE (Access-Based Enumeration): cada pessoa só VÊ as pastas a que tem acesso.
#>
#Requires -RunAsAdministrator

# --- Tarefa 7 · disco de dados ---
# O leitor de CD/DVD apanha a letra D: na instalação; passa para Z: para o D: ser o disco de dados.
$cd = Get-CimInstance Win32_Volume -Filter "DriveLetter='D:' AND DriveType=5"
if ($cd) { $cd | Set-CimInstance -Property @{ DriveLetter = 'Z:' }; 'Leitor de CD/DVD movido de D: para Z:' }
Get-Disk | Format-Table Number, FriendlyName, @{n='GB';e={[int]($_.Size/1GB)}}, PartitionStyle
$raw = Get-Disk | Where-Object PartitionStyle -eq 'RAW'
if ($raw) {
    $raw | Initialize-Disk -PartitionStyle GPT -PassThru |
        New-Partition -DriveLetter D -UseMaximumSize |
        Format-Volume -FileSystem NTFS -NewFileSystemLabel 'Dados' -AllocationUnitSize 4096 -Confirm:$false | Out-Null
}
Get-Volume -DriveLetter D | Format-Table DriveLetter, FileSystemLabel, FileSystem, HealthStatus, @{n='GB';e={[int]($_.Size/1GB)}}
fsutil fsinfo ntfsinfo D: | Select-String 'Bytes Per Cluster'

# --- Tarefa 8 · pastas, NTFS e partilha ---
$deps = 'Direcao', 'Operacoes', 'Financeiro', 'Comercial'
foreach ($d in $deps) { New-Item -Path "D:\Dados\$d" -ItemType Directory -Force | Out-Null }

icacls 'D:\Dados' /inheritance:r /grant 'SYSTEM:(OI)(CI)F' 'BUILTIN\Administrators:(OI)(CI)F' 'NT AUTHORITY\Authenticated Users:RX' | Out-Null
foreach ($d in $deps) {
    icacls "D:\Dados\$d" /grant "ATLANTICA\DL_Partilha_${d}_RW:(OI)(CI)M" | Out-Null
    if ($d -ne 'Direcao') {
        icacls "D:\Dados\$d" /grant "ATLANTICA\DL_Partilha_${d}_RO:(OI)(CI)RX" | Out-Null
    }
}

if (-not (Get-SmbShare -Name 'Dados' -ErrorAction SilentlyContinue)) {
    New-SmbShare -Name 'Dados' -Path 'D:\Dados' -FullAccess 'BUILTIN\Administrators' `
        -ChangeAccess 'NT AUTHORITY\Authenticated Users' -FolderEnumerationMode AccessBased | Out-Null
}
Get-SmbShare -Name 'Dados' | Format-List Name, Path, FolderEnumerationMode
Get-SmbShareAccess -Name 'Dados' | Format-Table AccountName, AccessControlType, AccessRight
foreach ($d in $deps) { "== D:\Dados\$d"; icacls "D:\Dados\$d" | Select-String 'DL_Partilha' }
