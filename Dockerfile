# Imagem custom do Asterisk para o AtendZappy — multiempresa via PJSIP Realtime
# (Postgres/pgvector). Base andrius/asterisk:20 (mesma versão do interno atual,
# schema realtime compatível). Config baked; res_pgsql.conf gerado do env pelo
# entrypoint (segredos ficam na stack, não na imagem).
FROM andrius/asterisk:20

# Config estática (transports, realtime, dialplan multiempresa, rtp, http).
COPY etc/pjsip.conf        /etc/asterisk/pjsip.conf
COPY etc/sorcery.conf      /etc/asterisk/sorcery.conf
COPY etc/extconfig.conf    /etc/asterisk/extconfig.conf
COPY etc/modules.conf      /etc/asterisk/modules.conf
COPY etc/extensions.conf   /etc/asterisk/extensions.conf
COPY etc/rtp.conf          /etc/asterisk/rtp.conf
COPY etc/http.conf         /etc/asterisk/http.conf

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# ws (webphone) 8088; SIP udp 5060; RTP 10000-10200 (publicados mode:host na stack).
EXPOSE 8088/tcp 5060/udp

ENTRYPOINT ["/entrypoint.sh"]
