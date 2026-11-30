# Aula 26 — Análise de pacotes com tcpdump

**Tempo de referência:** 120 minutos · Redes de Computadores II · IFAC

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

## 2. Instalação e preparação
Confirme tcpdump no servidor e cliente; instale se necessário. Verifique DNS, HTTP, SMTP e os serviços da aula anterior antes de capturar. Capture exclusivamente lab0 e ext0, quando disponível, com tráfego fictício; nunca host0, credenciais ou conteúdo de outros alunos.

## 3. Prática
Em terminal do servidor, execute uma captura por vez e gere o tráfego no cliente:
```bash
sudo tcpdump -ni lab0 -nn -c 20 'udp port 53 or tcp port 53'
sudo tcpdump -ni lab0 -nn -c 20 'tcp port 80'
sudo tcpdump -ni lab0 -nn -c 20 'tcp port 25 or tcp port 993'
```
Use dig, curl e openssl s_client para gerar tráfego controlado. Identifique SYN, SYN/ACK, ACK, FIN e RST quando observáveis. Com ext0, compare duas capturas filtradas por host 198.18.0.2; observe NAT e o proxy. Para guardar evidência, prefira transcrição de cabeçalhos; se precisar de pcap, capture apenas tráfego fictício sem credenciais e confira conteúdo antes de enviar.

## 4. Testes e homologação

Registre, para cada teste, o comando, resultado esperado e observado:

- Captura DNS, TCP/HTTP e e-mail/TLS associada a testes.
- Evidência de interface, filtro e horário.
- Comparação lab0/ext0 se disponível.

Só avance quando todos os requisitos aplicáveis estiverem funcionais e a homologação tiver sido confirmada. Não inicie a próxima etapa por conta própria.

## 5. Incidente controlado

Após a homologação, aguarde o professor inserir o incidente e apresentar o sintoma ou estado esperado. Não provoque a falha, não restaure backups indiscriminadamente e não reinicie o ambiente. Investigue utilizando os comandos de diagnóstico já aprendidos. Registre evidências antes de alterar qualquer configuração. Faça a correção mínima e repita os testes de homologação, verificando também os demais serviços.

## 6. Portfólio e entrega — Classroom 50

No seu repositório individual já associado ao Classroom 50, utilize:

```text
pacotes/aula-26/
└── README.md
```

Inclua pré-diagnóstico, instalação/configuração (ou confirmação do estado anterior), resultados de homologação e o relatório do incidente: **Sintoma → Hipótese → Testes e evidências → Causa → Correção → Validação**.  Não inclua senhas, tokens, chaves privadas, dados de terceiros ou capturas com credenciais. Se não houve incidente por falta de tempo, registre que não foi aplicado, sem inventar resultados.

Na raiz do seu portfólio:

```bash
git status
git remote -v
git add pacotes/aula-26/
git commit -m "Aula 26 - configuracao, homologacao e diagnostico"
git push
git status
```

Confirme que o commit está disponível no repositório individual do Classroom 50. Não envie ao repositório público da disciplina.
