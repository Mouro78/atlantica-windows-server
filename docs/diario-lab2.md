# Diário · Lab 2 (segurança do AD) e sites

Notas de execução, para o Pedro usar ao escrever o relatório. Por decisão de 27 dez (docs/plano-final.md) fizeram-se primeiro as tarefas que cobrem requisitos obrigatórios; a floresta parceira, o LAPS e o diagnóstico ficam como trabalho futuro.

## Tarefa 7 · Conta de administração separada em Protected Users

Feita a 27 dez a partir do LIS-PC001 (RSAT), como `ATLANTICA\Administrator`.

- `adm0-marta.lopes` criada em `OU=Administradores,OU=ATLANTICA` (fora da OU Utilizadores, por isso a U_Bloquear_CMD não se aplica), password por `Read-Host -AsSecureString`. Script: `scripts/08-seguranca/01-adm0-Protected-Users.ps1`.
- Membro de **Domain Admins** e **Protected Users**. O primeiro `Get-ADUser … MemberOf` veio vazio: os comandos falaram com DCs diferentes e a alteração ainda não tinha replicado. Segundos depois, `Get-ADGroupMember` e `MemberOf` mostram os dois grupos.
- Como `adm0-marta.lopes` no LIS-PC001:
  - `klist`: TGT emitido às 18:18:54 com End Time = Renew Time = 22:18:54 (4 h, sem renovação). O rui.costa (conta normal) tinha 10 h e renovação até 7 dias.
  - `dir \\LIS-SRV01\c$` (Kerberos) lista o disco; `dir \\192.168.10.1\c$` (pelo IP, obriga a NTLM) → "The user name or password is incorrect".
- Nota de tiers: uma conta adm0 não devia iniciar sessão num posto comum; aqui o LIS-PC001 faz de posto de administração.
- Evidências: `evidencias/fase3-ad-seguranca/LIS-PC001-T7-1` a `-4`.

## Tarefa 8 · Delegação ao suporte (GG_Suporte)

- Script `scripts/08-seguranca/02-delegacao-GG_Suporte.ps1`: grupo `GG_Suporte` (OU Grupos), utilizadora `sofia.costa` (OU Utilizadores, membro do grupo) e três ACE com `dsacls … /I:S` na `OU=Utilizadores,OU=ATLANTICA`, herdadas só por objetos user: **Reset Password**, **RPWP pwdLastSet**, **RPWP lockoutTime**. Permissão dada ao grupo, nunca à pessoa.
- A ACL da OU mostra também `Deny Everyone · DELETE / DELETE TREE` (proteção contra eliminação acidental).
- Como `sofia.costa` no LIS-PC001 (PowerShell, porque o cmd lhe está bloqueado):
  - funcionam: `Set-ADAccountPassword bruno.matias -Reset`, `Set-ADUser bruno.matias -ChangePasswordAtLogon $true`, `Unlock-ADAccount bruno.matias`;
  - falham: `Disable-ADAccount bruno.matias` → "Insufficient access rights to perform the operation"; `Set-ADAccountPassword adm0-marta.lopes -Reset` → "Access is denied" (outra OU e conta protegida pelo AdminSDHolder).
- Evidências: `LIS-PC001-T8-1-delegacao-dsacls.png/.txt`, `LIS-PC001-T8-2-sofia-pode.png`, `LIS-PC001-T8-3-sofia-nao-pode.png`.

## Bónus · Sites e sub-redes

- Script `scripts/04-sites/01-sites-subredes.ps1`: `Default-First-Site-Name` renomeado para **LISBOA**; sites PORTO, FARO, EVORA; sub-redes 192.168.10/20/30/40.0/24 associadas; site links LISBOA-PORTO, LISBOA-FARO, LISBOA-EVORA (custo 100, 15 min). O DEFAULTIPSITELINK fica só com LISBOA (180 min, sem efeito).
- `Get-ADDomainController`: LIS-SRV01 e LIS-SRV02 no site LISBOA.
- Justificação (D10): só Lisboa tem DCs; PORTO com POR-SRV01 é trabalho futuro; FARO e EVORA autenticam-se em Lisboa pelo site link.
- `nltest /dsgetsite` no PC continuou a dar `Default-First-Site-Name` (cache do Netlogon). Resolvido com `repadmin /syncall LIS-SRV01 /AdeP`, `Restart-Service Netlogon` nos dois DCs (por `Invoke-Command`) e `nltest /sc_reset:atlantica.pt` → `LISBOA`.
- Evidências: `LIS-PC001-Sites-1-sites-subredes-links.png`, `-2-dsgetsite-antes.png`, `-3-dsgetsite-LISBOA.txt`.

## O que falta do Lab 2 (trabalho futuro)

- [x] T7 · adm0 + Protected Users
- [x] T8 · delegação GG_Suporte
- [ ] T1–T6 · floresta parceira lusofrota.pt e trust (LUF-SRV01)
- [ ] T9 · auditoria das delegações (script do guião)
- [ ] T10 · Windows LAPS
- [ ] T11–T13 · diagnóstico, quebra de replicação, Recycle Bin
