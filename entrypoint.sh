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

# O arquivo persiste entre reinicios. Remova apenas o transporte gerenciado
# antes de regenerar; blocos duplicados invalidam toda a configuracao PJSIP.
transport_tmp="$(mktemp /etc/asterisk/pjsip.conf.XXXXXX)"
awk '
  /^[[:space:]]*\[/ {
    managed = ($0 ~ /^[[:space:]]*\[transport-udp\][[:space:]]*$/)
  }
  !managed { print }
' /etc/asterisk/pjsip.conf > "$transport_tmp"
cat "$transport_tmp" > /etc/asterisk/pjsip.conf
rm -f "$transport_tmp"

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

# AMI (Asterisk Manager Interface) — o backend usa p/ recarregar registrations
# outbound após provisionar trunk. Só habilita se AMI_USER/AMI_PASS vierem no env.
if [ -n "${ASTERISK_AMI_USER}" ] && [ -n "${ASTERISK_AMI_PASS}" ]; then
  cat > /etc/asterisk/manager.conf <<EOF
[general]
enabled=yes
port=5038
bindaddr=0.0.0.0

[${ASTERISK_AMI_USER}]
secret=${ASTERISK_AMI_PASS}
read=system,call,command,reporting
write=system,call,command,reporting
EOF
  echo "[entrypoint] AMI habilitado (user=${ASTERISK_AMI_USER})"
fi

echo "[entrypoint] res_pgsql.conf gerado (dbhost=${ASTERISK_DB_HOST:-pgvector_pgvector} dbname=${ASTERISK_DB_NAME:-atendzappy}) public_ip=${PUBLIC_IP:-<none>}"

# Sobe o Asterisk em foreground.
exec asterisk -f -vvvg
