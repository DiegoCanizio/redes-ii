# Aula 22: Firewall de pacotes e troubleshooting
**IFAC · Redes de Computadores II · 08/12/2026 · 150 min (após INC-020/021)**

> **Objetivo:** proteger os serviços que você já implantou, sem perder acesso ao servidor, e demonstrar por evidências a diferença entre serviço parado e pacote bloqueado.

## 1. Seu percurso (3 tempos)
| Tempo | Atividade | Resultado |
|---|---|---|
| 50 min | Conceitos, pré-diagnóstico e experimento | Distinguir serviço, porta e filtragem |
| 50 min | Política de acesso e homologação | Regras nftables e matriz de testes |
| 50 min | Chamado técnico e recuperação | Diagnóstico com evidências |

### Como o pacote chega ao serviço

```mermaid
flowchart LR
 C["Cliente lab0"] --> I["INPUT: destino local"]
 I --> F{"Regra de firewall"}
 F -->|accept| S["DNS / HTTP / FTP / SMTP / IMAPS"]
 F -->|drop| D["Pacote descartado"]
 S --> O["OUTPUT: resposta local"]
 O --> C
 C -.-> R["FORWARD: destino em outra rede"]
```

Um firewall de pacotes decide com base em endereços, protocolos, portas, interfaces e estados. Não conhece o assunto de um e-mail nem a URL completa de uma sessão HTTPS. INPUT corresponde ao tráfego destinado ao próprio servidor. OUTPUT corresponde ao tráfego originado nele, enquanto FORWARD trata do tráfego roteado entre redes. A porta de destino de uma solicitação TCP não é a mesma porta de origem do cliente.

| Conceito | Significado |
|---|---|
| accept | Permite a passagem nesta chain. Outra base chain ainda pode bloquear |
| drop | Descarta sem resposta |
| reject | Recusa com resposta explícita |
| counter | Conta pacotes e bytes que alcançam a regra |
| ct state established,related | Tráfego de conexões conhecidas ou relacionadas |
| policy | Decisão padrão ao final da base chain |
| handle | Identificador de uma regra para alteração seletiva |

A interface tradicional é o `iptables`, mas nesta prática utilizaremos o `nftables`. O `iptables` também pode usar o backend nft, o que pode ser verificado consultando a versão. Não implemente duas políticas concorrentes.

## 2. Antes de tocar no firewall

**Servidor e cliente**, em terminais distintos:
```bash
hostname
ip -br addr
ip route
```

**Servidor:**
```bash
sudo ss -lntup
sudo systemctl is-active nginx postfix dovecot
dominio=$(postconf -hx mydomain)
echo "$dominio"
command -v nft
command -v tcpdump
```
Se nftables/tcpdump faltarem, solicite confirmação de disponibilidade dos pacotes. Instale somente o necessário com sudo apt-get install -y nftables tcpdump (use --no-download se previamente baixados). iptables é opcional para comparação.
```bash
sudo nft list ruleset
iptables --version
```
Um erro Operation not permitted indica possível falta de capacidade no container: informe o professor. Não tente corrigir no host. Não execute nft flush ruleset, iptables -F, não altere host0, rota padrão, porta 22 ou r2_guard.

**Cliente:** defina o domínio que apareceu no servidor.
```bash
dominio=empresa.test  # substitua pelo seu domínio real
ping -c 2 192.168.50.10
dig @192.168.50.10 "$dominio" SOA +time=2 +tries=1
dig +tcp @192.168.50.10 "$dominio" SOA +time=2 +tries=1
curl --noproxy '*' -sS --max-time 5 -o /dev/null -w '%{http_code}\n' http://192.168.50.10/
nc -vz -w 3 192.168.50.10 25
nc -vz -w 3 192.168.50.10 993
nc -vz -w 3 192.168.50.10 995
```
Anote os resultados. HTTP deve responder com o status habitual do seu site. DNS TCP e UDP devem responder. Portas TCP devem aceitar conexão. nc só comprova conectividade TCP, não autenticação ou TLS. Se um serviço falhar antes de qualquer regra, diagnostique primeiro. Encerre sessões de teste do e-mail.

## 3. Experimento conhecido: bloquear HTTP

No servidor, verifique que a tabela r2_experimento ainda não existe (se existir, revise antes de continuar). Crie somente sua tabela, sem tocar nas demais.
```bash
sudo nft add table inet r2_experimento
sudo nft 'add chain inet r2_experimento entrada { type filter hook input priority -10; policy accept; }'
sudo nft add rule inet r2_experimento entrada iifname lab0 ip daddr 192.168.50.10 tcp dport 80 counter drop
sudo nft -a list table inet r2_experimento
```
Repita curl pelo cliente. Espera-se timeout. DNS e SSH devem permanecer funcionais. No servidor, ss ainda mostra Nginx em escuta. Repita nft -a list table e compare o contador.

Em outro terminal do servidor, faça uma captura curta (Ctrl+C para encerrar):
```bash
sudo tcpdump -i lab0 -nn -c 12 'tcp port 80'
```
Gere a tentativa pelo cliente. SYN repetido sem SYN-ACK é compatível com descarte. Não prova sozinho onde ocorreu. Compare contador e listener. Não capture credenciais.

Restaure somente o experimento:
```bash
sudo nft delete table inet r2_experimento
```
Repita curl. Deve retornar ao baseline.

## 4. Política de acesso do laboratório

A política abaixo é **deliberadamente incremental**, IPv4, aplicada somente a lab0 e ao servidor, sem mudar a política global. Permite manter FTP ativo/passivo e DHCP sem adivinhar a faixa de portas de dados. A regra final conta os demais fluxos sem bloqueá-los. Não é um firewall de produção com deny-by-default. Para uma política de produção seria necessário inventariar todos os serviços, portas passivas e IPv6.

| Requisito | Política |
|---|---|
| DHCP UDP 67 | Preservar |
| DNS TCP e UDP 53 | Permitir |
| HTTP/HTTPS, FTP, SSH | Preservar |
| SMTP 25 (STARTTLS) | Permitir |
| IMAPS 993, POP3S 995 | Permitir |
| IMAP 143 / POP3 110 | Bloquear acesso TCP em lab0 (inclusive STARTTLS nessas portas) |
| Proxy 3128 | Permitir na próxima aula |
| Gerenciamento host0 | Não tocar |

No servidor, crie ~/r2-politica.nft com nano e cole:
```nft
table inet r2_politica {
  chain entrada {
    type filter hook input priority -10; policy accept;
    iifname "lab0" ip daddr 192.168.50.10 tcp dport { 110, 143 } counter drop
    iifname "lab0" ct state established,related counter accept
    iifname "lab0" udp dport { 53, 67 } counter accept
    iifname "lab0" ip daddr 192.168.50.10 tcp dport { 21, 22, 25, 53, 80, 443, 993, 995, 3128 } counter accept
    iifname "lab0" counter
  }
}
```
A regra de bloqueio vem antes de established para também impedir sessões antigas nessas portas. O contador final não altera o veredito. A política accept não contorna restrições de outras tabelas.

```bash
sudo nft -c -f ~/r2-politica.nft
sudo nft list table inet r2_politica
```
Se a tabela não existir e a validação de sintaxe tiver sucesso, carregue uma vez:
```bash
sudo nft -f ~/r2-politica.nft
sudo nft -a list table inet r2_politica
```
Se já existir, não acrescente regras duplicadas: revise e, se necessário, substitua apenas sua tabela em uma transação validada. Não habilite persistência global nem reinicie o ambiente. Guarde o arquivo de política.

## 5. Homologação pelo cliente

Repita todos os testes da seção 2. Compare com:
| Teste | Esperado |
|---|---|
| dig UDP e dig +tcp | Resposta SOA |
| curl HTTP | Status habitual |
| nc 25, 993, 995 | Conecta |
| nc 110 e 143 | Timeout ou falha |
| FTP | Login e transferência de arquivo de teste conforme Aula 17 |
| SSH de gerenciamento | Permanece disponível |

```bash
nc -vz -w 3 192.168.50.10 110
nc -vz -w 3 192.168.50.10 143
```
Valide pelo menos uma sessão protegida conforme a Aula 21 (certificado e nome verificados). Não envie senha em claro. No servidor, confira os contadores. Não confunda porta bloqueada com serviço parado. A política deve permanecer ativa para a próxima aula.

## 6. Chamado técnico

Após homologação e autorização do professor, execute o [INC-022](Chamado%20T%C3%A9cnico%20INC-022.md). Use a sequência:
```mermaid
flowchart LR
 A[Sintoma] --> B[Hipótese] --> C[Teste] --> D[Evidência] --> E[Causa] --> F[Correção mínima] --> G[Validação]
```
Não apague tabelas de outras atividades. Utilize nft -a list ruleset para observar handles e counters. Para remover uma regra identificada, a sintaxe é sudo nft delete rule FAMILIA TABELA CHAIN handle NUMERO (substitua pelos valores reais). Registre evidência antes de alterar. Se houver dúvida, não execute comandos destrutivos.

## 7. Entrega
Guarde as evidências e o arquivo de política localmente. A entrega de segurança será única na Aula 24, em seguranca/aula-24/README.md. Não é necessário um commit separado desta aula. Não registre senhas, chaves privadas ou capturas sensíveis.

Referências: [nftables: chains](https://wiki.nftables.org/wiki-nftables/index.php/Configuring_chains) · [gestão de regras](https://wiki.nftables.org/wiki-nftables/index.php/Simple_rule_management).
