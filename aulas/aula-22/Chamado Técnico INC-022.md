# Chamado Técnico INC-022 — Serviços seletivamente indisponíveis
**Prioridade alta · Infraestrutura · Aula 22**

Após uma alteração de segurança, usuários relatam que alguns recursos antes homologados não respondem. A equipe precisa identificar quais fluxos foram afetados e restabelecer a disponibilidade **sem desativar a política de segurança legítima**.

1. Repita a matriz de testes da Aula 22. Compare DNS UDP e TCP, HTTP, SMTP, IMAPS, POP3S e portas deliberadamente bloqueadas.
2. Investigue por camada: endereço, rota, resolução, listener, conexão TCP, filtragem e aplicação. Registre resultados antes da intervenção.
3. Relacione regras e contadores às tentativas e utilize captura curta quando útil. Determine a causa de cada sintoma; não conclua apenas que o serviço está ativo.
4. Corrija somente as regras indevidas. Preserve r2_politica, r2_guard, host0 e os serviços anteriores.
5. Demonstre recuperação de todos os fluxos autorizados e manutenção dos bloqueios previstos.

| Serviço/fluxo | Antes do incidente | Durante | Causa e evidência | Depois |
|---|---|---|---|---|
| DNS UDP | | | | |
| DNS TCP | | | | |
| HTTP | | | | |
| SMTP/TLS | | | | |
| IMAPS/POP3S | | | | |
| IMAP 143/POP3 110 | | | | |

Guarde as evidências para a entrega integrada da Aula 24. Não reinicie o container, não limpe ruleset e não altere o gerenciamento.
