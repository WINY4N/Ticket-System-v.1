# 🔧 POST-DEPLOYMENT MAINTENANCE GUIDE

**After deployment - วิธีการ maintain, monitor, update ระบบ**

---

## 📋 Table of Contents
1. [Daily Operations](#daily-operations)
2. [Monitoring](#monitoring)
3. [Backups & Recovery](#backups--recovery)
4. [Updates & Patches](#updates--patches)
5. [Performance Tuning](#performance-tuning)
6. [Troubleshooting Common Issues](#troubleshooting-common-issues)
7. [Security Best Practices](#security-best-practices)
8. [Log Management](#log-management)

---

## 💼 Daily Operations

### Check System Health (ทำทุกวัน)

**SSH เข้า server:**
```bash
ssh ticketadmin@your-server.com
```

**Check services:**
```bash
# ตรวจสอบทั้งหมด
pm2 status
sudo systemctl status nginx
sudo systemctl status postgresql
```

ควรเห็น: ทั้งหมด **online** / **active (running)**

---

### Common Daily Tasks

```bash
# ตรวจสอบเซิร์ฟเวอร์

## View recent logs
pm2 logs ticket-api --lines 50

## Check disk usage
df -h

## Check memory usage
free -h

## Check open connections
netstat -an | grep :443 | wc -l

## Monitor in real-time
watch -n5 'pm2 status; echo "---"; free -h'
```

---

## 📊 Monitoring

### Real-time Monitoring

**Monitor API performance:**
```bash
pm2 logs ticket-api
```

**Monitor Nginx traffic:**
```bash
tail -f /var/log/nginx/access.log
```

**Monitor system resources:**
```bash
# Install btop (better top)
sudo apt install btop
btop
```

---

### Performance Metrics

**Check API response time:**
```bash
curl -w "\nTime: %{time_total}s\n" https://your-domain.com/api/health
```

**Database query performance:**
```bash
sudo -u postgres psql -d ticket_system
# อยู่ใน psql:
\timing
SELECT COUNT(*) FROM tickets;
\q
```

**Nginx status:**
```bash
curl http://localhost/nginx_status
```

---

## 🔄 Backups & Recovery

### Automatic Backups (Daily)

**ตรวจสอบ cron job:**
```bash
crontab -l
```

ควรเห็น: `0 2 * * * /path/to/backup.sh`

---

### Manual Backup Anytime

```bash
# Create backup
~/backup.sh

# Check backups
ls -lh ~/backups/

# Backup size
du -sh ~/backups/
```

---

### Restore from Backup

**ถ้าต้องการกลับคืนข้อมูล:**

```bash
# List backups
ls ~/backups/

# Restore specific backup
sudo -u postgres psql -d ticket_system < ~/backups/ticket_system_20260219.sql

# Verify restore
sudo -u postgres psql -d ticket_system -c "SELECT COUNT(*) FROM tickets;"
```

---

### Backup Management

```bash
# View backup size
du -sh ~/backups/*

# Delete old backups manually
rm ~/backups/ticket_system_old_date.sql

# Compress backups
tar -czf ~/backups_archived_feb.tar.gz ~/backups/

# Transfer to external storage
scp -r ~/backups/ user@backup-server:/mnt/backups/
```

---

## 📦 Updates & Patches

### Update System Packages

**Monthly:**
```bash
sudo apt update
sudo apt upgrade -y
sudo reboot
```

---

### Update Node.js Dependencies

**Check for updates:**
```bash
cd ~/Ticket-System/backend
npm outdated
```

**Update all packages:**
```bash
npm update
```

**Update specific package:**
```bash
npm install express@latest
```

**After update, restart:**
```bash
pm2 restart ticket-api
```

---

### Update Application Code

**Pull latest changes:**
```bash
cd ~/Ticket-System
git pull origin main
```

**If there are changes:**
```bash
cd backend
npm install
pm2 restart ticket-api

# Check if successful
pm2 logs ticket-api
```

---

### Renew SSL Certificate

```bash
# Manual renewal
sudo certbot renew

# Force renewal
sudo certbot renew --force-renewal

# Automatic renewal is already set up
sudo systemctl status certbot.timer
```

---

## ⚡ Performance Tuning

### Nginx Optimization

**บรรทัดต่อไปนี้ก่อน:**
1. Check current worker processes:
```bash
nproc
```

2. Edit Nginx config:
```bash
sudo nano /etc/nginx/nginx.conf
```

3. Update worker processes:
```
worker_processes auto;
worker_connections 4096;
```

4. Restart:
```bash
sudo systemctl restart nginx
```

---

### PostgreSQL Optimization

**เช็ก database size:**
```bash
sudo -u postgres psql -d ticket_system << EOF
SELECT
  schemaname,
  tablename,
  pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename))
FROM pg_tables
WHERE schemaname != 'pg_catalog'
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;
\q
EOF
```

**Optimize database:**
```bash
sudo -u postgres psql -d ticket_system << EOF
VACUUM;
ANALYZE;
EOF
```

---

### Node.js Memory Management

**Check PM2 memory:**
```bash
pm2 status
```

**If memory usage too high, increase swap:**
```bash
# Create swap if not already
sudo fallocate -l 2G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile

# Make permanent
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
```

---

## 🆘 Troubleshooting Common Issues

### Issue: Backend not responding

**วิธีแก้:**
```bash
# Check status
pm2 status ticket-api

# View logs
pm2 logs ticket-api --lines 100

# Restart
pm2 restart ticket-api

# If still not working
pm2 delete ticket-api
cd ~/Ticket-System/backend
npm start
```

---

### Issue: Database connection error

```bash
# Check PostgreSQL
sudo systemctl status postgresql

# Start if not running
sudo systemctl start postgresql

# Check database
sudo -u postgres psql -l

# Check credentials in .env
cat ~/Ticket-System/backend/.env | grep DB_

# Test connection
psql -h localhost -U ticketuser -d ticket_system -c "SELECT 1"
```

---

### Issue: Nginx 502 Bad Gateway

```bash
# Check if backend running
pm2 status

# Check Nginx config
sudo nginx -t

# View error logs
sudo tail -20 /var/log/nginx/error.log

# Restart Nginx
sudo systemctl restart nginx

# Check Nginx access logs
sudo tail -20 /var/log/nginx/access.log
```

---

### Issue: SSL certificate error

```bash
# Check cert status
sudo certbot certificates

# Renew cert
sudo certbot renew

# Check expiration
echo | openssl s_client -servername YOUR_DOMAIN -connect YOUR_DOMAIN:443 2>/dev/null | openssl x509 -noout -dates
```

---

### Issue: Out of disk space

```bash
# Check usage
df -h

# Find large files
du -sh /* | sort -rh | head -10

# Clean old backups
find ~/backups -mtime +30 -delete

# Clean journal logs
sudo journalctl --vacuum=10d

# Clean package cache
sudo apt clean
```

---

### Issue: High CPU usage

```bash
# Check processes
top
# Press 'q' to quit

# Or use
ps aux --sort=-%cpu | head -10

# Check PM2
pm2 monit
# Press 'q' to quit
```

---

### Issue: Port already in use

```bash
# Find process using port
sudo lsof -i :5000
sudo lsof -i :80
sudo lsof -i :443

# Kill process
sudo kill -9 <PID>

# Or use different port and update Nginx
```

---

## 🔐 Security Best Practices

### Change Admin Password

**สำคัญ! เปลี่ยนหลังจาก Deploy:**

```bash
# Generate bcrypt hash
node -e "const bcrypt = require('bcryptjs'); console.log(bcrypt.hashSync('NewSecurePassword123!', 10));"
```

**Copy hash แล้ว:**
```bash
sudo -u postgres psql -d ticket_system

UPDATE admins SET password_hash = '$2a$10/...' WHERE username = 'admin';
\q
```

---

### Keep Dependencies Updated

```bash
# Check vulnerabilities
npm audit

# Fix vulnerabilities
npm audit fix

# Update outdated packages
npm update
```

---

### Rotate Logs

**Setup log rotation:**
```bash
sudo cat > /etc/logrotate.d/ticket-system << EOF
/var/log/nginx/access.log {
    daily
    missingok
    rotate 14
    compress
    delaycompress
    notifempty
    create 640 www-data adm
}

/var/log/nginx/error.log {
    daily
    missingok
    rotate 14
    compress
    delaycompress
    notifempty
    create 640 www-data adm
}
EOF
```

---

### Firewall Rules

```bash
# View current rules
sudo ufw status numbered

# Add new rule
sudo ufw allow 8443/tcp

# Delete rule
sudo ufw delete allow 8443/tcp

# Deny specific IP
sudo ufw deny from 192.168.1.100
```

---

### Monitoring for Intrusions

```bash
# Install fail2ban
sudo apt install fail2ban

# Monitor failed logins
sudo tail -f /var/log/auth.log | grep "Failed password"
```

---

## 📝 Log Management

### View Application Logs

```bash
# PM2 logs (last 50 lines)
pm2 logs ticket-api --lines 50

# Real-time logs
pm2 logs ticket-api
```

---

### View Web Server Logs

```bash
# Nginx access logs
sudo tail -f /var/log/nginx/access.log

# Nginx error logs
sudo tail -f /var/log/nginx/error.log

# Search for specific IP
sudo grep "192.168.1.1" /var/log/nginx/access.log
```

---

### View Database Logs

```bash
# PostgreSQL logs
sudo tail -f /var/log/postgresql/postgresql.log

# Or via syslog
sudo journalctl -u postgresql -f
```

---

### Archive Old Logs

```bash
# Compress logs older than 30 days
find /var/log -name "*.log" -mtime +30 -exec gzip {} \;

# Delete compressed logs older than 90 days
find /var/log -name "*.log.gz" -mtime +90 -delete
```

---

## 📊 Useful Monitoring Commands

```bash
# All in one monitoring script
watch -n5 '
  echo "=== SYSTEM STATUS ===";
  date;
  echo "";
  echo "Services:";
  pm2 status;
  echo "";
  echo "Disk:";
  df -h | grep "/dev/";
  echo "";
  echo "Memory:";
  free -h | grep Mem;
'

# Or save as script
cat > ~/monitor.sh << 'EOF'
#!/bin/bash
while true; do
  clear
  echo "=== TICKET SYSTEM MONITOR ==="
  echo "Updated: $(date)"
  echo ""
  pm2 status
  echo ""
  df -h /
  echo ""
  free -h
  sleep 5
done
EOF

chmod +x ~/monitor.sh
~/monitor.sh
```

---

## 📅 Maintenance Schedule

### Daily (ทุกวัน)
- [ ] Check PM2 status
- [ ] Review error logs
- [ ] Monitor disk space

### Weekly (ทุกสัปดาห์)
- [ ] Check database size
- [ ] Review SSL certificate status
- [ ] Monitor CPU/Memory usage
- [ ] Verify backups

### Monthly (ทุกเดือน)
- [ ] Update system packages
- [ ] Update Node.js dependencies
- [ ] Review security logs
- [ ] Test backup restoration

### Quarterly (ทุก 3 เดือน)
- [ ] Major updates/upgrades
- [ ] Security audit
- [ ] Performance review
- [ ] Disaster recovery plan test

---

## 🚨 Emergency Procedures

### If System Down

```bash
# 1. Check what's wrong
pm2 status
sudo systemctl status nginx
sudo systemctl status postgresql

# 2. Restart services
sudo systemctl restart postgresql
pm2 restart ticket-api
sudo systemctl restart nginx

# 3. Check logs
pm2 logs ticket-api
sudo tail -f /var/log/nginx/error.log

# 4. If still down, reboot
sudo reboot
```

### If Database Corrupted

```bash
# 1. Stop application
pm2 stop ticket-api

# 2. Restore from backup
sudo -u postgres psql -d ticket_system < ~/backups/ticket_system_latest.sql

# 3. Verify
sudo -u postgres psql -d ticket_system -c "SELECT COUNT(*) FROM tickets;"

# 4. Restart
pm2 start ticket-api
```

### If Disk Full

```bash
# 1. Find large files
du -sh /* | sort -rh

# 2. Clean logs
sudo journalctl --vacuum=5d

# 3. Clean backups
find ~/backups -mtime +7 -delete

# 4. Clean package cache
sudo apt clean

# 5. Check again
df -h
```

---

## 📞 Quick Reference

```bash
# Status checks
pm2 status                          # API status
sudo systemctl status nginx         # Web server
sudo systemctl status postgresql    # Database

# Logs
pm2 logs ticket-api                 # API logs
sudo tail -f /var/log/nginx/access.log  # Web logs

# Restart
pm2 restart ticket-api
sudo systemctl restart nginx
sudo systemctl restart postgresql

# Backups
~/backup.sh                         # Manual backup
ls ~/backups/                       # List backups

# System
df -h                              # Disk usage
free -h                            # Memory usage
top                                # CPU usage

# Database
sudo -u postgres psql -d ticket_system
SELECT COUNT(*) FROM tickets;
\q
```

---

**Regular maintenance ensures system stability! 🔧**

---

*Last Updated: February 19, 2026*
*Post-Deployment Maintenance Guide*
