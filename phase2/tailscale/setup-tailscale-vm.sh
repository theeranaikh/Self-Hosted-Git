#!/usr/bin/env bash
# setup-tailscale-vm.sh — ติดตั้ง Tailscale บน Azure VM
# ใช้: bash setup-tailscale-vm.sh
# รันบน Azure VM ผ่าน SSH

set -euo pipefail

echo "==> ติดตั้ง Tailscale"
curl -fsSL https://tailscale.com/install.sh | sh

echo "==> เปิดใช้งาน IP forwarding (สำหรับ subnet routing)"
echo 'net.ipv4.ip_forward = 1' | sudo tee -a /etc/sysctl.d/99-tailscale.conf
echo 'net.ipv6.conf.all.forwarding = 1' | sudo tee -a /etc/sysctl.d/99-tailscale.conf
sudo sysctl -p /etc/sysctl.d/99-tailscale.conf

echo "==> เริ่มต้น Tailscale (เปิด browser login)"
sudo tailscale up --accept-routes

echo ""
echo "✅ Tailscale VM setup เสร็จ!"
echo "   IP ของ VM ใน Tailscale network:"
tailscale ip -4
