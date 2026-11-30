# Aula 20 — POP3 e IMAP4 com Dovecot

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
dig @192.168.50.10 empresa.test SOA
```

Confirme o IP do servidor (192.168.50.10/24), endereço do cliente recebido por DHCP, conectividade e resolução DNS. Se algum requisito anterior estiver indisponível, diagnostique antes de instalar ou alterar serviços. Não altere host0, a porta interna 22 do SSH ou a rota padrão.

## 2. Instalação e configuração
Garanta Postfix funcional, bob com senha temporária e ao menos uma mensagem no Maildir. Instale no servidor dovecot-core dovecot-imapd dovecot-pop3d tcpdump; no cliente netcat-openbsd, se faltar. Confira dovecot --version. Faça backup de arquivos de configuração antes de editar. Preserve os blocos PAM/passdb/userdb da distribuição.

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
auth_allow_cleartext = yes
auth_mechanisms = plain login
```
Autenticação em claro é exclusivamente temporária na rede isolada. Se política ou configuração instalada não permitir, não reduza a segurança fora do laboratório. Valide sudo doveconf -n; reinicie dovecot somente se válido. Confira ss -lntp e logs.

## 3. Testes de protocolo
Cliente IMAP: nc 192.168.50.10 143. Use a1 LOGIN bob SENHA_TEMPORARIA; a2 SELECT INBOX; a3 FETCH 1 BODY.PEEK[]; a4 LOGOUT. POP3: nc 192.168.50.10 110; USER bob; PASS SENHA_TEMPORARIA; STAT; LIST; RETR 1; QUIT. Não use DELE. Não capture payload de autenticação nem registre senha. Compare o acesso à mesma mensagem; examine cabeçalhos TCP com tcpdump -ni lab0 -nn 'tcp port 110 or tcp port 143'.

## 4. Testes e homologação

Registre, para cada teste, o comando, resultado esperado e observado:

- Dovecot ativo e escuta restrita.
- IMAP e POP3 autenticam e recuperam uma mensagem de teste.
- Maildir permanece acessível e Postfix entrega localmente.

Só avance quando todos os requisitos aplicáveis estiverem funcionais e a homologação tiver sido confirmada. Não inicie a próxima etapa por conta própria.

## 5. Incidente controlado

Após a homologação, aguarde o professor inserir o incidente e apresentar o sintoma ou estado esperado. Não provoque a falha, não restaure backups indiscriminadamente e não reinicie o ambiente. Investigue utilizando os comandos de diagnóstico já aprendidos. Registre evidências antes de alterar qualquer configuração. Faça a correção mínima e repita os testes de homologação, verificando também os demais serviços.

## 6. Portfólio e entrega — Classroom 50

No seu repositório individual já associado ao Classroom 50, utilize:

```text
email/aula-20/
└── README.md
```

Inclua pré-diagnóstico, instalação/configuração (ou confirmação do estado anterior), resultados de homologação e o relatório do incidente: **Sintoma → Hipótese → Testes e evidências → Causa → Correção → Validação**. Inclua doveconf -n revisado e comparação dos protocolos. Não inclua senhas, tokens, chaves privadas, dados de terceiros ou capturas com credenciais. Se não houve incidente por falta de tempo, registre que não foi aplicado, sem inventar resultados.

Na raiz do seu portfólio:

```bash
git status
git remote -v
git add email/aula-20/
git commit -m "Aula 20 - configuracao, homologacao e diagnostico"
git push
git status
```

Confirme que o commit está disponível no repositório individual do Classroom 50. Não envie ao repositório público da disciplina.
