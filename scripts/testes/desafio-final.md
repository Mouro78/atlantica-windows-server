# Desafio final do Lab 1 · o LIS-SRV01 deixa de responder

Objetivo: provar que o domínio continua a funcionar só com o LIS-SRV02.

## 1. Preparar

No LIS-SRV01, criar um utilizador que nunca iniciou sessão no LIS-PC001 (ex.: `bruno.matias`, já no CSV).

## 2. Provocar a falha

No VMware, desligar o LIS-SRV01 (**Power Off**).

## 3. Provar que funciona

No LIS-PC001, iniciar sessão como `ATLANTICA\bruno.matias` e, no PowerShell (o cmd está bloqueado pela GPO):

```powershell
nslookup atlantica.pt
$env:LOGONSERVER
nltest /dsgetdc:atlantica.pt /force
klist
gpresult /r /scope user
```

Guardar as saídas em `evidencias/fase1-lab1/desafio-final.txt`.

## 4. Recuperar

Alterar algo no LIS-SRV02 (ex.: descrição de um utilizador), ligar o LIS-SRV01 e confirmar:

```powershell
repadmin /replsummary
Get-ADUser bruno.matias -Server LIS-SRV01 -Properties Description
```

## Respostas para o relatório

- Como provam que não foram credenciais em cache? (pista: o utilizador nunca tinha iniciado sessão no LIS-PC001, e `klist` mostra bilhetes emitidos pelo LIS-SRV02)
- O que falharia se o LIS-SRV02 não tivesse DNS?
- E se o LIS-SRV01 nunca voltasse: o que fariam às FSMO? (transferir não é possível; seria preciso tomar, "seize", as cinco funções no LIS-SRV02 e limpar os metadados do LIS-SRV01)
