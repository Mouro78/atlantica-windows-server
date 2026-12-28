# Diário · Lab 4 (DNS e servidor de ficheiros) · 28 dez 2026

Notas de trabalho para o Pedro usar no relatório (não é texto final).

## DNS (T2–T4) · LIS-SRV01 / LIS-SRV02
- atlantica.pt (âmbito Domain) e 10.168.192.in-addr.arpa (âmbito Forest), integradas no AD, atualizações só seguras.
- PTR de .1, .2 e .100; aging 7+7 dias nas duas zonas; scavenging ligado só no LIS-SRV01 (um servidor chega).
- dcdiag: Connectivity e DNS passed.

## LIS-SRV03 (T5–T8)
- WS 2025 Standard Eval com GUI (D13), 2 vCPU, 2 GB, disco 60 GB + disco de dados 20 GB.
- 192.168.10.5, GW .254, DNS .1/.2, fuso GMT Standard Time, no domínio na OU Servidores.
- O leitor de CD tinha a letra D: → passou para Z:; disco 1 RAW → GPT, NTFS, rótulo Dados, cluster 4 KB.
- D:\Dados sem herança (SYSTEM e Administrators F, Authenticated Users RX); pastas Direcao, Operacoes, Financeiro, Comercial com DL_Partilha_<Dep>_RW (M) e _RO (RX, exceto Direção).
- Partilha \\LIS-SRV03\Dados: Administrators Full, Authenticated Users Change, ABE.
- Teste marta.lopes: vê só Operacoes, escreve lá, sem acesso às outras.

## FSRM (T10–T11)
- Quota hard 100 MB em D:\Dados\Operacoes, aviso aos 85 % (evento 12325 "90 % da quota").
- Filtro ativo "Audio and Video Files" em Operacoes; filtro passivo "Alarme ransomware" (*.locky, *.encrypted, *DECRYPT*, *RECOVER*FILES*) em D:\Dados.
- marta: 90 MB ok; +30 MB "not enough space"; aula.mp4 Access denied; LEIA_DECRYPT_FILES.txt grava → evento 8215 Error no servidor.
- Quota passou a soft e voltou a hard; ficheiros de teste apagados.

## SMB e VSS (T12–T13)
- SMB1 desligado; partilha Dados com EncryptData True (a configuração global continua False: cifra só onde é precisa).
- Get-SmbConnection no cliente exige administrador (Access denied como marta) → prova da cifra feita no servidor.
- vssadmin: armazenamento 10 % em D:, cópia sombra às 22:06:20 (ClientAccessible).
- marta apagou relatorio.txt e recuperou-o sozinha pelas Previous Versions da pasta Operacoes.

## Por fazer
- T9: GPO U_Unidades (P: por GPP com item-level targeting).
- Teste joana.reis (escreve em Direcao, lê o resto).
