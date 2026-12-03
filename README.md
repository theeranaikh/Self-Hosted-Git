# Self-Hosted Git

ระบบ Git repository ส่วนตัวที่รันบน Azure + Gitea พร้อม Web UI, CI/CD, Issue Tracker และ Container Registry ใช้โดเมนของตัวเองและสลับระหว่าง local กับ cloud ได้

## โครงสร้างโปรเจกต์

```
Self-Hosted-Git/
├── phase1/
│   ├── deploy/
│   │   ├── docker-compose.yml   # Gitea + Runner + Nginx + Certbot
│   │   └── .env.example         # template สำหรับ environment variables
│   ├── nginx/
│   │   └── conf.d/
│   │       └── gitea.conf       # Nginx reverse proxy + SSL config
│   └── scripts/
│       ├── setup.sh             # ติดตั้งทุกอย่างบน Azure VM
│       ├── backup.sh            # backup ไป Azure Blob Storage
│       └── switch-remote.sh     # สลับ git remote local ↔ cloud
└── docs/
    └── (coming soon)
```

## Phase 1 — Azure + Gitea

### สิ่งที่ต้องเตรียม

- Azure VM B1s (Ubuntu 22.04) พร้อม public IP
- โดเมนที่ชี้ A record มาที่ IP ของ VM
- Azure CLI login ไว้แล้ว (`az login`)

### ติดตั้ง

```bash
# 1. clone repo นี้ลงบน Azure VM
git clone https://github.com/theeranaikh/Self-Hosted-Git.git
cd Self-Hosted-Git

# 2. รัน setup script
sudo bash phase1/scripts/setup.sh git.yourdomain.com your@email.com

# 3. เปิด https://git.yourdomain.com แล้ว setup admin account
# 4. ไปที่ Admin > Site Administration > Runners > copy token
# 5. ใส่ token ใน /opt/gitea/.env แล้ว restart runner:
#    docker compose -f /opt/gitea/docker-compose.yml restart gitea-runner
```

### Backup

```bash
bash phase1/scripts/backup.sh <storage-account-name> <container-name>
```

### สลับ Local ↔ Cloud

```bash
# ดู remote ปัจจุบัน
bash phase1/scripts/switch-remote.sh status

# สลับไป local
bash phase1/scripts/switch-remote.sh local

# สลับไป cloud
bash phase1/scripts/switch-remote.sh cloud
```

ตั้งค่า host ผ่าน environment variables:
```bash
export GITEA_CLOUD_HOST=git.yourdomain.com
export GITEA_LOCAL_HOST=localhost:3000
```

## Branches

| Branch | วัตถุประสงค์ |
|--------|-------------|
| `main` | stable, production-ready |
| `develop` | งานพัฒนาทั้งหมด |

## Roadmap

- [x] Phase 1 — Azure VM + Gitea + SSL + CI/CD Runner
- [ ] Phase 2 — Local sync (Tailscale + git multi-remote)
- [ ] Phase 3 — Mac App (SwiftUI)
