# 🔥 SUPER SIMPLE - Copy Paste Commands (จบใน 15 นาที)

**ไม่ต้องคิด แค่ Copy Code ต่อไปนี้ Paste ลงเลย**

---

## ✅ ก่อนเริ่ม - Check 3 โปรแกรม

ติดตั้ง 3 โปรแกรมนี้ให้เสร็จก่อน:
- [ ] **Git** - https://git-scm.com/download/win
- [ ] **Node.js** - https://nodejs.org/en/ (ฉันใช้ LTS)
- [ ] **PostgreSQL** - https://www.postgresql.org/download/windows/

ติดตั้งเสร็จแล้ว? ✅ ก็ต่อไปได้

---

## 🔧 Step 1: เปิด CMD / PowerShell

1. Windows key + R
2. พิมพ์: cmd
3. Enter

ควรเห็น command line

---

## 🚀 Step 2: ไปที่ Folder Project

Copy paste command นี้:
```bash
cd C:\Users\%USERNAME%\Downloads\Ticket-System
```

Enter

---

## 🗄️ Step 3: สร้าง Database

**Step 3.1:** เปิด PostgreSQL Command
```bash
psql -U postgres
```

ถาม password: ใส่ password ตอนที่ติดตั้ง PostgreSQL

**Step 3.2:** ใน psql prompt ให้ copy paste นี้:
```sql
CREATE DATABASE ticket_system;
```

Enter

ควรเห็น: `CREATE DATABASE`

**Step 3.3:** Import schema:
```sql
\c ticket_system
```

Enter

**Step 3.4:** ออก psql:
```sql
\q
```

---

## 📂 Step 4: Backend Setup

```bash
cd database
psql -U postgres -d ticket_system -f schema.sql
```

Enter

ถาม password: ใส่ password postgres

ตรวจสอบ: ไม่มี Error

---

## 📦 Step 5: ติดตั้ง Dependencies

```bash
cd ..\backend
npm install
```

รอ 1-2 นาที

ควรเห็น: `added X packages`

---

## 🔧 Step 6: แก้ไข .env

1. เปิด Notepad
2. File → Open
3. ไปที่ `C:\Users\[ชื่อคุณ]\Downloads\Ticket-System\backend`
4. เปลี่ยน Filter เป็น "All files"
5. หา `.env`
6. เปิด

**ค้นหา (Ctrl+H) แทนที่:**
- **Find:** `password`
- **Replace with:** `password` (ชื่อ password ที่ตั้งตอนติดตั้ง postgres)

Click "Replace All"

**ค้นหา (Ctrl+H) แทนที่:**
- **Find:** `your_jwt_secret_key_change_this`
- **Replace with:** `MySecureKey123456789`

Click "Replace All"

Save (Ctrl+S)

---

## 🚀 Step 7: รัน Server

```bash
npm start
```

ควรเห็น:
```
Server is running on port 5000
```

**❌ อย่าปิด Command Line นี้!**

---

## ✨ Step 8: ทดสอบ (เปิด Browser ใหม่)

### ทดสอบ Server:
ใส่ URL: `http://localhost:5000/api/health`

ควรเห็น:
```json
{"message":"Server is running"}
```

---

## 📝 Step 9: ทดสอบ Customer Form

1. File Explorer ไปที่: `Ticket-System\frontend\index.html`
2. Double click เปิด
3. กรอก Form:
   - Company: Test Corp
   - Name: Test User
   - Email: test@test.com
   - Subject: Test
   - Detail: Test issue
4. Click Submit
5. ควรเห็น **Ticket ID**: 01-0001

---

## 🔐 Step 10: ทดสอบ Admin Dashboard

1. File Explorer ไปที่: `Ticket-System\frontend\login.html`
2. Double click เปิด
3. ใส่:
   - Username: `admin`
   - Password: `admin123`
4. Click Login
5. ควรเห็น **Dashboard** ที่มี Statistics และ Tickets

---

## ✅ สำเร็จแล้ว! 🎉

**ระบบ Ticket ทำงานเต็มที่ดี**

ได้:
- ✅ ฟอร์ม สำหรับลูกค้า
- ✅ Admin Dashboard
- ✅ Database พร้อม
- ✅ API ทำงาน

---

## 📋 ปัญหาทั่วไป

### "Cannot connect to database"
```bash
# ตรวจสอบ PostgreSQL ทำงาน
# Windows: Services.msc → PostgreSQL → Start
```

### "Port 5000 in use"
```bash
# ปิด Terminal ที่รัน npm start ก่อน
# หรือเปลี่ยน PORT ใน .env เป็น 5001
```

### "Login ไม่ได้"
```bash
# Reload page (F5)
# ตรวจสอบ Backend ทำงาน (ขั้นตอนที่ 8)
```

---

## 🚢 Deploy ไป Server (Linux)

**SSH เข้า Server แล้ว:**

```bash
sudo apt update
sudo apt install -y nodejs npm git postgresql postgresql-contrib

# Start PostgreSQL
sudo systemctl start postgresql

# Clone project
git clone https://github.com/YOUR_REPO Ticket-System
cd Ticket-System/database

# Create database
sudo -u postgres psql -c "CREATE DATABASE ticket_system;"
sudo -u postgres psql -d ticket_system -f schema.sql

# Setup backend
cd ../backend
npm install

# Edit .env
nano .env
# (แก้ DB_USER, DB_PASSWORD ให้ตรง)

# Start
npm start
```

Frontend เปิดผ่าน IP address ของ Server:
```
http://SERVER_IP/frontend/index.html
```

---

## 🎯 Done!

**เด็ก 5 ขวบก็ทำได้ แค่ Copy Paste!** 👶

สำเร็จแล้ว? → ช่วยเพื่อน 😏
