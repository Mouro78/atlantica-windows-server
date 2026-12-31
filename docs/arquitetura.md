# Arquitetura e decisões

## Cenário

A **Atlântica Logística, Lda.** é uma empresa fictícia de transportes com sede em Lisboa e três filiais: Norte (Porto), Sul (Faro) e Leste (Évora). A sede concentra a identidade, o endereçamento e os ficheiros; o Porto, Faro e Évora existem como sites e sub-redes no AD (o DC do Porto ficou como trabalho futuro).

## Domínio

| Item | Valor |
| --- | --- |
| Domínio DNS | `atlantica.pt` |
| NetBIOS | `ATLANTICA` |
| Caminho LDAP | `DC=atlantica,DC=pt` |
| UPN | `nome.apelido@atlantica.pt` |
| Nível funcional | Windows Server 2025 (floresta e domínio) |

Em produção usar-se-ia um subdomínio de um domínio registado (ex.: `ad.atlantica.pt`). No laboratório usa-se `atlantica.pt`, como indicado no programa.

## Decisões

Cada decisão tem o porquê. Esta lista cresce ao longo do projeto e alimenta a secção de arquitetura do relatório.

| # | Decisão | Alternativa considerada | Porquê |
| --- | --- | --- | --- |
| D1 | VMware Workstation Pro como hipervisor | Hyper-V | Escolha do autor; o programa aceita ambos. No VMware as placas chamam-se `Ethernet0`, como nos guiões. |
| D2 | LIS-SRV02 em Server Core | Desktop Experience | Menos componentes, menos atualizações, menor superfície de ataque e menos RAM. A escolha é definitiva desde o 2016. |
| D3 | LIS-SRV01 com Desktop Experience | Server Core | Facilita as consolas gráficas nas primeiras fases; a gestão diária passa para o LIS-PC001 (RSAT e WAC). |
| D4 | Dois DCs na sede, ambos com DNS e catálogo global | Um só DC | O domínio continua a funcionar se um DC falhar (provado no desafio final do Lab 1). |
| D5 | DNS cruzado: cada DC aponta primeiro para o parceiro e depois para 127.0.0.1 | Só 127.0.0.1 | Evita que um DC fique isolado a resolver só para si depois de um arranque. |
| D6 | Grupos segundo AGDLP | Permissões diretas a utilizadores | Quem entra ou sai de um departamento muda só o grupo global; o recurso nunca é tocado. |
| D7 | OPNsense como ATL-FW01 | RRAS em Windows Server | Firewall e gateway com acesso à internet controlado; substitui a placa NAT temporária do Lab 1. Regras entre sites e relay DHCP para o Porto ficam como trabalho futuro. |
| D8 | DHCP e DNS nos servidores Windows, não no OPNsense | DHCP no OPNsense | DHCP com failover e DNS integrado no AD são requisitos avaliados. |
| D9 | Contas administrativas separadas: `marta.lopes` (dia a dia) e `adm0-marta.lopes` (DCs, em Domain Admins e Protected Users) | Uma conta por pessoa | Modelo de níveis da Aula 2: a conta do dia a dia (email, browser) nunca tem privilégios de administração. O nível intermédio `adm1-` (servidores) fica como trabalho futuro. |
| D10 | Porto, Faro e Évora só como sites e sub-redes (sem DC) | Um DC por filial | Prova o desenho de sites e a localização do DC (nltest), poupa RAM no anfitrião (32 GB) e prazo. O DC do Porto fica como trabalho futuro. |
| D11 | Nomes neutros `<site>-<tipo>-<número>` (LIS-SRV01, LIS-PC001, ATL-FW01) | Nomes por função (DC01, FS01) | Indicação do professor: o nome não deve revelar o que atacar. A função fica na documentação e no campo Description do AD. Limite assumido: os DCs continuam visíveis pelos registos SRV do DNS. |
| D12 | Floresta parceira `lusofrota.pt` (LUF-SRV01) com confiança de floresta bidirecional e autenticação seletiva do lado `atlantica.pt` | Contas da parceira criadas no nosso domínio | A Lusofrota gere as próprias contas; nós só autorizamos onde podem entrar (Allowed to Authenticate). A floresta continua a ser a fronteira de segurança. **Não implementado (prazo): trabalho futuro.** |
| D13 | LIS-SRV03 com Desktop Experience | Server Core (D2) | Previous Versions, consola do FSRM e testes mais rápidos dentro do prazo; o servidor não é DC, por isso o risco é menor. |
| D14 | DHCP em failover Load Balance 50/50, MCLT 5 min, conta svc-dhcpdns para os registos DNS | Hot Standby; atualizações DNS com a conta de computador | Os dois DCs servem em simultâneo; a conta de serviço dedicada (OU ContasServico, sem grupos) evita que os registos fiquem presos a um DC. |
| D15 | Arranque "Automatic (Delayed Start)" do DHCP nos DCs | Arranque automático | O serviço só arranca depois de o AD responder, e não fica em IsAuthorized False (P12). |
| D16 | Partilha larga (Authenticated Users: Change) e controlo fino em NTFS com DL_; ABE; cifra SMB só na partilha Dados | Permissões finas na partilha; cifra global | Um só sítio para gerir permissões (NTFS); cada utilizador só vê o que pode abrir; a cifra fica onde estão os dados. |
| D17 | FSRM: quota hard 100 MB com aviso aos 85 %; filtro ativo de áudio/vídeo; filtro passivo "Alarme ransomware" | Só quotas | Controla o espaço e o tipo de ficheiros; o filtro passivo deteta nomes típicos de ransomware sem bloquear trabalho legítimo. |
| D18 | JEA_DHCP para o GG_Suporte com conta virtual, NoLanguage e transcrições só legíveis por administradores | Pôr o suporte em DHCP Administrators | O suporte faz só o que precisa; tudo fica registado e o rasto não pode ser apagado por quem é auditado (P13). |
