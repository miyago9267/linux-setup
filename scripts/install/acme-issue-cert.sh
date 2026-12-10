#!/usr/bin/env bash
# 用 acme.sh 的 Cloudflare DNS 簽發萬用字元憑證（RSA 與 ECC）並安裝到 /etc/nginx/certs。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root

read -r -p '請輸入 Cloudflare帳號id: ' CF_Account_ID
read -r -p '請輸入 Cloudflare區域id: ' CF_Zone_ID
read -r -p '請輸入 Cloudflare token: ' CF_Token
read -r -p '請輸入domain: ' ISSUE_DOMAIN
export CF_Account_ID
export CF_Zone_ID
export CF_Token

/root/.acme.sh/acme.sh --server letsencrypt --issue --dns dns_cf -d "${ISSUE_DOMAIN}" -d "*.${ISSUE_DOMAIN}" -k 4096
echo 'Wait 15 seconds...'
sleep 15
/root/.acme.sh/acme.sh --server letsencrypt --issue --dns dns_cf -d "${ISSUE_DOMAIN}" -d "*.${ISSUE_DOMAIN}" -k ec-384

mkdir -p "/etc/nginx/certs/${ISSUE_DOMAIN}/ecc" "/etc/nginx/certs/${ISSUE_DOMAIN}/rsa"
/root/.acme.sh/acme.sh --install-cert -d "${ISSUE_DOMAIN}" \
    --cert-file "/etc/nginx/certs/${ISSUE_DOMAIN}/rsa/cert.pem" \
    --key-file "/etc/nginx/certs/${ISSUE_DOMAIN}/rsa/private.key" \
    --fullchain-file "/etc/nginx/certs/${ISSUE_DOMAIN}/rsa/fullchain.pem" \
    --ca-file "/etc/nginx/certs/${ISSUE_DOMAIN}/rsa/chain.pem" \
    --reloadcmd 'systemctl reload nginx'

/root/.acme.sh/acme.sh --install-cert -d "${ISSUE_DOMAIN}" --ecc \
    --cert-file "/etc/nginx/certs/${ISSUE_DOMAIN}/ecc/cert.pem" \
    --key-file "/etc/nginx/certs/${ISSUE_DOMAIN}/ecc/private.key" \
    --fullchain-file "/etc/nginx/certs/${ISSUE_DOMAIN}/ecc/fullchain.pem" \
    --reloadcmd 'systemctl reload nginx'
