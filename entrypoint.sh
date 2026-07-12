#!/bin/sh
set -e

# Gera res_pgsql.conf a partir das envs (segredos NÃO ficam na imagem).
# Aponta para o Postgres do AtendZappy (pgvector), banco atendzappy.
cat > /etc/asterisk/res_pgsql.conf <<EOF
[general]
dbhost=${ASTERISK_DB_HOST:-pgvector_pgvector}
dbport=${ASTERISK_DB_PORT:-5432}
dbname=${ASTERISK_DB_NAME:-atendzappy}
dbuser=${ASTERISK_DB_USER:-postgres}
dbpass=${ASTERISK_DB_PASS}
requirements=warn
EOF

# transport-udp (trunks PSTN) — sempre criado. Com PUBLIC_IP, anuncia o IP
# público no SDP (senão o RTP dos trunks sai com IP interno e o áudio falha).
{
  echo ""
  echo "; --- transport-udp (trunks) gerado pelo entrypoint ---"
  echo "[transport-udp]"
  echo "type=transport"
  echo "protocol=udp"
  echo "bind=0.0.0.0:5060"
  if [ -n "${PUBLIC_IP}" ]; then
    echo "external_media_address=${PUBLIC_IP}"
    echo "external_signaling_address=${PUBLIC_IP}"
    echo "local_net=10.0.0.0/8"
    echo "local_net=172.16.0.0/12"
    echo "local_net=192.168.0.0/16"
  fi
} >> /etc/asterisk/pjsip.conf

echo "[entrypoint] res_pgsql.conf gerado (dbhost=${ASTERISK_DB_HOST:-pgvector_pgvector} dbname=${ASTERISK_DB_NAME:-atendzappy}) public_ip=${PUBLIC_IP:-<none>}"

# Sobe o Asterisk em foreground.
exec asterisk -f -vvvg
