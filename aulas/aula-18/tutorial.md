# Aula 18: SMTP por dentro e primeira configuração do Postfix

**Tempo de referência:** 125 minutos · Redes de Computadores II · IFAC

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
SMTP transporta mensagens. MUA é o cliente de e-mail, MTA transporta, Maildir armazena. Trabalhe somente com empresa.test. No servidor, execute `sudo apt install -y postfix`. No cliente, verifique se netcat-openbsd está instalado. Crie alice e bob se ainda não existirem, com senhas temporárias exclusivas. Garanta Maildir:
```bash
sudo -u alice mkdir -p /home/alice/Maildir/{cur,new,tmp}
sudo -u bob mkdir -p /home/bob/Maildir/{cur,new,tmp}
sudo cp -a /etc/postfix/main.cf /etc/postfix/main.cf.aula18.bak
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
```
Não configure relay para Internet nem escute em host0.

## 3. Sessão SMTP
No cliente: nc 192.168.50.10 25. Digite:
```text
EHLO cli.empresa.test
MAIL FROM:<alice@empresa.test>
RCPT TO:<bob@empresa.test>
DATA
Subject: Aula 18
From: alice@empresa.test
To: bob@empresa.test

Mensagem ficticia de laboratorio.
.
QUIT
```
Interprete os códigos 220, 250, 354 e 221. Em testes de destinatário, se RCPT for rejeitado não envie DATA. Use RSET e QUIT. No servidor, execute os comandos abaixo:

```bash
sudo find /home/bob/Maildir -type f
postqueue -p
sudo journalctl -u postfix -n 60 --no-pager
```

Consulte o journal geral ou mail.log se necessário.

## 4. Testes e homologação

Registre, para cada teste, o comando, resultado esperado e observado:

- Configuração válida e SMTP escutando apenas em loopback/lab0.
- TCP/25 responde, sessão SMTP local concluída.
- Mensagem encontrada no Maildir e fila/logs verificados.

Só avance quando todos os requisitos aplicáveis estiverem funcionais e a homologação tiver sido confirmada. Não inicie a próxima etapa por conta própria.

## 5. Incidente controlado

Após a homologação, aguarde o professor inserir o incidente e apresentar o sintoma ou estado esperado. Não provoque a falha, não restaure backups indiscriminadamente e não reinicie o ambiente. Investigue utilizando os comandos de diagnóstico já aprendidos. Registre evidências antes de alterar qualquer configuração. Faça a correção mínima e repita os testes de homologação, verificando também os demais serviços.

## 6. Portfólio e entrega: Classroom 50

No seu repositório individual já associado ao Classroom 50, utilize:

```text
email/aula-18/
└── README.md
```

Inclua pré-diagnóstico, instalação/configuração (ou confirmação do estado anterior), resultados de homologação e o relatório do incidente: **Sintoma → Hipótese → Testes e evidências → Causa → Correção → Validação**. Inclua parâmetros postconf -n revisados e códigos SMTP. Não inclua senhas, tokens, chaves privadas, dados de terceiros ou capturas com credenciais. Se não houve incidente por falta de tempo, registre que não foi aplicado, sem inventar resultados.

Na raiz do seu portfólio:

```bash
git status
git remote -v
git add email/aula-18/
git commit -m "Aula 18 - configuracao, homologacao e diagnostico"
git push
git status
```

Confirme que o commit está disponível no repositório individual do Classroom 50. Não envie ao repositório público da disciplina.
