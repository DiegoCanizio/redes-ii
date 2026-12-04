# Chamado Técnico INC-020/021
## Auditoria, segurança e recuperação do correio eletrônico

**Disciplina:** Redes de Computadores II — IFAC  
**Aulas:** 20 e 21  
**Prioridade:** Alta  
**Setor:** Infraestrutura de Redes

## 1. Preparação antes do incidente — Aula 20

Envie uma única vez as seis mensagens fictícias, utilizando o domínio real do laboratório. Inclua From, To, Subject, Message-ID, linha em branco e corpo que identifique M01–M06. Substitua DOMINIO pelo domínio real, mantendo o restante do identificador.

| Mensagem | Remetente | Destinatário | Subject | Message-ID |
|---|---|---|---|---|
| M01 | Alice | Bob | INC020-Contrato | `<inc020-021-m01@DOMINIO>` |
| M02 | Alice | Bob | INC020-Relatorio | `<inc020-021-m02@DOMINIO>` |
| M03 | Alice | Bob | INC020-Financeiro | `<inc020-021-m03@DOMINIO>` |
| M04 | Bob | Alice | INC020-Confirmacao | `<inc020-021-m04@DOMINIO>` |
| M05 | Bob | Alice | INC020-Solicitacao | `<inc020-021-m05@DOMINIO>` |
| M06 | Bob | Alice | INC020-Documento | `<inc020-021-m06@DOMINIO>` |

Exemplo de DATA para M01, após 354:

```text
From: alice@empresa.test
To: bob@empresa.test
Subject: INC020-Contrato
Message-ID: <inc020-021-m01@empresa.test>

Mensagem de teste M01.
.
```

Aguarde as respostas SMTP antes de avançar. Registre o Queue ID do 250 final e confirme cada mensagem na INBOX correspondente via IMAP. Não reenvie mensagens já entregues. Guarde as anotações da linha de base localmente durante a Aula 20, sem entrega ou commit. Após configurar TLS na Aula 21, confirme a leitura segura das originais e aguarde autorização.

## 2. Contextualização

Após manutenção na infraestrutura, funcionários relataram dificuldades de acesso seguro às caixas postais e desaparecimento de mensagens anteriormente recebidas. A equipe deverá restabelecer o acesso seguro e recuperar as mensagens originais.

## 3. Levantamento e auditoria de segurança

Verifique DNS, SMTP, IMAP e POP3. Compare com a homologação anterior. Investigue certificados apresentados, identidade, confiança, SAN, fingerprint e validade. Compare STARTTLS e TLS implícito. Restabeleça a segurança sem reduzir os requisitos anteriormente homologados. Uma porta aberta ou conexão criptografada não comprova a identidade do servidor.

## 4. Auditoria das caixas postais

Localize individualmente as seis mensagens. Compare armazenamento e apresentação por IMAP e POP3. Formule hipóteses antes de alterar configurações. Use identificadores e evidências, não apenas contagens.

| Mensagem | Message-ID / Queue ID | Local inicial | Evidência durante incidente | Local final |
|---|---|---|---|---|
| M01 | | | | |
| M02 | | | | |
| M03 | | | | |
| M04 | | | | |
| M05 | | | | |
| M06 | | | | |

## 5. Recuperação e homologação

Comprove:
- DNS A/MX e entrega SMTP com STARTTLS.
- Certificados confiáveis e identidade verificada no SMTP, IMAPS e POP3S.
- Autenticação protegida e leitura nos dois protocolos.
- Presença das seis mensagens originais nas INBOX correspondentes, com Message-ID e conteúdo preservados.
- Entrega e leitura de novas mensagens de teste.
- Preservação das mensagens da Aula 19 e dos demais serviços.

## 6. Restrições

Não desabilite a verificação TLS, não envie credenciais por conexão não verificada, não habilite autenticação em claro como solução. Não exclua mensagens, não reinstale indiscriminadamente serviços, não substitua arquivos completos sem diagnóstico e não altere host0 ou outros ambientes. Não use POP3 DELE. Não registre senhas, tokens, chaves privadas ou dados de terceiros.

## 7. Entrega — Classroom 50

Documente sintomas, hipóteses, testes, causas, intervenções e homologação, incluindo a tabela das seis mensagens. Consolide as evidências da preparação da Aula 20 e o relatório integrado exclusivamente em `email/aula-21/README.md`. A Aula 20 não possui entrega nem commit separado. Faça commit e push no portfólio individual. Se não aplicado, registre a situação sem inventar resultados.
