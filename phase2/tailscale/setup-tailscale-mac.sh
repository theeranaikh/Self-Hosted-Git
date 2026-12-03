#!/usr/bin/env bash
# setup-tailscale-mac.sh — ติดตั้ง Tailscale บน Mac
# ใช้: bash setup-tailscale-mac.sh

set -euo pipefail

if command -v tailscale &>/dev/null; then
  echo "✅ Tailscale ติดตั้งอยู่แล้ว"
  tailscale ip -4
  exit 0
fi

echo "==> ติดตั้ง Tailscale ผ่าน Homebrew"
if ! command -v brew &>/dev/null; then
  echo "❌ ต้องการ Homebrew: https://brew.sh"
  exit 1
fi

brew install --cask tailscale

echo ""
echo "✅ ติดตั้งเสร็จ!"
echo "   เปิด Tailscale จาก Applications แล้ว login ด้วย account เดียวกับ VM"
echo "   จากนั้นทดสอบด้วย: ping \$(tailscale ip -4 ของ VM)"
