# Arquitetura e decisões

## Cenário

A **Atlântica Logística, Lda.** é uma empresa fictícia de transportes com sede em Lisboa e três filiais: Norte (Porto), Sul (Faro) e Leste (Évora). A sede concentra a identidade, o endereçamento e os ficheiros; a filial do Porto tem um controlador de domínio próprio; Faro e Évora existem como sites e sub-redes no AD.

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
| D2 | LIS-SRV02, POR-SRV01 e LIS-SRV03 em Server Core | Desktop Experience | Menos componentes, menos atualizações, menor superfície de ataque e menos RAM. A escolha é definitiva desde o 2016. |
| D3 | LIS-SRV01 com Desktop Experience | Server Core | Facilita as consolas gráficas nas primeiras fases; a gestão diária passa para o LIS-PC001 (RSAT e WAC). |
| D4 | Dois DCs na sede, ambos com DNS e catálogo global | Um só DC | O domínio continua a funcionar se um DC falhar (provado no desafio final do Lab 1). |
| D5 | DNS cruzado: cada DC aponta primeiro para o parceiro e depois para 127.0.0.1 | Só 127.0.0.1 | Evita que um DC fique isolado a resolver só para si depois de um arranque. |
| D6 | Grupos segundo AGDLP | Permissões diretas a utilizadores | Quem entra ou sai de um departamento muda só o grupo global; o recurso nunca é tocado. |
| D7 | OPNsense como ATL-FW01 | RRAS em Windows Server | Firewall com regras entre sites, acesso à internet controlado, relay DHCP. Substitui a placa NAT temporária do Lab 1. |
| D8 | DHCP e DNS nos servidores Windows, não no OPNsense | DHCP no OPNsense | DHCP com failover e DNS integrado no AD são requisitos avaliados. |
| D9 | Contas administrativas separadas por nível: `marta.lopes` (dia a dia), `adm1-marta.lopes` (servidores), `adm0-marta.lopes` (DCs, em Protected Users) | Uma conta por pessoa | Modelo de níveis da Aula 2: as credenciais nunca descem de nível, e a conta do dia a dia (email, browser) nunca tem privilégios de administração. |
| D10 | Um DC só no Porto; Faro e Évora só como sites | Um DC por filial | Uma filial chega para provar a replicação entre sites e poupa RAM no anfitrião (32 GB). |
| D11 | Nomes neutros `<site>-<tipo>-<número>` (LIS-SRV01, LIS-PC001, ATL-FW01) | Nomes por função (DC01, FS01) | Indicação do professor: o nome não deve revelar o que atacar. A função fica na documentação e no campo Description do AD. Limite assumido: os DCs continuam visíveis pelos registos SRV do DNS. |
| D12 | Floresta parceira `lusofrota.pt` (LUF-SRV01) com confiança de floresta bidirecional e autenticação seletiva do lado `atlantica.pt` | Contas da parceira criadas no nosso domínio | A Lusofrota gere as próprias contas; nós só autorizamos onde podem entrar (Allowed to Authenticate). A floresta continua a ser a fronteira de segurança. |
