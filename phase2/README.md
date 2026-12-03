# Phase 2 — Local ↔ Cloud Sync

## 1. Tailscale (Mesh VPN)

ติดตั้งบนทุกเครื่องให้อยู่ network เดียวกัน เข้าถึง Gitea ได้จากทุกที่โดยไม่ต้องสลับ URL

### บน Azure VM

```bash
bash phase2/tailscale/setup-tailscale-vm.sh
```

จะได้ URL สำหรับ login เปิดในเบราว์เซอร์ ใช้ Google/GitHub account เพื่อ login

### บน Mac

```bash
bash phase2/tailscale/setup-tailscale-mac.sh
```

เปิด Tailscale app แล้ว login ด้วย account เดียวกัน

### ตั้งค่า DNS ใน Tailscale

ที่ https://login.tailscale.com/admin/dns เพิ่ม split DNS หรือ MagicDNS:
- เปิด **MagicDNS** — เรียก VM ด้วยชื่อเช่น `gitea-vm` แทน IP
- เพิ่ม nameserver override สำหรับ `theeranai.dev` ชี้ไป Tailscale IP ของ VM (optional)

## 2. Local Gitea

รัน Gitea บน Mac สำหรับ offline สมบูรณ์:

```bash
bash phase2/local-gitea/setup-local-gitea.sh
```

เปิด http://localhost:3000 ตั้ง admin account (แนะนำใช้ username เดียวกับ cloud คือ `theeranai`)

## 3. Auto-mirror จาก Cloud → Local

สร้าง token ทั้งสองฝั่ง แล้วรัน:

- **Local token:** http://localhost:3000/user/settings/applications
- **Cloud token:** https://git.theeranai.dev/user/settings/applications

```bash
bash phase2/scripts/setup-mirror.sh <local-token> <cloud-token> 30
```

Mirror จะ sync ทุก 30 นาที (เปลี่ยน interval ได้ตามต้องการ)

## 4. สลับ Remote

ใช้ script จาก Phase 1:

```bash
bash phase1/scripts/switch-remote.sh cloud   # push ขึ้น Azure
bash phase1/scripts/switch-remote.sh local   # push ไปเครื่องตัวเอง
bash phase1/scripts/switch-remote.sh status  # ดูค่าปัจจุบัน
```
