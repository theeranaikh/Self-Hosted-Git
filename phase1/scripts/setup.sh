#!/usr/bin/env bash
# setup.sh — ติดตั้ง Gitea + Nginx + SSL บน Azure VM (Ubuntu 22.04)
# ใช้: sudo bash setup.sh <your-domain> <your-email>
# ตัวอย่าง: sudo bash setup.sh git.example.com admin@example.com

set -euo pipefail

DOMAIN="${1:?Usage: sudo bash setup.sh <domain> <email>}"
EMAIL="${2:?Usage: sudo bash setup.sh <domain> <email>}"
DEPLOY_DIR="/opt/gitea"

echo "==> [1/6] อัปเดต packages"
apt-get update -qq && apt-get upgrade -y -qq

echo "==> [2/6] ติดตั้ง Docker"
if ! command -v docker &>/dev/null; then
  curl -fsSL https://get.docker.com | sh
  systemctl enable --now docker
fi

if ! command -v docker compose &>/dev/null; then
  apt-get install -y -qq docker-compose-plugin
fi

echo "==> [3/6] สร้าง directory และ copy files"
mkdir -p "$DEPLOY_DIR/nginx/conf.d"
cp -r "$(dirname "$0")/../deploy/docker-compose.yml" "$DEPLOY_DIR/"
cp -r "$(dirname "$0")/../nginx/conf.d/gitea.conf"   "$DEPLOY_DIR/nginx/conf.d/"

# แทนที่ placeholder domain
sed -i "s/git.yourdomain.com/$DOMAIN/g" "$DEPLOY_DIR/nginx/conf.d/gitea.conf"

echo "==> [4/6] สร้าง .env"
SECRET_KEY=$(openssl rand -hex 32)
INTERNAL_TOKEN=$(openssl rand -hex 32)

cat > "$DEPLOY_DIR/.env" <<EOF
DOMAIN=$DOMAIN
SECRET_KEY=$SECRET_KEY
INTERNAL_TOKEN=$INTERNAL_TOKEN
RUNNER_TOKEN=change_me_after_gitea_setup
EOF

chmod 600 "$DEPLOY_DIR/.env"

echo "==> [5/6] ขอ SSL certificate (Let's Encrypt)"
# รัน nginx ชั่วคราว HTTP only เพื่อผ่าน ACME challenge
docker run --rm -p 80:80 \
  -v "$DEPLOY_DIR/nginx/conf.d:/etc/nginx/conf.d:ro" \
  -v certbot_www:/var/www/certbot \
  nginx:alpine &
NGINX_PID=$!
sleep 3

docker run --rm \
  -v certbot_www:/var/www/certbot \
  -v certbot_certs:/etc/letsencrypt \
  certbot/certbot certonly \
  --webroot -w /var/www/certbot \
  --email "$EMAIL" \
  --agree-tos --no-eff-email \
  -d "$DOMAIN"

kill $NGINX_PID 2>/dev/null || true

echo "==> [6/6] รัน Docker Compose"
cd "$DEPLOY_DIR"
docker compose up -d

echo ""
echo "✅ ติดตั้งเสร็จแล้ว!"
echo "   เปิด https://$DOMAIN แล้ว setup admin account"
echo "   จากนั้นไปที่ Admin > Site Administration > Runners"
echo "   copy token มาใส่ใน .env ที่ RUNNER_TOKEN= แล้วรัน:"
echo "   docker compose restart gitea-runner"
