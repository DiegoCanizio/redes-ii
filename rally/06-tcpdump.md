# 09/12 — Captura de tráfego integrada (200 min)

| Min | Atividade |
|---|---|
| 0–25 | baseline, filtros |
| 25–65 | DNS, TCP e HTTP |
| 65–105 | SMTP e TLS |
| 105–150 | lab0/ext0 e NAT/proxy |
| 150–180 | diagnóstico orientado |
| 180–200 | portfólio |

Objetivo: formular hipótese antes de capturar. Em servidor: sudo tcpdump -i lab0 -nn -c 30 'udp port 53 or tcp port 53'; em outro terminal, consulta DNS pelo cliente. Compare TCP SYN/SYN-ACK/ACK de HTTP e de um serviço indisponível. Use -w apenas em captura de tráfego fictício sem credenciais; não capture host0 nem payload de FTP, SMTP real, POP3/IMAP ou senhas. Examine com tcpdump -nn -r arquivo.pcap.

Com rede externa homologada, capture em dois terminais, lab0 e ext0, filtrando host 198.18.0.2 ou TCP/3128 conforme trecho. Observe mudança do endereço de origem com NAT e duas conexões TCP independentes com proxy. Se ext0 indisponível, compare cliente-servidor e proxy local. Registre cinco evidências com horário, interface, filtro, hipótese e conclusão.
