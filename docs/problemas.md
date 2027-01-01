# Registo de problemas

Cada problema encontrado é registado aqui no momento em que acontece. Este registo alimenta a secção de dificuldades do relatório (10% da avaliação).

Formato: **problema → diagnóstico → causa → solução**, com o servidor identificado e os comandos usados.

## Modelo

### P00 · Título curto

- **Data e máquina:** AAAA-MM-DD · DC0X
- **Problema:** o que se observou (mensagem de erro exata).
- **Diagnóstico:** comandos usados e o que mostraram.
- **Causa:** a razão encontrada.
- **Solução:** o que se fez e como se confirmou que ficou resolvido.
- **Evidência:** `evidencias/faseX/ficheiro`

---

<!-- Novos problemas a partir daqui, o mais recente em cima. -->

### P14 · Replicação SRV02 → SRV01 com erro 8524 logo após o arranque

- **Data e máquina:** 2027-01-01 · LIS-SRV01, LIS-SRV02
- **Problema:** `repadmin /replsummary` no LIS-SRV02 mostrou 1 falha em 5 na replicação do LIS-SRV02 para o LIS-SRV01, com o erro `(8524) The DSA operation is unable to proceed because of a DNS lookup failure` e um *largest delta* de 21 h.
- **Diagnóstico:** no LIS-SRV01, `Resolve-DnsName LIS-SRV02.atlantica.pt` devolveu 192.168.10.2, ou seja, o DNS já resolvia.
- **Causa:** as VMs tinham estado desligadas durante a noite. Ao arrancar, o LIS-SRV01 tentou replicar antes de o DNS e o LIS-SRV02 estarem prontos, e essa tentativa falhada ficou registada até ao ciclo seguinte.
- **Solução:** `repadmin /syncall /AdeP` no LIS-SRV02 forçou a replicação das 5 partições, sem erros. Um novo `repadmin /replsummary` mostrou 0 falhas nos dois sentidos.
- **Evidência:** `evidencias/fase1-lab1/LIS-SRV02-relatorio-replsummary-8524-apos-arranque.png`, `LIS-SRV01-relatorio-Resolve-DnsName-SRV02.png`, `LIS-SRV02-relatorio-syncall-sem-erros.png`, `LIS-SRV02-relatorio-replsummary-0-falhas.png`


### P13 · Transcrições do JEA legíveis e graváveis por qualquer utilizador do domínio

- **Data e máquina:** 2026-12-31 · LIS-SRV01
- **Problema:** na auditoria da Tarefa 10 do Lab 3, a pasta `C:\ProgramData\JEAConfiguration\Transcripts` dava `ReadAndExecute` e `Write` a `BUILTIN\Users`.
- **Diagnóstico:** `(Get-Acl $t).Access` mostrou SYSTEM e Administrators com FullControl, mas também CREATOR OWNER e BUILTIN\Users, todos herdados de `C:\ProgramData`.
- **Causa:** o `New-PSSessionConfigurationFile` cria a pasta sem mudar as permissões, e ela herda as de `C:\ProgramData`. Num DC, `BUILTIN\Users` inclui Domain Users, portanto a própria sofia.costa, que está a ser auditada, podia ler e apagar as transcrições do que fez.
- **Solução:**
  ```powershell
  $t = 'C:\ProgramData\JEAConfiguration\Transcripts'
  icacls $t /inheritance:r /grant:r 'SYSTEM:(OI)(CI)F' 'BUILTIN\Administrators:(OI)(CI)F'
  icacls "$t\*" /reset /Q
  ```
  Confirmação: a ACL fica só com SYSTEM e Administrators (FullControl). As transcrições continuam a ser gravadas, porque a conta virtual do JEA é administradora. A correção ficou no `scripts/09-jea/01-T9-JEA-endpoint-LIS-SRV01.ps1`.
- **Evidência:** `evidencias/fase4-dhcp-jea/LIS-SRV01-L3-T10-JEA-transcricoes-ACL-antes.png`, `LIS-SRV01-L3-T10-JEA-transcricoes-ACL-depois.png`

### P12 · LIS-PC001 em APIPA e WinRM com erro 0x80090350: DHCP dos dois DCs não autorizado depois do arranque

- **Data e máquina:** 2026-12-31 · LIS-SRV01, LIS-SRV02, LIS-PC001
- **Problema:** ao testar o JEA como sofia.costa, todas as ligações ao LIS-SRV01 falharam com "WinRM cannot process the request… error 0x80090350 … Negotiate authentication: An unknown security error occurred", incluindo a que devia dar só "Access is denied". O LIS-PC001 também estava sem internet.
- **Diagnóstico:** `ipconfig /all` no PC mostrou o APIPA 169.254.9.72, e `Test-NetConnection 192.168.10.1` falhou: sem rede para o DC, o Kerberos não funciona (a sofia só entrou no PC com credenciais em cache). No LIS-SRV01, o serviço DHCPServer estava Running, o failover em Normal e o âmbito Active, mas `(Get-DhcpServerSetting).IsAuthorized` devolvia False. O LIS-SRV02 também estava False. O relógio estava certo.
- **Causa:** depois de as VMs serem ligadas, o serviço DHCP arrancou nos dois DCs antes de o Active Directory local estar pronto a responder. Não conseguiu confirmar a autorização, ficou em silêncio e só volta a verificar ao fim de uma hora. É o mesmo mecanismo do P11, agora causado pelo arranque e não por replicação.
- **Solução:**
  ```powershell
  Restart-Service DHCPServer                                   # LIS-SRV01 -> IsAuthorized True
  Invoke-Command LIS-SRV02 { Restart-Service DHCPServer }      # LIS-SRV02 -> True
  sc.exe config DHCPServer start= delayed-auto                 # prevenção, nos dois DCs
  ```
  Depois, `ipconfig /renew` no LIS-PC001 voltou a dar 192.168.10.100 com gateway .254, e o teste JEA passou. Prevenção: com o arranque "Automatic (Delayed Start)", o DHCP só começa uns dois minutos depois, quando o AD já responde.
- **Evidência:** `evidencias/fase4-dhcp-jea/LIS-PC001-L3-T10-P12-erro-0x80090350.png`, `LIS-PC001-L3-T10-P12-APIPA.png`, `LIS-SRV01-L3-T10-P12-IsAuthorized-False.png`, `LIS-SRV01-L3-T10-P12-restart-delayed-auto.png`, `LIS-SRV01-L3-T10-P12-SRV02-IsAuthorized-True.png`, `LIS-PC001-L3-T10-P12-renew-100.png`

### P11 · No teste de falha do DHCP, o LIS-PC001 fica em APIPA (169.254.x.x) com o LIS-SRV02 em PartnerDown

- **Data e máquina:** 2026-12-28 · LIS-SRV02 (servidor DHCP parceiro), LIS-PC001 (cliente)
- **Problema:** na Tarefa 7 do Lab 3, com o LIS-SRV01 desligado e o failover já em `PartnerDown` no LIS-SRV02, o `ipconfig /renew` no LIS-PC001 deu timeout e o PC ficou com o endereço APIPA 169.254.9.72.
- **Diagnóstico:** o estado do failover estava correto (`Get-DhcpServerv4Failover` = PartnerDown). `Get-DhcpServerInDC` listava os dois servidores como autorizados, mas no próprio LIS-SRV02 `(Get-DhcpServerSetting).IsAuthorized` devolvia `False`.
- **Causa:** a autorização foi gravada no AD a partir do LIS-SRV01. O serviço DHCP do LIS-SRV02 foi reiniciado pelo script da T6 antes de essa alteração chegar ao AD do próprio LIS-SRV02. Ao arrancar, o serviço consultou o seu DC, não se encontrou autorizado e ficou calado (proteção contra servidores DHCP não autorizados). Só volta a verificar de hora a hora.
- **Solução:**
  ```powershell
  Restart-Service DHCPServer
  (Get-DhcpServerSetting).IsAuthorized   # True
  ```
  Depois disso o `ipconfig /renew` no LIS-PC001 obteve 192.168.10.100 com `DHCP Server 192.168.10.2` e concessão de 5 minutos (a MCLT, como previsto em PartnerDown). Prevenção: o script `scripts/05-dhcp/05-T6-failover-LIS-SRV02.ps1` passou a forçar a replicação (`repadmin /syncall LIS-SRV01 /AdeP`) antes de reiniciar o serviço e a mostrar o `IsAuthorized`.
- **Evidência:** `evidencias/fase4-dhcp-jea/LIS-PC001-L3-T7-2-P11-renew-timeout-PartnerDown.png`, `LIS-SRV02-L3-T7-P11-IsAuthorized-False.png`, `LIS-SRV02-L3-T7-P11-restart-IsAuthorized-True.png`, `LIS-PC001-L3-T7-3-DHCP-pelo-SRV02.png`

### P10 · OPNsense recusa a password do root na consola depois da instalação

- **Data e máquina:** 2026-12-27 · ATL-FW01
- **Problema:** depois de instalar o OPNsense 26.7 e reiniciar a partir do disco, o login na consola dava "Login incorrect" para `root`, tanto com a password definida no instalador como com a de origem (`opnsense`).
- **Diagnóstico:** o instalador tinha sido feito com o keymap Portuguese, mas o sistema instalado arranca com o teclado US. Uma das tentativas mostrou `^[[3~` no campo do login (a tecla Delete lida em US). Com teclados diferentes, os símbolos da password escritos na instalação não correspondem às mesmas teclas na consola.
- **Causa:** diferença de mapa de teclado entre o instalador (PT) e o sistema instalado (US).
- **Solução:** repor a password em modo single user (procedimento oficial do OPNsense, troubleshooting › password reset):
  1. Reiniciar e, no menu do FreeBSD, escolher **2 (Boot Single user)**; Enter na pergunta da shell.
  2. `fsck -y /` (o disco tinha ficado "not properly dismounted" por causa do reinício forçado).
  3. `/sbin/mount -o rw /`
  4. `opnsense-shell password` › `y` › nova password só com letras e números.
  5. `reboot`

  Nota: `passwd root` não serve no OPNsense, porque as contas são recriadas a partir da configuração (config.xml) no arranque. Confirmação: "The root user has been reset successfully." e login aceite a seguir.
- **Lição:** em consolas de VMs, usar passwords sem símbolos dependentes do teclado (o comprimento compensa) ou confirmar o keymap antes de as definir.
- **Evidência:** `evidencias/fase2-opnsense-porto/ATL-FW01-P10-reposicao-root-single-user.png`

### P09 · DCs desligam-se sozinhos cerca de uma vez por hora

- **Data e máquina:** 2026-12-27 · LIS-SRV01 e LIS-SRV02
- **Problema:** os dois DCs apareciam desligados sem ninguém os ter desligado (por exemplo, às 16h encontrei-os ambos off). Durante a sessão, voltavam a desligar-se passado algum tempo.
- **Diagnóstico:**
  - Os eventos de encerramento do sistema (ID 1074) no LIS-SRV01 mostraram, às 12:16:14: *"The process C:\WINDOWS\system32\wlms\wlms.exe has initiated the shutdown… The license period for this installation of Windows has expired."* Os outros eventos (vmtoolsd.exe) correspondiam a encerramentos feitos por mim no VMware ("Shut Down Guest").
  - `slmgr /dlv` mostrou `ServerStandardEval`, `TIMEBASED_EVAL`, **License Status: Notification**, **0xC004F009 (grace time expired)** e "Remaining Windows rearm count: 1".
  - No LIS-PC001, `slmgr /dlv` mostrou **Licensed**, com 90 dias de avaliação: o Windows 11 ativou-se quando teve internet pela placa NAT (T12).
- **Causa:** a avaliação do Windows Server 2025 tem de ser ativada pela internet nos primeiros 10 dias. Os DCs estão numa LAN isolada (sem internet), por isso a ativação nunca aconteceu, o período de graça expirou e o serviço de licenciamento (wlms) passou a desligar o servidor a cada hora.
- **Solução:** reiniciar o período de graça com o único rearm disponível, um DC de cada vez para o domínio nunca ficar sem DC:
  ```powershell
  slmgr /rearm        # no Server Core: cscript //nologo C:\Windows\System32\slmgr.vbs /rearm
  Restart-Computer
  ```
  Confirmação: `slmgr /dlv` passou a mostrar **License Status: Initial grace period**, "Time remaining: 14398 minute(s) (10 day(s))" e "Remaining Windows rearm count: 0". Como já não havia mais rearms, a solução definitiva veio no mesmo dia, depois de instalar o ATL-FW01: com a LAN já com saída para a internet (`Test-NetConnection 1.1.1.1 -Port 443` = True a partir da 192.168.10.1), `slmgr /ato` (no Core, `cscript //nologo C:\Windows\System32\slmgr.vbs /ato`) devolveu "Product activated successfully", e `slmgr /dlv` passou a **License Status: Licensed**, "Timebased activation expiration: 259200 minute(s) (180 day(s))".
- **Lição:** numa LAN de laboratório sem internet, verificar o estado da licença (`slmgr /dlv`) logo na instalação, e não deixar passar os 10 dias.
- **Evidência:** `evidencias/fase1-lab1/LIS-SRV01-P09-slmgr-grace-expirado.png`, `evidencias/fase1-lab1/LIS-SRV01-P09-evento-1074-wlms-e-rearm.png`, `evidencias/fase1-lab1/LIS-SRV01-P09-rearm-grace-10dias.png`, `evidencias/fase1-lab1/LIS-SRV02-P09-rearm-grace-10dias.png`, `evidencias/fase1-lab1/LIS-PC001-P09-slmgr-licenciado.png`, `evidencias/fase1-lab1/LIS-SRV01-P09-slmgr-ato-ativado.png`, `evidencias/fase1-lab1/LIS-SRV02-P09-slmgr-ato-licenciado-180dias.png`

### P08 · RSAT do Active Directory não instala (0x800700B7)

- **Data e máquina:** 2026-12-27 · LIS-PC001
- **Problema:** no script 08, `Add-WindowsCapability` falhou na primeira RSAT com "Cannot create a file when that file already exists" (COMException, `Microsoft.Dism.Commands.AddWindowsCapabilityCommand`). As outras três instalaram-se.
- **Diagnóstico:** `Get-WindowsCapability -Online -Name Rsat* | Where-Object Name -match 'ActiveDirectory|GroupPolicy|Dns|ServerManager'` → `Rsat.ActiveDirectory.DS-LDS.Tools` **NotPresent**, as restantes **Installed**.
- **Causa provável:** conflito momentâneo no serviço de componentes (o PC acabava de arrancar de um snapshot e o Windows Update estaria a trabalhar ao mesmo tempo). Não foi preciso reiniciar.
- **Solução:** `Add-WindowsCapability -Online -Name 'Rsat.ActiveDirectory.DS-LDS.Tools~~~~0.0.1.0'` → `Online : True`, `RestartNeeded : False`. O script 08 passou a tentar outra vez ao fim de 30 s e a mostrar o estado final das 4 RSAT.
- **Evidência:** `evidencias/fase1-lab1/LIS-PC001-T12-2-internet-ok-erro-RSAT.png`, `LIS-PC001-T12-4-estado-RSAT.png`, `LIS-PC001-T12-5-RSAT-AD-instalada.png`

### P07 · Falha de energia: LIS-PC001 não arranca e SYSVOL bloqueado nos dois DCs

- **Data e máquina:** 2026-12-13 a 2026-12-17 · LIS-PC001, LIS-SRV01, LIS-SRV02 (anfitrião sem energia)
- **Problema:**
  1. Durante a Tarefa 12, a meio da instalação das RSAT, houve uma falha de energia no PC anfitrião. O LIS-PC001 entrou em ciclo "Automatic Repair couldn't repair your PC".
  2. Nos DCs, `repadmin /replsummary` estava sem falhas, mas `dcdiag /q` falhou em **DFSREvent**, **KccEvent** e **SystemLog** (evento 98: "Volume C: needs to be taken offline to perform a Full Chkdsk").
- **Diagnóstico:**
  - KccEvent (21:41): o LIS-SRV01 tentou resolver o LIS-SRV02 antes de este ter o DNS ativo. Passageiro: a replicação AD recuperou sozinha.
  - Eventos DFSR no LIS-SRV01: 5002 (parceiro inacessível) seguido de 5004 (ligação restabelecida) e **4612** ("initialized SYSVOL … waiting to perform initial replication … with its partner LIS-SRV02").
  - `Get-CimInstance -Namespace root\microsoftdfs -ClassName DfsrReplicatedFolderInfo` → **State 2 (initial sync) nos dois DCs**: cada um esperava pelo outro.
  - `Get-ChildItem C:\Windows\SYSVOL\domain\Policies`: o LIS-SRV01 tinha 3 GPO, o LIS-SRV02 só 2. Faltava `{22A71626…}` = **U_Bloquear_CMD** (`Get-GPO U_Bloquear_CMD`), criada a 3 dez. O SYSVOL **já não replicava do SRV01 para o SRV02 antes do corte**; a falha de energia tornou o problema visível.
  - `Repair-Volume -DriveLetter C -Scan` falhou ("snapshot error … Run an offline scan and fix").
- **Causa:** encerramento abrupto das VMs (sem UPS no anfitrião), sobre um SYSVOL que já estava dessincronizado. Depois do corte, o DFSR reinicializou o SYSVOL nos dois DCs e nenhum tinha um parceiro em estado Normal para fazer a sincronização inicial.
- **Solução:**
  1. LIS-PC001: reposto o snapshot `LIS-PC001-T11-dominio`; Tarefa 12 repetida (a placa NAT foi acrescentada de novo).
  2. Snapshots dos dois DCs antes de mexer (`LIS-SRV0x-P07-antes-sysvol`).
  3. Disco do LIS-SRV01: `chkdsk C: /f` agendado + reinício → `Repair-Volume -Scan` = **NoErrorsFound**.
  4. Sincronização **autoritativa** do SYSVOL a partir do LIS-SRV01 (tem a cópia completa) e não autoritativa no LIS-SRV02, com `scripts/99-reparacao/01-SYSVOL-autoritativo.ps1` (`msDFSR-Enabled`/`msDFSR-Options` com `Set-ADObject`). Eventos: **4114** nos dois (SYSVOL desligado), **4602** no SRV01 (autoritativo), estado final **4 (Normal)** nos dois.
  5. Confirmação: `net share` com SYSVOL e NETLOGON; `dcdiag /test:sysvolcheck /test:advertising /test:frssysvol` passed; `repadmin /replsummary` 0 falhas.
- **Lições:** snapshot antes de cada instalação longa; verificar o SYSVOL (e não só o `repadmin`) depois de promover um DC e depois de criar GPO; numa empresa, UPS nos servidores.
- **Evidência:** `evidencias/fase1-lab1/LIS-PC001-T12-P07-automatic-repair.png`, `LIS-SRV01-P07-dcdiag-apos-falha-energia.png`, `LIS-SRV01-P07-eventos-DFSR.png`, `LIS-SRV01-P07-DFSR-4612.png`, `LIS-SRV01-P07-DFSR-estado-2-nos-dois.png`, `LIS-SRV01-P07-Policies-SRV01-vs-SRV02.png`, `LIS-SRV01-P07-GPO-id-e-repair-volume.png`, `LIS-SRV01-P07-chkdsk-NoErrorsFound.png`, `LIS-SRV01-P07-sysvol-passo2-4114.png`, `LIS-SRV02-P07-sysvol-passo2-4114.png`, `LIS-SRV01-P07-sysvol-passo3-4602.png`, `LIS-SRV01-P07-sysvol-estado-final-4.png`, `LIS-SRV01-P07-dcdiag-replsummary-depois.png`, `LIS-SRV02-P07-Policies-depois.png` (3 GPO no SRV02, incluindo a U_Bloquear_CMD)

### P06 · Add-Computer falha com "The specified domain either does not exist or could not be contacted"

- **Data e máquina:** 2026-12-10 · LIS-PC001
- **Problema:** o script `07-LIS-PC001-dominio.ps1` configurou o IP 192.168.10.3, mas o `Add-Computer` falhou: "Computer 'DESKTOP-1MNAPOB' failed to join domain 'atlantica.pt' from its current workgroup 'WORKGROUP' with following error message: The specified domain either does not exist or could not be contacted." O output mostrava o IP em `AddressState : Tentative`.
- **Diagnóstico (rede → DNS → AD):**
  - `Get-NetIPAddress -InterfaceAlias Ethernet0 -AddressFamily IPv4` → `Preferred` (o estado Tentative era só a deteção de IP duplicado nos primeiros segundos).
  - `ping 192.168.10.1` → "Reply from 192.168.10.3: Destination host unreachable": a resposta vem do próprio PC, ou seja, o pedido ARP não teve resposta (falha na camada 2, não firewall, que daria "Request timed out").
  - Verificação no VMware: o LIS-SRV01 estava desligado.
- **Causa:** sem nenhum DC ligado não há servidor DNS para resolver `_ldap._tcp.dc._msdcs.atlantica.pt`, por isso o cliente não encontra o domínio. Agravante: o script tentou aderir enquanto o IP ainda estava em Tentative.
- **Solução:** ligar o LIS-SRV01 e o LIS-SRV02, confirmar `ping` e `Resolve-DnsName _ldap._tcp.dc._msdcs.atlantica.pt -Type SRV`, e repetir só `Add-Computer -DomainName atlantica.pt -NewName LIS-PC001 -Credential ATLANTICA\Administrator -Restart`. Correr o script inteiro de novo deu "Instance MSFT_NetIPAddress already exists" (o IP já existia). O script foi corrigido: só cria o IP se não existir, espera pelo estado `Preferred` e valida o registo SRV antes de aderir.
- **Evidência:** `evidencias/fase1-lab1/LIS-PC001-T11-P06-dominio-nao-contactavel.txt`, `evidencias/fase1-lab1/LIS-SRV01-T11-2-PC001-OU-Lisboa.png`

### P05 · Erro OOBELOCAL ao criar a conta local na instalação do Windows 11

- **Data e máquina:** 2026-12-10 · LIS-PC001
- **Problema:** na configuração inicial (OOBE), sem internet (LAN Segment), depois de "I don't have internet" › "Continue with limited setup", apareceu "Something went wrong — But you can try again. OOBELOCAL".
- **Diagnóstico:** erro conhecido do OOBE do Windows 11 ao criar contas locais; costuma ser transitório ou causado por nomes de conta reservados (`admin`, `administrator`, `user`).
- **Causa:** falha transitória do OOBE (a segunda tentativa funcionou com o mesmo procedimento).
- **Solução:** "Try again" → voltou o ecrã "Who's going to use this device?" e foi criada a conta `localadmin`. Alternativa, se repetisse: Shift+F10 › `start ms-cxh:localonly`.
- **Evidência:** `evidencias/fase1-lab1/LIS-PC001-T11-P05-OOBELOCAL.png`, `evidencias/fase1-lab1/LIS-PC001-T11-P05-conta-local-depois.png`

### P04 · Horas das evidências desfasadas 8 horas (fuso horário do Pacífico)

- **Data e máquina:** 2026-12-03 · LIS-SRV01 e LIS-SRV02
- **Problema:** a GPO U_Bloquear_CMD ficou com `CreationTime 03/12/2026 15:09`, quando em Lisboa eram 23:09. As horas nos logs e nas evidências não batiam com a hora real.
- **Diagnóstico:**
  - `Get-TimeZone` → `Pacific Standard Time (UTC-08:00)`.
  - `Get-Date` → 15:11, que em UTC-8 corresponde às 23:11 UTC, a hora certa de Lisboa. O relógio estava certo; só o fuso estava errado.
  - `w32tm /query /status` → `Source: Local CMOS Clock`, `Stratum 1`. O LIS-SRV01, que é o PDC Emulator, usa o relógio local como referência: sem internet, não há fonte NTP externa.
- **Causa:** o Windows Server instala-se com o fuso `Pacific Standard Time` por omissão, e na instalação não se escolheu Lisboa. O Kerberos usa UTC, por isso o AD funcionava; o erro afetava só a leitura das horas.
- **Solução:**
  ```powershell
  Set-TimeZone -Id "GMT Standard Time"   # em cada máquina
  Get-TimeZone; Get-Date
  ```
  O fuso ficou também nos scripts de base (`Config.psd1` → `TimeZone`), para as próximas VMs. Quando o ATL-FW01 der acesso à internet, o PDC (LIS-SRV01) passa a sincronizar com NTP externo (`w32tm /config /manualpeerlist:pool.ntp.org /syncfromflags:manual /reliable:yes /update`).
- **Evidência:** `evidencias/fase1-lab1/LIS-SRV01-P04-fuso-horario-antes.png`, `evidencias/fase1-lab1/LIS-SRV01-P04-fuso-horario-depois.png`, `evidencias/fase1-lab1/LIS-SRV02-P04-fuso-horario-depois.png`

### P03 · VMware Tools não ficam instaladas no Server Core

- **Data e máquina:** 2026-11-28 a 2026-11-30 · LIS-SRV02
- **Problema:** sem VMware Tools não é possível colar comandos na consola do Server Core. A instalação silenciosa (`D:\setup.exe /s /v"/qn REBOOT=R"`) devolvia o prompt de imediato e `Get-Service VMTools` respondia "Cannot find any service with service name 'VMTools'". Numa das tentativas abriu-se a janela "Windows Server Setup – An unknown command-line option [/s] was specified".
- **Diagnóstico:**
  - `Get-Process setup*,msiexec` mostrou o instalador a correr na primeira tentativa, mas a VM foi desligada antes de terminar.
  - `dir D:\` confirmou o conteúdo do CD (`VMwareToolsUpgrader.exe`, `setup.exe`).
  - A janela "Windows Server Setup" mostrou que o `setup.exe` executado era o do ISO do Windows Server e não o das Tools.
- **Causa:** três fatores somados: (1) sem `-Wait`, não se sabe quando a instalação termina, e desligar a VM a meio deixou-a incompleta; (2) um erro de escrita no parâmetro (`/v"qn` em vez de `/v"/qn`) fez o instalador terminar logo; (3) o VMware voltou a ligar o ISO do Windows Server à drive D:, que também tem um `setup.exe`.
- **Solução:** montar de novo o CD (VM › Install VMware Tools), confirmar o conteúdo da drive e correr a instalação à espera do fim:
  ```powershell
  Start-Process D:\setup.exe -ArgumentList '/s /v"/qn REBOOT=R"' -Wait
  Get-Service VMTools
  ```
  Confirmação: `VMTools` em estado `Running`. Lição: antes de correr um `setup.exe` a partir de um CD, confirmar qual o ISO montado (`Get-Volume | Where-Object DriveType -eq 'CD-ROM'`).
- **Evidência:** `evidencias/fase1-lab1/LIS-SRV02-T6-P03-setup-errado.png`, `evidencias/fase1-lab1/LIS-SRV02-T6-P03-vmtools-running.png`

### P02 · Add-Computer falha com "The user name or password is incorrect"

- **Data e máquina:** 2026-11-28 · LIS-SRV02
- **Problema:** ao juntar o LIS-SRV02 ao domínio, o `Add-Computer` falhou com "Computer 'WIN-E3S10C2CQVU' failed to join domain 'atlantica.pt' from its current workgroup 'WORKGROUP' with following error message: The user name or password is incorrect."
- **Diagnóstico:** a rede e o DNS estavam bem: `Test-NetConnection 192.168.10.1 -Port 389` deu `TcpTestSucceeded : True` e `nslookup atlantica.pt` devolveu 192.168.10.1. O erro era, por isso, de autenticação. Revendo o comando, a credencial indicada era `ATLANTICA\Administrador`.
- **Causa:** o nome da conta estava em português. Num Windows Server em inglês, a conta de administração do domínio chama-se `Administrator`, e uma conta inexistente dá o mesmo erro que uma palavra-passe errada (o Windows não distingue os dois casos, de propósito, para não revelar que contas existem).
- **Solução:** repetir com `Add-Computer -DomainName atlantica.pt -NewName LIS-SRV02 -Credential ATLANTICA\Administrator -Restart`. Confirmação: depois do reinício, o sconfig mostra `Domain: atlantica.pt` e `Computer name: LIS-SRV02`.
- **Evidência:** `evidencias/fase1-lab1/LIS-SRV02-T6-erro-credencial.png`, `evidencias/fase1-lab1/LIS-SRV02-T6-sconfig-dominio.png`

### P01 · nslookup responde "Server: UnKnown, Address ::1" depois da promoção

- **Data e máquina:** 2026-11-28 · LIS-SRV01
- **Problema:** depois de promover o LIS-SRV01 a primeiro DC da floresta `atlantica.pt`, o `nslookup atlantica.pt` dava "DNS request timed out", servidor "UnKnown" no endereço `::1` e nenhum endereço na resposta.
- **Diagnóstico:** `Get-DnsClientServerAddress -InterfaceAlias Ethernet0` mostrou IPv4 `{127.0.0.1}` e IPv6 `{::1}`. A promoção tinha substituído o DNS configurado na Tarefa 4 (192.168.10.1) pelos endereços de loopback, e o `nslookup` consulta primeiro o servidor IPv6. Não havia zona inversa para 192.168.10.0/24.
- **Causa:** (1) o assistente de promoção configura o cliente DNS para loopback IPv4 e IPv6; (2) sem zona inversa, o `nslookup` não consegue traduzir o IP do servidor DNS num nome ("UnKnown").
- **Solução:**
  ```powershell
  Set-DnsClientServerAddress -InterfaceAlias Ethernet0 -ServerAddresses 192.168.10.1,127.0.0.1
  netsh interface ipv6 delete dnsservers "Ethernet0" all
  Add-DnsServerPrimaryZone -NetworkId "192.168.10.0/24" -ReplicationScope Forest
  ipconfig /registerdns
  ```
  Confirmação: `nslookup atlantica.pt` responde `Server: LIS-SRV01.atlantica.pt` / `Address: 192.168.10.1`, e `Resolve-DnsName atlantica.pt` devolve o registo A 192.168.10.1. Os passos ficaram automatizados em `scripts/01-dominio/02b-LIS-SRV01-pos-promocao.ps1`.
- **Evidência:** `evidencias/fase1-lab1/LIS-SRV01-T5-P01-dns.txt`
