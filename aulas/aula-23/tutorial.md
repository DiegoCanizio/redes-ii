# Aula 23 — Firewall de borda, roteamento e NAT
**IFAC · 10/12/2026 · 50 minutos**

## 1. Entenda a diferença

```mermaid
flowchart LR
 C["Cliente 192.168.50.x"] --> L["lab0: 192.168.50.10"]
 L --> F["FORWARD no servidor"]
 F --> N["POSTROUTING: SNAT / masquerade"]
 N --> E["ext0: 198.18.0.1"]
 E --> W["Origem isolada 198.18.0.2:8000"]
```

O firewall local protege o próprio servidor (INPUT). O firewall de borda controla pacotes que atravessam o roteador (FORWARD). NAT traduz endereços/portas: SNAT altera origem; DNAT altera destino; masquerade é uma forma de SNAT que usa o endereço da interface de saída. NAT não substitui filtragem. O encaminhamento IPv4 precisa estar habilitado e existir um caminho de ida e retorno.

## 2. Selecione o cenário autorizado

No servidor:
```bash
ip -br addr
ip route
sudo nft list table inet r2_guard
sysctl net.ipv4.ip_forward
```
No cliente:
```bash
ip route get 198.18.0.2
```

**Cenário A:** somente após confirmação do professor de que ext0, origem simulada, proteção r2_guard e rota específica do cliente foram homologadas. Não use Internet real, host0 ou rota default. No servidor, confirme a origem:
```bash
curl --noproxy '*' --max-time 5 http://198.18.0.2:8000/
```

**Cenário B:** se ext0 ou proteção não estiverem disponíveis, acompanhe a demonstração ou a análise do diagrama. Não execute os comandos de alteração a seguir. Na Aula 24 usaremos uma origem Nginx local. Registre NAT como demonstração, não como teste realizado.

## 3. Cenário A — habilitar encaminhamento e NAT

Anote o valor anterior de net.ipv4.ip_forward. Não altere sem autorização. Verifique que rally_nat não existe; se já existir, não duplique.
```bash
sudo sysctl -w net.ipv4.ip_forward=1
sudo nft add table ip rally_nat
sudo nft 'add chain ip rally_nat postrouting { type nat hook postrouting priority srcnat; policy accept; }'
sudo nft add rule ip rally_nat postrouting oifname ext0 ip saddr 192.168.50.0/24 ip daddr 198.18.0.2 counter masquerade
sudo nft list table ip rally_nat
```
Não remova r2_guard. Se sysctl falhar, pare e informe o professor.

No cliente:
```bash
curl --noproxy '*' --max-time 5 http://198.18.0.2:8000/
```
No servidor, em dois terminais:
```bash
sudo tcpdump -i lab0 -nn -c 10 'host 198.18.0.2 and tcp port 8000'
sudo tcpdump -i ext0 -nn -c 10 'host 198.18.0.2 and tcp port 8000'
```
Gere novas requisições. A origem observada na lab0 é o IP do cliente; na ext0 é 198.18.0.1. A regra NAT é consultada para novas conexões; contadores não representam necessariamente todos os pacotes. Preserve a topologia e NAT até a Aula 24, somente se homologados.

## 4. Fixação
Explique por que o servidor pode alcançar a origem mesmo quando o cliente não consegue. Diferencie INPUT, FORWARD e POSTROUTING. Que evidência comprova a tradução de origem? O que seria necessário para um DNAT? Não configure DNAT nesta prática.

Não há entrega separada. Guarde a evidência real ou o registro da demonstração para a Aula 24.
