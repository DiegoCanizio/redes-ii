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

## 2. Configuração do TLS — no servidor

### 2.1. Entenda o objetivo

Até a Aula 20, usamos SMTP, IMAP e POP3 em texto claro na rede isolada. Agora distinguiremos três propriedades: **criptografia** (proteção do tráfego), **identidade** (nome correto do servidor) e **confiança** (certificado aceito pelo cliente).

Um certificado contém a chave pública, a identidade e a validade. A chave privada permanece no servidor. O SAN (Subject Alternative Name) indica os nomes DNS válidos; o fingerprint permite identificar o certificado. Usaremos um certificado autoassinado didático, adequado ao domínio .test, sem depender de uma autoridade certificadora pública. A confiança será estabelecida explicitamente pelo cliente, após conferir o fingerprint.

### 2.2. Verificar a instalação e o armazenamento

```bash
openssl version
dovecot --version
sudo systemctl is-active postfix dovecot
sudo postconf home_mailbox
sudo doveconf -n | grep -E 'mail_driver|mail_path|mail_inbox_path|mail_location'
sudo doveadm mailbox status -u bob messages INBOX
sudo doveadm mailbox status -u alice messages INBOX
```

No Dovecot 2.4, preserve as três diretivas Maildir da Aula 20, inclusive mail_inbox_path = ~/Maildir. Confirme a entrega e a leitura das seis mensagens preparadas para o chamado integrado. Se algum requisito não funcionar, diagnostique antes de continuar.

### 2.3. Identificar o domínio real

```bash
dominio=$(postconf -hx mydomain)
mailhost="mail.$dominio"
echo "$dominio"
echo "$mailhost"
dig @192.168.50.10 "$dominio" MX +short
dig @192.168.50.10 "$mailhost" A +short
```

No ambiente padrão, espera-se empresa.test e mail.empresa.test; o MX indica mail.empresa.test e o A retorna 192.168.50.10. Se o domínio for empresa24.test ou outro domínio autorizado, utilize o nome efetivo em todos os passos. Não associe o domínio à numeração do container. As variáveis devem ser redefinidas se abrir outro terminal.

### 2.4. Verificar os certificados existentes

```bash
sudo ls -l /etc/ssl/certs/rally-mail.crt
sudo ls -l /etc/ssl/private/rally-mail.key
sudo postconf smtpd_tls_cert_file smtpd_tls_key_file smtpd_tls_security_level
sudo doveconf -n | grep -E 'ssl_server_cert_file|ssl_server_key_file|ssl_cert|ssl_key|^ssl ='
```

Exemplo encontrado no servidor de testes antes desta aula:

```text
ls: cannot access '/etc/ssl/certs/rally-mail.crt': No such file or directory
ls: cannot access '/etc/ssl/private/rally-mail.key': No such file or directory
smtpd_tls_cert_file = /etc/ssl/certs/ssl-cert-snakeoil.pem
smtpd_tls_key_file = /etc/ssl/private/ssl-cert-snakeoil.key
```

O Postfix utiliza os arquivos padrão snakeoil; não os exclua. A existência de um certificado não comprova que seu nome DNS é adequado. Se existir, inspecione o certificado padrão:

```bash
sudo openssl x509 -in /etc/ssl/certs/ssl-cert-snakeoil.pem -noout -subject -issuer -dates -ext subjectAltName
```

A ausência de linhas no filtro de doveconf -n não prova que o Dovecot não tenha certificado: valores padrão e dados sensíveis podem não aparecer. Consulte as diretivas de configuração sem exibir chaves privadas:

```bash
sudo grep -RnE '^[[:space:]]*(ssl|ssl_server_cert_file|ssl_server_key_file|ssl_cert|ssl_key)[[:space:]]*=' /etc/dovecot --include='*.conf'
```

Se sudo pedir senha, utilize a senha da conta autorizada do servidor. Ela não aparece durante a digitação. Falha de autenticação do sudo não é erro de TLS.

### 2.5. Decidir se é necessário gerar

| Situação | Ação |
|---|---|
| Ambos os arquivos rally-mail estão ausentes | Gerar o par conforme a próxima etapa. |
| Ambos existem | Validar antes de reutilizar. |
| Apenas um existe ou há links simbólicos | Parar e investigar com o professor. |
| Par inválido, vencido ou incompatível | Preservar os arquivos e planejar a substituição com o professor. |

Se os dois arquivos existem, execute:

```bash
sudo openssl x509 -in /etc/ssl/certs/rally-mail.crt -noout -subject -issuer -dates -ext subjectAltName
sudo openssl verify -purpose sslserver -verify_hostname "$mailhost" -CAfile /etc/ssl/certs/rally-mail.crt /etc/ssl/certs/rally-mail.crt
sudo openssl x509 -in /etc/ssl/certs/rally-mail.crt -noout -pubkey | sha256sum
sudo openssl pkey -in /etc/ssl/private/rally-mail.key -pubout | sha256sum
```

Confira o SAN DNS:mail.DOMINIO, as datas notBefore e notAfter e o retorno OK do verify. Os dois hashes de chave pública devem coincidir, e os comandos devem concluir sem erro. O verify utiliza o próprio certificado autoassinado como confiável neste laboratório; isso não implica confiança pública. Não prossiga com um par inválido.

### 2.6. Gerar o certificado didático

Execute somente se os dois arquivos rally-mail estiverem ausentes, inclusive links simbólicos:

```bash
if sudo test ! -e /etc/ssl/certs/rally-mail.crt &&
   sudo test ! -L /etc/ssl/certs/rally-mail.crt &&
   sudo test ! -e /etc/ssl/private/rally-mail.key &&
   sudo test ! -L /etc/ssl/private/rally-mail.key; then
    sudo openssl req -x509 -newkey rsa:2048 -nodes -sha256 -days 30 \
        -subj "/CN=$mailhost" \
        -addext "subjectAltName=DNS:$mailhost" \
        -keyout /etc/ssl/private/rally-mail.key \
        -out /etc/ssl/certs/rally-mail.crt &&
    sudo chmod 600 /etc/ssl/private/rally-mail.key &&
    sudo chmod 644 /etc/ssl/certs/rally-mail.crt
else
    echo "Arquivos existentes: verificar antes de continuar."
fi
```

| Opção | Finalidade |
|---|---|
| -x509 | Gerar certificado autoassinado. |
| -newkey rsa:2048 | Criar chave RSA de 2048 bits. |
| -nodes | Não proteger a chave com senha de arquivo; permite inicialização automática. |
| -sha256 | Algoritmo de assinatura. |
| -days 30 | Validade didática de 30 dias. |
| -subj | Definir o CN. |
| -addext | Incluir o nome DNS no SAN. |
| -keyout / -out | Destinos da chave privada e do certificado público. |

Os sinais + exibidos durante a geração são normais. Repita as verificações da seção 2.5 e confira proprietário root e permissões antes de continuar. Não compartilhe a chave privada nem sobrescreva os certificados padrão.

### 2.7. Configurar o Postfix — SMTP STARTTLS

Faça backup e altere somente as diretivas TLS:

```bash
sudo cp -a /etc/postfix/main.cf "/etc/postfix/main.cf.aula21.$(date +%Y%m%d-%H%M%S).bak"
sudo postconf -e 'smtpd_tls_cert_file = /etc/ssl/certs/rally-mail.crt'
sudo postconf -e 'smtpd_tls_key_file = /etc/ssl/private/rally-mail.key'
sudo postconf -e 'smtpd_tls_security_level = may'
sudo postfix check && sudo postfix reload
sudo postconf smtpd_tls_cert_file smtpd_tls_key_file smtpd_tls_security_level
```

O valor may oferece STARTTLS na porta 25, sem obrigar todos os servidores SMTP a negociar TLS. Nesta aula, utilize sempre STARTTLS verificado. Não altere relay, mydestination, Maildir ou mapas de transporte. Se a validação falhar, investigue os logs antes de avançar.

### 2.8. Configurar o Dovecot — IMAPS e POP3S

**Passo 1 — Confirme a versão:**

```bash
dovecot --version
```

No servidor de testes foi identificada a versão 2.4.2. Portanto, use o bloco 2.4 como referência principal.

**Passo 2 — Faça backup e abra o arquivo:**

```bash
sudo cp -a /etc/dovecot/dovecot.conf "/etc/dovecot/dovecot.conf.aula21.$(date +%Y%m%d-%H%M%S).bak"
sudo nano /etc/dovecot/dovecot.conf
```

O dovecot.conf inclui os arquivos de conf.d/. Não apague esses includes nem os cabeçalhos de versão. Preserve protocolos, interfaces, autenticação e armazenamento configurados na Aula 20. Altere as diretivas TLS existentes no bloco efetivo ou defina-as no final do arquivo, depois dos includes, no escopo global. Não mantenha valores contraditórios no mesmo bloco.

**Passo 3 — Dovecot 2.4.x (configuração principal):**

```conf
ssl = required
ssl_server_cert_file = /etc/ssl/certs/rally-mail.crt
ssl_server_key_file = /etc/ssl/private/rally-mail.key
auth_allow_cleartext = no
```

Na configuração anterior, auth_allow_cleartext estava definido como yes. Altere para no. Não remova mail_driver, mail_path ou mail_inbox_path.

| Diretiva | Finalidade |
|---|---|
| ssl = required | Exigir TLS para autenticação. |
| ssl_server_cert_file | Caminho do certificado público. |
| ssl_server_key_file | Caminho da chave privada. |
| auth_allow_cleartext = no | Impedir autenticação em claro em conexões não protegidas. |

Os mecanismos PLAIN e LOGIN podem continuar disponíveis dentro de uma sessão TLS verificada.

**Alternativa — somente se a versão instalada for 2.3.x:**

```conf
ssl = required
ssl_cert = </etc/ssl/certs/rally-mail.crt
ssl_key = </etc/ssl/private/rally-mail.key
disable_plaintext_auth = yes
```

Na versão 2.3 o sinal < antes do caminho é obrigatório: manda ler o conteúdo do arquivo. Na versão 2.4 os nomes das diretivas e a sintaxe mudaram. Não aplique os dois blocos.

**Passo 4 — Salve e valide:**

No nano, pressione Ctrl+O, Enter e Ctrl+X. Depois:

```bash
sudo doveconf -n
```

Se houver erro, corrija antes de reiniciar. Confirme a configuração Maildir e TLS. Não utilize opções que exibam segredos nem publique a saída sem revisar.

```bash
sudo doveconf -n >/dev/null && sudo systemctl restart dovecot
sudo systemctl is-active dovecot
sudo ss -lntp
sudo journalctl -u dovecot -n 30 --no-pager
```

Verifique a escuta nas portas 993 (IMAPS) e 995 (POP3S), restrita à lab0 e loopback. As portas 143 e 110 podem permanecer disponíveis para STARTTLS, mas a autenticação desprotegida não é permitida. Se faltar listener, investigue os arquivos de serviços e protocolos; não altere host0.

Referências: [Dovecot 2.4 — SSL/TLS](https://doc.dovecot.org/2.4.2/core/config/ssl.html) e [Dovecot 2.3 — SSL/TLS](https://doc.dovecot.org/2.3/configuration_manual/dovecot_ssl_configuration/).

### 2.9. Transferir o certificado público ao cliente

No servidor, registre o fingerprint:

```bash
openssl x509 -in /etc/ssl/certs/rally-mail.crt -noout -fingerprint -sha256
```

No cliente, se o SSH já estiver disponível pela lab0, use a conta autorizada do servidor (substitua USUARIO e confirme a identidade SSH):

```bash
scp USUARIO@192.168.50.10:/etc/ssl/certs/rally-mail.crt ~/certificado-publico.crt
```

Se SCP não estiver disponível, não altere a rede. No servidor execute cat /etc/ssl/certs/rally-mail.crt; copie o bloco PEM inteiro, incluindo BEGIN CERTIFICATE e END CERTIFICATE, e cole em nano ~/certificado-publico.crt no cliente. Salve o arquivo. **Nunca copie a chave privada.**

No cliente:

```bash
cd ~
openssl x509 -in certificado-publico.crt -noout -fingerprint -sha256
openssl x509 -in certificado-publico.crt -noout -subject -dates -ext subjectAltName
```

O fingerprint deve ser idêntico ao exibido no terminal confiável do servidor. Se divergir, não confie no arquivo. Não é necessário alterar o armazenamento global de certificados do cliente; utilizaremos -CAfile.

## 3. Validação integrada — no cliente

### 3.1. Preparação

```bash
cd ~
dominio=empresa.test  # ajuste ao domínio real
mailhost="mail.$dominio"
dig "$dominio" MX +short
dig "$mailhost" A +short
openssl verify -purpose sslserver -verify_hostname "$mailhost" -CAfile certificado-publico.crt certificado-publico.crt
```

O verify deve retornar OK. Se o nome não resolver, investigue DNS antes de prosseguir.

### 3.2. SMTP STARTTLS — porta 25

```bash
openssl s_client -brief -nocommands -crlf -starttls smtp -connect "$mailhost:25" \
    -servername "$mailhost" -verify_hostname "$mailhost" \
    -verify_return_error -CAfile certificado-publico.crt
```

Após verificar TLS, confirme que se trata de SMTP (250 após STARTTLS), não IMAP (* OK Dovecot) ou POP3 (+OK). Execute EHLO e os demais comandos SMTP, um por vez, aguardando as respostas. Aguarde 354 antes de enviar cabeçalhos e corpo; aguarde 250 final antes de iniciar outra transação. Após envio bem-sucedido, recomece em MAIL FROM, sem repetir STARTTLS. QUIT encerra a sessão. Se receber 221, reconecte e confira se o envio anterior já foi entregue. Envie uma nova mensagem de teste, com assunto distinto das seis originais. Encerre com QUIT.

### 3.3. IMAPS — porta 993

```bash
openssl s_client -brief -nocommands -crlf -connect "$mailhost:993" \
    -servername "$mailhost" -verify_hostname "$mailhost" \
    -verify_return_error -CAfile certificado-publico.crt
```

Somente após verificar TLS, execute:

```text
a1 LOGIN bob SENHA_TEMPORARIA
a2 SELECT INBOX
a3 SEARCH ALL
a4 FETCH 1:* (UID BODY.PEEK[HEADER.FIELDS (FROM TO SUBJECT MESSAGE-ID)])
a5 LOGOUT
```

Execute FETCH apenas se houver mensagens. Repita para Alice. Não registre senhas.

### 3.4. POP3S — porta 995

```bash
openssl s_client -brief -nocommands -crlf -connect "$mailhost:995" \
    -servername "$mailhost" -verify_hostname "$mailhost" \
    -verify_return_error -CAfile certificado-publico.crt
```

Após verificar TLS, utilize USER bob, PASS com a senha temporária, STAT, LIST, UIDL, RETR para mensagem existente e QUIT. Não use DELE. Não registre credenciais.

### 3.5. Interpretar os resultados

Nos três testes, espera-se Verification: OK e o nome correto do servidor (ou Verify return code: 0 (ok) na saída completa). A opção -quiet também pode ser usada na interação após homologar, mantendo -verify_return_error e -verify_hostname. Não publique PSK de retomada de sessão. Registre a versão TLS negociada. STARTTLS inicia no protocolo de aplicação e negocia TLS; IMAPS e POP3S negociam TLS desde o início.

| Opção | Função |
|---|---|
| -connect | Endereço e porta. |
| -servername | Nome apresentado via SNI. |
| -verify_hostname | Nome esperado no certificado. |
| -verify_return_error | Interrompe a conexão se a verificação falhar. |
| -CAfile | Certificado confiável do laboratório. |
| -crlf | Terminação de linha adequada aos protocolos. |
| -nocommands | Não interpreta R, Q e outros caracteres como comandos internos do OpenSSL. |
| -brief | Exibe resumo da negociação e verificação, evitando dados desnecessários da sessão. |

| Erro | Investigar |
|---|---|
| Connection refused / timeout | Serviço, listener, rede. |
| Name or service not known | DNS. |
| Self-signed certificate | Certificado apresentado e confiança. |
| Hostname mismatch | SAN e nome esperado. |
| Expired / not yet valid | Datas e relógio. |
| TLS OK, LOGIN falha | Autenticação e logs. |
| LOGIN OK, INBOX falha | Maildir e configuração efetiva. |

Não retire -verify_return_error nem envie credenciais por uma conexão não verificada.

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

Inclua pré-diagnóstico, instalação/configuração (ou confirmação do estado anterior), resultados de homologação e o relatório do incidente: **Sintoma → Hipótese → Testes e evidências → Causa → Correção → Validação**. Inclua a tabela de rastreamento das seis mensagens e as evidências de preparação e homologação da Aula 20 no próprio relatório da Aula 21. Não há relatório ou commit separado para a Aula 20. Registre versão TLS, identidade e fluxo completo; nunca inclua chave privada. Não inclua senhas, tokens, chaves privadas, dados de terceiros ou capturas com credenciais. Se não houve incidente por falta de tempo, registre que não foi aplicado, sem inventar resultados.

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
