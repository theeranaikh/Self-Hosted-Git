#!/usr/bin/env bash
# setup-mirror.sh — ตั้ง mirror repo จาก cloud Gitea → local Gitea อัตโนมัติ
# ใช้: bash setup-mirror.sh <local-token> <cloud-token> [interval-minutes]
# ตัวอย่าง: bash setup-mirror.sh abc123 xyz456 30

set -euo pipefail

LOCAL_TOKEN="${1:?Usage: setup-mirror.sh <local-token> <cloud-token> [interval-minutes]}"
CLOUD_TOKEN="${2:?Usage: setup-mirror.sh <local-token> <cloud-token> [interval-minutes]}"
INTERVAL="${3:-30}"
CLOUD_HOST="git.theeranai.dev"
LOCAL_HOST="localhost:3000"
CLOUD_USER="theeranai"

echo "==> ดึงรายการ repo จาก cloud"
REPOS=$(curl -s "https://$CLOUD_HOST/api/v1/repos/search?limit=50&token=$CLOUD_TOKEN" \
  | python3 -c "
import json,sys
data = json.load(sys.stdin)
for r in data.get('data', []):
    print(r['name'])
")

if [ -z "$REPOS" ]; then
  echo "❌ ไม่พบ repo หรือ token ไม่ถูกต้อง"
  exit 1
fi

echo "   พบ repo: $(echo "$REPOS" | wc -l | tr -d ' ') repos"

for REPO in $REPOS; do
  echo "==> Mirror: $REPO"

  # ตรวจว่า repo มีใน local แล้วหรือยัง
  STATUS=$(curl -s -o /dev/null -w "%{http_code}" \
    -H "Authorization: token $LOCAL_TOKEN" \
    "http://$LOCAL_HOST/api/v1/repos/$CLOUD_USER/$REPO")

  if [ "$STATUS" = "200" ]; then
    echo "   มีอยู่แล้ว ข้ามไป"
    continue
  fi

  # สร้าง mirror repo
  curl -s -X POST "http://$LOCAL_HOST/api/v1/repos/migrate" \
    -H "Authorization: token $LOCAL_TOKEN" \
    -H "Content-Type: application/json" \
    -d "{
      \"clone_addr\": \"https://$CLOUD_HOST/$CLOUD_USER/$REPO.git\",
      \"auth_token\": \"$CLOUD_TOKEN\",
      \"uid\": 1,
      \"repo_name\": \"$REPO\",
      \"mirror\": true,
      \"mirror_interval\": \"${INTERVAL}m\",
      \"private\": false
    }" | python3 -c "
import json,sys
r = json.load(sys.stdin)
if 'full_name' in r:
    print('   ✅ Mirror สร้างแล้ว:', r['full_name'])
else:
    print('   ❌ Error:', r.get('message','unknown'))
"
done

echo ""
echo "✅ ตั้ง mirror เสร็จ — sync ทุก ${INTERVAL} นาที"
echo "   ดูที่ http://$LOCAL_HOST/$CLOUD_USER"
