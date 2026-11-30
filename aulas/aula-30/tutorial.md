# Aula 30 — Avaliação 2 prática individual

**Tempo de referência:** 150 minutos.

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

## 2. Preparação e homologação
Verifique os serviços requisitados no enunciado disponibilizado em aula. Utilize o ambiente persistente e o seu portfólio, conforme regras de consulta comunicadas na avaliação. Não recrie o ambiente nem modifique host0. Documente o baseline e aguarde a homologação.

## 3. Situações de diagnóstico
Após a homologação, receba uma situação por vez. Registre o sintoma, formule hipótese, selecione testes e guarde evidências antes de corrigir. Identifique a causa, faça a alteração mínima e valide a recuperação. Não interfira em outros ambientes. Não serão fornecidos comandos de correção nem a causa.

## 4. Entrega
Registre em av2/aula-30/README.md o baseline e, separadamente, sintoma, hipótese, testes e evidências, causa, correção e validação de cada situação. Siga as instruções específicas da avaliação. No repositório individual Classroom 50: git status, git add av2/aula-30/, git commit -m "Aula 30 - AV2", git push; confirme o envio. Não inclua credenciais ou capturas sensíveis.
