# Aula 25: Comissionamento e finalização dos portfólios
**IFAC · 11/12/2026 · 150 minutos**

Hoje não há conteúdo novo. Seu objetivo é demonstrar que consegue operar a infraestrutura e deixar seu portfólio completo, não reconstruir o ambiente nem simular evidências.

| Tempo | Atividade |
|---|---|
| 1º (50 min) | Inventário, testes e identificação de pendências |
| 2º (50 min) | Correções mínimas, documentação e organização |
| 3º (50 min) | Conferência de evidências, commit/push e revisão |

## 1. Matriz de aceite
Use o domínio real. No servidor: hostname, ip -br addr, ip route, sudo ss -lntup, systemctl status de cada serviço, logs, validação de sintaxe. No cliente, confirme os resultados reais:
| Serviço | Teste de referência | Evidência esperada |
|---|---|---|
| DHCP | `ip -4 addr show dev lab0` e `resolvectl status lab0` | Endereço e DNS coerentes |
| DNS | `dig @192.168.50.10 DOMINIO SOA`, consultas com `+tcp` e registros A, MX e PTR | Resposta adequada |
| HTTP | curl --max-time 5 http://DOMINIO/ (use o nome configurado) | Status e conteúdo esperados |
| FTP | teste de login/listagem/transferência da Aula 17 | Transferência confirmada |
| SMTP | sessão STARTTLS e mensagem nova | Queue ID e entrega |
| IMAPS/POP3S | OpenSSL com nome e CA verificados, leitura | TLS verificado e mensagem recuperada |
| Firewall | `nft -a list ruleset` e testes com `nc` nas portas 110, 143, 993 e 995 | Política e contadores coerentes |
| Proxy | `curl -x` para os três destinos e consulta ao access.log | 200/200/403 |
| NAT (se aplicável) | rota e capturas da Aula 23 | Evidência ou demonstração registrada |

Não apague filas, mensagens, regras ou configurações indiscriminadamente. Não capture payload de senha. Use os tutoriais anteriores para corrigir com evidência.

## 2. Guia de diagnóstico para revisão
```mermaid
flowchart TD
 A[Endereço e interface] --> B[Rota e nome]
 B --> C[Porta e listener]
 C --> D[Filtragem e contadores]
 D --> E[Protocolo e configuração efetiva]
 E --> F[Logs e evidência]
 F --> G[Correção mínima]
 G --> H[Reteste de todos os serviços afetados]
```

| Sintoma | Teste que ajuda a separar hipóteses |
|---|---|
| Nome não resolve | dig direto ao BIND versus resolução do sistema |
| Porta não conecta | ss no servidor, nc e tcpdump no cliente/rede, nft counters |
| SMTP aceita mas não entrega | Queue ID, postqueue -p, logs e postconf efetivo |
| LOGIN OK, INBOX falha | doveconf -n, doveadm mailbox status, Maildir |
| TLS falha | SAN, validade, fingerprint e confiança. Não retire a verificação |
| HTTP 403 no proxy | access.log, ACL e ordem de http_access |
| Proxy responde 503 | DNS da origem, conectividade, logs |

## 3. Conferência dos portfólios
Confira entregas anteriores aplicáveis e a atividade integrada de e-mail da Aula 21. **A Aula 20 não possui entrega separada.** Consolide segurança em seguranca/aula-24/README.md. Não crie entregas retroativas para os blocos suprimidos. Indique pendências reais e não invente testes.

Na raiz do portfólio:
```bash
git status
git remote -v
git diff
git diff --cached
```
Revise antes de adicionar. Faça git add dos arquivos pertinentes, commit com mensagem clara e push. Confirme no GitHub Classroom 50. Não envie chaves, certificados privados, tokens ou senhas. Não há uma nova entrega autônoma da Aula 25.

## 4. Preparação para 15/12
Revise o método diagnóstico por etapas: sintoma, hipótese, teste, evidência, causa, correção e validação. Pratique explicar a diferença entre configuração, estado do serviço e resultado funcional. As regras específicas da avaliação serão comunicadas pelo professor. Este roteiro não é o enunciado da prova.
