#!/usr/bin/env bash
# backup.sh — backup Gitea data ไปยัง Azure Blob Storage
# ต้องติดตั้ง azure-cli และ login ไว้แล้ว
# ใช้: bash backup.sh <storage-account> <container>

set -euo pipefail

STORAGE_ACCOUNT="${1:?Usage: bash backup.sh <storage-account> <container>}"
CONTAINER="${2:?Usage: bash backup.sh <storage-account> <container>}"
BACKUP_DIR="/tmp/gitea-backup"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="gitea-backup-$TIMESTAMP.tar.gz"

echo "==> หยุด Gitea ชั่วคราว"
docker stop gitea

echo "==> สร้าง backup"
mkdir -p "$BACKUP_DIR"
docker run --rm \
  --volumes-from gitea \
  -v "$BACKUP_DIR:/backup" \
  busybox tar czf "/backup/$BACKUP_FILE" /data

echo "==> รัน Gitea กลับ"
docker start gitea

echo "==> อัปโหลดไป Azure Blob Storage"
az storage blob upload \
  --account-name "$STORAGE_ACCOUNT" \
  --container-name "$CONTAINER" \
  --name "$BACKUP_FILE" \
  --file "$BACKUP_DIR/$BACKUP_FILE" \
  --auth-mode login

rm -rf "$BACKUP_DIR"
echo "✅ Backup สำเร็จ: $BACKUP_FILE"
