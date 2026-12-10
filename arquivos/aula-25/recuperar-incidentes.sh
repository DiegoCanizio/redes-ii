#!/usr/bin/env bash
# IFAC | Redes II | Aula 25: recuperacao dos incidentes ja estudados
# Uso dentro do proprio servidor de laboratorio. Nao executa no host.
set -Eeuo pipefail
export LC_ALL=C
umask 077
die(){ printf 'ERRO: %s\n' "$*" >&2; exit 1; }
usage(){
    cat <<'USO'
Uso: sudo bash recuperar-incidentes.sh diagnostico
     sudo bash recuperar-incidentes.sh preparar|aplicar|status|restaurar 16|17|18|19|21|22|24
16 e 17 representam o mesmo incidente FTP. 21 inclui a Aula 20.
23 nao tem incidente: consulte o tutorial e o professor para provisionamento.
Diagnostico nao altera configuracoes; preparar verifica requisitos locais.
Antes de aplicar, homologue pelo cliente conforme o roteiro.
Restaurar e uma ferramenta de recuperacao; registre suas evidencias antes.
USO
}
if [[ ${1:-} == --help || ${1:-} == -h ]]; then usage; exit 0; fi
[[ $EUID == 0 ]] || die "Use sudo dentro de seu servidor."
[[ $(hostname -s) =~ ^srv-r2-(s(0[1-9]|1[0-9]|2[0-6])|test)$ ]] || die "Execute somente no seu servidor srv-r2-sNN, nao no host ou cliente."
systemd-detect-virt --container --quiet || die "Fora de container."
ip -4 -o addr show dev lab0 | grep -Fq '192.168.50.10/24' || die "Endereco de lab0 inesperado."
action=${1:-}; id=${2:-}
if [[ $action == diagnostico && $# == 1 ]]; then
    echo "=== DIAGNOSTICO LOCAL: $(hostname -s) ==="
    date -Is
    ip -br addr; ip route; ss -lntup
    echo "=== Servicos (inativo nao significa incidente) ==="
    for unit in kea-dhcp4-server bind9 nginx vsftpd postfix dovecot squid; do
        printf '%s: ' "$unit"; systemctl is-active "$unit" || true
    done
    echo "=== FTP: Aula 16/17 ==="
    grep -E '^(write_enable|local_enable|pasv_min_port|pasv_max_port)=' /etc/vsftpd.conf 2>/dev/null || true
    echo "=== SMTP e DNS: Aulas 18/19/24 ==="
    if command -v postconf >/dev/null; then
        postconf mydomain mydestination inet_interfaces home_mailbox transport_maps header_checks || true
        postqueue -p || true
        domain=$(postconf -hx mydomain || true)
        if [[ $domain =~ ^empresa[0-9]*\.test$ ]] && command -v dig >/dev/null; then
            for n in mail educacao noticias jogos; do
                printf '%s.%s: ' "$n" "$domain"
                dig @192.168.50.10 "$n.$domain" A +short +time=2 +tries=1 || true
            done
            dig @192.168.50.10 "$domain" MX +short +time=2 +tries=1 || true
        else echo "Dominio inesperado ou dig ausente; consulte Aula 19."; fi
    fi
    echo "=== Dovecot e TLS: Aulas 20/21 ==="
    if command -v doveconf >/dev/null; then
        dovecot --version || true
        for param in ssl mail_driver mail_path mail_inbox_path mail_location auth_allow_cleartext disable_plaintext_auth; do
            value=$(doveconf -h "$param" 2>/dev/null) && printf '%s = %s\n' "$param" "$value" || true
        done
    fi
    if [[ -f /etc/ssl/certs/rally-mail.crt ]]; then
        openssl x509 -in /etc/ssl/certs/rally-mail.crt -noout -subject -dates -ext subjectAltName || true
    fi
    echo "=== Firewall/NAT/proxy: Aulas 22/23/24 ==="
    nft list tables || true
    for table in 'inet r2_politica' 'inet r2_inc022' 'inet r2_guard' 'ip rally_nat' 'inet rally_proxy'; do
        read -r family name <<< "$table"
        nft list table "$family" "$name" 2>/dev/null || true
    done
    ip -br addr show ext0 2>/dev/null || echo "ext0 ausente: confirme cenario A/B."
    sysctl net.ipv4.ip_forward || true
    if command -v squid >/dev/null; then
        squid -k parse 2>&1 | tail -n 5 || true
        grep -E '^[[:space:]]*(http_port|acl|http_access|dns_nameservers)' /etc/squid/squid.conf || true
    fi
    echo "=== Estados administrativos (podem ser residuais) ==="
    find /run/redes2-incidentes -mindepth 1 -maxdepth 2 -type d -print 2>/dev/null || true
    echo "Diagnostico local concluido. Compare com o roteiro e teste pelo cliente."
    exit 0
fi
[[ $# == 2 && $action =~ ^(preparar|aplicar|status|restaurar)$ && $id =~ ^(16|17|18|19|21|22|24)$ ]] || { usage; exit 2; }
# Evita intervencoes simultaneas por esta ferramenta.
mkdir -p /run/redes2-incidentes
if [[ $action != status ]]; then
    exec 8>/run/redes2-incidentes/aula25.lock
    flock -n 8 || die "Outra operacao da Aula 25 em curso."
fi
if [[ $action == aplicar || $action == restaurar ]]; then
    echo "Ambiente: $(hostname -s) | Aula $id | $action"
    if [[ $action == aplicar ]]; then
        echo "Confirme que os requisitos foram validados PELO CLIENTE e que nao ha outro incidente ativo sobre o mesmo servico."
    else
        echo "Confirme que registrou os sintomas, testes e evidencias antes de restaurar."
    fi
    read -r -p "Digite SIM para continuar: " answer
    [[ $answer == SIM ]] || die "Cancelado."
fi
smtp_local(){
    local state=/run/redes2-incidentes/av-smtp
    local interfaces
    interfaces=$(postconf -hx inet_interfaces) || die "Postfix ausente."
    case "$action" in
      preparar|aplicar)
        systemctl is-active --quiet postfix || die "Postfix inativo; consulte Aula 18."
        postfix check
        ss -H -lnt 'sport = :25' | grep -Eq '192\.168\.50\.10:25|0\.0\.0\.0:25|\*:25' || die "SMTP sem listener de laboratorio."
        [[ $(postconf -hx home_mailbox) == Maildir/ ]] || die "Maildir ausente."
        id alice >/dev/null; id bob >/dev/null
        [[ ! -e $state && ! -e /run/redes2-incidentes/smtp-aula19-avancado ]] || die "Incidente SMTP anterior pendente."
        [[ -z $(postconf -hx transport_maps) && -z $(postconf -hx header_checks) ]] || die "INC-019 ou mapas existentes; nao sobrepor."
        if [[ $action == aplicar ]]; then
            mkdir -m 700 "$state"
            touch "$state/aplicado"
            if ! systemctl stop postfix; then
                systemctl start postfix && rm -f "$state/aplicado" && rmdir "$state"
                die "Falha na aplicacao."
            fi
            echo "INC-018 aplicado: Postfix interrompido. Teste porta 25 pelo cliente."
        else echo "Requisitos locais OK. Confirme entrega pelo cliente."; fi
        ;;
      status)
        systemctl is-active postfix || true
        printf 'inet_interfaces = %s\n' "$interfaces"
        ss -lnt 'sport = :25'
        [[ ! -e $state ]] || echo "Estado INC-018 presente."
        ;;
      restaurar)
        [[ -f $state/aplicado ]] || die "Sem registro da variante de parada. Se inet_interfaces estiver em loopback, consulte Aula 18 e professor; nao sobrescreva configuracao."
        postfix check
        systemctl start postfix
        systemctl is-active --quiet postfix
        rm -f "$state/aplicado"; rmdir "$state"
        echo "Postfix iniciado. Valide SMTP e entrega pelo cliente."
        ;;
    esac
}
ftp_local() (
set -Eeuo pipefail
export LC_ALL=C
umask 077
action=$1
conf=/etc/vsftpd.conf
state=/run/redes2-incidentes/ftp
backup=$state/original

die() { echo "ERRO: $*" >&2; exit 1; }
systemd-detect-virt --container --quiet || die "Execução fora de container."
ip link show lab0 >/dev/null || die "Interface lab0 ausente."
[[ -f $conf && ! -L $conf ]] || die "Configuração ausente ou link simbólico."
mkdir -p /run/redes2-incidentes
exec 9>/run/redes2-incidentes/ftp.lock
flock -n 9 || die "Outra operação FTP está em andamento."

baseline() {
    systemctl is-active --quiet vsftpd || die "vsftpd não está ativo."
    [[ $(grep -c '^write_enable=' "$conf" || true) == 1 ]] ||
        die "Esperada exatamente uma diretiva write_enable."
    grep -qx 'write_enable=YES' "$conf" ||
        die "Baseline exige write_enable=YES."
    [[ ! -e $state ]] || die "Backup ou estado anterior presente; inspecione/restaure."
}

case "$action" in
    preparar)
        baseline
        echo "Configuração pronta. Confirme login, listagem, download e upload pelo cliente."
        ;;
    aplicar)
        baseline
        mkdir -m 700 "$state"
        cp -a -- "$conf" "$backup"
        if ! sed -i 's/^write_enable=YES$/write_enable=NO/' "$conf" ||
           ! systemctl restart vsftpd ||
           ! systemctl is-active --quiet vsftpd; then
            echo "Falha ao aplicar; tentando restaurar backup." >&2
            if cp -a -- "$backup" "$conf" &&
               systemctl restart vsftpd &&
               systemctl is-active --quiet vsftpd; then
                rm -f -- "$backup" "$state/aplicado"
                rmdir "$state"
                die "Incidente não aplicado; configuração original restaurada."
            fi
            die "Rollback falhou. Backup preservado em $backup; inspecione logs."
        fi
        touch "$state/aplicado"
        echo "Incidente aplicado. Teste pelo cliente: leitura funciona; upload deve falhar."
        ;;
    status)
        grep -n '^write_enable=' "$conf" || true
        systemctl is-active vsftpd || true
        if [[ -f $backup ]]; then
            echo "Backup disponível."
        else
            echo "Sem backup de incidente."
        fi
        ;;
    restaurar)
        [[ -f $backup ]] || die "Sem backup; nenhuma alteração realizada."
        [[ $(grep -c '^write_enable=' "$conf" || true) == 1 ]] || die "Diretiva divergente. Revise Aula 17."
        if grep -qx 'write_enable=NO' "$conf"; then
            sed -i 's/^write_enable=NO$/write_enable=YES/' "$conf"
        elif ! grep -qx 'write_enable=YES' "$conf"; then
            die "Diretiva divergente. Backup preservado."
        fi
        if ! systemctl restart vsftpd ||
           ! systemctl is-active --quiet vsftpd; then
            die "Serviço não recuperado; backup preservado em $backup."
        fi
        rm -f -- "$backup" "$state/aplicado"
        rmdir "$state"
        echo "Configuração restaurada. Valide login, listagem, download e upload."
        ;;
esac
)
mail_local() (
set -Eeuo pipefail
export LC_ALL=C
umask 077
action=$1
state=/run/redes2-incidentes/smtp-aula19-avancado
transport=/etc/postfix/aula19-transport
headers=/etc/postfix/aula19-headers
die() { echo "ERRO: $*" >&2; exit 1; }
systemd-detect-virt --container --quiet || die "Fora de container."
ip link show lab0 >/dev/null || die "lab0 ausente."
mkdir -p /run/redes2-incidentes
exec 9>/run/redes2-incidentes/aula19-avancado.lock
flock -n 9 || die "Operacao em andamento."
domain=$(postconf -hx mydomain)
[[ $domain =~ ^empresa[0-9]*\.test$ ]] || die "Dominio inesperado: $domain"
domain_regex=$(printf '%s' "$domain" | sed 's/\./\\./g')
smtp_active() {
    systemctl is-active --quiet postfix &&
    ss -H -lnt 'sport = :25' |
        awk '$4 == "192.168.50.10:25" {ok=1} END {exit !ok}'
}
baseline() {
    [[ ! -e /run/redes2-incidentes/av-smtp ]] || die "INC-018 pendente; recupere antes."
    smtp_active || die "SMTP indisponivel na lab0."
    postfix check || die "Configuracao inicial invalida."
    id alice >/dev/null 2>&1 || die "Alice inexistente."
    id bob >/dev/null 2>&1 || die "Bob inexistente."
    [[ $(postconf -h config_directory) == /etc/postfix ]] || die "config_directory inesperado."
    [[ -f /etc/postfix/main.cf && ! -L /etc/postfix/main.cf ]] || die "main.cf invalido."
    [[ $(postconf -hx home_mailbox) == Maildir/ ]] || die "Maildir nao configurado."
    destinations=$(postconf -hx mydestination | tr ',[:space:]' '\n')
    grep -Fxi -- "$domain" <<< "$destinations" >/dev/null || die "Dominio nao local."
    for param in transport_maps header_checks content_filter smtp_fallback_relay; do
        [[ -z $(postconf -hx "$param") ]] || die "$param ja configurado."
    done
    [[ $(postconf -hx local_transport) == local:* ]] || die "Transporte local diferente."
    [[ $(postconf -hx default_transport) == smtp* ]] || die "Transporte SMTP diferente."
    maps=$(postconf -m)
    grep -qx regexp <<< "$maps" || die "regexp indisponivel."
    listeners=$(ss -H -lnt 'sport = :2525')
    [[ -z $listeners ]] || die "Porta 2525 ocupada."
    queue=$(postqueue -j) || die "Fila indisponivel."
    [[ -z $queue ]] || die "Fila inicial nao vazia; investigar, nunca apagar."
    for path in "$state" "$transport" "$headers" /run/redes2-incidentes/postfix; do
        [[ ! -e "$path" && ! -L "$path" ]] || die "Estado anterior: $path"
    done
}
restore_config() {
    local current_transport current_headers
    current_transport=$(postconf -h transport_maps) || return 1
    current_headers=$(postconf -h header_checks) || return 1
    [[ -z $current_transport || $current_transport == "regexp:$transport" ]] || return 1
    [[ -z $current_headers || $current_headers == "regexp:$headers" ]] || return 1
    postconf -e 'transport_maps =' 'header_checks =' &&
        postfix check && postfix reload && smtp_active
}
cleanup_incident() {
    rm -f -- "$transport" "$headers" "$state/main.cf.original"
    rmdir "$state"
}
case "$action" in
    preparar)
        baseline
        echo "Dominio: $domain. Confirme entrega normal para Alice e Bob pelo cliente."
        ;;
    aplicar)
        baseline
        mkdir -m 700 "$state"
        cp -a /etc/postfix/main.cf "$state/main.cf.original"
        if printf '/^bob@%s$/ smtp:[127.0.0.1]:2525\n' "$domain_regex" > "$transport" &&
           printf '%s\n' '/^Subject:[[:space:]]*INC019-URGENTE[[:space:]]*$/ HOLD' > "$headers" &&
           chmod 644 "$transport" "$headers" &&
           [[ $(postmap -q "bob@$domain" "regexp:$transport") == "smtp:[127.0.0.1]:2525" ]] &&
           [[ $(postmap -q "Subject: INC019-URGENTE" "regexp:$headers") == HOLD ]] &&
           postconf -e "transport_maps = regexp:$transport" "header_checks = regexp:$headers" &&
           postfix check && postfix reload && smtp_active; then
            echo "INC-019 aplicado em $domain. Homologue os quatro envios."
        else
            echo "Falha na aplicacao; tentando reverter." >&2
            if restore_config; then
                cleanup_incident
                die "Incidente cancelado."
            fi
            die "Restauracao pendente. Backup preservado."
        fi
        ;;
    status)
        postconf mydomain transport_maps header_checks
        systemctl is-active postfix || true
        ss -lnt 'sport = :25'
        postqueue -p
        ;;
    restaurar)
        [[ -f "$state/main.cf.original" ]] || die "Backup inexistente."
        restore_config || die "Configuracao divergente ou falha de reload. Backup preservado."
        cleanup_incident
        echo "Configuracao restaurada. Fila preservada; recuperar IDs individualmente."
        postqueue -p
        ;;
esac
)
tls_local() (
set -Eeuo pipefail
export LC_ALL=C
umask 077
action=$1
state=/run/redes2-incidentes/email-integrado
main=/etc/dovecot/dovecot.conf
override=/etc/dovecot/inc020-021.conf
assets=/etc/dovecot/inc020-021-tls
include="!include $override"
cert=/etc/ssl/certs/rally-mail.crt
folder=Arquivo-2026
die(){ echo "ERRO: $*" >&2; exit 1; }
systemd-detect-virt --container --quiet || die "Fora de container."
ip link show lab0 >/dev/null || die "lab0 ausente."
mkdir -p /run/redes2-incidentes
exec 9>/run/redes2-incidentes/email-integrado.lock
flock -n 9 || die "Operacao concorrente."
domain=$(postconf -hx mydomain)
[[ $domain =~ ^empresa[0-9]*\.test$ ]] || die "Dominio inesperado: $domain"
mailhost=mail.$domain
version=$(dovecot --version)
case "$version" in
    2.3.*) major=23 ;;
    2.4.*) major=24 ;;
    *) die "Versao nao suportada: $version" ;;
esac
mid(){ printf '<inc020-021-m%s@%s>' "$1" "$domain"; }
count(){
    local result
    result=$(doveadm search -u "$1" mailbox "$2" HEADER Message-ID "$(mid "$3")") || return 1
    awk 'NF {n++} END {print n+0}' <<< "$result"
}
tls_ok(){
    local port=$1
    if [[ $port == 25 ]]; then
        timeout 12 openssl s_client -brief -starttls smtp -connect "192.168.50.10:$port" \
            -servername "$mailhost" -verify_hostname "$mailhost" -verify_return_error \
            -CAfile "$cert" </dev/null >/dev/null 2>&1
    else
        timeout 12 openssl s_client -brief -connect "192.168.50.10:$port" \
            -servername "$mailhost" -verify_hostname "$mailhost" -verify_return_error \
            -CAfile "$cert" </dev/null >/dev/null 2>&1
    fi
}
fingerprint(){
    local port=$1 tmp result
    tmp=$(mktemp) || return 1
    # Somente inspecao do certificado, sem autenticacao ou credenciais.
    timeout 12 openssl s_client -connect "192.168.50.10:$port" \
        -servername "$mailhost" -showcerts </dev/null >"$tmp" 2>/dev/null || true
    result=$(openssl x509 -in "$tmp" -noout -fingerprint -sha256) || { rm -f "$tmp"; return 1; }
    rm -f "$tmp"
    printf '%s\n' "$result"
}
baseline(){
    [[ ! -e /run/redes2-incidentes/av-smtp && ! -e /run/redes2-incidentes/smtp-aula19-avancado ]] || die "INC-018/019 pendente; recupere antes."
    [[ -z $(postconf -hx transport_maps) && -z $(postconf -hx header_checks) ]] || die "Mapas SMTP pendentes; consulte Aula 19."
    local u n all inbox p
    systemctl is-active --quiet postfix || die "Postfix inativo."
    systemctl is-active --quiet dovecot || die "Dovecot inativo."
    [[ -f $main && ! -L $main && -f $cert ]] || die "Arquivos base ausentes."
    [[ $(postconf -hx home_mailbox) == Maildir/ ]] || die "Postfix fora do Maildir."
    [[ $(doveconf -h ssl) == required ]] || die "TLS nao obrigatorio no Dovecot."
    if [[ $major == 24 ]]; then
        [[ $(doveconf -h mail_driver) == maildir ]] || die "mail_driver incorreto."
        [[ $(doveconf -h mail_path) == '~/Maildir' ]] || die "mail_path incorreto."
        [[ $(doveconf -h mail_inbox_path) == '~/Maildir' ]] || die "mail_inbox_path incorreto."
        [[ $(doveconf -h auth_allow_cleartext) == no ]] || die "Autenticacao clara permitida."
    else
        [[ $(doveconf -h mail_location) == 'maildir:~/Maildir' ]] || die "mail_location incorreto."
        [[ $(doveconf -h disable_plaintext_auth) == yes ]] || die "Autenticacao clara permitida."
    fi
    doveconf -n >/dev/null || die "Configuracao invalida."
    for p in "$state" "$override" "$assets"; do
        [[ ! -e $p && ! -L $p ]] || die "Artefato anterior: $p"
    done
    if grep -Fxq "$include" "$main"; then die "Include anterior encontrado."; fi
    for p in 25 993 995; do tls_ok "$p" || die "TLS baseline falhou na porta $p."; done
    for n in 01 02 03 04 05 06; do
        u=bob; [[ $n != 04 && $n != 05 && $n != 06 ]] || u=alice
        all=$(count "$u" '*' "$n") || die "Busca falhou: M$n"
        inbox=$(count "$u" INBOX "$n") || die "Busca INBOX falhou: M$n"
        [[ $all == 1 && $inbox == 1 ]] || die "M$n deve existir uma unica vez em INBOX de $u."
    done
    all=$(doveadm mailbox list -u bob) || die "Nao foi possivel listar caixas."
    if grep -Fxq "$folder" <<< "$all"; then
        local existing
        existing=$(doveadm search -u bob mailbox "$folder" ALL) || die "Busca da pasta falhou."
        [[ -z $existing ]] || die "Pasta de destino possui mensagens; preservar e consultar professor."
    fi
    all=$(doveadm mailbox list -s -u bob) || die "Nao foi possivel listar inscricoes."
    if grep -Fxq "$folder" <<< "$all"; then die "Inscricao preexistente."; fi
}
move_checked(){
    local n=$1 src=$2 dst=$3 all a b
    all=$(count bob '*' "$n") || return 1
    a=$(count bob "$src" "$n") || return 1
    b=$(count bob "$dst" "$n") || return 1
    [[ $all == 1 && $a == 1 && $b == 0 ]] || return 1
    doveadm move -u bob "$dst" mailbox "$src" HEADER Message-ID "$(mid "$n")" || return 1
    [[ $(count bob "$src" "$n") == 0 && $(count bob "$dst" "$n") == 1 && $(count bob '*' "$n") == 1 ]]
}
restore_steps(){
    local n a b all p
    [[ -f $state/domain && $(cat "$state/domain") == "$domain" ]] || return 1
    # Remove somente a linha de include inserida; preserva outras edicoes.
    if grep -Fxq "$include" "$main"; then
        sed -i '\|^!include /etc/dovecot/inc020-021.conf$|d' "$main" || return 1
    fi
    doveconf -n >/dev/null && systemctl reload dovecot || return 1
    for p in 25 993 995; do tls_ok "$p" || return 1; done
    for n in 02 03; do
        all=$(count bob '*' "$n") || return 1
        a=$(count bob INBOX "$n") || return 1
        [[ $all == 1 ]] || return 1
        [[ $a != 1 ]] || continue
        b=$(count bob "$folder" "$n") || return 1
        [[ $b == 1 && $a == 0 ]] || return 1
        move_checked "$n" "$folder" INBOX || return 1
    done
    # Preservar a pasta, pois pode conter mensagens posteriores.
    # Preservar artefatos TLS se ainda referenciados em outras configuracoes.
    if grep -R -F "$assets/" /etc/dovecot --include='*.conf' \
        --exclude='inc020-021.conf' >/dev/null 2>&1; then return 1; fi
    rm -f -- "$override" "$assets/cert.pem" "$assets/key.pem" || return 1
    if [[ -d $assets ]]; then rmdir "$assets" || return 1; fi
    rm -f -- "$state/domain" "$state/dovecot.conf.original" || return 1
    rmdir "$state"
}
apply_steps(){
    local wrongfp actual subscribed p
    mkdir -m 700 "$assets" || return 1
    openssl req -x509 -newkey rsa:2048 -nodes -days 30 \
        -subj "/CN=arquivo.$domain" -addext "subjectAltName=DNS:arquivo.$domain" \
        -keyout "$assets/key.pem" -out "$assets/cert.pem" >/dev/null 2>&1 || return 1
    chmod 600 "$assets/key.pem" || return 1
    if [[ $major == 24 ]]; then
        printf 'ssl_server_cert_file = %s/cert.pem\nssl_server_key_file = %s/key.pem\n' "$assets" "$assets" >"$override" || return 1
    else
        printf 'ssl_cert = <%s/cert.pem\nssl_key = <%s/key.pem\n' "$assets" "$assets" >"$override" || return 1
    fi
    printf '\n%s\n' "$include" >>"$main" || return 1
    doveconf -n >/dev/null && systemctl reload dovecot || return 1
    wrongfp=$(openssl x509 -in "$assets/cert.pem" -noout -fingerprint -sha256) || return 1
    for p in 993 995; do
        actual=$(fingerprint "$p") || return 1
        [[ $actual == "$wrongfp" ]] || return 1
        if tls_ok "$p"; then return 1; fi
    done
    tls_ok 25 || return 1
    local folders
    folders=$(doveadm mailbox list -u bob) || return 1
    if ! grep -Fxq "$folder" <<< "$folders"; then
        doveadm mailbox create -u bob "$folder" || return 1
    fi
    subscribed=$(doveadm mailbox list -s -u bob) || return 1
    if grep -Fxq "$folder" <<< "$subscribed"; then
        doveadm mailbox unsubscribe -u bob "$folder" || return 1
    fi
    move_checked 02 INBOX "$folder" || return 1
    move_checked 03 INBOX "$folder" || return 1
}
case "$action" in
    preparar)
        baseline
        echo "APTO: $domain / Dovecot $version. Confirme login e leitura segura pelo cliente."
        ;;
    aplicar)
        baseline
        mkdir -m 700 "$state"
        cp -a "$main" "$state/dovecot.conf.original"
        printf '%s\n' "$domain" >"$state/domain"
        if apply_steps; then
            echo "INC-020/021 aplicado. SMTP preservado; valide efeitos no cliente."
        else
            echo "Falha de aplicacao: tentativa de restauracao seletiva." >&2
            if restore_steps; then die "Aplicacao cancelada, mensagens e TLS restaurados."; fi
            die "Restauracao pendente; preservar estado e investigar."
        fi
        ;;
    status)
        echo "Dominio: $domain / $version"
        for p in 25 993 995; do
            if tls_ok "$p"; then echo "TLS $p: OK"; else echo "TLS $p: FALHA"; fi
        done
        doveadm mailbox list -u bob
        echo "Inscricoes:"; doveadm mailbox list -s -u bob
        for n in 01 02 03 04 05 06; do
            u=bob; [[ $n != 04 && $n != 05 && $n != 06 ]] || u=alice
            a=$(count "$u" INBOX "$n"); b=$(count "$u" '*' "$n")
            printf 'M%s %s: INBOX=%s total=%s\n' "$n" "$u" "$a" "$b"
        done
        ;;
    restaurar)
        [[ -f $state/dovecot.conf.original ]] || die "Estado inexistente."
        restore_steps || die "Restauracao incompleta; preservar backup e investigar."
        echo "TLS e mensagens restaurados; pasta criada preservada."
        ;;
esac
)
security_local() (
set -Eeuo pipefail
export LC_ALL=C
umask 077
op=$1
die(){ echo "ERRO: $*" >&2; exit 1; }
systemd-detect-virt --container --quiet || die "Fora de container."
ip -4 addr show dev lab0 | grep -Fq '192.168.50.10/24' || die "lab0 nao corresponde ao servidor."
base=/run/redes2-incidentes/seguranca
mkdir -p "$base"
exec 9>"$base/lock"
flock -n 9 || die "Outra operacao em curso."
domain=$(postconf -hx mydomain)
[[ $domain =~ ^empresa[0-9]*\.test$ ]] || die "Dominio nao homologado: $domain"
fw=r2_inc022
fst=$base/inc022
pst=$base/inc024
conf=/etc/squid/squid.conf
good="acl permitidos dstdomain educacao.$domain noticias.$domain"
bad="acl permitidos dstdomain educacao.$domain jogos.$domain"
fw_rules(){
    cat <<'NFT'
table inet r2_inc022 {
  chain entrada {
    type filter hook input priority -20; policy accept;
    iifname "lab0" ip daddr 192.168.50.10 tcp dport { 53, 80 } counter drop
  }
}
NFT
}
fw_pre(){
    command -v nft >/dev/null || die "nft ausente."
    nft list table inet r2_politica >/dev/null || die "Politica da Aula 22 ausente."
    nft list ruleset >/dev/null || die "Sem acesso nftables."
    [[ ! -e $fst ]] || die "Estado INC-022 existente; verificar/restaurar."
    if nft list table inet "$fw" >/dev/null 2>&1; then die "Tabela incidente preexistente."; fi
    fw_rules | nft -c -f - || die "Validacao nft falhou."
}
proxy_pre(){
    local origem nome resposta codigo
    command -v dig >/dev/null || die "dig ausente; consulte Aula 19."
    command -v curl >/dev/null || die "curl ausente."
    [[ $(grep -Ec '^[[:space:]]*acl[[:space:]]+origem_sim[[:space:]]' "$conf" || true) == 1 ]] || die "ACL origem_sim divergente."
    origem=$(awk '$1=="acl" && $2=="origem_sim" && $3=="dst" && NF==4 {print $4}' "$conf")
    case "$origem" in
        198.18.0.2/32) ip -4 addr show dev ext0 | grep -Fq '198.18.0.1/24' || die "ext0 ausente/incorreta; solicite professor." ;;
        192.168.50.10/32) ;;
        *) die "Origem nao corresponde ao cenario A ou B." ;;
    esac
    origem=$(printf '%s' "$origem" | cut -d/ -f1)
    for nome in educacao noticias jogos; do
        resposta=$(dig @192.168.50.10 "$nome.$domain" A +short +time=2 +tries=1) || die "Consulta falhou: $nome"
        [[ $resposta == "$origem" ]] || die "DNS $nome.$domain: esperado $origem; obtido $resposta. Consulte Aula 24, secao 3."
    done
    codigo=$(curl --noproxy '*' -sS --max-time 5 -o /dev/null -w '%{http_code}' "http://$origem:8000/") || die "Origem HTTP indisponivel."
    [[ $codigo == 200 ]] || die "Origem HTTP retornou $codigo, esperado 200."
    [[ ! -e $pst ]] || die "Estado INC-024 existente."
    if nft list table inet "$fw" >/dev/null 2>&1; then die "INC-022 ainda ativo."; fi
    nft list table inet r2_politica >/dev/null || die "Politica Aula 22 ausente."
    systemctl is-active --quiet squid || die "Squid inativo."
    [[ -f $conf && ! -L $conf ]] || die "squid.conf ausente ou link."
    squid -k parse >/dev/null 2>&1 || die "Configuracao Squid invalida."
    [[ $(grep -Fxc "$good" "$conf" || true) == 1 ]] || die "ACL esperada nao encontrada exatamente uma vez."
    [[ $(grep -Ec '^[[:space:]]*acl[[:space:]]+permitidos[[:space:]]' "$conf" || true) == 1 ]] || die "ACL adicional: revisar manualmente."
}
replace_line(){
    local from=$1 to=$2 tmp
    [[ $(grep -Fxc "$from" "$conf" || true) == 1 ]] || return 1
    tmp=$(mktemp /etc/squid/.r2-edit.XXXXXX) || return 1
    # Preserva dono, modo e atributos do arquivo existente.
    cp -a "$conf" "$tmp" || { rm -f "$tmp"; return 1; }
    if ! awk -v from="$from" -v to="$to" '{if($0==from) print to; else print}' "$conf" >"$tmp"; then rm -f "$tmp"; return 1; fi
    mv -T "$tmp" "$conf"
}
reload_proxy(){
    squid -k parse >/dev/null 2>&1 && systemctl restart squid && systemctl is-active --quiet squid
}
case "$op" in
 fw-pre) fw_pre; echo "Pre-requisitos locais INC-022 OK." ;;
 fw-apply)
    fw_pre
    mkdir -m 700 "$fst"
    if ! nft -a list ruleset >"$fst/baseline.nft"; then rmdir "$fst" 2>/dev/null || true; die "Backup falhou."; fi
    if ! fw_rules | nft -f -; then rm -f "$fst/baseline.nft"; rmdir "$fst"; die "Aplicacao atomica falhou."; fi
    nft -a list table inet "$fw"
    ;;
 fw-status)
    if nft list table inet "$fw" >/dev/null 2>&1; then nft -a list table inet "$fw"; else echo "Tabela do incidente ausente."; fi
    if [[ -d $fst ]]; then echo "Estado administrativo existente."; fi
    nft -a list table inet r2_politica
    ;;
 fw-restore)
    [[ -f $fst/baseline.nft ]] || die "Sem estado de aplicacao; nao remover tabela desconhecida."
    # Somente a tabela reservada criada pelo incidente, sem restaurar ruleset inteiro.
    if nft list table inet "$fw" >/dev/null 2>&1; then nft delete table inet "$fw"; fi
    nft list table inet r2_politica >/dev/null || die "Politica legitima ausente; revisar."
    rm -f "$fst/baseline.nft"; rmdir "$fst"
    echo "Tabela de incidente retirada; outras regras preservadas."
    ;;
 proxy-pre) proxy_pre; echo "Pre-requisitos locais INC-024 OK." ;;
 proxy-apply)
    proxy_pre
    mkdir -m 700 "$pst"
    cp -a "$conf" "$pst/squid.conf.original"
    if ! replace_line "$good" "$bad" || ! reload_proxy; then
        echo "Falha; restaurando arquivo imediatamente anterior." >&2
        cp -a "$pst/squid.conf.original" "$conf"
        if reload_proxy; then rm -f "$pst/squid.conf.original"; rmdir "$pst"; fi
        die "Aplicacao cancelada; confira servico."
    fi
    echo "INC-024 aplicado."
    ;;
 proxy-status)
    systemctl is-active squid || true
    grep -En '^[[:space:]]*acl[[:space:]]+permitidos[[:space:]]' "$conf" || true
    if [[ -d $pst ]]; then echo "Estado administrativo existente."; fi
    ;;
 proxy-restore)
    [[ -f $pst/squid.conf.original ]] || die "Sem estado de aplicacao."
    if [[ $(grep -Fxc "$good" "$conf" || true) == 1 && $(grep -Ec '^[[:space:]]*acl[[:space:]]+permitidos[[:space:]]' "$conf" || true) == 1 ]]; then
        echo "ACL ja corrigida pelo aluno."
        reload_proxy || die "Revalidacao falhou; backup preservado."
    elif [[ $(grep -Fxc "$bad" "$conf" || true) == 1 && $(grep -Ec '^[[:space:]]*acl[[:space:]]+permitidos[[:space:]]' "$conf" || true) == 1 ]]; then
        if ! replace_line "$bad" "$good" || ! reload_proxy; then die "Restauracao incompleta; backup preservado."; fi
    else
        die "ACL divergente; revisar manualmente. Nao sobrescrever trabalho do aluno."
    fi
    rm -f "$pst/squid.conf.original"; rmdir "$pst"
    echo "ACL original restabelecida; outras edicoes preservadas."
    ;;
 *) die "Operacao desconhecida." ;;
esac
)

case "$id" in
    16|17) ftp_local "$action" ;;
    18) smtp_local ;;
    19) mail_local "$action" ;;
    21) tls_local "$action" ;;
    22|24)
        kind=fw; [[ $id != 24 ]] || kind=proxy
        case "$action" in
            preparar) op=pre ;;
            aplicar) op=apply ;;
            status) op=status ;;
            restaurar) op=restore ;;
        esac
        security_local "$kind-$op"
        ;;
esac
echo "Operacao local concluida. Valide pelo cliente e registre somente evidencias relevantes."
