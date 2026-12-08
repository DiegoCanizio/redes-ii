# Aula 23: Firewall de borda, roteamento e NAT

**IFAC · Redes de Computadores II · 10/12/2026 · 1 tempo (50 minutos)**

> **Desafio:** fazer o cliente acessar um servidor HTTP em outra rede, utilizando seu próprio servidor Linux como roteador, sem comprometer o isolamento do laboratório.

Ao final, você deverá conseguir explicar a diferença entre INPUT e FORWARD, habilitar o encaminhamento IPv4, configurar SNAT com masquerade e comprovar a tradução de endereço com tcpdump.

| Etapa | Tempo |
|---|---:|
| Conhecer a nova topologia e a proteção administrativa | 10 min |
| Testar sem e com encaminhamento | 10 min |
| Configurar e testar NAT | 15 min |
| Capturar pacotes e consolidar evidências | 15 min |

## 1. O que mudou no laboratório?

Até a Aula 22, seu cliente e servidor estavam na mesma rede (192.168.50.0/24). O professor está preparando uma **segunda rede, externa simulada**, exclusivamente para as práticas das Aulas 23 e 24. Ela não é a Internet real.

```mermaid
flowchart LR
 subgraph LAN["Rede interna 192.168.50.0/24"]
 C["Cliente cli-r2-sNN<br/>IP via DHCP"]
 end
 subgraph R["Servidor srv-r2-sNN / roteador"]
 L["lab0<br/>192.168.50.10"]
 F["FORWARD + NAT"]
 E["ext0<br/>198.18.0.1"]
 L --- F --- E
 M["host0: gerenciamento"]
 end
 subgraph EXT["Rede externa simulada 198.18.0.0/24"]
 W["Origem HTTP<br/>198.18.0.2:8000"]
 end
 C <-->|"rota específica"| L
 E <--> W
```

| Elemento | Endereço / finalidade | Quem configura |
|---|---|---|
| Cliente, lab0 | 192.168.50.x via DHCP | Aulas anteriores |
| Servidor, lab0 | 192.168.50.10/24 | Aulas anteriores |
| Servidor, host0 | Rede administrativa / SSH | Professor (não alterar) |
| Servidor, ext0 | 198.18.0.1/24 | Professor |
| Origem HTTP externa | 198.18.0.2:8000 | Professor |
| Rota do cliente para 198.18.0.0/24 | Via 192.168.50.10, dev lab0 | Professor |
| Proteção r2_guard | Filtragem de encaminhamento | Professor |
| Encaminhamento IPv4 e NAT | Inicialmente desabilitado e não configurado, respectivamente | **Você, nesta aula** |

A origem HTTP está em um namespace de rede separado, sem rota padrão e sem rota para a rede interna. Cada aluno possui uma rede externa própria, isolada dos demais, apesar de os endereços serem iguais. Não crie ext0, namespaces, rotas ou tabelas administrativas por conta própria. A rede 198.18.0.0/24 é apenas a faixa escolhida para o ambiente simulado.

## 2. Conceitos necessários

| Termo | Função |
|---|---|
| INPUT | Pacotes destinados a um serviço no próprio servidor |
| OUTPUT | Pacotes gerados pelo próprio servidor |
| FORWARD | Pacotes que atravessam o servidor rumo a outra rede |
| NAT | Tradução de endereços e, quando necessário, portas |
| SNAT | Altera o endereço de origem |
| DNAT | Altera o endereço de destino (ex.: redirecionamento de portas) |
| masquerade | Forma de SNAT que usa o endereço da interface de saída |
| POSTROUTING | Etapa após a decisão de roteamento, onde faremos o SNAT |

NAT não é sinônimo de firewall. O roteamento seleciona o caminho e o firewall decide quais fluxos podem passar. O NAT, por sua vez, traduz endereços. Para funcionar, uma conexão precisa de um caminho de ida e de retorno.

## 3. Confira o ambiente antes de começar (somente leitura)

Use dois terminais distintos: **SERVIDOR** e **CLIENTE**. Substitua NN pelo identificador do seu ambiente ao se conectar.

### 3.1: SERVIDOR

```bash
hostname
ip -br addr
ip route
sysctl net.ipv4.ip_forward
sudo nft list table inet r2_guard
sudo nft list table inet r2_politica
```

Procure lab0 com 192.168.50.10/24 e ext0 com 198.18.0.1/24. A rota padrão por host0 deve permanecer como antes. A tabela r2_politica é a política de firewall local da Aula 22.

**O que é net.ipv4.ip_forward?** É o parâmetro do kernel que controla o encaminhamento de pacotes IPv4 entre interfaces. O comando sysctl sem -w apenas consulta seu valor.

| Valor | Significado |
|---|---|
| 0 | Encaminhamento desabilitado |
| 1 | Encaminhamento habilitado |

A preparação feita pelo professor deixa o valor em 0, mesmo que o valor anterior ao provisionamento fosse 1. Anote o valor que você encontrou **agora**, antes de modificar qualquer coisa. Se for 1, informe o professor: o ambiente pode já estar parcialmente configurado. Não force o retorno a 0 sozinho.

### 3.2: O que é a tabela r2_guard?

A tabela abaixo foi criada pelo professor junto com a rede externa. Ela não é uma atividade pendente da Aula 22.

```nft
table inet r2_guard {
    chain forward {
        type filter hook forward priority -100; policy drop;
        iifname "lab0" oifname "ext0" ip saddr 192.168.50.0/24 ip daddr 198.18.0.0/24 counter accept
        iifname "ext0" oifname "lab0" ip saddr 198.18.0.0/24 ip daddr 192.168.50.0/24 ct state established,related counter accept
    }
}
```

Na saída real do nft podem aparecer contagens de pacotes e bytes.

```mermaid
flowchart TD
 C["Cliente / lab0"] --> G{"r2_guard<br/>FORWARD / policy drop"}
 G -->|"lab0 → ext0<br/>redes autorizadas"| E["Origem externa simulada"]
 E -->|"Resposta established/related"| G
 G -->|"Retorno autorizado"| C
 G -->|"Outros encaminhamentos"| X["DROP — inclusive lab0 → host0"]
```

- A primeira regra permite encaminhar pacotes da rede interna para a externa simulada.
- A segunda permite o retorno de conexões já estabelecidas ou relacionadas.
- A política drop descarta os demais encaminhamentos, inclusive novas conexões vindas da rede externa e tráfego roteado para host0.
- Essa chain não trata diretamente INPUT e OUTPUT. O acesso administrativo ao próprio servidor e seus serviços locais não é o alvo dessas regras.

**Não remova, edite ou recrie r2_guard.** Habilitar ip_forward sem essa proteção pode permitir encaminhamentos indesejados. Não execute nft flush ruleset ou iptables -F. A tabela é uma proteção administrativa, não uma garantia contra alterações deliberadas por quem possui privilégios de root.

### 3.3: CLIENTE

```bash
hostname
ip -br addr
ip route get 198.18.0.2
```

Exemplo de resultado (o IP do cliente pode variar):

```text
198.18.0.2 via 192.168.50.10 dev lab0 src 192.168.50.50
```

A rota foi inserida pelo professor. Ela se aplica à rede externa simulada, não é uma nova rota padrão.

### 3.4: Escolha do cenário

**Cenário A (prática):** somente prossiga quando o professor autorizar e você confirmar ext0, rota específica, r2_guard com as regras previstas, ip_forward = 0 e ausência de configuração NAT anterior. Se faltar algum componente ou houver divergência, solicite auxílio.

**Cenário B (demonstração):** se sua infraestrutura não estiver disponível, acompanhe os três testes demonstrados pelo professor. Não execute sysctl ou comandos nft de alteração. Registre a atividade como demonstração. Na Aula 24, poderá usar a origem HTTP local do Nginx conforme orientação.

## 4. Experimento A: sem encaminhamento e sem NAT

**SERVIDOR:**
```bash
curl --noproxy '*' --max-time 5 -fsS http://198.18.0.2:8000/
```

Resultado esperado:
```html
<h1>Internet simulada Redes II</h1><p>Origem isolada.</p>
```

Se não responder, pare: a origem deve estar disponível antes dos demais testes.

**CLIENTE:**
```bash
curl --noproxy '*' --max-time 5 -fsS http://198.18.0.2:8000/
```

Espera-se uma falha de acesso (por exemplo, timeout). Registre a mensagem real. O servidor consegue acessar a origem por estar diretamente conectado a ext0, mas não está encaminhando os pacotes do cliente.

```mermaid
flowchart LR
 C["Cliente"] --> R["Servidor<br/>ip_forward = 0"]
 R -. "Não encaminha" .-> E["Origem HTTP"]
 R -->|"Acesso originado no servidor funciona"| E
```

## 5. Experimento B: habilite o encaminhamento, ainda sem NAT

**SERVIDOR:** confirme novamente a proteção e verifique se a tabela NAT da aula já existe.
```bash
sudo nft list table inet r2_guard
sudo nft list table ip rally_nat
```

Se a segunda consulta retornar No such file or directory, a tabela ainda não existe (esperado). Se retornar uma tabela existente ou outro erro, não continue sem orientação.

Com a autorização do professor e a proteção confirmada:
```bash
sudo sysctl -w net.ipv4.ip_forward=1
sysctl net.ipv4.ip_forward
```

O resultado esperado é net.ipv4.ip_forward = 1. Se houver Permission denied, Read-only file system ou outro erro, não tente contornar a proteção nem alterar o host: comunique ao professor.

**CLIENTE:**
```bash
curl --noproxy '*' --max-time 5 -fsS http://198.18.0.2:8000/
```

Espera-se que ainda falhe. Agora o servidor pode encaminhar os pacotes, mas a origem externa não possui rota de retorno para 192.168.50.0/24. Se o cliente já conseguir acessar a origem, informe o professor: existe um caminho de retorno ou NAT não previsto. Não duplique regras.

```mermaid
flowchart LR
 C["Cliente 192.168.50.x"] --> R["Roteador<br/>ip_forward = 1"]
 R -->|"Origem do pacote: IP do cliente"| E["Origem 198.18.0.2"]
 E -. "Sem rota de retorno para 192.168.50.0/24" .-> C
```

## 6. Experimento C: configure o NAT

**SERVIDOR:** crie um arquivo de configuração chamado ~/rally_nat.nft utilizando nano. Copie o conteúdo completo:

```nft
table ip rally_nat {
    chain postrouting {
        type nat hook postrouting priority srcnat; policy accept;
        oifname "ext0" ip saddr 192.168.50.0/24 ip daddr 198.18.0.2 counter masquerade
    }
}
```

A regra se aplica apenas a pacotes IPv4 da rede interna destinados à origem simulada e que saem por ext0. Não altera o endereço dos pacotes que saem por host0.

Valide antes de aplicar (sem saída e código 0 indicam sucesso):
```bash
sudo nft -c -f ~/rally_nat.nft
echo $?
```

Somente se a validação retornar 0 e a tabela ainda estiver ausente, aplique uma vez:
```bash
sudo nft -f ~/rally_nat.nft
sudo nft -a list table ip rally_nat
```

Se houver erro, não prossiga para os testes como se a regra tivesse sido carregada. Revise e solicite auxílio se necessário.

**CLIENTE:**
```bash
curl --noproxy '*' --max-time 5 -fsS http://198.18.0.2:8000/
```

Agora deve retornar a mesma página HTTP que o servidor obteve no Experimento A.

```mermaid
flowchart LR
 C["Cliente<br/>192.168.50.x"] <-->|"Origem interna: IP do cliente"| R["Servidor / NAT"]
 R <-->|"Origem traduzida: 198.18.0.1"| E["Origem HTTP<br/>198.18.0.2"]
```

O destino responde para 198.18.0.1, na sua própria rede. O mecanismo de rastreamento de conexões permite desfazer a tradução no retorno e entregar a resposta ao cliente. O IP do cliente não muda na lab0.

## 7. Comprove a tradução com tcpdump

Uma página funcionando não demonstra por si só que houve tradução. Vamos observar a origem dos pacotes antes e depois do NAT.

**SERVIDOR (terminal 1):**
```bash
sudo timeout 20 tcpdump -ni lab0 -c 8 'host 198.18.0.2 and tcp port 8000'
```

**SERVIDOR (terminal 2):**
```bash
sudo timeout 20 tcpdump -ni ext0 -c 8 'host 198.18.0.2 and tcp port 8000'
```

Com as duas capturas iniciadas, execute imediatamente no **CLIENTE**:
```bash
curl --noproxy '*' --max-time 5 -fsS http://198.18.0.2:8000/
```

Se necessário, repita as capturas e a requisição. Elas encerram após oito pacotes ou 20 segundos. Ctrl+C também encerra. Não utilize opções de exibição de payload.

Exemplo simplificado de pacotes de ida (portas de origem ilustrativas):

| Interface | Origem | Destino |
|---|---|---|
| lab0 | 192.168.50.50:45678 | 198.18.0.2:8000 |
| ext0 | 198.18.0.1:45678 | 198.18.0.2:8000 |

O número da porta de origem também pode mudar. Compare a resposta no sentido inverso e registre seus valores reais.

**SERVIDOR:**
```bash
sudo nft list table ip rally_nat
sudo nft list table inet r2_guard
```

Os contadores ajudam a identificar regras atingidas. Em uma chain NAT, a regra é avaliada para o primeiro pacote de uma nova conexão. Não espere que o contador represente todos os pacotes do fluxo.

## 8. Homologação e diagnóstico

| Teste | Estado esperado | Resultado observado |
|---|---|---|
| Servidor → origem HTTP | Funciona desde o início | |
| Cliente → origem, ip_forward = 0 | Falha | |
| Cliente → origem, ip_forward = 1, sem NAT | Falha | |
| Cliente → origem, com NAT | Funciona | |
| Captura em lab0 | IP de origem do cliente | |
| Captura em ext0 | IP de origem 198.18.0.1 | |
| r2_guard | Preservada | |
| DHCP/DNS, HTTP interno e acesso administrativo | Preservados | |

Se o teste final falhar, siga esta ordem:
1. No cliente, confirme a rota específica com ip route get.
2. No servidor, confirme ext0, a origem HTTP, ip_forward e a tabela r2_guard.
3. Confira a regra NAT, os endereços, a interface de saída e os contadores.
4. Compare as capturas em lab0 e ext0. Um SYN sem resposta é uma pista, não uma conclusão.
5. Faça apenas correções na configuração que você criou. Solicite o professor para problemas de provisionamento.

## 9. Fechamento e conexão com a Aula 24

Responda com suas próprias palavras:

- Por que o servidor acessava a origem HTTP antes de o cliente conseguir?
- Por que habilitar o encaminhamento não resolveu sozinho?
- Qual endereço mudou entre lab0 e ext0? Qual a finalidade de masquerade?
- Por que r2_guard precisa continuar ativa? Qual a diferença entre a chain forward dela e a chain postrouting do NAT?

**Preserve a rede externa, ip_forward = 1, r2_guard e rally_nat após homologar.** Na Aula 24, compararemos o acesso direto por NAT com o acesso mediado pelo Squid. Não reinicie o container, não altere a rota padrão e não remova a infraestrutura criada pelo professor. Se precisar voltar ao estado inicial, peça orientação.

Não há entrega separada da Aula 23. Guarde a matriz, as capturas de cabeçalhos e seu arquivo rally_nat.nft para integrar em **seguranca/aula-24/README.md**, na sexta-feira. Se acompanhou demonstração, identifique-a como tal. Não invente resultados.
