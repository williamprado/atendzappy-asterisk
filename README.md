# atendzappy-asterisk

Imagem custom do Asterisk (base `andrius/asterisk:20`) para o webphone SIP
multiempresa do AtendZappy. Ramais/trunks vêm do **PJSIP Realtime** (Postgres do
AtendZappy / pgvector) — o backend grava as tabelas `ps_*` quando a empresa
salva o SIP; nenhum reload/arquivo por empresa.

O `/etc/asterisk` pode usar volume persistente. O entrypoint regenera somente
o transporte `transport-udp`, removendo suas definicoes anteriores antes de
escrever a atual. Isso evita objetos duplicados em reinicios e preserva as
demais secoes do `pjsip.conf`.

## Envs (na stack)
- `ASTERISK_DB_HOST` (default `pgvector_pgvector`), `ASTERISK_DB_PORT` (5432),
  `ASTERISK_DB_NAME` (`atendzappy`), `ASTERISK_DB_USER` (`postgres`), `ASTERISK_DB_PASS`.
- `PUBLIC_IP` — IP público do servidor (NAT do RTP dos trunks).

## Portas
- `8088/tcp` — WebSocket do webphone (o backend faz proxy WSS -> ws).
- `5060/udp` — SIP dos trunks (operadoras).
- `10000-10200/udp` — RTP (mídia). Publicar em `mode: host` no Swarm.
