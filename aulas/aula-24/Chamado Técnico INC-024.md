# Chamado Técnico INC-024 — Política de navegação inconsistente
**Prioridade alta · Infraestrutura · Aula 24**

Após manutenção, usuários relatam que a política de navegação não corresponde ao regulamento da empresa. Investigue a causa, recupere as permissões corretas e demonstre que o proxy continua restrito.

| Destino | Resultado exigido |
|---|---|
| educacao.DOMINIO:8000 | HTTP 200 |
| noticias.DOMINIO:8000 | HTTP 200 |
| jogos.DOMINIO:8000 | HTTP 403 |
| Outros destinos, portas, CONNECT | Negado |

1. Confirme DNS, conectividade até o proxy, serviço em escuta e disponibilidade da origem.
2. Teste os três destinos explicitamente via proxy e compare com os logs. Diferencie timeout, erro de conexão e resposta HTTP 403.
3. Examine a política e a ordem das ACLs; identifique a causa com evidência antes de alterar.
4. Faça a correção mínima, valide squid -k parse e recarregue/reinicie apenas o Squid. Repita a matriz.
5. No cenário A, comprove que o acesso direto continua bloqueado e o mediado permitido. No B, registre a limitação de topologia.

Não use allow all, não amplie a origem/portas autorizadas, não desative nftables, não altere host0. Registre o relatório integrado em seguranca/aula-24/README.md, junto às evidências das Aulas 22 e 23.
