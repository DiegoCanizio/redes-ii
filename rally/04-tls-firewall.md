# 04/12 — TLS e firewall local (150 min)

Blocos 21 e 22. **Não execute flush ruleset, não aplique política global DROP e não altere host0.**

| Min | Atividade |
|---|---|
| 0–25 | TLS e certificado |
| 25–60 | STARTTLS, IMAPS e validação |
| 60–80 | Netfilter, iptables e nftables |
| 80–125 | filtragem local em lab0 |
| 125–150 | diagnóstico e portfólio |

## TLS
Use certificado de laboratório com SAN DNS:mail.empresa.test, chave privada protegida e certificado público disponível no cliente. Consulte o [bloco 21](../aulas/aula-21/tutorial.md) para conceitos, mas valide a sintaxe do Dovecot conforme a versão instalada. Postfix: configure caminhos smtpd_tls_cert_file e smtpd_tls_key_file, smtpd_tls_security_level=may para STARTTLS didático; postfix check e reload. Dovecot: configure certificado/chave e exija TLS, conforme versão; doveconf -n, reinicie e confirme 993/995. Remova permissão de autenticação em claro. Não copie chave privada ao cliente.

No servidor, caso ainda não exista certificado didático adequado, gere um par específico (não sobrescreva certificado existente; use outros nomes se necessário):
```bash
sudo openssl req -x509 -newkey rsa:2048 -nodes -days 30 -subj '/CN=mail.empresa.test' -addext 'subjectAltName=DNS:mail.empresa.test' -keyout /etc/ssl/private/rally-mail.key -out /etc/ssl/certs/rally-mail.crt
sudo chmod 600 /etc/ssl/private/rally-mail.key
sudo postconf -e 'smtpd_tls_cert_file = /etc/ssl/certs/rally-mail.crt'
sudo postconf -e 'smtpd_tls_key_file = /etc/ssl/private/rally-mail.key'
sudo postconf -e 'smtpd_tls_security_level = may'
sudo postfix check
sudo postfix reload
```
Dovecot 2.3: ssl = required, ssl_cert = </etc/ssl/certs/rally-mail.crt, ssl_key = </etc/ssl/private/rally-mail.key, disable_plaintext_auth = yes.
Dovecot 2.4: ssl = required, ssl_server_cert_file = /etc/ssl/certs/rally-mail.crt, ssl_server_key_file = /etc/ssl/private/rally-mail.key, auth_allow_cleartext = no.
Valide sudo doveconf -n antes do restart e confira listeners. Transfira somente o certificado público para o cliente, com o nome certificado-publico.crt, e confira seu fingerprint por canal confiável.

No cliente:
```bash
openssl s_client -starttls smtp -connect 192.168.50.10:25 -servername mail.empresa.test -verify_hostname mail.empresa.test -verify_return_error -CAfile certificado-publico.crt
openssl s_client -connect 192.168.50.10:993 -servername mail.empresa.test -verify_hostname mail.empresa.test -verify_return_error -CAfile certificado-publico.crt
```
Compare TLS explícito e implícito.

## Firewall local
nftables é ferramenta principal; iptables representa interface histórica do Netfilter. Compare iptables --version, nft list ruleset e ss. Só execute com autorização e permissões homologadas.

No servidor, confirme HTTP ativo e acessível do cliente. Crie uma tabela exclusiva:
```bash
sudo nft add table inet rally_local
sudo nft 'add chain inet rally_local input { type filter hook input priority -10; policy accept; }'
sudo nft add rule inet rally_local input iifname lab0 ip saddr 192.168.50.0/24 tcp dport 80 counter drop
sudo nft list table inet rally_local
```
Cliente: curl --max-time 5 http://192.168.50.10; compare DNS e SSH. Servidor: ss -lntp; contadores da tabela. Remova exclusivamente sua tabela: sudo nft delete table inet rally_local. Confirme HTTP restaurado. Não persistir regra experimental. INPUT recebe tráfego local, OUTPUT gera tráfego local, FORWARD trata tráfego roteado. Não misture mudanças iptables e nftables.

Entrega: resultado TLS verificado, tabela de portas e serviço/filtragem, regra experimental e evidência de restauração.
