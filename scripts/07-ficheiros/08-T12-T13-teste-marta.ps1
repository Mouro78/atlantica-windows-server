<#
    Máquina : LIS-PC001 como ATLANTICA\marta.lopes (PowerShell SEM elevação)
    Lab 4   : Tarefas 12 e 13
    Uso     : .\08-...ps1 antes   -> cria o relatorio.txt e mostra a ligação SMB (antes da cifra)
              .\08-...ps1 depois  -> depois do script 07 no LIS-SRV03: mostra Encrypted True e apaga o ficheiro
              Depois recupera-se no Explorador: \\LIS-SRV03\Dados\Operacoes › botão direito › Properties ›
              Previous Versions › Restore (ou Open, e copiar o relatorio.txt).
#>
param([ValidateSet('antes','depois')] [string]$Fase = 'antes')
$p = '\\LIS-SRV03\Dados\Operacoes'
if ($Fase -eq 'antes') {
    Set-Content -Path "$p\relatorio.txt" -Value 'versão 1 · importante'
    Get-Content "$p\relatorio.txt"
} else {
    Get-ChildItem $p | Out-Null
}
Get-SmbConnection | Where-Object ServerName -like 'LIS-SRV03*' | Format-Table ServerName, ShareName, Dialect, Signed, Encrypted
if ($Fase -eq 'depois') {
    Remove-Item "$p\relatorio.txt"
    "relatorio.txt apagado. Recuperar pelas Previous Versions da pasta Operacoes."
}
