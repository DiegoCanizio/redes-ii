# Aula 27 — Troubleshooting integrado de serviços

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

## 2. Preparação e configuração
Não reinstale serviços funcionais. Verifique ferramentas já usadas: ip, ping, dig, ss, systemctl, journalctl, curl, lftp, nc, openssl s_client, nft, squid -k parse e tcpdump. Recupere configurações versionadas somente se necessárias e após justificar a alteração.

## 3. Prática integrada
Execute um teste funcional por camada, não apenas um comando de status: DHCP e resolução DNS, HTTP, FTP, SMTP com entrega local, leitura IMAP protegida, firewall e proxy. Compare o resultado com seu portfólio. Use a cadeia interface → endereço → rota → DNS → porta → serviço → aplicação → política; selecione a ferramenta pela hipótese, não por tentativa aleatória.

## 4. Testes e homologação

Registre, para cada teste, o comando, resultado esperado e observado:

- Matriz de testes funcionais dos serviços existentes.
- Evidência de pelo menos uma validação por camada.
- Configurações homologadas sem alterar a gerência.

Só avance quando todos os requisitos aplicáveis estiverem funcionais e a homologação tiver sido confirmada. Não inicie a próxima etapa por conta própria.

## 5. Incidente controlado

Após a homologação, aguarde o professor inserir o incidente e apresentar o sintoma ou estado esperado. Não provoque a falha, não restaure backups indiscriminadamente e não reinicie o ambiente. Investigue utilizando os comandos de diagnóstico já aprendidos. Registre evidências antes de alterar qualquer configuração. Faça a correção mínima e repita os testes de homologação, verificando também os demais serviços.

## 6. Portfólio e entrega — Classroom 50

No seu repositório individual já associado ao Classroom 50, utilize:

```text
integracao/aula-27/
└── README.md
```

Inclua pré-diagnóstico, instalação/configuração (ou confirmação do estado anterior), resultados de homologação e o relatório do incidente: **Sintoma → Hipótese → Testes e evidências → Causa → Correção → Validação**.  Não inclua senhas, tokens, chaves privadas, dados de terceiros ou capturas com credenciais. Se não houve incidente por falta de tempo, registre que não foi aplicado, sem inventar resultados.

Na raiz do seu portfólio:

```bash
git status
git remote -v
git add integracao/aula-27/
git commit -m "Aula 27 - configuracao, homologacao e diagnostico"
git push
git status
```

Confirme que o commit está disponível no repositório individual do Classroom 50. Não envie ao repositório público da disciplina.
