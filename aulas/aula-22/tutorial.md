# Aula 22 — Firewall local com iptables e nftables

**Tempo de referência:** 75 minutos · Redes de Computadores II · IFAC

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
No servidor, instale nftables e iptables se faltarem. Compare iptables --version e sudo nft list ruleset. INPUT = destino local, OUTPUT = origem local, FORWARD = tráfego roteado. Não execute flush ruleset, não mude política global nem habilite persistência de regra experimental. O gerenciamento host0 deve permanecer intacto.

Crie uma tabela exclusiva após confirmar HTTP funcional:
```bash
sudo nft add table inet rally_local
sudo nft 'add chain inet rally_local input { type filter hook input priority -10; policy accept; }'
sudo nft add rule inet rally_local input iifname lab0 ip saddr 192.168.50.0/24 tcp dport 80 counter drop
sudo nft list table inet rally_local
```

## 3. Teste da política
Cliente: curl --max-time 5 http://192.168.50.10/; compare com nc -vz -w 3 192.168.50.10 22 e dig @192.168.50.10 empresa.test SOA. No servidor, compare ss -lntp e contadores. Depois encerre o experimento removendo **somente a tabela que você criou**: sudo nft delete table inet rally_local. Confirme retorno do HTTP. Essa é uma prática de configuração conhecida, não o incidente da etapa 5.

## 4. Testes e homologação

Registre, para cada teste, o comando, resultado esperado e observado:

- HTTP ativo antes e depois do teste, bloqueado durante a política de laboratório.
- DNS e SSH preservados.
- Contadores associados ao teste e tabela experimental removida.

Só avance quando todos os requisitos aplicáveis estiverem funcionais e a homologação tiver sido confirmada. Não inicie a próxima etapa por conta própria.

## 5. Incidente controlado

Após a homologação, aguarde o professor inserir o incidente e apresentar o sintoma ou estado esperado. Não provoque a falha, não restaure backups indiscriminadamente e não reinicie o ambiente. Investigue utilizando os comandos de diagnóstico já aprendidos. Registre evidências antes de alterar qualquer configuração. Faça a correção mínima e repita os testes de homologação, verificando também os demais serviços.

## 6. Portfólio e entrega — Classroom 50

No seu repositório individual já associado ao Classroom 50, utilize:

```text
firewall/aula-22/
└── README.md
```

Inclua pré-diagnóstico, instalação/configuração (ou confirmação do estado anterior), resultados de homologação e o relatório do incidente: **Sintoma → Hipótese → Testes e evidências → Causa → Correção → Validação**.  Não inclua senhas, tokens, chaves privadas, dados de terceiros ou capturas com credenciais. Se não houve incidente por falta de tempo, registre que não foi aplicado, sem inventar resultados.

Na raiz do seu portfólio:

```bash
git status
git remote -v
git add firewall/aula-22/
git commit -m "Aula 22 - configuracao, homologacao e diagnostico"
git push
git status
```

Confirme que o commit está disponível no repositório individual do Classroom 50. Não envie ao repositório público da disciplina.
