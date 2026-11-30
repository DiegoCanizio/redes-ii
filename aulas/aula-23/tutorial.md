# Aula 23 — Troubleshooting de firewall e política local

**Tempo de referência:** 70 minutos · Redes de Computadores II · IFAC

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
Reutilize nftables, tcpdump, curl e netcat. No servidor, prepare uma pasta fictícia para uma aplicação de teste, sem dados pessoais:
```bash
mkdir -p ~/rally-web23
printf 'Servico de teste\n' > ~/rally-web23/index.html
python3 -m http.server 8080 --bind 192.168.50.10 --directory ~/rally-web23
```
Mantenha a aplicação em execução durante a prática. Em outro terminal, confira sudo ss -lntp e sudo nft list ruleset. Não modifique host0, política global ou tabelas de terceiros.

## 3. Teste
Cliente: nc -vz -w 3 192.168.50.10 8080; curl --max-time 5 http://192.168.50.10:8080/. Servidor: sudo tcpdump -ni lab0 -nn 'tcp port 8080'. Relacione listener, conectividade, resposta da aplicação e tráfego. Identifique contadores e handles com nft -a list ruleset. Só altere regras sob requisito explícito e com evidência.

## 4. Testes e homologação

Registre, para cada teste, o comando, resultado esperado e observado:

- Porta 8080 em LISTEN e aplicação acessível pelo cliente.
- HTTP/DNS/SSH anteriores preservados.
- Evidência de conexão TCP e resposta HTTP.

Só avance quando todos os requisitos aplicáveis estiverem funcionais e a homologação tiver sido confirmada. Não inicie a próxima etapa por conta própria.

## 5. Incidente controlado

Após a homologação, aguarde o professor inserir o incidente e apresentar o sintoma ou estado esperado. Não provoque a falha, não restaure backups indiscriminadamente e não reinicie o ambiente. Investigue utilizando os comandos de diagnóstico já aprendidos. Registre evidências antes de alterar qualquer configuração. Faça a correção mínima e repita os testes de homologação, verificando também os demais serviços.

## 6. Portfólio e entrega — Classroom 50

No seu repositório individual já associado ao Classroom 50, utilize:

```text
firewall/aula-23/
└── README.md
```

Inclua pré-diagnóstico, instalação/configuração (ou confirmação do estado anterior), resultados de homologação e o relatório do incidente: **Sintoma → Hipótese → Testes e evidências → Causa → Correção → Validação**.  Não inclua senhas, tokens, chaves privadas, dados de terceiros ou capturas com credenciais. Se não houve incidente por falta de tempo, registre que não foi aplicado, sem inventar resultados.

Na raiz do seu portfólio:

```bash
git status
git remote -v
git add firewall/aula-23/
git commit -m "Aula 23 - configuracao, homologacao e diagnostico"
git push
git status
```

Confirme que o commit está disponível no repositório individual do Classroom 50. Não envie ao repositório público da disciplina.
