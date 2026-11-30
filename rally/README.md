# Redes II — Rally de Aulas | dezembro de 2026

> IFAC · Tecnologia em Sistemas para Internet · Redes de Computadores II

Este é o roteiro vigente para os encontros de dezembro. Os tutoriais numerados continuam como leitura complementar; **use os procedimentos deste Rally** quando houver divergência, especialmente rede, firewall e serviços de e-mail.

| Data | Aulas-horário | Conteúdo | Roteiro |
|---|---|---|---|
| 01/12 | 42–43 | FTP/SFTP/SCP | [Transferência](01-transferencia.md) |
| 02/12 | 44–48 | SMTP/Postfix | [SMTP](02-smtp.md) |
| 03/12 | 49–51 | POP3/IMAP | [Dovecot](03-dovecot.md) |
| 04/12 | 52–54 | TLS/firewall local | [Segurança](04-tls-firewall.md) |
| 08/12 | 55–59 | Gateway, NAT e Squid | [Borda e proxy](05-borda-proxy.md) |
| 09/12 | 60–63 | Captura integrada | [tcpdump](06-tcpdump.md) |
| 10/12 | 64–66 | Comissionamento | [Aceite](07-comissionamento.md) |
| 11/12 | 67–69 | AV2 | [Avaliação](08-av2.md) |
| 15/12 | 70–72 | Revisão | [Encerramento](09-encerramento.md) |

## Regras comuns
Servidor srv-r2-sNN e cliente cli-r2-sNN já existentes. Use lab0 (192.168.50.0/24), servidor 192.168.50.10; respeite o endereço DHCP do cliente. host0 é gerenciamento e nunca é alvo de experimentos. Não execute comandos de reset de firewall, apt upgrade, nem recrie containers. Instale pacotes somente quando necessário e com orientação do docente. Se o cliente não tiver acesso aos repositórios APT, solicite provisionamento.

Portfólio: rally/01-transferencia/, rally/02-smtp/ etc. README com objetivo, configuração relevante, testes e evidências. Para incidentes: sintoma, hipótese, teste, evidência, causa, correção e validação. Não envie senhas, tokens, chaves privadas ou capturas contendo credenciais. Versione somente artefatos autorizados; não faça git add indiscriminado.
