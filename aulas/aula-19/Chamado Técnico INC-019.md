# Chamado Técnico INC-019
## Auditoria e recuperação do sistema de correio eletrônico

**Disciplina:** Redes de Computadores II — IFAC  
**Aula:** 19 — Postfix, DNS e registros MX  
**Prioridade:** Alta  
**Setor responsável:** Infraestrutura de Redes

## Contexto

Funcionários da empresa relatam que algumas mensagens eletrônicas não estão chegando aos seus destinatários, apesar de o servidor SMTP confirmar seu recebimento. A equipe de infraestrutura deverá investigar o incidente, identificar as causas e recuperar as mensagens afetadas.

Inicie a atividade somente após a homologação do serviço e a autorização do professor. Utilize o domínio efetivamente configurado no seu ambiente de laboratório, preservando a configuração dos demais serviços.

## 1. Produção de evidências

Envie as quatro mensagens abaixo pelo cliente SMTP. Utilize os endereços de Alice e Bob no domínio do seu laboratório. Envie uma mensagem por sessão ou transação SMTP, aguardando a resposta do servidor antes de cada comando. Após DATA, aguarde a resposta 354, finalize a mensagem com um ponto em uma linha separada e registre a resposta final.

| Mensagem | Remetente | Destinatário | Assunto |
|---|---|---|---|
| M01 | Alice | Bob | INC019-Teste01 |
| M02 | Bob | Alice | INC019-Teste02 |
| M03 | Alice | Bob | INC019-URGENTE |
| M04 | Bob | Alice | INC019-URGENTE |

Utilize um corpo fictício que identifique univocamente a mensagem (M01, M02, M03 ou M04). Registre o identificador de fila (Queue ID) retornado pelo Postfix, o horário do envio e a resposta SMTP de cada mensagem. Não envie novamente as mensagens para substituir as originais.

## 2. Investigação

Determine o destino de cada mensagem. Verifique quais foram entregues, quais permanecem pendentes e quais necessitam de intervenção.

Investigue as causas das diferenças de comportamento, correlacionando evidências do protocolo SMTP, dos logs, da fila e do estado interno do servidor. Formule hipóteses, realize testes e registre os resultados antes de modificar qualquer configuração.

Construa uma tabela de acompanhamento:

| Mensagem | Queue ID | Resposta SMTP | Estado inicial | Evidência | Estado final |
|---|---|---|---|---|---|
| M01 | | | | | |
| M02 | | | | | |
| M03 | | | | | |
| M04 | | | | | |

## 3. Recuperação

Corrija as inconsistências identificadas e recupere as quatro mensagens originais. A recuperação deverá preservar as mensagens e os demais serviços do ambiente.

Não será suficiente enviar novas mensagens para substituir aquelas que não foram entregues. Registre as intervenções realizadas e as evidências que justificam cada uma.

## 4. Homologação

Comprove:

- Entrega das quatro mensagens originais nas respectivas caixas postais.
- Envio e entrega de novas mensagens de teste.
- Ausência de mensagens pendentes relacionadas ao incidente.
- Funcionamento do DNS, incluindo os registros A e MX do domínio do laboratório.
- Preservação dos demais serviços anteriormente homologados.

## 5. Restrições

- Não apague indiscriminadamente filas nem mensagens.
- Não reinstale o serviço nem substitua integralmente arquivos de configuração para tentar resolver o problema.
- Não altere a interface de gerenciamento, as restrições de relay ou os ambientes de outros alunos.
- Não registre senhas, chaves privadas, tokens ou conteúdo de mensagens de terceiros.

## 6. Relatório técnico e entrega

Documente cronologicamente o atendimento ao chamado, incluindo:

- Pré-diagnóstico e evidências da homologação anterior.
- Sintomas observados e hipóteses confirmadas ou descartadas.
- Identificadores de fila e ciclo de vida de cada mensagem.
- Comandos executados e resultados obtidos.
- Causas identificadas e justificativas das correções.
- Evidências da recuperação das mensagens originais e da homologação final.

Registre o relatório em `email/aula-19/README.md` no seu repositório individual associado ao Classroom 50. Realize o commit e o push e confirme a disponibilização da entrega no GitHub.

O chamado será considerado encerrado após a recuperação comprovada das mensagens originais e a homologação do serviço.
