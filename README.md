# Redes de Computadores II

Repositório oficial de materiais da disciplina **Redes de Computadores II**, do curso de **Tecnologia em Sistemas para Internet** do Instituto Federal do Acre (IFAC).

Este repositório reúne os roteiros de aula, arquivos de apoio e materiais necessários às atividades práticas da disciplina.

> **A proposta da disciplina é aprender redes construindo, testando, diagnosticando e reconstruindo serviços reais.**

---

## Professor

**Diego Canizio Lopes**  
Professor EBTT — Instituto Federal do Acre (IFAC)

Área de atuação e pesquisa: Redes de Computadores, Sistemas de Comunicação, 5G/NR e aplicação de Inteligência Artificial ao gerenciamento e à alocação de recursos em redes.

---

## Sobre a disciplina

Redes de Computadores II dá continuidade aos conhecimentos desenvolvidos em Redes de Computadores I, com maior ênfase na **implantação, configuração, operação e diagnóstico de serviços de rede**.

Os conteúdos abordados no semestre 2026/2 foram:

- Administração Linux, endereçamento, roteamento e acesso remoto por SSH.
- Captura de pacotes, diagnóstico e documentação de serviços.
- DHCP com Kea e DNS com BIND.
- HTTP e Nginx.
- FTP com vsftpd e os modos ativo e passivo.
- SMTP com Postfix, POP3 e IMAP4 com Dovecot.
- Segurança de transporte com TLS e certificados.
- Firewall de pacotes com nftables, encaminhamento e NAT.
- Firewall de conteúdo com proxy Squid e políticas de acesso.

A disciplina possui forte componente prático. O objetivo não é apenas executar comandos, mas compreender **o que está acontecendo, como verificar se funcionou e como diagnosticar quando não funcionar**.

---

## Como os roteiros estão organizados

Os roteiros das aulas ficam em:

```text
aulas/
├── aula-01/
│   └── tutorial.md
├── aula-02/
│   └── tutorial.md
├── aula-03/
│   └── tutorial.md
└── ...
```

Cada tutorial pode conter:

- objetivos da aula;
- preparação do ambiente;
- instalação das ferramentas necessárias;
- conceitos essenciais;
- comandos e configurações;
- testes de validação;
- problemas propositais para diagnóstico;
- evidências a serem produzidas;
- atividades de consolidação.

Nas primeiras aulas, os roteiros serão mais detalhados e guiados. Ao longo do semestre, a quantidade de instruções será reduzida progressivamente, exigindo maior autonomia na configuração e no diagnóstico.

---

## Ambiente de laboratório

Cada estudante utiliza um servidor persistente srv-r2-sNN e um cliente cli-r2-sNN. A rede de laboratório usa lab0 (192.168.50.0/24), com servidor em 192.168.50.10 e cliente por DHCP. A interface host0 é reservada ao gerenciamento. Não altere essa interface, a porta interna 22 ou a rota padrão. Não recrie containers. A configuração e os testes devem ser documentados no repositório individual.

## Entregas no Classroom 50

Use seu repositório individual já vinculado à turma, não este repositório público. Pré-diagnóstico → instalação e configuração → testes → homologação → incidente após liberação → relatório → commit e push. Inclua evidências, causa, correção e validação. Não versione senhas, tokens, chaves privadas ou capturas com credenciais. Confira o commit remoto após cada entrega. Nem toda aula tem entrega: consulte o calendário vigente no índice.

## Aulas

[Consulte os materiais das Aulas 01 a 24](aulas/README.md).

O conteúdo da disciplina encerra na Aula 24, em 10/12/2026. Para a consolidação, consulte o [roteiro de recuperação da Aula 25](aulas/aula-25/consolidacao.md). Os encontros de 11/12 (Aula 25, consolidação dos repositórios) e 15/12 (Aula 26, prova) não introduzem conteúdo novo. As orientações da prova serão comunicadas pelo professor.
