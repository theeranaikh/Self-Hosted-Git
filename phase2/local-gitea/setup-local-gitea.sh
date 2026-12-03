#!/usr/bin/env bash
# setup-local-gitea.sh — รัน Gitea local บน Mac + ตั้ง mirror จาก cloud
# ใช้: bash setup-local-gitea.sh [gitea-cloud-token]

set -euo pipefail

CLOUD_TOKEN="${1:-}"
CLOUD_HOST="git.theeranai.dev"
LOCAL_HOST="localhost:3000"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "==> [1/3] ตรวจสอบ Docker"
if ! command -v docker &>/dev/null; then
  echo "❌ ต้องการ Docker Desktop: https://docs.docker.com/desktop/mac/"
  exit 1
fi

echo "==> [2/3] สร้าง .env"
if [ ! -f "$SCRIPT_DIR/.env" ]; then
  SECRET_KEY=$(openssl rand -hex 32)
  INTERNAL_TOKEN=$(openssl rand -hex 32)
  cat > "$SCRIPT_DIR/.env" <<EOF
LOCAL_SECRET_KEY=$SECRET_KEY
LOCAL_INTERNAL_TOKEN=$INTERNAL_TOKEN
EOF
  chmod 600 "$SCRIPT_DIR/.env"
  echo "   สร้าง .env ใหม่"
else
  echo "   ใช้ .env เดิม"
fi

echo "==> [3/3] รัน Gitea local"
cd "$SCRIPT_DIR"
docker compose up -d

echo ""
echo "✅ Gitea local รันที่ http://localhost:3000"
echo "   เปิดเบราว์เซอร์ตั้ง admin account ก่อน"
echo ""

if [ -n "$CLOUD_TOKEN" ]; then
  echo "==> ตั้ง auto-mirror จาก cloud ให้อัตโนมัติ"
  echo "   ใช้คำสั่ง: bash $SCRIPT_DIR/../scripts/setup-mirror.sh <local-token> $CLOUD_TOKEN"
fi
