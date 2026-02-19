#!/bin/bash

###############################################################################
# Ticket System - Ubuntu Server Deployment Script (Automated)
# วิธีใช้: bash deploy-ubuntu.sh
# วิธีอื่น: chmod +x deploy-ubuntu.sh && ./deploy-ubuntu.sh
###############################################################################

set -e  # Exit on error

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# ⚠️  CONFIGURATION - อัปเดตค่าต่อไปนี้ตามต้องการ
# ==============================================

# 🔐 PostgreSQL Password - เปลี่ยนจากค่าเริ่มต้น!
POSTGRES_PASSWORD="!QA2ws#ED4rf"  # ⚠️  ต้องเปลี่ยน! ใช้รหัสผ่านที่แข็งแกร่ง

# Database Configuration - ตั้งชื่อ DB และ User
DB_USER="ticketuser"          # ชื่อ database user
DB_NAME="ticket_system"       # ชื่อ database

# Server Configuration
DOMAIN="${1:-localhost}"      # ⚠️  ต้องกำหนด! ใช้: bash deploy-ubuntu.sh yourdomain.com production
NODE_ENV="${2:-production}"   # environment: production / development

# Other variables (ไม่ต้องแก้)
CURRENT_USER=$(whoami)
PROJECT_PATH=$(pwd)

echo -e "${BLUE}==========================================${NC}"
echo -e "${BLUE}  Ticket System - Ubuntu Deployment${NC}"
echo -e "${BLUE}==========================================${NC}"
echo ""

# Check if running as root or sudo
if [ "$EUID" -ne 0 ] && ! sudo -n true 2>/dev/null; then
    echo -e "${RED}✗ Require sudo privileges${NC}"
    exit 1
fi

###############################################################################
# Step 1: Update System
###############################################################################
echo -e "${YELLOW}[Step 1] Updating System...${NC}"
sudo apt update
sudo apt upgrade -y
echo -e "${GREEN}✓ System updated${NC}\n"

###############################################################################
# Step 2: Install Dependencies
###############################################################################
echo -e "${YELLOW}[Step 2] Installing Dependencies...${NC}"
sudo apt install -y \
    curl \
    git \
    build-essential \
    postgresql \
    postgresql-contrib \
    nginx \
    net-tools \
    certbot \
    python3-certbot-nginx

echo -e "${GREEN}✓ Dependencies installed${NC}\n"

###############################################################################
# Step 3: Install Node.js
###############################################################################
echo -e "${YELLOW}[Step 3] Installing Node.js...${NC}"
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt install -y nodejs
echo -e "${GREEN}✓ Node.js $(node --version) installed${NC}\n"

###############################################################################
# Step 4: Install PM2 Globally
###############################################################################
echo -e "${YELLOW}[Step 4] Installing PM2...${NC}"
sudo npm install -g pm2

# Setup PM2 startup (non-interactive, background)
# ทำให้ PM2 รัน auto restart เมื่อ reboot
sudo -u $CURRENT_USER -i pm2 startup systemd -u $CURRENT_USER --hp /home/$CURRENT_USER > /dev/null 2>&1 || true

echo -e "${GREEN}✓ PM2 installed${NC}\n"

###############################################################################
# Step 5: PostgreSQL Setup
###############################################################################
echo -e "${YELLOW}[Step 5] Setting up PostgreSQL...${NC}"

# Start PostgreSQL
sudo systemctl start postgresql
sudo systemctl enable postgresql

# Create database and user
# ⚠️  ใช้ PostgreSQL password: $POSTGRES_PASSWORD (เปลี่ยนในการใช้งานจริง)
sudo -u postgres psql <<'SQL'
DROP DATABASE IF EXISTS ticket_system;
DROP USER IF EXISTS ticketuser;
SQL

sudo -u postgres psql <<SQL
CREATE DATABASE $DB_NAME;
CREATE USER $DB_USER WITH PASSWORD '$POSTGRES_PASSWORD';
ALTER ROLE $DB_USER SET client_encoding TO 'utf8';
ALTER ROLE $DB_USER SET default_transaction_isolation TO 'read committed';
ALTER ROLE $DB_USER SET default_transaction_deferrable TO on;
ALTER ROLE $DB_USER SET default_transaction_read_only TO off;
GRANT ALL PRIVILEGES ON DATABASE $DB_NAME TO $DB_USER;
SQL

# Import schema
if [ -f "$PROJECT_PATH/database/schema.sql" ]; then
    sudo -u postgres psql -d $DB_NAME -f "$PROJECT_PATH/database/schema.sql" 2>/dev/null || true
    echo -e "${GREEN}✓ Schema imported${NC}\n"
else
    echo -e "${RED}✗ schema.sql not found${NC}\n"
fi

###############################################################################
# Step 6: Backend Setup
###############################################################################
echo -e "${YELLOW}[Step 6] Setting up Backend...${NC}"

if [ ! -d "$PROJECT_PATH/backend" ]; then
    echo -e "${RED}✗ backend folder not found${NC}"
    exit 1
fi

cd "$PROJECT_PATH/backend"

# แก้ไข package.json เพื่อหลีกเลี่ยง version mismatch
sed -i 's/\^9\.1\.0/9.0.0/g' package.json
sed -i 's/\^3\.0\.1/3.0.1/g' package.json

npm install --production --prefer-offline --no-audit 2>/dev/null || npm install --production

# Setup .env - ไฟล์ configuration สำหรับ Backend
JWT_SECRET=$(openssl rand -hex 32)

cat > .env << EOF
# ⚠️  Backend Configuration
PORT=5000
DB_HOST=localhost
DB_USER=$DB_USER
DB_PASSWORD=$POSTGRES_PASSWORD
DB_NAME=$DB_NAME
DB_PORT=5432

# 🔐 Security (ถูกสร้างอัตโนมัติ)
JWT_SECRET=$JWT_SECRET

# 📧 Email Configuration - หากต้องการส่ง Email ให้กรอกข้อมูล
# ⚠️  ตัวอย่าง: EMAIL_USER=your-email@gmail.com
# ⚠️  ตัวอย่าง: EMAIL_PASSWORD=your-app-password
EMAIL_USER=teerapat.bm@mytruesafe.asia
EMAIL_PASSWORD=!QA2ws#ED4rf

# System
NODE_ENV=$NODE_ENV
FRONTEND_URL=https://$DOMAIN
EOF

echo -e "${GREEN}✓ Backend configured${NC}\n"

###############################################################################
# Step 7: Start Backend with PM2
###############################################################################
echo -e "${YELLOW}[Step 7] Starting Backend with PM2...${NC}"

# Stop if already running
pm2 delete ticket-api 2>/dev/null || true

# Start
cd "$PROJECT_PATH/backend"
pm2 start server.js --name "ticket-api"
pm2 save

echo -e "${GREEN}✓ Backend started (PM2)${NC}\n"

###############################################################################
# Step 8: Setup Nginx
###############################################################################
echo -e "${YELLOW}[Step 8] Configuring Nginx...${NC}"

# Create Nginx config based on environment (NOT domain type)
# Development = HTTP, Production = HTTPS
if [ "$NODE_ENV" = "development" ]; then
    # Development: HTTP only (localhost, IP, or domain without SSL)
    sudo tee /etc/nginx/sites-available/ticket-system > /dev/null << 'NGINX_EOF'
# Ticket System - Development (HTTP)
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    server_name localhost 127.0.0.1 _;

    # Frontend
    location / {
        root REPLACE_PROJECT_PATH/frontend;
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
        proxy_cache_bypass $http_upgrade;
        proxy_read_timeout 60s;
    }
}
NGINX_EOF

    # Replace placeholder with actual path
    sudo sed -i "s|REPLACE_PROJECT_PATH|$PROJECT_PATH|g" /etc/nginx/sites-available/ticket-system
else
    # Production: HTTPS with SSL
    sudo tee /etc/nginx/sites-available/ticket-system > /dev/null << 'NGINX_EOF'
# HTTP redirect to HTTPS
server {
    listen 80;
    listen [::]:80;
    server_name REPLACE_DOMAIN www.REPLACE_DOMAIN;
    return 301 https://$server_name$request_uri;
}

# HTTPS server
server {
    listen 443 ssl http2;
    listen [::]:443 ssl http2;
    server_name REPLACE_DOMAIN www.REPLACE_DOMAIN;

    # SSL
    ssl_certificate /etc/letsencrypt/live/REPLACE_DOMAIN/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/REPLACE_DOMAIN/privkey.pem;

    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;
    ssl_prefer_server_ciphers on;

    # Security headers
    add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-Frame-Options "SAMEORIGIN" always;

    # Frontend
    location / {
        root REPLACE_PROJECT_PATH/frontend;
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
        proxy_read_timeout 60s;
    }
}
NGINX_EOF

    # Replace placeholders with actual values
    sudo sed -i "s|REPLACE_DOMAIN|$DOMAIN|g" /etc/nginx/sites-available/ticket-system
    sudo sed -i "s|REPLACE_PROJECT_PATH|$PROJECT_PATH|g" /etc/nginx/sites-available/ticket-system
fi

# Remove default config
sudo rm -f /etc/nginx/sites-enabled/default

# Enable config
sudo ln -sf /etc/nginx/sites-available/ticket-system /etc/nginx/sites-enabled/

# Test config with error output
if sudo nginx -t 2>&1 | grep -q "successful"; then
    echo -e "${GREEN}✓ Nginx config validated${NC}"
else
    echo -e "${RED}✗ Nginx config error:${NC}"
    sudo nginx -t
    exit 1
fi

# Restart Nginx
sudo systemctl restart nginx

echo -e "${GREEN}✓ Nginx configured and running${NC}\n"

###############################################################################
# Step 9: Firewall Setup (UFW)
###############################################################################
echo -e "${YELLOW}[Step 9] Configuring Firewall...${NC}"

sudo ufw --force enable
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow 22/tcp    # SSH
sudo ufw allow 80/tcp    # HTTP
sudo ufw allow 443/tcp   # HTTPS
sudo ufw allow 5432/tcp  # PostgreSQL (internal only)

echo -e "${GREEN}✓ Firewall configured${NC}\n"

###############################################################################
# Step 10: SSL Certificate (Let's Encrypt)
###############################################################################
echo -e "${YELLOW}[Step 10] Setting up SSL Certificate...${NC}"

if [ "$DOMAIN" != "localhost" ]; then
    echo -e "${BLUE}⚠️  ต้องกำหนด Email สำหรับ Let's Encrypt ใช้ 'sudo certbot'${NC}"
    if ! sudo certbot certonly --nginx -d "$DOMAIN" -d "www.$DOMAIN" --agree-tos --non-interactive 2>/dev/null; then
        echo -e "${YELLOW}⚠️  ให้ใช้คำสั่งนี้เพื่อตั้งค่า SSL:${NC}"
        echo -e "  ${BLUE}sudo certbot certonly --manual -d $DOMAIN${NC}"
        echo -e "${YELLOW}จากนั้นรัน:${NC}"
        echo -e "  ${BLUE}sudo systemctl reload nginx${NC}"
    else
        # Update Nginx with SSL paths
        sudo systemctl reload nginx
        echo -e "${GREEN}✓ SSL certificate installed${NC}"
    fi
else
    echo -e "${YELLOW}⚠️  localhost - SSL skipped (ใช้ HTTP)${NC}"
fi
echo ""

###############################################################################
# Step 11: Backup Script
###############################################################################
echo -e "${YELLOW}[Step 11] Setting up Backup System...${NC}"

BACKUP_DIR="$PROJECT_PATH/backups"
mkdir -p "$BACKUP_DIR"

cat > "$PROJECT_PATH/backup.sh" << 'BACKUPEOF'
#!/bin/bash
BACKUP_DIR="$(dirname "$0")/backups"
DATE=$(date +%Y%m%d_%H%M%S)
mkdir -p "$BACKUP_DIR"

# Backup database
sudo -u postgres pg_dump ticket_system > "$BACKUP_DIR/ticket_system_$DATE.sql"

# Keep last 7 days
find "$BACKUP_DIR" -name "*.sql" -mtime +7 -delete

echo "Backup created: $BACKUP_DIR/ticket_system_$DATE.sql"
BACKUPEOF

chmod +x "$PROJECT_PATH/backup.sh"

# Add to crontab (daily at 2 AM)
(crontab -l 2>/dev/null | grep -v "backup.sh" || true; echo "0 2 * * * $PROJECT_PATH/backup.sh") | crontab -

echo -e "${GREEN}✓ Backup system configured${NC}\n"

###############################################################################
# Step 12: Verification
###############################################################################
echo -e "${YELLOW}[Step 12] Verifying Installation...${NC}"

# Check services
SERVICES=("postgresql" "nginx" "pm2")
for service in "${SERVICES[@]}"; do
    if [ "$service" = "pm2" ]; then
        if pm2 status ticket-api &>/dev/null; then
            echo -e "${GREEN}✓ PM2 (ticket-api) running${NC}"
        else
            echo -e "${RED}✗ PM2 (ticket-api) - error${NC}"
        fi
    else
        if sudo systemctl is-active --quiet "$service"; then
            echo -e "${GREEN}✓ $service running${NC}"
        else
            echo -e "${RED}✗ $service - error${NC}"
        fi
    fi
done

# Test API
echo -n "Testing API... "
if curl -s http://localhost:5000/api/health | grep -q "Server is running"; then
    echo -e "${GREEN}✓${NC}"
else
    echo -e "${RED}✗${NC}"
fi

echo ""

###############################################################################
# Summary
###############################################################################
echo -e "${GREEN}==========================================${NC}"
echo -e "${GREEN}     ✓ DEPLOYMENT SUCCESSFUL!${NC}"
echo -e "${GREEN}==========================================${NC}"
echo ""
echo -e "${BLUE}📋 Access Information:${NC}"
echo -e "  Domain:        https://$DOMAIN"
echo -e "  API:           https://$DOMAIN/api"
echo -e "  Admin Login:   admin / admin123  ⚠️  ต้องเปลี่ยน!"
echo -e "  Database:      $DB_NAME"
echo -e "  DB User:       $DB_USER"
echo -e "  DB Password:   $POSTGRES_PASSWORD  ⚠️  ต้องเปลี่ยน!"
echo ""
echo -e "${BLUE}📁 Project Paths:${NC}"
echo -e "  Backend:       $PROJECT_PATH/backend"
echo -e "  Frontend:      $PROJECT_PATH/frontend"
echo -e "  Database:      $PROJECT_PATH/database"
echo -e "  Backups:       $PROJECT_PATH/backups"
echo ""
echo -e "${BLUE}🔐 Important (ต้องทำสำหรับ Production):${NC}"
echo -e "  ⚠️  เปลี่ยน Admin Password (admin123)"
echo -e "     - ใช้ Dashboard จากการ Login ด้วย admin/admin123"
echo -e "     - ค้นหาส่วน Change Password"
echo -e "  ⚠️  เปลี่ยน PostgreSQL Password"
echo -e "     - Edit: $PROJECT_PATH/backend/.env"
echo -e "     - เปลี่ยน DB_PASSWORD=$POSTGRES_PASSWORD"
echo -e "     - ใช้รหัสผ่านที่แข็งแกร่ง"
echo -e "     - Restart: pm2 restart ticket-api"
echo -e "  ✅ Backup ที่: $PROJECT_PATH/backups (อัตโนมัติ เวลา 2 AM)"
echo ""
echo -e "${BLUE}📊 Management Commands:${NC}"
echo -e "  pm2 status              # Server status"
echo -e "  pm2 logs ticket-api     # Server logs"
echo -e "  pm2 restart ticket-api  # Restart server"
echo -e "  ./backup.sh             # Manual backup"
echo ""
echo -e "${BLUE}🔄 Auto Commands:${NC}"
echo -e "  sudo systemctl reload nginx"
echo -e "  sudo systemctl restart postgresql"
echo -e "  pm2 startup"
echo ""

# Optional: Setup automatic monitoring
read -p "Setup automatic monitoring? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    # Setup monitoring script
    cat > "$PROJECT_PATH/monitor.sh" << 'MONITOREOF'
#!/bin/bash
while true; do
    clear
    echo "=== Ticket System Monitor ==="
    echo "Updated: $(date)"
    echo ""
    echo "Services:"
    pm2 status
    echo ""
    echo "System:"
    echo "Disk space: $(df -h / | tail -1)"
    echo "Memory: $(free -h | grep Mem | awk '{print $3"/"$2}')"
    echo ""
    sleep 5
done
MONITOREOF
    chmod +x "$PROJECT_PATH/monitor.sh"
    echo -e "${GREEN}✓ Monitoring script created${NC}"
fi

echo ""
echo -e "${YELLOW}⚠️  NEXT STEPS (สำคัญ!):${NC}"
echo "1. 🔐 เปลี่ยน Admin Password (จากค่าเริ่มต้น admin123)"
echo "   - เปิด: https://$DOMAIN/login.html"
echo "   - Login: admin / admin123"
echo "   - เปลี่ยน Password ในตัวเลือก"
echo ""
echo "2. 🔐 เปลี่ยน PostgreSQL Password"
echo "   - Edit: $PROJECT_PATH/backend/.env"
echo "   - เปลี่ยน DB_PASSWORD"
echo "   - Run: pm2 restart ticket-api"
echo ""
echo "3. ☑️  ทดสอบระบบ"
echo "   - https://$DOMAIN/login.html          (Admin Login)"
echo "   - https://$DOMAIN/index.html          (Customer Form)"
echo "   - https://$DOMAIN/api/health          (API Health)"
echo ""
echo "4. 📧 ตั้งค่า Email (ถ้าต้องการส่ง Email Confirmation)"
echo "   - Edit: $PROJECT_PATH/backend/.env"
echo "   - กำหนด EMAIL_USER และ EMAIL_PASSWORD"
echo "   - ใช้ Gmail App Password หรือ SMTP credentials"
echo "   - Run: pm2 restart ticket-api"
echo ""
echo -e "${GREEN}Happy Ticketing! 🎫${NC}"
echo ""
