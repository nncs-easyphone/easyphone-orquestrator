#!/bin/sh
# EasyPhone Orchestrator — entrypoint do Traefik
# Monta as flags do desafio ACME conforme ACME_CHALLENGE (dns|http).
set -eu

ACME_CHALLENGE="${ACME_CHALLENGE:-dns}"

case "$ACME_CHALLENGE" in
  dns)
    : "${DNS_CHALLENGE_API_KEY:?defina DNS_CHALLENGE_API_KEY para ACME_CHALLENGE=dns}"
    : "${HTTPREQ_ENDPOINT:?defina HTTPREQ_ENDPOINT para ACME_CHALLENGE=dns}"
    set -- "$@" \
      --certificatesresolvers.letsencrypt.acme.dnschallenge=true \
      --certificatesresolvers.letsencrypt.acme.dnschallenge.provider=httpreq \
      --certificatesresolvers.letsencrypt.acme.dnschallenge.resolvers=8.8.8.8:53,1.1.1.1:53
    ;;
  http)
    set -- "$@" \
      --certificatesresolvers.letsencrypt.acme.httpchallenge=true \
      --certificatesresolvers.letsencrypt.acme.httpchallenge.entrypoint=web
    ;;
  *)
    echo "ACME_CHALLENGE invalido: '${ACME_CHALLENGE}' (use dns ou http)" >&2
    exit 1
    ;;
esac

exec traefik "$@"
