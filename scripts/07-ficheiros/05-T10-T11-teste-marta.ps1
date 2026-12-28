<#
    Máquina : LIS-PC001 como ATLANTICA\marta.lopes (PowerShell SEM elevação)
    Lab 4   : Tarefas 10 e 11 · testar a quota e os filtros como utilizadora
    Esperado: 90 MB grava; 30 MB falha ("not enough space"); .mp4 negado; o .txt de "resgate" grava
              (filtro passivo) mas gera alarme no LIS-SRV03.
#>
$p = '\\LIS-SRV03\Dados\Operacoes'
'== Quota: 90 MB'
$f = [IO.File]::Create("$p\v90.bin"); $f.SetLength(90MB); $f.Close(); 'v90.bin gravado'
'== Quota: mais 30 MB (deve falhar)'
try { $f = [IO.File]::Create("$p\v30.bin"); $f.SetLength(30MB); $f.Close(); 'v30.bin gravado (?)' }
catch { "Recusado: $($_.Exception.InnerException.Message)"; if ($f) { $f.Close() } }
'== Filtro ativo: vídeo (deve falhar)'
try { 'teste' | Out-File "$p\aula.mp4" -ErrorAction Stop; 'aula.mp4 gravado (?)' } catch { "Recusado: $($_.Exception.Message)" }
'== Filtro passivo: nota de resgate (grava, mas dispara alarme)'
'teste' | Out-File "$p\LEIA_DECRYPT_FILES.txt"; 'LEIA_DECRYPT_FILES.txt gravado'
Get-ChildItem $p | Format-Table Name, Length
