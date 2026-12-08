# Aula 17: FTP: modos ativo/passivo, canais de dados e troubleshooting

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

Reutilize o vsftpd da Aula 16. Não recrie a raiz FTP nem o usuário. Confira ferramentas: no servidor, vsftpd e tcpdump. No cliente, lftp e netcat-openbsd. Instale apenas o que faltar (sudo apt install). Se o cliente não tiver acesso ao APT, solicite auxílio.

Servidor:
```bash
systemctl is-active vsftpd
sudo ss -lntp | grep ':21'
sudo grep -E '^(listen_address|local_root|pasv_enable|pasv_address|pasv_min_port|pasv_max_port)=' /etc/vsftpd.conf
ls -ld /srv/ftp/ftpuser /srv/ftp/ftpuser/arquivos
```
A raiz permanece sob controle de root. O diretório arquivos é a área de trabalho de ftpuser. A faixa passiva da Aula 16 é 40000 a 40010. Valide a configuração anterior. Se houver divergência, recupere apenas o requisito necessário da Aula 16.

## 3. Prática: controle e dados

Cliente: crie arquivo fictício com printf 'Teste FTP\n' > aula17.txt. Abra lftp -u ftpuser ftp://192.168.50.10 e informe a senha temporária quando solicitado.

```text
cd arquivos
set ftp:passive-mode true
ls
get servidor.txt
put aula17.txt
set ftp:passive-mode false
ls
get servidor.txt -o ativo-servidor.txt
set ftp:passive-mode true
bye
```

Em outro terminal no servidor, sudo tcpdump -ni lab0 -nn 'tcp port 21 or portrange 40000-40010'. Para modo ativo, capture TCP entre cliente e servidor em lab0, sem payload. Identifique quem inicia o canal de dados em cada modo e explique por que TCP/21 sozinho não comprova transferência. Não grave credenciais. Se houver tempo, compare com SFTP/SCP sobre SSH (porta 22) utilizando apenas a conta de laboratório autorizada. Não altere SSH nem a estrutura FTP.

Ferramentas: ss, systemctl, journalctl -u vsftpd, lftp, namei -l, id, tcpdump e log de transferências.

## 4. Testes e homologação

Registre, para cada teste, o comando, resultado esperado e observado:

- TCP/21 escuta somente em lab0.
- Login, listagem, download e upload funcionam no modo passivo.
- Teste em modo ativo e identificação dos canais de dados (registre restrições do ambiente, se houver).
- Evidência de transferência no servidor e retorno ao modo passivo.

Só avance quando todos os requisitos aplicáveis estiverem funcionais e a homologação tiver sido confirmada. Não inicie a próxima etapa por conta própria.

## 5. Incidente controlado

Após a homologação, aguarde o professor inserir o incidente e apresentar o sintoma ou estado esperado. Não provoque a falha, não restaure backups indiscriminadamente e não reinicie o ambiente. Investigue utilizando os comandos de diagnóstico já aprendidos. Registre evidências antes de alterar qualquer configuração. Faça a correção mínima e repita os testes de homologação, verificando também os demais serviços.

## 6. Portfólio e entrega: Classroom 50

No seu repositório individual já associado ao Classroom 50, utilize:

```text
transferencia/aula-17/
└── README.md
```

Inclua pré-diagnóstico, instalação/configuração (ou confirmação do estado anterior), resultados de homologação e o relatório do incidente: **Sintoma → Hipótese → Testes e evidências → Causa → Correção → Validação**. Inclua tabela ativo/passivo e evidência de controle e dados sem payload. Não inclua senhas, tokens, chaves privadas, dados de terceiros ou capturas com credenciais. Se não houve incidente por falta de tempo, registre que não foi aplicado, sem inventar resultados.

Na raiz do seu portfólio:

```bash
git status
git remote -v
git add transferencia/aula-17/
git commit -m "Aula 17 - configuracao, homologacao e diagnostico"
git push
git status
```

Confirme que o commit está disponível no repositório individual do Classroom 50. Não envie ao repositório público da disciplina.
