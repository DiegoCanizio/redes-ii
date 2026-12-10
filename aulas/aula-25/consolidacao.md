# Aula 25: recuperação e consolidação do portfólio

**11/12/2026 | 150 minutos | Redes de Computadores II**

Hoje vamos concluir o que ficou pendente nas aulas anteriores. Não há conteúdo novo, nem uma nova entrega da Aula 25. Você pode trabalhar na ordem indicada abaixo e repetir os testes no seu próprio ambiente. O objetivo é terminar com os serviços funcionando, os incidentes resolvidos e os seis registros individuais disponíveis no Classroom 50.

## 1. Organize seu trabalho

1. Abra seu servidor e seu cliente habituais. Confirme o endereço 192.168.50.10 no servidor e o endereço recebido por DHCP no cliente.
2. Confira os seis diretórios do seu portfólio na tabela da seção 5. Não refaça uma atividade que já está concluída e documentada.
3. Faça o diagnóstico inicial. Identifique se falta uma instalação, uma configuração ou apenas a documentação.
4. Resolva as pendências na ordem da seção 3. Não aplique um incidente sobre um serviço ainda não homologado.
5. Registre os sintomas e as evidências antes de corrigir. Ao terminar, repita os testes pelo cliente.
6. Confirme os commits no Classroom 50. Não envie nada para este repositório de materiais.

Trabalhe somente no seu par de containers. Não altere host0, a porta interna 22, a rota padrão ou r2_guard. Não use nft flush ruleset. Não recrie containers, não apague filas ou mensagens e não exponha senhas, tokens ou chaves privadas.

## 2. Ferramenta local de recuperação

Abra [recuperar-incidentes.sh](../../arquivos/aula-25/recuperar-incidentes.sh) e copie o conteúdo integral usando a visualização Raw do GitHub. No **seu servidor**, crie o arquivo:

~~~bash
nano ~/recuperar-incidentes.sh
~~~

Cole o conteúdo, salve com Ctrl+O, Enter e Ctrl+X. Valide a sintaxe antes de utilizar:

~~~bash
bash -n ~/recuperar-incidentes.sh
sudo bash ~/recuperar-incidentes.sh diagnostico
~~~

O cliente não precisa de acesso à Internet ou GitHub para usar os comandos de teste. A ferramenta não instala os serviços e não usa o host administrativo. O diagnóstico consulta configurações e serviços locais, sem alterá-los. Ele não comprova a entrega de e-mail, autenticação FTP/IMAP, DNS pelo cliente ou NAT de ponta a ponta.

A ferramenta reconhece os números 16, 17, 18, 19, 21, 22 e 24. Use 17 para o FTP (16 e 17 representam a mesma falha), 21 para o incidente integrado das Aulas 20 e 21. A Aula 23 não tem incidente independente.

| Comando | Finalidade |
|---|---|
| sudo bash ~/recuperar-incidentes.sh diagnostico | Inventário local |
| sudo bash ~/recuperar-incidentes.sh status 17 | Consultar estado do incidente e do serviço |
| sudo bash ~/recuperar-incidentes.sh preparar 17 | Verificar requisitos locais |
| sudo bash ~/recuperar-incidentes.sh aplicar 17 | Reproduzir a falha conhecida, após testes pelo cliente |
| sudo bash ~/recuperar-incidentes.sh restaurar 17 | Recuperação assistida, depois de registrar evidências |

Troque 17 pelo número desejado. Se o incidente já estiver aplicado, não aplique novamente. Faça status, teste, registre, diagnostique e corrija. A restauração assistida é uma alternativa de recuperação, não substitui a explicação de causa. Se já corrigiu manualmente, use a restauração apenas se houver estado compatível e siga o resultado do script. Não remova backups manualmente. Para aplicar ou restaurar, é preciso digitar SIM. Não execute operações simultâneas.

A ferramenta reaproveita o estado dos incidentes anteriores quando corresponde à variante documentada e contém os backups esperados. Se a variante for diferente, o estado estiver ausente ou uma configuração tiver sido modificada de forma incompatível, interrompa e consulte o professor. Não force. Aplique somente os incidentes já estudados e autorizados nesta aula.

## 3. Requisitos, impedimentos e encaminhamentos

### 3.1 Rede, DHCP, DNS e HTTP (base)

**Requisitos:** lab0 do servidor em 192.168.50.10/24, cliente com lease DHCP válido, comunicação entre eles, DNS direto e reverso conforme a prática, Nginx funcional.

**Impedimentos:** endereço ausente, DHCP sem lease, zona inválida, nome incorreto, serviço parado ou firewall bloqueando o tráfego.

**O que fazer:** revise [Aula 06](../aula-06/tutorial.md), [Aula 07](../aula-07/tutorial.md), [Aula 08](../aula-08/tutorial.md), [Aula 09](../aula-09/tutorial.md), [Aula 10](../aula-10/tutorial.md), [Aula 11](../aula-11/tutorial.md), [Aula 12](../aula-12/tutorial.md) e [Aula 13](../aula-13/tutorial.md) conforme a pendência. Consulte ip -br addr, ip route, ss, dig, curl e logs. Não altere a rede de gerenciamento. HTTP 404 pelo IP pode ser a resposta intencional do virtual host padrão. Confira o site pelo nome correto.

### 3.2 Aulas 16 e 17: FTP

**Requisitos:** vsftpd ativo, ftpuser autorizado, raiz controlada e diretório de arquivos gravável, cliente lftp, porta 21 e canal de dados funcionando, faixa passiva 40000 a 40010 e write_enable=YES.

**Impedimentos:** FTP já indisponível, autenticação incorreta, permissões erradas, canal de dados bloqueado, write_enable=NO ou backup de incidente FTP pendente.

**O que fazer:** instale/configure pela [Aula 16](../aula-16/tutorial.md), valide modos ativo/passivo pela [Aula 17](../aula-17/tutorial.md). No cliente, use lftp com ftpuser e valide ls, get e put de arquivo fictício. Não registre a senha.

**Incidente:** o upload deixa de funcionar, embora autenticação e leitura continuem disponíveis. Use preparar 17, aplicar 17, teste pelo cliente e registre a diferença. Faça o diagnóstico e a correção seletiva, ou restaurar 17 se precisar da recuperação assistida. Valide put/get novamente. Não aplique 16 e 17 em sequência como se fossem incidentes distintos.

**Entregas:** transferencia/aula-16/README.md e vsftpd.conf; transferencia/aula-17/README.md. Inclua a comparação ativo/passivo e evidências dos canais sem credenciais.

### 3.3 Aula 18: SMTP

**Requisitos:** Postfix ativo na porta 25, Alice e Bob existentes, domínio local coerente, Maildir/, nc no cliente e entrega funcional.

**Impedimentos:** serviço parado, listener restrito a loopback, porta 25 bloqueada, domínio ou usuários incorretos, INC-019 ativo.

**O que fazer:** siga a [Aula 18](../aula-18/tutorial.md). Confira postconf, systemctl, ss e Maildir. No cliente, faça EHLO, MAIL FROM, RCPT TO, DATA e QUIT, aguardando cada resposta. Confirme a entrega antes de provocar a falha.

**Incidente:** a sessão SMTP não pode ser estabelecida. Use preparar 18, aplicar 18 e status 18. A versão local reproduz a parada do Postfix prevista no roteiro docente. Se seu incidente anterior foi a variante de listener restrito ao loopback, compare com a configuração da Aula 18 e solicite auxílio se necessário. A restauração automatizada só atua na variante de parada com estado conhecido. Depois da recuperação, confirme porta 25 e entrega de mensagem fictícia.

**Entrega:** email/aula-18/README.md, com códigos SMTP, configuração relevante, evidências de entrega e incidente.

### 3.4 Aula 19: Postfix, DNS e MX

**Requisitos:** Aula 18 funcional, BIND ativo, zona real válida, A de mail.DOMINIO e MX coerentes, usuários Alice/Bob, Maildir/, domínio local, suporte regexp, porta 2525 livre, fila inicialmente vazia e ausência de mapas/filtros anteriores.

**Impedimentos:** INC-018 ativo, DNS inconsistente, domínio inesperado (empresa.teste, por exemplo), fila não vazia, transport_maps/header_checks ou artefatos anteriores.

**O que fazer:** siga a [Aula 19](../aula-19/tutorial.md). Confirme o domínio real com postconf -hx mydomain, ajuste a zona existente sem duplicar registros, incremente serial, valide com named-checkzone/named-checkconf e consulte A/MX pelo cliente.

**Incidente:** consulte o [Chamado INC-019](../aula-19/Chamado%20T%C3%A9cnico%20INC-019.md). Use preparar 19, aplicar 19, execute os quatro envios descritos no chamado e rastreie Queue IDs. A restauração seletiva (restaurar 19) remove somente os mapas conhecidos do incidente, quando compatíveis. Ela NÃO libera nem apaga mensagens. Após corrigir, use postqueue -p, libere apenas os IDs HOLD do chamado com sudo postsuper -H ID e tente a entrega com sudo postqueue -i ID, substituindo ID pelo Queue ID real. Confirme a entrega das mensagens originais, sem reenviar ou apagar a fila. Se houver mensagens de outras atividades, preserve-as e consulte o professor.

**Entrega:** email/aula-19/README.md, com A/MX, consultas, rastreamento e recuperação dos quatro envios.

### 3.5 Aulas 20 e 21: Dovecot e TLS

**Requisitos:** Postfix entregando localmente, Dovecot com Maildir compatível, autenticação de Alice/Bob, seis mensagens originais únicas conforme Aula 20, certificado rally-mail válido para mail.DOMINIO, SMTP STARTTLS (25), IMAPS (993), POP3S (995), TLS obrigatório e autenticação em claro desabilitada no Dovecot.

**Impedimentos:** INC-018 ou INC-019 pendente, mensagens ausentes/duplicadas, conflito Maildir/mbox, TLS inválido, autenticação falhando, pasta Arquivo-2026 com mensagens ou estado anterior não resolvido. Se já chegou à Aula 22, 110 e 143 indisponíveis são comportamento esperado, não desative a política só para repetir testes antigos.

**O que fazer:** revise [Aula 20](../aula-20/tutorial.md) para armazenamento e preparação das seis mensagens e [Aula 21](../aula-21/tutorial.md) para TLS. Confira a versão do Dovecot e suas diretivas efetivas. Não gere outro certificado se o atual estiver válido. Confira os seis Message-IDs antes de enviar qualquer mensagem que falte, evitando duplicatas. Use apenas o certificado público no cliente.

**Incidente:** consulte o [Chamado INC-020/021](../aula-21/Chamado%20T%C3%A9cnico%20INC-020-021.md). Use preparar 21, aplicar 21 e status 21. Teste identidade TLS, compare SMTP/IMAPS/POP3S e investigue as caixas postais. Recupere as mensagens originais e a identidade correta. restaurar 21 auxilia a recuperar o estado conhecido, sem apagar mensagens ou a pasta. Caso já tenha feito o incidente, não precisa repeti-lo; uma pasta vazia não inscrita pode ser reutilizada pela ferramenta, mas uma pasta com mensagens deve ser preservada.

**Entrega única:** email/aula-21/README.md, com as evidências das duas aulas e as seis mensagens. Não existe commit separado da Aula 20.

### 3.6 Aula 22: firewall de pacotes

**Requisitos:** nftables, tcpdump, r2_politica, DNS TCP/UDP, Nginx respondendo, SMTP 25, IMAPS 993 e POP3S 995 acessíveis; 110/143 indisponíveis conforme a política. FTP e TLS devem continuar funcionais.

**Impedimentos:** serviços anteriores indisponíveis, r2_politica ausente, experimento HTTP ainda ativo, INC-022 já aplicado ou estado anterior. INC-019 e INC-020/021 podem comprometer o e-mail mesmo quando a porta TCP responde.

**O que fazer:** revise [Aula 22](../aula-22/tutorial.md), seções 2 a 5. Faça os testes pelo cliente, inclusive DNS UDP/TCP. Um HTTP 404 pelo IP pode ser legítimo. Não confunda conexão TCP com autenticação ou TLS.

**Incidente:** consulte o [Chamado INC-022](../aula-22/Chamado%20T%C3%A9cnico%20INC-022.md). Use preparar 22, aplicar 22, status 22. O diagnóstico deve distinguir serviço ativo de pacote bloqueado. Depois de registrar as evidências, corrija somente a tabela/regra do incidente, ou use restaurar 22 para recuperação assistida. Preserve r2_politica, r2_guard, NAT e proxy. Valide pelo cliente DNS TCP/UDP, HTTP e as portas de e-mail.

**Entrega:** guarde as evidências para seguranca/aula-24/README.md.

### 3.7 Aula 23: roteamento e NAT

**Requisitos para a prática real:** ext0 em 198.18.0.1/24, origem HTTP em 198.18.0.2:8000, rota no cliente, r2_guard presente, ambiente autorizado. Para repetir o experimento do início, ip_forward=0 e ausência de NAT inicial. Se já concluiu a prática, preserve a configuração e valide o estado final, sem reiniciar o experimento.

**Impedimentos:** ext0 ausente, origem fora do ar, rota ou r2_guard ausentes, permissão insuficiente para sysctl/nftables. INC-022 deve estar encerrado conforme a sequência de homologação, embora não bloqueie diretamente a origem externa.

**O que fazer:** siga a [Aula 23](../aula-23/tutorial.md). A rede externa é criada pelo professor, não pela ferramenta local. Se faltar infraestrutura ou permissão, informe o professor e utilize a demonstração autorizada, sem inventar evidência. Se já estiver na Aula 24 com rally_proxy, o bloqueio direto é legítimo. Não remova as proteções para forçar um teste NAT.

**Entrega:** topologia, matriz e evidências reais de NAT ou demonstração identificada no relatório integrado de segurança. Não há incidente nem commit separado.

### 3.8 Aula 24: Squid

**Requisitos comuns:** r2_politica presente, INC-022 encerrado, Squid ativo em 192.168.50.10:3128, ACL válida, três registros A (educacao, noticias, jogos) resolvendo exclusivamente para a mesma origem e origem HTTP respondendo 200 na porta 8000.

**Cenário A:** ext0 e origem 198.18.0.2:8000 provisionadas, r2_guard preservada, NAT homologado conforme Aula 23 e bloqueio de acesso direto pela tabela rally_proxy. O Squid abre sua própria conexão e não depende de ip_forward/NAT para acessar a origem.

**Cenário B:** Nginx local em 192.168.50.10:8000. Não exige ext0, NAT ou bloqueio FORWARD.

**Impedimentos:** INC-022 ainda ativo, DNS ausente/incorreto, origem indisponível, porta 3128 bloqueada, ACL divergente, Squid inativo ou INC-024 anterior pendente. A matriz 200/200/403 sozinha não comprova que jogos possui DNS válido.

**O que fazer:** siga a [Aula 24](../aula-24/tutorial.md), escolha o cenário autorizado. No servidor, confira os três registros com dig @192.168.50.10 e o IP/porta da origem com curl. No cliente, substitua o domínio abaixo pelo seu:

~~~bash
dominio=empresa.test
for nome in educacao noticias jogos; do
    printf '%s: ' "$nome"
    curl --noproxy '' -x http://192.168.50.10:3128 --max-time 8 \
        -sS -o /dev/null -w '%{http_code}\n' "http://$nome.$dominio:8000/"
done
~~~

**Incidente:** consulte o [Chamado INC-024](../aula-24/Chamado%20T%C3%A9cnico%20INC-024.md). A homologação inicial deve ser 200/200/403. Use preparar 24, aplicar 24 e teste novamente. O sintoma previsto é 200/403/200. Se não corresponder, confira DNS, origem, ACL e logs do Squid. Registre antes de corrigir. Use restaurar 24 se precisar recuperar a ACL conhecida, e valide 200/200/403 novamente. Não use http_access allow all. No cenário A confirme também que o acesso direto continua bloqueado.

**Entrega única:** seguranca/aula-24/README.md, com Aulas 22, 23 e 24, incidentes, matriz e comparação firewall de pacotes e proxy.

## 4. Como registrar sem perder tempo

Use somente os trechos relevantes das saídas, não copie todo o terminal. Para cada incidente, registre sintoma, hipótese, comando e resultado, causa, correção e validação. Identifique servidor ou cliente. Se usar restaurar, indique que foi recuperação assistida e explique o que mudou. Não invente testes ou evidências.

Exemplo ilustrativo (permissão local, não é um incidente novo):

~~~markdown
## Diagnóstico
- Sintoma: o script inventario.sh não executa.
- Hipótese: falta de permissão de execução.
- Teste (servidor): ls -l inventario.sh
- Evidência: -rw-r--r--
- Causa: o proprietário não possui permissão de execução.
- Correção: chmod u+x inventario.sh
- Validação (servidor): ./inventario.sh -> Inventário concluído.
~~~

Se uma atividade ou incidente não foi executado, informe o motivo real. Se a configuração já estava concluída e documentada, não provoque a falha novamente apenas para gerar outro commit.

## 5. Checklist dos seis registros

| Aula | Caminho no portfólio individual | Evidência mínima |
|---|---|---|
| 16 | transferencia/aula-16/README.md + vsftpd.conf | Login, listagem, upload, download, configuração |
| 17 | transferencia/aula-17/README.md | Ativo/passivo, controle/dados e incidente |
| 18 | email/aula-18/README.md | SMTP, entrega local e incidente |
| 19 | email/aula-19/README.md | A/MX, fila e quatro mensagens |
| 20/21 | email/aula-21/README.md | Seis mensagens, IMAP/POP3, TLS e incidente integrado |
| 22/23/24 | seguranca/aula-24/README.md | Firewall, NAT ou demonstração, DNS, proxy e incidentes |

Acesse a raiz do seu portfólio individual, confira git remote -v e git status. Adicione somente a pasta que concluiu, revise git diff --cached, faça commit com mensagem descritiva e git push. Por exemplo:

~~~bash
git add seguranca/aula-24/
git diff --cached
git commit -m "Seguranca integrada: aulas 22 a 24"
git push
git status
~~~

Confirme o commit remoto no Classroom 50. Não envie arquivos com senhas, tokens, chaves privadas, backups administrativos ou logs completos. O gerenciador de recuperação não precisa ser versionado. Não existe entrega da Aula 25.

## 6. Antes de encerrar

- Verifique se os serviços voltaram ao estado funcional e se as políticas legítimas permanecem.
- Não deixe incidentes ativos depois de concluir seus registros.
- Confirme os seis caminhos, os commits remotos e a ausência de credenciais.
- Informe ao professor somente as pendências que dependem da infraestrutura ou de intervenção administrativa. Diga o serviço, o teste, o resultado e o que já tentou.

Se o ambiente apresentar erro que a ferramenta não reconhece, preserve-o e consulte o professor. Não tente corrigir tudo de uma vez.
