# Aula 19 — Postfix, DNS e registros MX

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
Reutilize BIND e Postfix. Confirme serviço, zona e arquivos efetivos com named-checkconf, systemctl e postconf. Instale dnsutils no cliente se faltar. Faça backup do arquivo da zona empresa.test (confirme caminho no BIND; normalmente /etc/bind/db.empresa.test). Edite a zona existente:
```dns
mail    IN A  192.168.50.10
@       IN MX 10 mail.empresa.test.
```
Evite duplicatas. Incremente o serial SOA e valide com sudo named-checkconf e sudo named-checkzone empresa.test /etc/bind/db.empresa.test (ajuste caminho). Recarregue bind9 somente se a validação passar.

## 3. Integração
No cliente:
```bash
dig empresa.test MX
dig mail.empresa.test A
getent hosts mail.empresa.test
nc -vz -w 3 192.168.50.10 25
nc -vz -w 3 mail.empresa.test 25
```
Repita a sessão SMTP da Aula 18 usando mail.empresa.test, com novo assunto. Confirme Maildir, fila e logs. Explique o papel do MX e a diferença entre resolver um nome e entregar uma mensagem.

## 4. Testes e homologação

Registre, para cada teste, o comando, resultado esperado e observado:

- DNS retorna MX 10 mail.empresa.test. e A 192.168.50.10.
- Conexão SMTP por nome e endereço.
- Entrega local confirmada por mensagem com assunto identificável.

Só avance quando todos os requisitos aplicáveis estiverem funcionais e a homologação tiver sido confirmada. Não inicie a próxima etapa por conta própria.

## 5. Incidente controlado

Após a homologação, aguarde o professor inserir o incidente e apresentar o sintoma ou estado esperado. Não provoque a falha, não restaure backups indiscriminadamente e não reinicie o ambiente. Investigue utilizando os comandos de diagnóstico já aprendidos. Registre evidências antes de alterar qualquer configuração. Faça a correção mínima e repita os testes de homologação, verificando também os demais serviços.

## 6. Portfólio e entrega — Classroom 50

No seu repositório individual já associado ao Classroom 50, utilize:

```text
email/aula-19/
└── README.md
```

Inclua pré-diagnóstico, instalação/configuração (ou confirmação do estado anterior), resultados de homologação e o relatório do incidente: **Sintoma → Hipótese → Testes e evidências → Causa → Correção → Validação**. Inclua registros A/MX e consultas. Não inclua senhas, tokens, chaves privadas, dados de terceiros ou capturas com credenciais. Se não houve incidente por falta de tempo, registre que não foi aplicado, sem inventar resultados.

Na raiz do seu portfólio:

```bash
git status
git remote -v
git add email/aula-19/
git commit -m "Aula 19 - configuracao, homologacao e diagnostico"
git push
git status
```

Confirme que o commit está disponível no repositório individual do Classroom 50. Não envie ao repositório público da disciplina.
