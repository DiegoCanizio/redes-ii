# 03/12 — Dovecot, POP3 e IMAP (150 min)

Bloco [20](../aulas/aula-20/tutorial.md). SMTP entrega; POP3/IMAP acessam a caixa postal.

| Min | Atividade |
|---|---|
| 0–20 | baseline do Postfix e Maildir |
| 20–50 | instalação e configuração |
| 50–90 | IMAP e POP3 |
| 90–110 | comparação e captura |
| 110–140 | incidente |
| 140–150 | entrega |

Instale dovecot-core dovecot-imapd dovecot-pop3d no servidor. Verifique dovecot --version e sudo doveconf -n. A configuração do tutorial original é sintaxe 2.3; Dovecot 2.4 alterou opções e requer adaptação. O professor deve validar a versão antes da prática. Não copie configuração antiga cegamente.

Requisitos: protocolos imap pop3, armazenamento Maildir em ~/Maildir, autenticação local da conta didática bob, escuta apenas em 192.168.50.10 e loopback. Confirme localização da caixa e sintaxe com doveconf -n antes de reiniciar. Para uma demonstração em texto claro, habilite somente na rede isolada, use senha temporária e restaure proteção TLS no encontro seguinte. Caso versão/política não permita, faça teste com TLS conforme orientação docente.

Cliente IMAP em laboratório isolado: nc 192.168.50.10 143; a1 LOGIN bob <senha de laboratório>; a2 SELECT INBOX; a3 FETCH 1 BODY.PEEK[]; a4 LOGOUT. POP3: nc 192.168.50.10 110; USER bob; PASS <senha>; STAT; LIST; RETR 1; QUIT. Não use DELE. Nunca registre a senha.

Servidor: ss -lntp; journalctl -u dovecot; capture cabeçalhos TCP/110 e 143 em lab0. Compare permanência da mensagem, comandos e finalidade. Se ocorrer incidente, verifique conexão, resposta, autenticação e acesso à caixa separadamente.

Entrega: tabela SMTP/POP3/IMAP, teste de leitura, evidências sem segredos e relatório.
