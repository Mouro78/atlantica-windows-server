# Diário · Lab 3 T9–T10 (JEA) · 31 dez 2026

Notas de trabalho para o relatório (não é texto final).

- Objetivo: o GG_Suporte (sofia.costa) vê o DHCP e reinicia-o no LIS-SRV01 sem ser administrador.
- Módulo `Atlantica-JEA` com a role capability `OperadorDHCP.psrc`:
  - ModulesToImport DhcpServer;
  - VisibleFunctions com os 4 Get-Dhcp* (são funções, não cmdlets);
  - VisibleCmdlets Get-Service e Restart-Service só com -Name DHCPServer (ValidateSet);
  - VisibleExternalCommands whoami.exe.
- Endpoint `JEA_DHCP` (`C:\JEA\JEA_DHCP.pssc`): RestrictedRemoteServer (NoLanguage), RunAsVirtualAccount, transcrições, só GG_Suporte.
- Antes do teste: P12 (PC em APIPA porque o DHCP dos dois DCs não estava autorizado após o arranque).
- Teste como sofia (LIS-PC001):
  - sem endpoint: Access denied;
  - whoami: winrm virtual users\winrm va_17_atlantica_sofia.costa;
  - concessões, failover e Restart-Service DHCPServer funcionam;
  - NTDS (ValidateSet), Stop-Computer (não reconhecido) e `$x = 1` (NoLanguage) recusados.
- Na sessão JEA o próprio Select-Object é restrito e o `;` não é aceite. A formatação tem de ser feita do lado do cliente.
- Auditoria: uma transcrição por comando, com Username sofia.costa, RunAs a conta virtual e o JEA_DHCP.
- Problema encontrado: a pasta das transcrições dava Read/Write a BUILTIN\Users (P13). Corrigido: só SYSTEM e Administrators.
- Atenção (para a fundamentação): num DC, a conta virtual tem direitos de Domain Admins, por isso a lista de comandos tem de ser mínima e os parâmetros limitados.
