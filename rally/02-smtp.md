# 02/12 — Arquitetura de e-mail e Postfix (250 min)

Blocos [18](../aulas/aula-18/tutorial.md) e [19](../aulas/aula-19/tutorial.md). SMTP, MUA/MTA, MX, fila, entrega local e diagnóstico.

| Min | Atividade |
|---|---|
| 0–25 | baseline e dependências |
| 25–65 | arquitetura, DNS/MX e sessão SMTP |
| 65–110 | configuração e Maildir |
| 110–150 | entrega e logs |
| 150–190 | captura, fila e códigos |
| 190–235 | incidentes |
| 235–250 | portfólio |

## Rede e segurança
Somente empresa.test, sem relay externo. Postfix deve escutar loopback e 192.168.50.10, não host0. Pacotes: postfix, tcpdump, dnsutils, netcat-openbsd conforme necessidade. Crie usuários alice e bob de laboratório se ausentes, com senhas temporárias distintas. Verifique DNS interno com dig @192.168.50.10 empresa.test MX. Crie A de mail e MX conforme zona existente, incrementando serial e validando named-checkzone antes de reload.

## Configuração
Backup de /etc/postfix/main.cf. No servidor:
```bash
sudo postconf -e 'myhostname = mail.empresa.test'
sudo postconf -e 'mydomain = empresa.test'
sudo postconf -e 'myorigin = $mydomain'
sudo postconf -e 'inet_interfaces = 127.0.0.1, 192.168.50.10'
sudo postconf -e 'inet_protocols = ipv4'
sudo postconf -e 'mydestination = $myhostname, localhost.$mydomain, localhost, $mydomain'
sudo postconf -e 'mynetworks = 127.0.0.0/8'
sudo postconf -e 'smtpd_relay_restrictions = reject_unauth_destination'
sudo postconf -e 'home_mailbox = Maildir/'
sudo postfix check
sudo systemctl restart postfix
ss -lntp | grep ':25'
```
Não execute o script antigo de observação sem essas restrições. Confirme Maildir de bob após entrega.

Cliente: nc 192.168.50.10 25. Digite EHLO cli.empresa.test, MAIL FROM:<alice@empresa.test>, RCPT TO:<bob@empresa.test>, DATA, Subject: Teste local, linha em branco, texto fictício, ponto isolado e QUIT. Observe 220, 250, 354, 221. Para destinatários de diagnóstico, use RCPT, RSET e QUIT; não envie DATA a destinos que não sejam locais.

Servidor: postqueue -p; journalctl -u postfix --since '10 min ago'; sudo find /home/bob/Maildir -type f. Em algumas instalações, logs ficam também no journal geral ou /var/log/mail.log. Capture TCP/25 em lab0 apenas com dados fictícios.

## Entrega
Configuração relevante (sem segredo), diagrama MUA/MTA/caixa, DNS/MX, transcrição de códigos, evidência da entrega e relatório de incidente.
