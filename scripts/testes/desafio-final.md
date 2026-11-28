# Desafio final do Lab 1 · o DC01 deixa de responder

Objetivo: provar que o domínio continua a funcionar só com o DC02.

## 1. Preparar

No DC01, criar um utilizador que nunca iniciou sessão no PC01 (ex.: `bruno.matias`, já no CSV).

## 2. Provocar a falha

No VMware, desligar o DC01 (**Power Off**).

## 3. Provar que funciona

No PC01, iniciar sessão como `ATLANTICA\bruno.matias` e, no PowerShell (o cmd está bloqueado pela GPO):

```powershell
nslookup atlantica.pt
$env:LOGONSERVER
nltest /dsgetdc:atlantica.pt /force
klist
gpresult /r /scope user
```

Guardar as saídas em `evidencias/fase1-lab1/desafio-final.txt`.

## 4. Recuperar

Alterar algo no DC02 (ex.: descrição de um utilizador), ligar o DC01 e confirmar:

```powershell
repadmin /replsummary
Get-ADUser bruno.matias -Server DC01 -Properties Description
```

## Respostas para o relatório

- Como provam que não foram credenciais em cache? (pista: o utilizador nunca tinha iniciado sessão no PC01, e `klist` mostra bilhetes emitidos pelo DC02)
- O que falharia se o DC02 não tivesse DNS?
- E se o DC01 nunca voltasse: o que fariam às FSMO? (transferir não é possível; seria preciso tomar, "seize", as cinco funções no DC02 e limpar os metadados do DC01)
