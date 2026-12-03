#!/usr/bin/env bash
# switch-remote.sh — สลับ git remote ระหว่าง local กับ cloud
# ใช้ใน repo ใดก็ได้: bash /path/to/switch-remote.sh [local|cloud]

set -euo pipefail

CLOUD_HOST="${GITEA_CLOUD_HOST:-git.yourdomain.com}"
LOCAL_HOST="${GITEA_LOCAL_HOST:-localhost:3000}"

usage() {
  echo "Usage: switch-remote.sh [local|cloud|status]"
  echo ""
  echo "  local   — ชี้ origin ไปที่ Gitea บนเครื่อง"
  echo "  cloud   — ชี้ origin ไปที่ Gitea บน Azure"
  echo "  status  — แสดง remote ปัจจุบัน"
  exit 1
}

get_repo_name() {
  git remote get-url origin 2>/dev/null \
    | sed -E 's|.*[:/]([^/]+/[^/]+)(\.git)?$|\1|'
}

TARGET="${1:-status}"

case "$TARGET" in
  status)
    echo "Remote ปัจจุบัน:"
    git remote -v
    ;;
  local)
    REPO=$(get_repo_name)
    NEW_URL="http://$LOCAL_HOST/$REPO.git"
    git remote set-url origin "$NEW_URL"
    echo "✅ สลับเป็น local: $NEW_URL"
    ;;
  cloud)
    REPO=$(get_repo_name)
    NEW_URL="https://$CLOUD_HOST/$REPO.git"
    git remote set-url origin "$NEW_URL"
    echo "✅ สลับเป็น cloud: $NEW_URL"
    ;;
  *)
    usage
    ;;
esac
