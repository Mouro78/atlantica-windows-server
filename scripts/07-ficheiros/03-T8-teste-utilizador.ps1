<#
    Máquina : LIS-PC001, com sessão iniciada como o utilizador a testar (PowerShell SEM elevação)
              1.º marta.lopes (Operações), depois tiago.neves (Financeiro), depois joana.reis (Direção)
    Lab 4   : Tarefa 8 · o que cada pessoa vê e pode fazer na partilha
    Porquê  : prova o AGDLP e o ABE do ponto de vista do utilizador, não do administrador.
              Erros vermelhos de "Access denied" ou "does not exist" SÃO o resultado esperado
              nas pastas de outros departamentos.
#>
"Utilizador: $(whoami)"
whoami /groups | Select-String 'GG_|DL_Partilha' | ForEach-Object { $_.Line.Split(' ')[0] }

"`n== O que vejo em \\LIS-SRV03\Dados (ABE)"
Get-ChildItem \\LIS-SRV03\Dados | Format-Table Name

"`n== Escrever na pasta de cada departamento"
foreach ($d in 'Direcao', 'Operacoes', 'Financeiro', 'Comercial') {
    $f = "\\LIS-SRV03\Dados\$d\teste-$env:USERNAME.txt"
    try   { "Olá de $env:USERNAME" | Out-File $f -ErrorAction Stop; "$d : ESCREVE" }
    catch { try { Get-ChildItem "\\LIS-SRV03\Dados\$d" -ErrorAction Stop | Out-Null; "$d : só lê" }
            catch { "$d : SEM ACESSO" } }
}
