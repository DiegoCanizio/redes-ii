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
