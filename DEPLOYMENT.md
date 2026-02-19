# 🚀 DEPLOYMENT GUIDES - Ubuntu Server

**วิธีการ Deploy Ticket System ไป Ubuntu Server อย่างเป็นทางการ**

---

## 📚 Available Guides

### 1️⃣ [UBUNTU_DEPLOYMENT.md](UBUNTU_DEPLOYMENT.md) - **Main Guide**
**Manual step-by-step deployment**
- 32 ขั้นตอนละเอียด
- Install all dependencies
- PostgreSQL setup
- Nginx configuration
- SSL certificate setup
- Firewall configuration
- Monitoring setup
- Troubleshooting
- **ใช้เมื่อ:** ต้องรู้ละเอียด / Custom config

**Time required:** 30-45 minutes

---

### 2️⃣ [deploy-ubuntu.sh](deploy-ubuntu.sh) - **Automated Script**
**One-click deployment (fully automated)**
- Everything in one script
- Auto-generates SSL certificate
- Auto-backup system
- Auto-PM2 configuration
- **ใช้เมื่อ:** ต้องการเร็วที่สุด

**Time required:** 5-10 minutes

**How to use:**
```bash
# Download & run
bash deploy-ubuntu.sh [DOMAIN] [NODE_ENV]

# Examples
bash deploy-ubuntu.sh ticketsystem.com production
bash deploy-ubuntu.sh localhost development
```

---

### 3️⃣ [POST_DEPLOYMENT.md](POST_DEPLOYMENT.md) - **Maintenance Guide**
**After deployment - maintain, monitor, update**
- Daily operations
- Monitoring setup
- Backup & recovery
- Updates & patches
- Performance tuning
- Troubleshooting
- Security best practices
- Log management
- **ใช้เมื่อ:** System พร้อมแล้ว ต้องดูแล

**Reference for:** Day-to-day operations

---

## 🎯 Quick Decision Guide

```
┌─────────────────────────────┐
│ How to deploy on Ubuntu?    │
└──────────────┬──────────────┘
               │
        ┌──────┴───────┐
        │              │
   ❌ Manual?      ✅ Auto?
   (Detailed)     (Fast)
        │              │
        ↓              ↓
UBUNTU_DEP..   deploy-ubuntu.sh
(32 steps)     (One command)
        │              │
        └──────┬───────┘
               │
        ┌──────▼──────────┐
        │  System live!   │
        └─────────────────┘
               │
               ↓
        POST_DEPLOYMENT.md
        (Maintenance)
```

---

## 📋 Pre-Deployment Checklist

Before deploying, ensure you have:

- [ ] Ubuntu Server 20.04+ (LTS)
- [ ] SSH access to server
- [ ] Domain name (optional but recommended)
- [ ] Static IP address
- [ ] 2GB RAM minimum
- [ ] 10GB disk space
- [ ] Internet connection

---

## 🚀 Fastest Way (Automated Script)

### Step 1: SSH to Server
```bash
ssh root@YOUR_SERVER_IP
```

### Step 2: Download Deployment Script
```bash
cd /tmp
wget https://raw.githubusercontent.com/YOUR_REPO/Ticket-System/main/deploy-ubuntu.sh
chmod +x deploy-ubuntu.sh
```

### Step 3: Run Deploy
```bash
# With domain
bash deploy-ubuntu.sh yourdomain.com production

# Or localhost
bash deploy-ubuntu.sh localhost development
```

### Step 4: Wait 5-10 minutes
Script handles:
- ✅ All dependencies
- ✅ PostgreSQL database
- ✅ Node.js setup
- ✅ PM2 process manager
- ✅ Nginx configuration
- ✅ SSL certificate
- ✅ Firewall rules
- ✅ Backup automation

### Step 5: Done!
Access at: `https://yourdomain.com`

---

## 🔧 Manual Way (Detailed Steps)

### For complete control
1. Read [UBUNTU_DEPLOYMENT.md](UBUNTU_DEPLOYMENT.md)
2. Follow all 32 steps
3. Understand each component
4. Customize as needed

**Best for:** Learning, custom configs, advanced users

---

## 📊 Comparison

| Feature | Automated | Manual |
|---------|-----------|--------|
| **Time** | 5-10 min | 30-45 min |
| **Difficulty** | ⭐ Easy | ⭐⭐⭐ Medium |
| **Control** | Limited | Full |
| **Learning** | No | Yes |
| **Customization** | Pre-set | Full |
| **Best for** | Production | Development/Learning |

---

## 🎯 After Deployment

### Immediate Tasks (0-1 hour)
1. [ ] Access `https://yourdomain.com`
2. [ ] Login (admin/admin123)
3. [ ] Change admin password
4. [ ] Create test ticket
5. [ ] Verify everything works

### First Week
1. [ ] Read [POST_DEPLOYMENT.md](POST_DEPLOYMENT.md)
2. [ ] Setup monitoring
3. [ ] Test backups
4. [ ] Update PostgreSQL password
5. [ ] Setup email (optional)

### First Month
1. [ ] Monitor system health
2. [ ] Review security settings
3. [ ] Optimize performance
4. [ ] Backup first week of data
5. [ ] Plan maintenance schedule

---

## 🆘 Troubleshooting During Deployment

### Error: Permission denied
```bash
sudo bash deploy-ubuntu.sh
# Or use sudo for each step
```

### Error: Apt lock
```bash
sudo pkill -9 apt
sudo apt update
```

### Error: Port already in use
```bash
# Change port in .env
nano backend/.env
# Change PORT=5001
```

### Error: SSL certificate
```bash
# Requires real domain
# Use localhost for testing first
bash deploy-ubuntu.sh localhost
```

---

## 🔒 Security Reminders

After deployment:
1. **Change admin password** (critical!)
   ```bash
   # Update in database
   ```

2. **Update DB password** in .env

3. **Enable firewall** (done by script)

4. **Setup backups** (done by script)

5. **Monitor logs** regularly

6. **Keep system updated**
   ```bash
   sudo apt update && sudo apt upgrade
   ```

---

## 📞 Support Resources

### During Deployment
- Read error messages carefully
- Check [UBUNTU_DEPLOYMENT.md](UBUNTU_DEPLOYMENT.md) Troubleshooting section
- Check logs: `pm2 logs ticket-api`

### After Deployment
- Use [POST_DEPLOYMENT.md](POST_DEPLOYMENT.md) for maintenance
- Check Nginx logs: `sudo tail -f /var/log/nginx/error.log`
- Monitor system: `watch -n5 'pm2 status; free -h; df -h'`

---

## 🎓 Learning Path

1. **For Complete Beginners:**
   - Use `deploy-ubuntu.sh` (automated)
   - Read [POST_DEPLOYMENT.md](POST_DEPLOYMENT.md) to learn maintenance
   - Later: Read [UBUNTU_DEPLOYMENT.md](UBUNTU_DEPLOYMENT.md) to understand details

2. **For Experienced Developers:**
   - Read [UBUNTU_DEPLOYMENT.md](UBUNTU_DEPLOYMENT.md)
   - Customize as needed
   - Use [POST_DEPLOYMENT.md](POST_DEPLOYMENT.md) for reference

3. **For DevOps Engineers:**
   - Study `deploy-ubuntu.sh` and customize
   - Implement CI/CD pipeline
   - Setup advanced monitoring
   - Implement load balancing

---

## ✨ Features Included

✅ Node.js 18 LTS  
✅ PostgreSQL 13+  
✅ Nginx web server  
✅ PM2 process manager  
✅ SSL/HTTPS (Let's Encrypt)  
✅ Automated backups  
✅ Firewall configuration  
✅ System monitoring  
✅ Log rotation  
✅ Security headers  
✅ Auto startup on reboot  

---

## 🎉 Success Indicators

After deployment, you should see:

✅ `pm2 status` shows `ticket-api` online  
✅ `sudo systemctl status nginx` shows active  
✅ `sudo systemctl status postgresql` shows active  
✅ `curl https://yourdomain.com` returns HTML  
✅ `curl https://yourdomain.com/api/health` returns JSON  
✅ Login screen accessible  
✅ SSL certificate valid (🔒 in browser)  

---

## 🔄 Deployment Workflow

```
1. Choose deployment method
   ├─ Automated (script)
   └─ Manual (step-by-step)
        ↓
2. SSH to server
        ↓
3. Run deployment
        ↓
4. Wait for completion
        ↓
5. Verify installation
        ↓
6. Change admin password
        ↓
7. Test all features
        ↓
8. Setup monitoring
        ↓
9. System live! 🎉
```

---

## 📈 Next Steps

After successful deployment:

1. **Optimization** - See [POST_DEPLOYMENT.md](POST_DEPLOYMENT.md)
2. **Scaling** - Load balancing, replica databases
3. **Monitoring** - Advanced APM tools
4. **Backup Strategy** - Off-site backups
5. **CI/CD Pipeline** - Automated deployments
6. **Custom Features** - Extend functionality

---

## 🎯 TL;DR (Too Long, Didn't Read)

**Fastest way:**
```bash
ssh root@YOUR_SERVER_IP
bash deploy-ubuntu.sh yourdomain.com production
```

**Access:** `https://yourdomain.com`  
**Username:** admin  
**Password:** admin123  
**Time:** 5-10 minutes  

---

## 📞 Still Need Help?

1. **Pre-deployment:** Check [UBUNTU_DEPLOYMENT.md](UBUNTU_DEPLOYMENT.md) Step 1-5
2. **Installation issues:** Check Troubleshooting section
3. **Post-deployment:** Read [POST_DEPLOYMENT.md](POST_DEPLOYMENT.md)
4. **System maintenance:** Reference [POST_DEPLOYMENT.md](POST_DEPLOYMENT.md)

---

**Happy Deployment! 🚀**

*Last Updated: February 19, 2026*
*Ticket System - Production Ready Deployment*
