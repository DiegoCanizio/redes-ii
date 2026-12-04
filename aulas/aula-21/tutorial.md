# Aula 21 — Sistema de e-mail integrado e TLS

**Tempo de referência:** 75 minutos · Redes de Computadores II · IFAC

## 1. Pré-diagnóstico da rede

No servidor e no cliente, execute e registre:

```bash
hostname
ip -br addr
ip route
ip -4 addr show dev lab0
```

No cliente:

```bash
ping -c 2 192.168.50.10
resolvectl status lab0
dig @192.168.50.10 empresa.test SOA  # ajuste ao domínio real
```

Confirme o IP do servidor (192.168.50.10/24), endereço do cliente recebido por DHCP, conectividade e resolução DNS. Se algum requisito anterior estiver indisponível, diagnostique antes de instalar ou alterar serviços. Não altere host0, a porta interna 22 do SSH ou a rota padrão.

## 2. Instalação e configuração
Reutilize BIND, Postfix e Dovecot. Verifique openssl. Valide DNS A/MX, SMTP, entrega e leitura antes de TLS. Confirme a configuração Maildir da Aula 20, inclusive mail_inbox_path no 2.4, e as seis mensagens originais. Gere certificado didático para o domínio real se não houver um válido; não sobrescreva chaves existentes. Se apenas um dos arquivos existir, investigue antes de continuar:
```bash
dominio=$(postconf -hx mydomain)
mailhost="mail.$dominio"
if sudo test ! -e /etc/ssl/private/rally-mail.key && sudo test ! -e /etc/ssl/certs/rally-mail.crt; then
    sudo openssl req -x509 -newkey rsa:2048 -nodes -days 30 -subj "/CN=$mailhost" -addext "subjectAltName=DNS:$mailhost" -keyout /etc/ssl/private/rally-mail.key -out /etc/ssl/certs/rally-mail.crt
fi
sudo chmod 600 /etc/ssl/private/rally-mail.key
sudo postconf -e 'smtpd_tls_cert_file = /etc/ssl/certs/rally-mail.crt'
sudo postconf -e 'smtpd_tls_key_file = /etc/ssl/private/rally-mail.key'
sudo postconf -e 'smtpd_tls_security_level = may'
sudo postfix check
sudo postfix reload
```
No Dovecot 2.3: ssl = required, ssl_cert = </etc/ssl/certs/rally-mail.crt, ssl_key = </etc/ssl/private/rally-mail.key, disable_plaintext_auth = yes. No 2.4: ssl = required, ssl_server_cert_file = /etc/ssl/certs/rally-mail.crt, ssl_server_key_file = /etc/ssl/private/rally-mail.key, auth_allow_cleartext = no. Aplique as diretivas em local efetivo após os includes, preservando Maildir e cabeçalhos de versão. Valide `sudo doveconf -n` antes de reiniciar. Copie somente o certificado público ao cliente como certificado-publico.crt, verificando o fingerprint por canal confiável.

## 3. Validação integrada
```bash
dominio=empresa.test  # substitua pelo domínio real
mailhost="mail.$dominio"
openssl s_client -crlf -starttls smtp -connect "$mailhost:25" -servername "$mailhost" -verify_hostname "$mailhost" -verify_return_error -CAfile certificado-publico.crt
openssl s_client -crlf -connect "$mailhost:993" -servername "$mailhost" -verify_hostname "$mailhost" -verify_return_error -CAfile certificado-publico.crt
openssl s_client -crlf -connect "$mailhost:995" -servername "$mailhost" -verify_hostname "$mailhost" -verify_return_error -CAfile certificado-publico.crt
```
Na sessão TLS, teste SMTP e IMAP usando comandos das aulas anteriores. Compare STARTTLS e TLS implícito. Teste POP3S em 995; os três testes são obrigatórios para o chamado. Encerre cada sessão antes de iniciar a próxima. Não envie credenciais se a verificação TLS falhar. Não ignore erros de certificado.

## 4. Testes e homologação

Registre, para cada teste, o comando, resultado esperado e observado:

- DNS, MX, SMTP e Maildir funcionais.
- Certificado confiável e nome verificado no SMTP/IMAPS/POP3S.
- Leitura por IMAP e POP3 protegidos; autenticação em claro não permitida. Seis mensagens originais confirmadas.

Só avance quando todos os requisitos aplicáveis estiverem funcionais e a homologação tiver sido confirmada. Não inicie a próxima etapa por conta própria.

## 5. Incidente integrado — INC-020/021

Após homologar ambas as aulas, aguarde autorização do professor para executar o [Chamado Técnico INC-020/021](Chamado%20T%C3%A9cnico%20INC-020-021.md). Preserve as mensagens originais e os requisitos de segurança. Não provoque falhas por conta própria.

## 6. Portfólio e entrega — Classroom 50

No seu repositório individual já associado ao Classroom 50, utilize:

```text
email/aula-21/
└── README.md
```

Inclua pré-diagnóstico, instalação/configuração (ou confirmação do estado anterior), resultados de homologação e o relatório do incidente: **Sintoma → Hipótese → Testes e evidências → Causa → Correção → Validação**. Inclua a tabela de rastreamento das seis mensagens e referencie a Aula 20. Registre versão TLS, identidade e fluxo completo; nunca inclua chave privada. Não inclua senhas, tokens, chaves privadas, dados de terceiros ou capturas com credenciais. Se não houve incidente por falta de tempo, registre que não foi aplicado, sem inventar resultados.

Na raiz do seu portfólio:

```bash
git status
git remote -v
git add email/aula-21/
git commit -m "Aula 21 - configuracao, homologacao e diagnostico"
git push
git status
```

Confirme que o commit está disponível no repositório individual do Classroom 50. Não envie ao repositório público da disciplina.
