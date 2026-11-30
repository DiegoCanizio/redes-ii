# Aula 24 — Firewall de borda, encaminhamento e NAT

**Tempo de referência:** 80 minutos · Redes de Computadores II · IFAC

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
Trabalhe apenas se a rede externa simulada estiver disponível. Não crie namespaces, não mude host0 ou rota padrão. Confira ext0, rota específica no cliente e presença da proteção de encaminhamento. Se ext0 não existir, registre a atividade prática como não aplicável e acompanhe a demonstração.

Topologia: cliente → lab0 do servidor 192.168.50.10 → ext0 198.18.0.1 → origem simulada 198.18.0.2:8000. No servidor, confira ip -br addr, sudo nft list table inet r2_guard e curl --max-time 5 http://198.18.0.2:8000/. Cliente: ip route get 198.18.0.2.

Somente após liberação e confirmação da proteção, no servidor:
```bash
sudo sysctl -w net.ipv4.ip_forward=1
sudo nft add table ip rally_nat
sudo nft 'add chain ip rally_nat postrouting { type nat hook postrouting priority srcnat; policy accept; }'
sudo nft add rule ip rally_nat postrouting oifname ext0 ip saddr 192.168.50.0/24 ip daddr 198.18.0.0/24 counter masquerade
```
Não remova r2_guard. Não encaminhe tráfego para host0 ou redes externas reais.

## 3. Teste
Cliente: curl --max-time 5 http://198.18.0.2:8000/. Em dois terminais no servidor, capture cabeçalhos com tcpdump -ni lab0 -nn 'host 198.18.0.2' e tcpdump -ni ext0 -nn 'host 198.18.0.2'. Observe o IP de origem antes/depois do NAT. Preserve a configuração homologada para a Aula 25.

## 4. Testes e homologação

Registre, para cada teste, o comando, resultado esperado e observado:

- Rede externa isolada e rota específica.
- Origem simulada acessível via NAT, com contadores e captura nas duas interfaces.
- Serviços internos e gerenciamento preservados. Se cenário indisponível, registre a demonstração como tal.

Só avance quando todos os requisitos aplicáveis estiverem funcionais e a homologação tiver sido confirmada. Não inicie a próxima etapa por conta própria.

## 5. Incidente controlado

Após a homologação, aguarde o professor inserir o incidente e apresentar o sintoma ou estado esperado. Não provoque a falha, não restaure backups indiscriminadamente e não reinicie o ambiente. Investigue utilizando os comandos de diagnóstico já aprendidos. Registre evidências antes de alterar qualquer configuração. Faça a correção mínima e repita os testes de homologação, verificando também os demais serviços.

## 6. Portfólio e entrega — Classroom 50

No seu repositório individual já associado ao Classroom 50, utilize:

```text
firewall/aula-24/
└── README.md
```

Inclua pré-diagnóstico, instalação/configuração (ou confirmação do estado anterior), resultados de homologação e o relatório do incidente: **Sintoma → Hipótese → Testes e evidências → Causa → Correção → Validação**.  Não inclua senhas, tokens, chaves privadas, dados de terceiros ou capturas com credenciais. Se não houve incidente por falta de tempo, registre que não foi aplicado, sem inventar resultados.

Na raiz do seu portfólio:

```bash
git status
git remote -v
git add firewall/aula-24/
git commit -m "Aula 24 - configuracao, homologacao e diagnostico"
git push
git status
```

Confirme que o commit está disponível no repositório individual do Classroom 50. Não envie ao repositório público da disciplina.
