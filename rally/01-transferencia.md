# 01/12 — FTP, SFTP e SCP (100 min)

Blocos [16](../aulas/aula-16/tutorial.md) e [17](../aulas/aula-17/tutorial.md). Objetivo: distinguir transporte, autenticação, autorização e confidencialidade.

| Min | Etapa |
|---|---|
| 0–10 | baseline e pacotes |
| 10–25 | FTP e configuração |
| 25–45 | transferência e controle/dados |
| 45–65 | SFTP/SCP e comparação |
| 65–90 | desafio de diagnóstico |
| 90–100 | portfólio |

## 1. Baseline
Nos dois containers: ip -br addr; ip route. No servidor: systemctl is-active ssh; ss -lntp. Não altere host0. Se FTP já estiver instalado, valide antes de mexer.

Servidor: sudo apt install vsftpd tcpdump. Cliente: lftp, openssh-client e tcpdump (solicite provisionamento caso necessário).

## 2. FTP
Crie ftpuser se ainda não existir: sudo adduser ftpuser. Use senha exclusiva de laboratório, nunca sua senha institucional. Faça backup de /etc/vsftpd.conf. Edite o arquivo existente e assegure uma única ocorrência de cada opção:

```conf
listen=YES
listen_ipv6=NO
listen_address=192.168.50.10
anonymous_enable=NO
local_enable=YES
write_enable=YES
chroot_local_user=YES
allow_writeable_chroot=YES
pasv_enable=YES
pasv_min_port=40000
pasv_max_port=40010
```
A configuração de chroot gravável é simplificação didática, não política de produção. Reinicie vsftpd; confirme ss -lntp e logs. Crie arquivo em /home/ftpuser com dono ftpuser. No cliente crie outro arquivo, abra lftp -u ftpuser ftp://192.168.50.10, execute ls, get, put. Em lftp compare set ftp:passive-mode false e true. Capture somente cabeçalhos: sudo tcpdump -i lab0 -nn 'tcp port 21 or portrange 40000-40010'. Não salve payload de autenticação.

## 3. SFTP e SCP
Cliente:
```bash
printf 'teste de transferencia\n' > teste.txt
scp teste.txt ftpuser@192.168.50.10:~/
sftp ftpuser@192.168.50.10
```
Na sessão: ls, put, get, bye. Capture em lab0 TCP/22 sem payload; compare porta, criptografia, conexão de dados e permissões. O professor indicará um diretório de teste.

## 4. Desafio
Somente após baseline funcional, o professor poderá introduzir alteração. Não tente reconstruir tudo. Registre operação que falha, operações que continuam funcionando, hipótese, evidências e correção mínima. Valide novamente upload/download.

## 5. Entrega
rally/01-transferencia/README.md, tabela FTP/SFTP/SCP, resultados de put/get, portas observadas e relatório do incidente, se aplicado. Não publique pcap contendo credenciais.
