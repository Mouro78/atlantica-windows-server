# 00 · Anfitrião (VMware Workstation Pro)

No VMware as VMs criam-se no assistente, por isso esta pasta tem os passos em vez de scripts. Corresponde às Tarefas 1, 2, 3, 6 e 11 do Laboratório 1.

## 1. Preparar o anfitrião

- Ativar a virtualização AMD-V (SVM) no firmware do PC.
- Instalar o VMware Workstation Pro (gratuito, registo na Broadcom).
- Descarregar as ISO de avaliação: Windows Server 2025 (180 dias), Windows 11 Enterprise (90 dias) e OPNsense.

## 2. Redes (LAN Segments)

Em qualquer VM: **VM › Settings › Network Adapter › LAN Segment › LAN Segments… › Add**.

| Nome | Uso |
| --- | --- |
| LAN | Sede, 192.168.10.0/24 |
| LAN-PORTO | Filial do Porto, 192.168.20.0/24 |

## 3. Criar cada VM

**File › New Virtual Machine › Custom**, e depois:

| VM | Sistema convidado | RAM | vCPU | Disco | Rede |
| --- | --- | --- | --- | --- | --- |
| DC01 | Windows Server 2025 | 4 GB | 2 | 80 GB | LAN |
| DC02 | Windows Server 2025 | 2 GB | 2 | 60 GB | LAN |
| PC01 | Windows 11 x64 | 4 GB | 2 | 80 GB | LAN |

Em todas: **Options › Advanced › Firmware type: UEFI** com **Secure Boot** ativo.

No PC01, o Windows 11 exige TPM: **Options › Access Control › Encrypt** e depois **Hardware › Add › Trusted Platform Module**.

## 4. Instalação do Windows Server

- DC01: **Windows Server 2025 Standard Evaluation (Desktop Experience)**.
- DC02: **Windows Server 2025 Standard Evaluation**, sem "(Desktop Experience)" = Server Core. Não se converte depois.
- Instalação **Custom**, disco vazio, password forte para o Administrator.

## 5. Snapshots

Um por tarefa, com o nome da tarefa: `DC01-T4-base`, `DC01-T5-floresta`, `DC01-T7`, `DC02-T7`, `PC01-T11-dominio`, `Lab1-final`.
Nos DCs, repor sempre os snapshots de todos em conjunto.
