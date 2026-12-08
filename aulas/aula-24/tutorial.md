# Aula 24: Firewall de conteúdo e proxy Squid
**IFAC · Redes de Computadores II · 10/12/2026 · 100 minutos**

## 1. Objetivos
Implantar um proxy explícito restrito, aplicar ACLs por origem/destino, interpretar os códigos HTTP e logs, distinguir bloqueio de rede de bloqueio na aplicação. O exercício usa domínios fictícios e não depende de acesso à Internet.

```mermaid
flowchart LR
 C["Cliente"] -->|HTTP via proxy 3128| P{"Squid: ACL"}
 P -->|permitido| W["Origem HTTP :8000"]
 P -->|negado| X["HTTP 403"]
 C -. "acesso direto" .-> W
```

Um proxy recebe a requisição e abre sua própria conexão à origem. Diferentemente do NAT, são conexões distintas. Uma ACL define uma condição. A diretiva `http_access` decide pela primeira regra aplicável. Uma regra pode exigir várias ACLs simultaneamente (AND). HTTPS normalmente usa CONNECT: sem interceptação TLS, não se conhece o caminho ou conteúdo criptografado. Nesta prática CONNECT é negado. Não faça SSL Bump nem proxy aberto.

## 2. Preparação (20 min)

No servidor:
```bash
hostname
ip -br addr
dominio=$(postconf -hx mydomain)
echo "$dominio"
sudo nft list table inet r2_politica
command -v squid
```
Se o Squid não estiver instalado, execute `sudo apt-get install -y squid`. Caso os pacotes já tenham sido baixados, use também a opção `--no-download`. Verifique squid -v. Se faltar pacote ou houver erro dpkg, informe o professor, não apague arquivos do gerenciador de pacotes.

Escolha somente o cenário autorizado:
| Cenário | IP da origem | Porta |
|---|---|---|
| A: rede externa homologada na Aula 23 | 198.18.0.2 | 8000 |
| B: origem Nginx no próprio servidor | 192.168.50.10 | 8000 |

```bash
origem=192.168.50.10  # cenário B; no A substitua por 198.18.0.2
```

**Somente cenário B:** no servidor, confira que a porta 8000 está livre (sudo ss -lntp). Se já houver origem autorizada, reutilize após testar. Não sobrescreva. Crie /etc/nginx/conf.d/r2-origem.conf usando sudo nano:
```nginx
server {
    listen 192.168.50.10:8000;
    server_name _;
    location / {
        default_type text/plain;
        return 200 "Origem de teste Redes II";
    }
}
```
Use `sudo nginx -T` para verificar se o Nginx inclui conf.d/*.conf. Revise a configuração sem publicar informações sensíveis. Valide e recarregue:
```bash
sudo nginx -t && sudo systemctl reload nginx
```
No servidor, em ambos os cenários:
```bash
curl --noproxy '*' --max-time 5 "http://$origem:8000/"
```
Deve retornar HTTP funcional. No cenário B, este é um laboratório de ACL, não um teste de roteamento. O acesso direto à origem pode permanecer disponível. Não alegue que todo acesso passa pelo proxy.

## 3. DNS para os destinos fictícios

Localize a zona direta do domínio real já implantada na Aula 19:
```bash
sudo named-checkconf -z
sudo grep -R -n 'zone ' /etc/bind --include='*.conf*'
```
Identifique o arquivo indicado pela declaração file da zona (caminhos relativos usam o diretório do BIND). Faça backup desse arquivo e edite-o, preservando SOA, MX e demais registros. Se zona dinâmica, consulte o professor antes de editar. Acrescente ou ajuste três registros A, sem duplicidades:
```dns
educacao    IN A    192.168.50.10
noticias    IN A    192.168.50.10
jogos       IN A    192.168.50.10
```
No cenário A use 198.18.0.2 nos três. Incremente o serial do SOA. Substitua CAMINHO_DA_ZONA pelo caminho real:
```bash
sudo named-checkzone "$dominio" CAMINHO_DA_ZONA
sudo named-checkconf -z
sudo rndc reload "$dominio"
for nome in educacao noticias jogos; do
    dig @192.168.50.10 "$nome.$dominio" A +short
done
```
Cada nome deve retornar exclusivamente o IP da origem. Se não, corrija antes de configurar o proxy.

## 4. Política de acesso (30 min)

| Destino | Decisão |
|---|---|
| educacao.DOMINIO:8000 | Permitir |
| noticias.DOMINIO:8000 | Permitir |
| jogos.DOMINIO:8000 | Negar |
| Outros destinos, portas, CONNECT | Negar |
| Origem do cliente fora da rede lab | Negar |

No servidor, faça backup da configuração anterior:
```bash
sudo cp -a /etc/squid/squid.conf "/etc/squid/squid.conf.aula24.$(date +%Y%m%d-%H%M%S).bak"
```
Para este laboratório isolado, usaremos configuração mínima integral, não uma política de produção. As variáveis dominio e origem devem estar definidas no mesmo terminal. Confira echo "$dominio $origem". Execute:
```bash
sudo tee /etc/squid/squid.conf >/dev/null <<EOF
http_port 192.168.50.10:3128
dns_nameservers 192.168.50.10
acl rede_lab src 192.168.50.0/24
acl origem_sim dst $origem/32
acl porta_sim port 8000
acl permitidos dstdomain educacao.$dominio noticias.$dominio
acl CONNECT method CONNECT
http_access deny CONNECT
http_access allow rede_lab origem_sim porta_sim permitidos
http_access deny all
cache deny all
EOF
sudo squid -k parse && sudo systemctl restart squid
sudo systemctl is-active squid
sudo ss -lntp | grep ':3128'
```
O Squid consulta explicitamente o BIND do laboratório. Não depende do resolvedor de gerenciamento. A ACL `dst` limita o endereço real, `dstdomain` limita os nomes e `port` restringe a porta. cache deny all facilita comparar requisições reais. Se parse falhar, não reinicie: revise a linha informada e, se necessário, restaure seu backup.

## 5. Homologação (15 min)

No cliente, defina o domínio real e teste explicitamente o proxy, sem interferência de variáveis NO_PROXY:
```bash
dominio=empresa.test  # ajuste
for nome in educacao noticias jogos; do
    echo "$nome:"
    curl --noproxy '' -x http://192.168.50.10:3128 --max-time 8 \
      -sS -o /dev/null -w '%{http_code}\n' "http://$nome.$dominio:8000/"
done
```
Esperado: 200, 200, 403. O código 000 significa que não houve resposta HTTP. O status 503 indica indisponibilidade do serviço e, neste laboratório, pode estar associado a problemas de comunicação ou resolução da origem. No servidor:
```bash
sudo tail -n 20 /var/log/squid/access.log
sudo journalctl -u squid -n 30 --no-pager
```
Compare TCP_MISS/200 e TCP_DENIED/403 (rótulos podem variar). Teste IP direto pelo proxy: deve ser negado, pois não está na lista de nomes. Não teste destinos reais.

**Somente cenário A:** depois de confirmar NAT, proxy e proteção r2_guard, bloqueie o acesso direto do cliente à origem (não o tráfego OUTPUT do Squid). Verifique antes que rally_proxy não existe:
```bash
sudo nft add table inet rally_proxy
sudo nft 'add chain inet rally_proxy encaminhamento { type filter hook forward priority -10; policy accept; }'
sudo nft add rule inet rally_proxy encaminhamento iifname lab0 oifname ext0 ip daddr 198.18.0.2 tcp dport 8000 counter drop
```
No cliente, curl --noproxy '*' --max-time 5 http://198.18.0.2:8000/ deve falhar. O teste mediado para educacao deve continuar em 200. Não remova r2_guard. No cenário B, apenas compare ACLs. Não altere FORWARD.

## 6. Chamado técnico (25 min)

Após homologação e autorização, execute o [INC-024](Chamado%20T%C3%A9cnico%20INC-024.md). Preserve o requisito de proxy restrito. Nunca resolva com http_access allow all. Utilize matriz de testes, logs, configuração efetiva e validação sintática antes de recarregar.

## 7. Entrega integrada (finalizar na sexta-feira)
No portfólio individual Classroom 50, use **seguranca/aula-24/README.md** (sem acento no caminho). Inclua:
- Aula 22: matriz, política nftables e INC-022.
- Aula 23: topologia, evidência NAT real ou demonstração identificada.
- Aula 24: DNS, ACL, testes, logs e INC-024.
- Para cada incidente: sintoma → hipótese → teste/evidência → causa → correção → validação.
- Comparação firewall de pacotes × proxy e limitações de HTTPS.

Anexe política e configurações sanitizadas se úteis. Não inclua segredos. Se um incidente não foi aplicado, indique isso. Na sexta, confira git status, git add seguranca/aula-24/, git commit -m "Seguranca integrada: aulas 22 a 24", git push e confirme o commit remoto.

Referências: [Squid ACL](https://www.squid-cache.org/Doc/config/acl/) · [http_access](https://www.squid-cache.org/Doc/config/http_access/) · [dns_nameservers](https://www.squid-cache.org/Doc/config/dns_nameservers/).
