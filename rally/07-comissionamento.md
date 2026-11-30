# 10/12 — Comissionamento integrado (150 min)

Bloco 29 adaptado ao ambiente persistente. Não recriar containers. 20 min baseline; 70 min aceite; 35 min correções ou incidente; 25 min evidências.

Matriz de aceite: rede (lab0 e rota), DHCP (lease e DNS), DNS (A, PTR e MX), HTTP (nome e status), FTP/SFTP (transferência autorizada), SMTP (entrega local), IMAP/TLS (leitura com identidade validada), firewall (permitido e bloqueado), proxy (domínio permitido/negado), NAT e captura se cenário homologado. SSH de gerenciamento não pode ser interrompido.

Para cada item, registre requisito, comando/teste, resultado esperado, resultado observado, evidência e pendência. Se houver falha, diagnostique antes de mudar configurações. SNMP e Docker/Compose são leituras complementares conforme orientação docente, não execute Docker dentro do nspawn sem homologação.

Entrega: rally/07-comissionamento/README.md com matriz, correções e pendências.
