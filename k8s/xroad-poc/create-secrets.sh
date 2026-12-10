#!/usr/bin/env bash
# Tạo các Secret của POC (không lưu giá trị vào Git). Chạy lại an toàn: secret đã có sẽ được giữ nguyên.
# Pull image GHCR cần biến môi trường GHCR_USER và GHCR_TOKEN (PAT có quyền read:packages).
set -euo pipefail

NS="${NS:-x-road}"

kubectl get namespace "$NS" >/dev/null 2>&1 || kubectl create namespace "$NS"

if ! kubectl -n "$NS" get secret xroad-token-pin >/dev/null 2>&1; then
  kubectl -n "$NS" create secret generic xroad-token-pin \
    --from-literal=pin="$(openssl rand -base64 12)"
fi

if ! kubectl -n "$NS" get secret xroad-cs-secofficer >/dev/null 2>&1; then
  kubectl -n "$NS" create secret generic xroad-cs-secofficer \
    --from-literal=password="$(openssl rand -base64 12)"
fi

if [ -n "${GHCR_USER:-}" ] && [ -n "${GHCR_TOKEN:-}" ]; then
  kubectl -n "$NS" create secret docker-registry github-registry-secret \
    --docker-server=ghcr.io \
    --docker-username="$GHCR_USER" \
    --docker-password="$GHCR_TOKEN" \
    --dry-run=client -o yaml | kubectl apply -f -
else
  echo "Bỏ qua github-registry-secret: cần đặt GHCR_USER và GHCR_TOKEN" >&2
fi
