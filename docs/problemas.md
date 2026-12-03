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
