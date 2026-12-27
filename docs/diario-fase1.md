# Diário da Fase 1 (Lab 1): domínio e dois controladores

Registo do que se fez, porquê, e como se provou que ficou bem. Serve de base às secções de implementação e testes do relatório.

| Data | Sessão |
| --- | --- |
| 2026-11-28 | Tarefas 1 a 6 (até à adesão do LIS-SRV02) |
| 2026-11-30 | VMware Tools no LIS-SRV02, Tarefa 7 |
| 2026-12-03 | Snapshots T7, Tarefas 8 a 10 |

## Tarefas 1 a 3 · Preparar o VMware e instalar o LIS-SRV01

- VM com firmware UEFI e Secure Boot, ligada ao LAN Segment `LAN`, uma rede isolada só para o laboratório que não toca na rede real.
- Windows Server 2025 com Desktop Experience (decisão D3): é o único servidor com interface gráfica, para usar as consolas nas primeiras fases.
- VMware Tools instaladas (copiar/colar, drivers, desempenho).

## Tarefa 4 · Configuração base do LIS-SRV01

- Nome `LIS-SRV01`: convenção neutra `<site>-<tipo>-<número>` (decisão D11), para o nome não revelar que é um DC.
- IP fixo 192.168.10.1/24, gateway 192.168.10.254 (futuro ATL-FW01) e DNS 192.168.10.1. Um DC nunca usa DHCP: se o IP mudasse, os clientes deixavam de o encontrar.
- Evidência: `evidencias/fase1-lab1/LIS-SRV01-T4-ipconfig.png`

## Tarefa 5 · Criar a floresta `atlantica.pt`

- Instalação do AD DS e promoção do LIS-SRV01 a primeiro DC de uma floresta nova, com DNS e nível funcional Windows Server 2025.
- A palavra-passe DSRM (Directory Services Restore Mode) serve para arrancar o servidor em modo de recuperação do AD.
- Script gerado pelo assistente guardado em `evidencias/fase1-lab1/LIS-SRV01-T5-view-script.ps1`.
- **P01:** depois da promoção, o `nslookup` respondia "UnKnown ::1". O assistente tinha posto o DNS em loopback IPv4 e IPv6, e não havia zona inversa. Corrigido o DNS, removido o `::1` e criada a zona inversa 192.168.10.0/24. Ver `docs/problemas.md`.
- O `dcdiag` mostrou um aviso DFSR (evento 6016) no primeiro arranque. É esperado: os eventos 4602/6018 confirmaram depois a inicialização do SYSVOL, e as partilhas SYSVOL e NETLOGON existem.
- Evidências: `LIS-SRV01-T5-P01-dns.txt`, `LIS-SRV01-T5-zona-inversa.png`

## Tarefa 6 · Juntar o LIS-SRV02 ao domínio

- Windows Server 2025 em Server Core (decisão D2): menos componentes, menos atualizações, menor superfície de ataque e menos RAM.
- Rede configurada no `sconfig`: IP 192.168.10.2/24, gateway 192.168.10.254, DNS 192.168.10.1. O DNS tem de apontar para o DC, porque é por DNS (registos SRV) que um servidor encontra o domínio.
- Testes antes da adesão, para separar problemas de rede de problemas de credenciais:
  - `Test-NetConnection 192.168.10.1 -Port 389` → `TcpTestSucceeded : True` (LDAP acessível)
  - `nslookup atlantica.pt` → 192.168.10.1
- Adesão e mudança de nome num só passo:
  ```powershell
  Add-Computer -DomainName atlantica.pt -NewName LIS-SRV02 -Credential ATLANTICA\Administrator -Restart
  ```
- **P02:** a primeira tentativa falhou com "The user name or password is incorrect" porque a conta foi escrita como `Administrador`.
- **P03:** as VMware Tools não ficavam instaladas no Server Core. Somaram-se três causas: VM desligada a meio da instalação, um erro de escrita no parâmetro (`/v"qn`) e o ISO do Windows montado na drive em vez do das Tools. Resolvido com:
  ```powershell
  Start-Process D:\setup.exe -ArgumentList '/s /v"/qn REBOOT=R"' -Wait
  ```
- Confirmação: o `sconfig` mostra `Domain: atlantica.pt` e o ADUC do LIS-SRV01 mostra o LIS-SRV02 em Computers.
- Evidências: `LIS-SRV02-T6-sconfig-rede.png`, `LIS-SRV02-T6-testes-antes-adesao.png`, `LIS-SRV02-T6-erro-credencial.png`, `LIS-SRV02-T6-sconfig-dominio.png`, `LIS-SRV01-T6-ADUC-LIS-SRV02.png`, `LIS-SRV02-T6-P03-*.png`

## Tarefa 7 · Promover o LIS-SRV02 a segundo DC

```powershell
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools
Install-ADDSDomainController -DomainName atlantica.pt -InstallDns -Credential (Get-Credential ATLANTICA\Administrator)
```

- O primeiro comando só instala os componentes. O segundo junta o servidor ao domínio que já existe (não cria floresta nova), com DNS e, por omissão, Global Catalog (decisão D4).
- Como a zona DNS está integrada no AD, o LIS-SRV02 recebe-a por replicação, sem transferências de zona.

### Provas (requisito obrigatório "2 DCs com replicação validada")

| Teste | Resultado | Evidência |
| --- | --- | --- |
| `Get-ADDomainController -Filter *` | LIS-SRV01 e LIS-SRV02, ambos `IsGlobalCatalog True` | `LIS-SRV02-T7-1-dois-DCs.png` |
| `Get-Service NTDS, DNS, Netlogon, ADWS, KDC` | Todos `Running` | `LIS-SRV02-T7-2-servicos.png` |
| `net share` | SYSVOL e NETLOGON partilhados (SYSVOL replicado do LIS-SRV01) | `LIS-SRV02-T7-3-net-share.png` |
| `repadmin /replsummary` | 0 falhas em 5, nos dois sentidos | `LIS-SRV02-T7-4-replsummary.png` |
| ADUC › Domain Controllers | Os dois DCs, tipo GC | `LIS-SRV01-T7-ADUC-Domain-Controllers.png` |

### DNS cruzado (decisão D5)

Cada DC pergunta primeiro ao parceiro e depois a si próprio, para não ficar isolado a resolver só para si depois de um arranque. O `::1` que a promoção coloca no IPv6 foi removido (mesma causa do P01).

| DC | DNS IPv4 | DNS IPv6 | Evidência |
| --- | --- | --- | --- |
| LIS-SRV01 | 192.168.10.2, 127.0.0.1 | (vazio) | `LIS-SRV01-T7-DNS-cruzado.png` |
| LIS-SRV02 | 192.168.10.1, 127.0.0.1 | (vazio) | `LIS-SRV02-T7-DNS-cruzado.png` |

## Tarefa 8 · Funções FSMO

Cinco operações que só um DC de cada vez pode fazer, para evitar conflitos:

| Função | Âmbito | Para que serve |
| --- | --- | --- |
| Schema Master | floresta | alterar o esquema do AD |
| Domain Naming Master | floresta | adicionar ou remover domínios |
| PDC Emulator | domínio | hora do domínio, palavras-passe, bloqueios de conta, edição de GPOs |
| RID Master | domínio | distribuir blocos de identificadores (RID) aos DCs |
| Infrastructure Master | domínio | referências a objetos de outros domínios |

```powershell
netdom query fsmo
Move-ADDirectoryServerOperationMasterRole -Identity LIS-SRV02 -OperationMasterRole PDCEmulator -Confirm:$false
netdom query fsmo
Move-ADDirectoryServerOperationMasterRole -Identity LIS-SRV01 -OperationMasterRole PDCEmulator -Confirm:$false
netdom query fsmo
```

- Estado inicial: as cinco funções no LIS-SRV01, por ser o primeiro DC.
- O PDC Emulator passou para o LIS-SRV02 e voltou ao LIS-SRV01. Foi uma **transferência** (os dois DCs ligados combinam a passagem); um **seize** só se usa quando o detentor nunca vai voltar.
- O PDC fica no LIS-SRV01 porque é a fonte de hora do domínio, que mais tarde se aponta para NTP externo.
- Evidências: `LIS-SRV01-T8-FSMO-PDC-no-SRV02.png`, `LIS-SRV01-T8-FSMO-completo.png`

## Tarefa 9 · Objetos: OUs, grupos AGDLP e utilizadores

```powershell
.\01-estrutura-OU.ps1     # OU raiz ATLANTICA e sub-OU; redircmp para OU=Lisboa,OU=Computadores
.\02-grupos-AGDLP.ps1     # GG_<departamento> (Global) e DL_Partilha_<departamento>_RW/RO (Domain Local)
.\03-utilizadores.ps1     # 5 utilizadores fictícios a partir de utilizadores.csv
```

- Uma OU raiz própria separa os nossos objetos dos contentores de origem (Users, Computers), que não aceitam GPO.
- O `redircmp` envia os computadores novos para `OU=Lisboa,OU=Computadores`, onde as GPO se aplicam.
- AGDLP (decisão D6): contas → grupos globais (pessoas) → grupos domain local (recursos) → permissões. Só os DL_ recebem permissões nas partilhas (Fase 5).
- Utilizadores com `ChangePasswordAtLogon`: o administrador nunca conhece a password final.
- Verificação do guião: `Get-ADGroupMember DL_Partilha_Operacoes_RW -Recursive` devolve marta.lopes e bruno.matias.
- As contas `adm0-` e o GG_Suporte ficam para o Lab 2 (tarefas 7 e 8).
- Evidências: `LIS-SRV01-T9-1-OUs-redircmp.png`, `LIS-SRV01-T9-2-grupos-AGDLP.txt`, `LIS-SRV01-T9-3-utilizadores-AGDLP.png`

## Tarefa 10 · Primeira GPO

- **Default Domain Policy** consultada: histórico 24, idade máxima 42 dias, comprimento mínimo 7, complexidade ativa, **limiar de bloqueio 0 (nunca bloqueia)**. Fica como melhoria para a fase de segurança (comprimento ≥ 14, bloqueio de contas), também para demonstrar o evento 4740.
- GPO **U_Bloquear_CMD** ligada só à OU Utilizadores, `DisableCMD = 2` (bloqueia o cmd, permite scripts de logon), parte de computador desligada (`ComputerSettingsDisabled`).
- `Get-GPInheritance` na OU Utilizadores: `U_Bloquear_CMD` + `Default Domain Policy` herdada.
- Verificação no LIS-PC001 como marta.lopes: feita na Tarefa 11 (cmd bloqueado + `gpresult`).
- Evidências: `LIS-SRV01-T10-1-Default-Domain-Policy.png`, `LIS-SRV01-T10-2-GPO-U_Bloquear_CMD.png`

## Tarefa 11 · LIS-PC001 no domínio

- VM: UEFI + Secure Boot, vTPM (só os ficheiros do TPM cifrados), 1 socket × 2 cores, 4 GB, 80 GB, LAN Segment `LAN`. Instalação offline, sem conta Microsoft (conta local `localadmin`, que o LAPS vai gerir no Lab 2).
- Sistema: **Windows 11 Enterprise (avaliação) 26H2**, build 26300 (≥ 24H2, requisito do Windows LAPS).
- Script `07-LIS-PC001-dominio.ps1`: fuso de Lisboa, IP 192.168.10.3/24, DNS = os dois DCs, nome LIS-PC001 e adesão ao domínio.
- Problemas: **P05** (OOBELOCAL na conta local) e **P06** (domínio não contactável, LIS-SRV01 desligado).
- `Get-ADComputer LIS-PC001` → `OU=Lisboa,OU=Computadores` (o `redircmp` da Tarefa 9 funcionou).
- Como `ATLANTICA\marta.lopes`: o cmd mostra "The command prompt has been disabled by your administrator"; `gpresult /r /scope user` lista **U_Bloquear_CMD**, aplicada a partir de LIS-SRV01, e os grupos `GG_Operacoes` → `DL_Partilha_Operacoes_RW` (AGDLP visível no token do utilizador).
- Nota: `Site Name: N/A` porque ainda não há subnets associadas a sites AD (fica resolvido na fase de sites).
- Evidências: `LIS-PC001-T11-1-winver-26H2.png`, `LIS-SRV01-T11-2-PC001-OU-Lisboa.png`, `LIS-PC001-T11-3-cmd-bloqueado-marta.png`, `LIS-PC001-T11-4-gpresult-marta.png`

## Tarefa 12 · Posto de administração: placa NAT, RSAT e WAC

Feita a 27 dez (a 1.ª tentativa, a 13 dez, foi interrompida pela falha de energia do P07).

- Antes: `Test-ComputerSecureChannel` = **True** depois da reposição do snapshot; Ethernet0 = 192.168.10.3 (LAN), Ethernet1 = 192.168.32.132 (NAT do VMware). Snapshot `LIS-PC001-T12-pre-RSAT`.
- Script `08-LIS-PC001-NAT-RSAT.ps1`: placas renomeadas LAN/NAT, métrica LAN 10 e NAT 50, rota por omissão retirada da LAN. `Test-NetConnection www.microsoft.com -Port 443` → **True** pela placa NAT (o nome foi resolvido pelo DNS dos DCs).
- RSAT: GroupPolicy, Dns e ServerManager instaladas à 1.ª. **ActiveDirectory.DS-LDS.Tools** falhou com "Cannot create a file when that file already exists" (0x800700B7) e instalou-se à 2.ª tentativa, sem reinício (P08). O script passou a repetir sozinho e a ser idempotente.
- `Get-ADDomainController` a partir do PC: falhou primeiro ("Unable to find a default server with Active Directory Web Services running") porque os DCs estavam desligados. Com os DCs ligados, lista LIS-SRV01 (.1) e LIS-SRV02 (.2).
- `dsa.msc` no PC mostra a estrutura ATLANTICA › Utilizadores › departamentos (OU Operacoes: Marta Lopes, Bruno Matias).
- Windows Admin Center 2611 (v2): **Administration Mode** (até ~10 nós, sem base de dados, instalável no Windows 11), **Express setup** (num cliente fica só local, porta 6600), **certificado autoassinado** (não há PKI; trabalho futuro: AD CS), atualizações em modo "Notify" (o PC deixa de ter internet), diagnóstico "Required".
- Servidores adicionados com "Add one" pelo FQDN (a pesquisa no AD com `LIS-SRV*` não devolveu resultados). O WAC abre o **LIS-SRV02 (Server Core)** com Overview, CPU e ferramentas gráficas.
- Fecho: placa NAT desligada no VMware, `New-NetRoute -InterfaceAlias LAN -DestinationPrefix 0.0.0.0/0 -NextHop 192.168.10.254` (pronta para o ATL-FW01), `nslookup atlantica.pt` → servidor LIS-SRV01, respostas 192.168.10.1 e 192.168.10.2.
- Evidências: `LIS-PC001-T12-1` a `LIS-PC001-T12-12` em `evidencias/fase1-lab1/`.

## Desafio final · O LIS-SRV01 deixa de responder

Feito a 27 dez, entre as 16:41 e as 16:53.

1. **Preparar:** a partir do LIS-PC001 (RSAT), `New-ADUser rui.costa … -Server LIS-SRV01` na OU Operacoes, membro de GG_Operacoes, com a password pedida por `Read-Host -AsSecureString`. `repadmin /syncall LIS-SRV01 /AdeP` (5 partições, sem erros) e `Get-ADUser rui.costa -Server LIS-SRV02` confirmaram a conta no DC02 antes da falha.
2. **Provocar a falha:** LIS-SRV01 desligado com "Shut Down Guest" (equivale ao `Stop-VM` do guião em Hyper-V).
3. **Provar que funciona**, no LIS-PC001 como `ATLANTICA\rui.costa` (primeiro login, sem credenciais em cache):
   - cmd bloqueado ("The command prompt has been disabled by your administrator");
   - `$env:LOGONSERVER` = `\\LIS-SRV02`;
   - `nltest /dsgetdc:atlantica.pt /force` → `\\LIS-SRV02.atlantica.pt` (192.168.10.2), flags GC, KDC, WRITABLE, DNS_DC;
   - `klist`: 7 bilhetes Kerberos emitidos às 16:44, todos com `Kdc Called: LIS-SRV02`;
   - `gpresult /r /scope user`: U_Bloquear_CMD "applied from LIS-SRV02.atlantica.pt"; grupos GG_Operacoes e DL_Partilha_Operacoes_RW;
   - DNS: `nslookup atlantica.pt` deu timeout, porque o nslookup só pergunta ao 1.º servidor (192.168.10.1, desligado). `nslookup atlantica.pt 192.168.10.2` e `Resolve-DnsName atlantica.pt` (resolvedor do Windows, que passa ao 2.º servidor) responderam .1 e .2.
4. **Recuperar:** no LIS-SRV02, com o DC01 ainda desligado, `Set-ADUser rui.costa -Description "Alterado no LIS-SRV02 com o LIS-SRV01 desligado"` (whenChanged 16:50:31). Religado o LIS-SRV01, `Get-ADUser rui.costa -Server LIS-SRV01` mostra a descrição nova e `repadmin /replsummary` dá 0/5 falhas nos dois sentidos (largest delta 11m58s = o tempo em que o DC01 esteve desligado).

Nota: este teste só passa a GPO porque o SYSVOL foi reparado no P07; antes disso o LIS-SRV02 não tinha a U_Bloquear_CMD.

Perguntas do guião para o relatório (respostas a escrever pelo Pedro):
- Como provam que não foram credenciais em cache? (ver `klist`, primeiro login do rui.costa)
- O que falharia se o DC02 não tivesse DNS? (ver o timeout do nslookup no .1)
- E se o DC01 nunca voltasse: o que fariam às FSMO? (ver Tarefa 8)

Evidências: `LIS-PC001-Desafio-1` a `-7`, `LIS-SRV01-Desafio-2-shutdown.png`, `LIS-SRV02-Desafio-8` e `-9`.

## O que falta na Fase 1

- [x] Snapshots conjuntos `LIS-SRV01-T7-dois-DCs` e `LIS-SRV02-T7-dois-DCs`
- [x] Tarefa 8 · Funções FSMO (consultar e transferir o PDC Emulator)
- [x] Tarefa 9 · OUs, grupos AGDLP e utilizadores
- [x] Tarefa 10 · GPO U_Bloquear_CMD (verificada no LIS-PC001)
- [x] Tarefa 11 · LIS-PC001 no domínio
- [x] Tarefa 12 · Internet, WAC e RSAT
- [x] Desafio final · desligar um DC e provar que o domínio continua a funcionar
- [ ] Snapshots conjuntos `Lab1-final` (LIS-SRV01, LIS-SRV02, LIS-PC001)
