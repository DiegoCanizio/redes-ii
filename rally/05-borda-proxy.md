# 08/12 — Firewall de borda, NAT e Squid (250 min)

Blocos 23 e 24. Somente depois de autorização do professor e homologação da rede externa simulada. Não usar Internet institucional como destino. Não alterar host0, rota padrão ou firewall do host.

| Min | Atividade |
|---|---|
| 0–30 | topologia, rotas e baseline |
| 30–75 | FORWARD e caminho de ida/volta |
| 75–120 | NAT e filtragem |
| 120–150 | Squid e ACL |
| 150–205 | testes e controle obrigatório |
| 205–235 | incidente |
| 235–250 | entrega |

## Topologia
Cliente lab0 → servidor lab0 (192.168.50.10) → ext0 (198.18.0.1/24) → origem simulada (198.18.0.2:8000). Servidor tem host0 exclusivamente para administração. A origem não tem rota padrão. Cliente possui apenas rota específica para 198.18.0.0/24 via servidor.

Verifique ip -br addr, ip route e ip route get 198.18.0.2. No servidor: curl --max-time 5 http://198.18.0.2:8000/. A ausência de rota de retorno para 192.168.50.0/24 impede resposta ao cliente antes do NAT. O docente instalará proteção de encaminhamento antes de habilitar ip_forward. Não remova a tabela r2_guard.

Servidor, após autorização:
```bash
sudo sysctl -w net.ipv4.ip_forward=1
sudo nft add table ip rally_nat
sudo nft 'add chain ip rally_nat postrouting { type nat hook postrouting priority srcnat; policy accept; }'
sudo nft add rule ip rally_nat postrouting oifname ext0 ip saddr 192.168.50.0/24 ip daddr 198.18.0.0/24 counter masquerade
```
Cliente: curl --max-time 5 http://198.18.0.2:8000/. Compare origem de pacotes em lab0 e ext0. Nunca habilite encaminhamento sem proteção homologada. Para desfazer NAT, exclua apenas table ip rally_nat.

## Squid
Configure DNS interno: educacao.empresa.test, noticias.empresa.test e jogos.empresa.test apontam para 198.18.0.2. Use o servidor DNS existente, incremente serial e valide zona. Instale squid no servidor. Faça backup da configuração antes de editar. Configuração didática mínima, com acesso apenas aos domínios e à origem simulada:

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
sudo squid -k parse; sudo systemctl restart squid. Teste:
```bash
curl --noproxy '' -x http://192.168.50.10:3128 http://educacao.empresa.test:8000/
curl --noproxy '' -x http://192.168.50.10:3128 http://jogos.empresa.test:8000/
```
Controle obrigatório: no servidor crie tabela separada inet rally_proxy e chain forward com prioridade -10, policy accept; adicione regra iifname lab0 oifname ext0 ip daddr 198.18.0.2 tcp dport 8000 counter drop. O acesso direto do cliente deve falhar, o Squid usa OUTPUT e continua funcionando. Exclua somente a tabela experimental após o exercício. ACL e HTTPS/CONNECT têm limitações; não fazer interceptação TLS.

Se infraestrutura externa não passar na homologação, docente fornecerá alternativa com Nginx local na porta 8080 e Squid restrito à origem local; FORWARD/NAT ficam em demonstração. Não improvise conexão com host0.

Entrega: diagrama, rota, regra NAT, contadores, testes direto/proxy e diagnóstico.
