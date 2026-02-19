# 🚀 UBUNTU SERVER DEPLOYMENT GUIDE - Production Ready

**Deploy Ticket System ไป Ubuntu Server อย่างเป็นทางการ**

---

## 📋 Table of Contents
1. [Prerequisites](#prerequisites)
2. [Server Setup](#server-setup)
3. [Install Dependencies](#install-dependencies)
4. [PostgreSQL Setup](#postgresql-setup)
5. [Clone Project](#clone-project)
6. [Backend Setup](#backend-setup)
7. [Frontend Setup (Nginx)](#frontend-setup-nginx)
8. [Process Management (PM2)](#process-management-pm2)
9. [SSL Certificate (Let's Encrypt)](#ssl-certificate-lets-encrypt)
10. [Domain Setup](#domain-setup)
11. [Firewall Configuration](#firewall-configuration)
12. [Monitoring & Maintenance](#monitoring--maintenance)
13. [Troubleshooting](#troubleshooting)

---

## Prerequisites

### สิ่งที่ต้องมี:
- [ ] Ubuntu Server 20.04 LTS หรือสูงกว่า
- [ ] SSH access ไป server
- [ ] Domain name (optional แต่ recommended)
- [ ] Static IP address
- [ ] 2GB RAM ขึ้นไป
- [ ] 10GB disk space ขึ้นไป

### เตรียมให้พร้อม:
- [ ] Server username/password
- [ ] SSH key pair (optional แต่ recommended)
- [ ] Domain name (เช่น ticketsystem.com)

---

## 🖥️ Server Setup

### Step 1: SSH เข้า Ubuntu Server

**บน Local Computer:**
```bash
ssh root@YOUR_SERVER_IP
```

หรือถ้าใช้ SSH key:
```bash
ssh -i /path/to/key.pem root@YOUR_SERVER_IP
```

หลังจาก login ก็ root@server:

---

### Step 2: Update System

**ที่ server:**
```bash
sudo apt update
sudo apt upgrade -y
```

รอให้เสร็จ (ประมาณ 2-5 นาที)

---

### Step 3: Create Non-Root User (เพื่อความปลอดภัย)

**ซ้ำ ที่ server:**
```bash
adduser ticketadmin
```

ตั้ง password แล้ว Enter ผ่านคำถาม

ให้ permissions:
```bash
usermod -aG sudo ticketadmin
```

Switch เข้า user ใหม่:
```bash
su - ticketadmin
```

---

## 📦 Install Dependencies

### Step 4: ติดตั้ง curl และ build tools

```bash
sudo apt install -y curl git build-essential
```

---

### Step 5: ติดตั้ง Node.js (LTS)

```bash
# Import NodeSource GPG key
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -

# ติดตั้ง Node.js
sudo apt install -y nodejs

# Verify
node --version
npm --version
```

---

### Step 6: ติดตั้ง PostgreSQL

```bash
# ติดตั้ง PostgreSQL
sudo apt install -y postgresql postgresql-contrib

# Start PostgreSQL
sudo systemctl start postgresql
sudo systemctl enable postgresql

# Verify
sudo systemctl status postgresql
```

ควรเห็น: `active (running)`

---

### Step 7: ติดตั้ง Nginx (Web Server)

```bash
# ติดตั้ง Nginx
sudo apt install -y nginx

# Start Nginx
sudo systemctl start nginx
sudo systemctl enable nginx

# Verify
sudo systemctl status nginx
```

---

### Step 8: ติดตั้ง PM2 (Process Manager)

```bash
# Global
sudo npm install -g pm2

# Verify
pm2 --version
```

---

## 🗄️ PostgreSQL Setup

### Step 9: สร้าง Database

```bash
# Switch to postgres user
sudo -u postgres psql

# ใน psql prompt:
```

Copy-paste คำสั่งต่อไปนี้:
```sql
CREATE DATABASE ticket_system;
CREATE USER ticketuser WITH PASSWORD 'ChooseStrongPassword123!';
ALTER ROLE ticketuser SET client_encoding TO 'utf8';
ALTER ROLE ticketuser SET default_transaction_isolation TO 'read committed';
ALTER ROLE ticketuser SET default_transaction_deferrable TO on;
ALTER ROLE ticketuser SET default_transaction_read_only TO off;
GRANT ALL PRIVILEGES ON DATABASE ticket_system TO ticketuser;
\q
```

ออกจาก psql

---

### Step 10: Import Schema

```bash
# สร้าง temp folder
mkdir -p /tmp/ticket-setup
cd /tmp/ticket-setup

# ให้มี schema.sql ที่นี่ แล้าว:
sudo -u postgres psql -d ticket_system -f schema.sql
```

**ตรวจสอบ:**
```bash
sudo -u postgres psql -d ticket_system -c "\dt"
```

ควรเห็น 3 tables: admins, companies, tickets

---

## 📂 Clone Project

### Step 11: Clone Repository

**ที่ home directory ของ ticketadmin:**
```bash
cd ~
git clone https://github.com/YOUR_REPO/Ticket-System.git
cd Ticket-System
```

**หรือถ้ายังไม่มี Git repo:**
```bash
cd ~
mkdir Ticket-System
cd Ticket-System
# Copy-paste ไฟล์ทั้งหมดจาก local (ใช้ SCP)
```

---

## 🔧 Backend Setup

### Step 12: ติดตั้ง Dependencies

```bash
cd ~/Ticket-System/backend
npm install
```

รอให้เสร็จ (ประมาณ 1-2 นาที)

---

### Step 13: ตั้งค่า .env File

```bash
# สร้าง .env ใหม่
cat > .env << EOF
PORT=5000
DB_HOST=localhost
DB_USER=ticketuser
DB_PASSWORD=ChooseStrongPassword123!
DB_NAME=ticket_system
DB_PORT=5432
JWT_SECRET=$(openssl rand -hex 32)
EMAIL_USER=your-email@gmail.com
EMAIL_PASSWORD=your-app-password
NODE_ENV=production
FRONTEND_URL=http://your-domain.com
EOF
```

**ตรวจสอบ:**
```bash
cat .env
```

---

### Step 14: ทดสอบ Backend

```bash
# ทดสอบ
npm start
```

ควรเห็น:
```
Server is running on port 5000
Environment: production
```

**กด Ctrl+C เพื่อหยุด**

---

### Step 15: ตั้งค่า PM2 สำหรับ Backend

```bash
# Start with PM2
pm2 start server.js --name "ticket-api"

# Save PM2 config
pm2 save

# Startup at boot
pm2 startup
```

**ตรวจสอบ:**
```bash
pm2 status
```

ควรเห็น: `ticket-api` - `online`

---

## 🌐 Frontend Setup (Nginx)

### Step 16: ตั้งค่า Nginx Config

```bash
# สร้าง config ใหม่
sudo cat > /etc/nginx/sites-available/ticket-system << 'EOF'
server {
    listen 80;
    listen [::]:80;
    
    server_name your-domain.com www.your-domain.com;
    
    # Frontend (static files)
    location / {
        root /home/ticketadmin/Ticket-System/frontend;
        try_files $uri $uri/ =404;
    }
    
    # API Proxy
    location /api {
        proxy_pass http://localhost:5000/api;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
    }
    
    # 404 error
    error_page 404 /404.html;
}
EOF
```

---

### Step 17: Enable Nginx Config

```bash
# Create symbolic link
sudo ln -s /etc/nginx/sites-available/ticket-system /etc/nginx/sites-enabled/

# Test config
sudo nginx -t
```

ควรเห็น: `successful`

---

### Step 18: Restart Nginx

```bash
sudo systemctl restart nginx
```

**ตรวจสอบ:**
```bash
sudo systemctl status nginx
```

---

## ✅ Test ระบบ

### Step 19: ทดสอบ Health Check

```bash
# ทดสอบ API
curl http://localhost:5000/api/health
```

ควรได้:
```json
{"message":"Server is running"}
```

---

### Step 20: ทดสอบ Frontend

**เปิด Browser:**
```
http://YOUR_SERVER_IP
```

ควรเห็น: Customer Form

**ลอง Login:**
```
http://YOUR_SERVER_IP/login.html
Username: admin
Password: admin123
```

ควรเห็น: Admin Dashboard

---

## 🔐 SSL Certificate (Let's Encrypt)

### Step 21: ติดตั้ง Certbot

```bash
sudo apt install -y certbot python3-certbot-nginx
```

---

### Step 22: สร้าง SSL Certificate

```bash
# สร้าง certificate
sudo certbot certonly --nginx -d your-domain.com -d www.your-domain.com

# ตอบคำถาม:
# - Email: your-email@gmail.com
# - Agree terms: Y
# - Share email: Y
```

---

### Step 23: อัปเดต Nginx Config

```bash
sudo cat > /etc/nginx/sites-available/ticket-system << 'EOF'
# HTTP to HTTPS redirect
server {
    listen 80;
    listen [::]:80;
    server_name your-domain.com www.your-domain.com;
    return 301 https://$server_name$request_uri;
}

# HTTPS server
server {
    listen 443 ssl http2;
    listen [::]:443 ssl http2;
    
    server_name your-domain.com www.your-domain.com;
    
    # SSL certificates
    ssl_certificate /etc/letsencrypt/live/your-domain.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/your-domain.com/privkey.pem;
    
    # SSL settings
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;
    ssl_prefer_server_ciphers on;
    
    # Frontend (static files)
    location / {
        root /home/ticketadmin/Ticket-System/frontend;
        try_files $uri $uri/ =404;
    }
    
    # API Proxy
    location /api {
        proxy_pass http://localhost:5000/api;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
    }
}
EOF
```

---

### Step 24: Restart Nginx

```bash
sudo nginx -t
sudo systemctl restart nginx
```

---

### Step 25: Auto-Renew SSL

```bash
# Test renewal
sudo certbot renew --dry-run

# Setup cron (automatic)
sudo systemctl enable certbot.timer
```

---

## 🌍 Domain Setup

### Step 26: Update DNS Records

**ที่ Domain Provider (เช่น Namecheap, GoDaddy):**

1. ไปที่ DNS Management
2. เพิ่ม A Record:
   - **Name:** @ (root domain)
   - **Value:** YOUR_SERVER_IP
   - **TTL:** 3600

3. เพิ่ม A Record สำหรับ www:
   - **Name:** www
   - **Value:** YOUR_SERVER_IP
   - **TTL:** 3600

4. Save

รอ 5-30 นาที ให้ DNS propagate

---

### Step 27: ทดสอบ Domain

```bash
# Ping domain
ping your-domain.com

# Check SSL
curl -I https://your-domain.com
```

ควรเห็น: `HTTP/2 200`

---

## 🔒 Firewall Configuration

### Step 28: ตั้งค่า UFW Firewall

```bash
# Enable UFW
sudo ufw enable

# Allow ports
sudo ufw allow 22/tcp          # SSH
sudo ufw allow 80/tcp          # HTTP
sudo ufw allow 443/tcp         # HTTPS

# Check
sudo ufw status
```

---

## 📊 Monitoring & Maintenance

### Step 29: Setup Log Monitoring

```bash
# Check Nginx logs
sudo tail -f /var/log/nginx/access.log
sudo tail -f /var/log/nginx/error.log

# Check PM2 logs
pm2 logs ticket-api
```

---

### Step 30: Backup Database

**สร้าง backup script:**
```bash
cat > ~/backup.sh << 'EOF'
#!/bin/bash
BACKUP_DIR="/home/ticketadmin/backups"
DATE=$(date +%Y%m%d_%H%M%S)

mkdir -p $BACKUP_DIR

# Backup database
sudo -u postgres pg_dump ticket_system > $BACKUP_DIR/ticket_system_$DATE.sql

# Keep last 7 days
find $BACKUP_DIR -name "*.sql" -mtime +7 -delete

echo "Backup created: $BACKUP_DIR/ticket_system_$DATE.sql"
EOF

chmod +x ~/backup.sh
```

**รัน manual:**
```bash
./backup.sh
```

**Setup cron (daily backup at 2 AM):**
```bash
crontab -e
# Add line:
0 2 * * * /home/ticketadmin/backup.sh
```

---

### Step 31: Monitor Disk Space

```bash
# Check disk usage
df -h

# Check database size
sudo -u postgres psql -d ticket_system -c "SELECT pg_size_pretty(pg_database_size('ticket_system'));"
```

---

### Step 32: Update Application

**เมื่อมีอัปเดต code:**
```bash
cd ~/Ticket-System
git pull origin main

cd backend
npm install
npm start
```

---

## 🆘 Troubleshooting

### Error: "Cannot connect to database"

```bash
# Check PostgreSQL status
sudo systemctl status postgresql

# Check if database exists
sudo -u postgres psql -l

# Check .env credentials
cat ~/Ticket-System/backend/.env
```

---

### Error: "Port 5000 in use"

```bash
# Find process using port 5000
sudo lsof -i :5000

# Kill process
sudo kill -9 <PID>

# Or restart PM2
pm2 restart ticket-api
```

---

### Error: "Nginx: bad gateway"

```bash
# Check if backend running
pm2 status

# Check API connection
curl http://localhost:5000/api/health

# Restart backend
pm2 restart ticket-api

# Restart Nginx
sudo systemctl restart nginx
```

---

### Error: "SSL certificate error"

```bash
# Check certificate
sudo certbot certificates

# Renew manually
sudo certbot renew --force-renewal

# Check Nginx config
sudo nginx -t

# Restart Nginx
sudo systemctl restart nginx
```

---

### Error: "Out of disk space"

```bash
# Check usage
df -h

# Clean old backups
rm ~/backups/ticket_system_*.sql

# Clean logs
sudo journalctl --vacuum=10d
```

---

## 📋 Management Cheatsheet

### Standard Commands

```bash
# **Backend Control**
pm2 start ~/Ticket-System/backend/server.js --name "ticket-api"
pm2 stop ticket-api
pm2 restart ticket-api
pm2 delete ticket-api
pm2 logs ticket-api

# **Nginx Control**
sudo systemctl start nginx
sudo systemctl stop nginx
sudo systemctl restart nginx
sudo systemctl status nginx

# **PostgreSQL Control**
sudo systemctl start postgresql
sudo systemctl stop postgresql
sudo systemctl status postgresql

# **Firewall**
sudo ufw status
sudo ufw enable
sudo ufw disable

# **SSL Renewal**
sudo certbot renew

# **Database**
sudo -u postgres psql -d ticket_system
SELECT * FROM tickets;
\q

# **System Info**
sudo ps aux | grep node
netstat -tuln | grep LISTEN
df -h
memory usage

# **Logs**
sudo tail -f /var/log/nginx/access.log
sudo tail -f /var/log/nginx/error.log
pm2 logs
sudo journalctl -u postgresql
```

---

## 🎯 Post-Deployment Checklist

- [ ] PostgreSQL running
- [ ] Backend (PM2) running
- [ ] Nginx serving
- [ ] Frontend accessible
- [ ] API accessible
- [ ] SSL certificate active
- [ ] Domain configured
- [ ] Firewall rules set
- [ ] Backup scheduled
- [ ] Monitoring logs
- [ ] Admin password changed

---

## 🚀 ขั้นตอนQUICK Deploy

**Summary (All Steps):**

```bash
# 1. SSH เข้า
ssh root@SERVER_IP

# 2. Update & users
sudo apt update && sudo apt upgrade -y
adduser ticketadmin
usermod -aG sudo ticketadmin
su - ticketadmin

# 3. Install dependencies
sudo apt install -y curl git build-essential nodejs postgresql postgresql-contrib nginx
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo npm install -g pm2

# 4. PostgreSQL
sudo systemctl start postgresql
sudo -u postgres psql << 'SQL'
CREATE DATABASE ticket_system;
CREATE USER ticketuser WITH PASSWORD 'STRONG_PASSWORD';
GRANT ALL PRIVILEGES ON DATABASE ticket_system TO ticketuser;
\q
SQL

# 5. Clone & setup
cd ~
git clone REPO_URL Ticket-System
cd Ticket-System/backend
npm install

# 6. .env configuration
nano .env
# Edit database credentials

# 7. PM2 start
pm2 start server.js --name "ticket-api"
pm2 startup
pm2 save

# 8. Nginx config
# Edit /etc/nginx/sites-available/ticket-system
# Enable & restart

# 9. SSL
sudo certbot certonly --nginx

# 10. Done!
curl https://YOUR_DOMAIN.com
```

---

## 📞 Support & Monitoring

**Monitor เรื่อยๆ:**
```bash
# Daily check
pm2 status
sudo systemctl status nginx
sudo systemctl status postgresql

# Weekly backup
./backup.sh

# Monthly SSL renewal
sudo certbot renew
```

---

## ✅ Success Indicators

✅ API responds: `curl https://domain.com/api/health`  
✅ Frontend loads: `https://domain.com`  
✅ Login works: admin/admin123  
✅ Form submits: Create ticket  
✅ Database saves: Check with SQL  
✅ SSL valid: Browser shows 🔒  
✅ Backups exist: `ls ~/backups/`

---

**Deployment Complete! 🎉**

**System ทำงาน 24/7 แล้ว!**

---

*Created: February 19, 2026*
*Production Ready - Ubuntu Server Deployment*
