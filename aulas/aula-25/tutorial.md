# Aula 25 — Proxy explícito e filtragem de conteúdo com Squid

**Tempo de referência:** 100 minutos · Redes de Computadores II · IFAC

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
Instale squid no servidor, se necessário. A origem simulada é 198.18.0.2:8000; se a rede externa não estiver disponível, utilize somente a origem local indicada em aula. No BIND, adicione A para educacao, noticias e jogos.empresa.test apontando para a origem autorizada; incremente o serial e valide a zona antes de reload.

Faça backup de /etc/squid/squid.conf e configure política mínima para a origem simulada:
```conf
http_port 192.168.50.10:3128
acl rede_lab src 192.168.50.0/24
acl origem_sim dst 198.18.0.2/32
acl porta_sim port 8000
acl permitidos dstdomain educacao.empresa.test noticias.empresa.test
acl CONNECT method CONNECT
http_access deny CONNECT
http_access allow rede_lab origem_sim porta_sim permitidos
http_access deny all
```
Em origem local, substitua apenas o IP da origem autorizada pelo endereço indicado. Valide sudo squid -k parse e reinicie squid. Não permita relay/proxy aberto nem interceptação TLS.

## 3. Testes e controle
```bash
curl --noproxy '' -x http://192.168.50.10:3128 http://educacao.empresa.test:8000/
curl --noproxy '' -x http://192.168.50.10:3128 http://noticias.empresa.test:8000/
curl --noproxy '' -x http://192.168.50.10:3128 http://jogos.empresa.test:8000/
```
Compare status e logs (sudo tail -n 30 /var/log/squid/access.log). Com ext0 disponível, crie uma tabela exclusiva inet rally_proxy e chain forward com prioridade -10, política accept; adicione regra iifname lab0 oifname ext0 ip daddr 198.18.0.2 tcp dport 8000 counter drop para bloquear o acesso direto, mantendo o proxy. Valide os dois caminhos. Não remova a proteção r2_guard. Na alternativa local, siga apenas os requisitos de ACL, sem encaminhamento.

## 4. Testes e homologação

Registre, para cada teste, o comando, resultado esperado e observado:

- Squid escuta apenas lab0 e parse válido.
- Dois domínios autorizados e um negado conforme política.
- Logs confirmam respostas. Se ext0 disponível, acesso direto bloqueado e mediado permitido.

Só avance quando todos os requisitos aplicáveis estiverem funcionais e a homologação tiver sido confirmada. Não inicie a próxima etapa por conta própria.

## 5. Incidente controlado

Após a homologação, aguarde o professor inserir o incidente e apresentar o sintoma ou estado esperado. Não provoque a falha, não restaure backups indiscriminadamente e não reinicie o ambiente. Investigue utilizando os comandos de diagnóstico já aprendidos. Registre evidências antes de alterar qualquer configuração. Faça a correção mínima e repita os testes de homologação, verificando também os demais serviços.

## 6. Portfólio e entrega — Classroom 50

No seu repositório individual já associado ao Classroom 50, utilize:

```text
proxy/aula-25/
└── README.md
```

Inclua pré-diagnóstico, instalação/configuração (ou confirmação do estado anterior), resultados de homologação e o relatório do incidente: **Sintoma → Hipótese → Testes e evidências → Causa → Correção → Validação**. Inclua configuração sanitizada e comparação firewall/proxy. Não inclua senhas, tokens, chaves privadas, dados de terceiros ou capturas com credenciais. Se não houve incidente por falta de tempo, registre que não foi aplicado, sem inventar resultados.

Na raiz do seu portfólio:

```bash
git status
git remote -v
git add proxy/aula-25/
git commit -m "Aula 25 - configuracao, homologacao e diagnostico"
git push
git status
```

Confirme que o commit está disponível no repositório individual do Classroom 50. Não envie ao repositório público da disciplina.
