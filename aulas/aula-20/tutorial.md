# Aula 20: POP3 e IMAP4 com Dovecot

**Tempo de referência:** 150 minutos · Redes de Computadores II · IFAC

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
Garanta Postfix funcional, bob com senha temporária e ao menos uma mensagem no Maildir. Instale no servidor dovecot-core dovecot-imapd dovecot-pop3d tcpdump. No cliente netcat-openbsd, se faltar. Use `sudo apt-get install -y --no-download dovecot-core dovecot-imapd dovecot-pop3d` para aproveitar os pacotes já baixados. Verifique tcpdump separadamente. Confira `dovecot --version`. Faça backup de arquivos de configuração antes de editar. Preserve os blocos PAM/passdb/userdb da distribuição.

Para Dovecot 2.3, ajuste as opções existentes:
```conf
protocols = imap pop3
listen = 127.0.0.1, 192.168.50.10
mail_location = maildir:~/Maildir
disable_plaintext_auth = no
auth_mechanisms = plain login
```
Para 2.4 (mantenha cabeçalhos de versão e includes fornecidos pelo pacote):
```conf
protocols = imap pop3
listen = 127.0.0.1, 192.168.50.10
mail_driver = maildir
mail_path = ~/Maildir
mail_inbox_path = ~/Maildir
auth_allow_cleartext = yes
auth_mechanisms = plain login
```
**Atenção: Dovecot 2.4.2:** o arquivo `/etc/dovecot/dovecot.conf` inclui `conf.d/*.conf`. O arquivo `10-mail.conf` pode manter `mail_inbox_path = /var/mail/%{user}`, mesmo após alterar o driver e o caminho Maildir. Isso provocou `SERVERBUG` e `Permission denied` ao selecionar INBOX no ambiente de testes. Defina as três diretivas de armazenamento juntas, em local efetivo após os includes, sem eliminar os demais arquivos. Verifique a configuração efetiva:

```bash
sudo doveconf -n | grep -E 'mail_driver|mail_path|mail_inbox_path|mail_home'
sudo postconf home_mailbox
```

Após validar e reiniciar o Dovecot, execute `sudo doveadm mailbox status -u bob messages INBOX` e repita para alice. Não altere permissões indiscriminadamente.

Autenticação em claro é exclusivamente temporária na rede isolada. Se política ou configuração instalada não permitir, não reduza a segurança fora do laboratório. Valide com `sudo doveconf -n`. Reinicie o Dovecot somente se a configuração for válida. Confira ss -lntp e logs.

## 3. Testes de protocolo
No cliente, abra uma sessão IMAP com `nc 192.168.50.10 143`. Digite cada comando separadamente e aguarde a resposta antes do seguinte. Substitua SENHA_TEMPORARIA pela senha de Bob. Execute FETCH 1 apenas se a mensagem existir.

```text
a1 LOGIN bob SENHA_TEMPORARIA
a2 SELECT INBOX
a3 SEARCH ALL
a4 FETCH 1 BODY.PEEK[]
a5 FETCH 1:* (UID BODY.PEEK[HEADER.FIELDS (FROM TO SUBJECT MESSAGE-ID)])
a6 LOGOUT
```

Para POP3, abra outra sessão com `nc 192.168.50.10 110` e use os comandos abaixo, um por vez. Execute RETR 1 somente se houver mensagem 1.

```text
USER bob
PASS SENHA_TEMPORARIA
STAT
LIST
RETR 1
QUIT
```

Não use DELE. Não capture o conteúdo da autenticação nem registre a senha. Compare o acesso à mesma mensagem. Em outro terminal, examine os cabeçalhos TCP com `sudo tcpdump -i lab0 -nn 'tcp port 110 or tcp port 143'` enquanto gera tráfego no cliente. Não use as opções -A ou -X.

## 4. Testes e homologação

Registre, para cada teste, o comando, resultado esperado e observado:

- Dovecot ativo e escuta restrita.
- IMAP e POP3 autenticam e recuperam uma mensagem de teste.
- Maildir permanece acessível e Postfix entrega localmente.

Só avance quando todos os requisitos aplicáveis estiverem funcionais e a homologação tiver sido confirmada. Não inicie a próxima etapa por conta própria.

## 5. Atividade prática: preparação das mensagens para a Aula 21

Agora que o Dovecot está funcionando, vamos utilizar o Postfix para enviar mensagens e os protocolos IMAP e POP3 para consultar as caixas postais de Alice e Bob.

1. Consulte a tabela de mensagens e o exemplo de envio na seção 1 do [Chamado Técnico INC-020/021](../aula-21/Chamado%20T%C3%A9cnico%20INC-020-021.md).
2. Envie as seis mensagens por SMTP, utilizando o domínio real do seu laboratório e os assuntos e Message-ID indicados. Se uma mensagem já estiver entregue, não a envie novamente.
3. Anote o Queue ID retornado pelo Postfix após cada envio.
4. Acesse as caixas postais de Alice e Bob por IMAP. Confirme, pelos cabeçalhos das mensagens, que cada destinatário recebeu as três mensagens previstas.
5. Consulte as mensagens por POP3 e compare os resultados com os obtidos por IMAP.

Durante a prática, experimente os seguintes comandos IMAP, após autenticar:

```text
a2 LIST "" "*"
a3 LSUB "" "*"
a4 SELECT INBOX
a5 SEARCH ALL
a6 UID SEARCH ALL
a7 FETCH 1:* (UID BODY.PEEK[HEADER.FIELDS (FROM TO SUBJECT MESSAGE-ID)])
a8 LOGOUT
```

Execute FETCH somente quando houver mensagens na caixa selecionada. No POP3, após autenticar, utilize STAT, LIST, UIDL e RETR para uma mensagem existente. Encerre com QUIT, sem utilizar DELE.

Mantenha as seis mensagens nas respectivas INBOX e guarde suas anotações localmente: elas serão utilizadas na atividade da Aula 21.

**Esta aula não possui entrega no Classroom 50.** Não é necessário criar um relatório, realizar commit ou enviar arquivos ao GitHub. A documentação da atividade integrada será entregue na Aula 21.
