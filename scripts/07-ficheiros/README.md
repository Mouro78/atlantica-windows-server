# 07-ficheiros

Fase 5 · Lab 4 T6–T13 · LIS-SRV03 (192.168.10.5), partilha Dados com AGDLP e ABE, quotas e filtros FSRM, SMB cifrado e VSS.

| Script | Onde | Tarefa |
|---|---|---|
| 01-T6-LIS-SRV03-rede-dominio.ps1 | LIS-SRV03 (Administrator local) | IP .5, DNS nos DCs, fuso, domínio na OU Servidores |
| 02-T7-T8-disco-partilha.ps1 | LIS-SRV03 (ATLANTICA\Administrator) | D: GPT/NTFS 4 KB, pastas por departamento, NTFS por DL_, partilha Dados com ABE |
| 03-T8-teste-utilizador.ps1 | LIS-PC001 como marta.lopes / tiago.neves / joana.reis | o que cada um vê e pode escrever |
| 04-T10-T11-FSRM-quotas-filtros.ps1 | LIS-SRV03 | quota 100 MB (aviso 85 %), filtro ativo vídeo, filtro passivo ransomware |
| 05-T10-T11-teste-marta.ps1 | LIS-PC001 como marta.lopes | 90 MB ok, +30 MB recusado, .mp4 recusado, nota de resgate grava |
| 06-T10-T11-eventos-limpeza.ps1 | LIS-SRV03 | eventos SRMSVC, hard → soft → hard, limpeza |
| 07-T12-T13-SMB-VSS.ps1 | LIS-SRV03 | SMB1 off, partilha cifrada, cópia sombra |
| 08-T12-T13-teste-marta.ps1 | LIS-PC001 como marta.lopes | `antes` (cria relatorio.txt) / `depois` (Encrypted True, apaga) |

Ordem: 01 → 02 → 03 → 04 → 05 → 06 → 08 antes → 07 → 08 depois → Previous Versions.
Pasta de teste das quotas e filtros: Operacoes (no guião: Docentes).
