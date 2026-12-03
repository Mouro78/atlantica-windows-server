# Guia de diagnóstico do AD

Tabela de consulta para quando a replicação ou a autenticação falham. Base: Aula 2 (slides "Os eventos que importam" e "Quando a replicação corre mal"), adaptada aos nomes do projeto.

**Regra:** na maioria dos casos o problema é DNS. Começar sempre por aí.

## Método

1. `repadmin /replsummary` → ver se há falhas e entre que DCs.
2. `repadmin /showrepl <DC> /errorsonly` ou `Get-ADReplicationFailure -Target <DC>` → obter o **código de erro**.
3. Procurar o código na tabela abaixo → causa provável e primeiro passo.
4. Corrigir, forçar a replicação (`repadmin /syncall <DC> /AdeP`) e validar outra vez com o `replsummary`.
5. Registar em `docs/problemas.md` (problema → diagnóstico → causa → solução).

## repadmin e dcdiag

| repadmin | Para quê |
| --- | --- |
| `/replsummary` | Resumo de todos os DCs. Começar aqui. |
| `/showrepl LIS-SRV01 /errorsonly` | Só os parceiros com erro. |
| `/syncall LIS-SRV01 /AdeP` | Forçar a replicação: todas as partições (A), por nome (d), entre sites (e), em push (P). |
| `/replicate LIS-SRV02 LIS-SRV01 "DC=atlantica,DC=pt"` | Só uma partição: destino, origem, contexto. |
| `/queue` · `/kcc` | Fila pendente · recalcular a topologia. |
| `/showobjmeta LIS-SRV01 "<DN>"` | Quem alterou cada atributo, e quando. |

| dcdiag | Para quê |
| --- | --- |
| `/q` | Só os erros. |
| `/test:dns /v` | Saúde DNS do DC, detalhada. |
| `/test:replications` | Falhas e atrasos de replicação. |
| `/e /q` | Todos os DCs da floresta. |
| `/v /f:LIS-SRV01-dcdiag.txt` | Detalhado, para ficheiro (evidência para o relatório). |
| `/fix` | Só corrige o SPN da conta do DC. |

## Erros de replicação

| Erro | Causa provável | Primeiro passo | No projeto |
| --- | --- | --- | --- |
| 8524 | DNS: o DC não resolve o parceiro | `dcdiag /test:dns` · `nslookup` do registo `_msdcs` | P01 (DNS em loopback depois da promoção) |
| 1722 · 1256 | RPC / sistema remoto indisponível: DC desligado ou firewall | `Test-NetConnection LIS-SRV02 -Port 135` | Lab 2, Tarefa 12; mais tarde, regras do ATL-FW01 entre Lisboa e Porto |
| 8453 · 5 | Acesso negado: canal seguro ou conta do DC | `nltest /sc_verify:atlantica.pt` | — |
| 1398 | Hora desfasada mais de 5 minutos | `w32tm /query /status` no DC e no PDC (LIS-SRV01) | PDC no LIS-SRV01, com NTP externo |
| 8614 | DC desligado mais do que o *tombstone lifetime* (180 dias) | Não forçar: despromover e voltar a promover | — |
| 2095 | USN rollback: DC restaurado de snapshot sem VM-GenID | Despromover; nunca reverter DCs por snapshot | Regra dos snapshots: repor sempre os dois DCs em conjunto |

## Eventos de segurança

| ID | Registo | Significado |
| --- | --- | --- |
| 4624 · 4625 | Security | Início de sessão com sucesso · falhado |
| 4740 | Security (PDC) | Conta bloqueada: procurar no PDC Emulator |
| 4768 · 4769 · 4771 | Security (DC) | TGT · bilhete de serviço · pré-autenticação falhada |
| 4776 | Security (DC) | Validação NTLM |
| 4728 · 4732 · 4756 | Security | Membro adicionado a grupo global · local · universal |
| 5136 | Security | Objeto do diretório alterado (requer auditoria *DS Changes*) |
| 1644 | Directory Service | Pesquisa LDAP dispendiosa (requer diagnóstico ativo) |
| 201–209 | System (Kdcsvc) | Uso de RC4 que deixa de funcionar com a imposição |

```powershell
# Quem foi bloqueado hoje? (no PDC Emulator, LIS-SRV01)
Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4740; StartTime=(Get-Date).Date} |
    Select-Object TimeCreated, Message

# Há serviços ainda a pedir RC4?
Get-WinEvent -FilterHashtable @{LogName='System'; ProviderName='Microsoft-Windows-Kerberos-Key-Distribution-Center'; Id=201..209} -MaxEvents 20
```
