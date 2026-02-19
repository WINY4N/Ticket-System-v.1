# Ticket System - Setup Guide (ภาษาไทย)

ยินดีต้อนรับเข้าสู่ระบบ Open Ticket สำหรับรับรายงานปัญหาจากลูกค้า

## 📋 สิ่งที่ต้องเตรียม

### 1. ติดตั้ง PostgreSQL

#### Windows:
1. ไปที่ https://www.postgresql.org/download/
2. ดาวน์โหลด PostgreSQL for Windows
3. รันตัวติดตั้ง
4. **จำ password ของ postgres user ไว้**
5. เลือก port 5432 (default)

#### Mac:
```bash
brew install postgresql@15
brew services start postgresql@15
```

#### Ubuntu/Linux:
```bash
sudo apt update
sudo apt install postgresql postgresql-contrib
```

### 2. สร้างและ Set up Database

**สำหรับ Windows:**
1. ค้นหา "psql" ใน Start Menu หรือ
2. เปิด Command Prompt/PowerShell แล้วพิมพ์:

```bash
psql -U postgres
```

3. ใส่ password ที่ตั้งไว้ตอนติดตั้ง

**เมื่อเข้า psql แล้ว:**

```sql
\i 'C:/Users/YourUsername/Downloads/Ticket-System/database/schema.sql'
```

(เปลี่ยน YourUsername เป็นชื่อ account Windows ของคุณ)

4. ตรวจสอบ:
```sql
\l
```

ควรเห็น `ticket_system` database

5. ออก:
```sql
\q
```

### 3. ตั้งค่า Backend

#### ขั้นที่ 1: เปิด Node.js Command
```bash
cd C:\Users\YourUsername\Downloads\Ticket-System\backend
```

#### ขั้นที่ 2: ติดตั้ง dependencies
```bash
npm install
```

(จะติดตั้ง express, pg, nodemailer, jwt ฯลฯ)

#### ขั้นที่ 3: ตั้งค่า .env file
เปิดไฟล์ `backend/.env` และตรวจสอบ:

```env
PORT=5000
DATABASE_URL=postgresql://postgres:password@localhost:5432/ticket_system
DB_HOST=localhost
DB_USER=postgres
DB_PASSWORD=password          # ← เปลี่ยนเป็น password ของคุณ
DB_NAME=ticket_system
DB_PORT=5432
JWT_SECRET=your_jwt_secret    # ← เปลี่ยนเป็นค่าสุ่ม ยาว 30+ ตัวอักษร
EMAIL_USER=your_email@gmail.com
EMAIL_PASSWORD=your_app_password
```

**สำหรับการส่ง Email:**

กรณีใช้ Gmail:
1. เปิด Google Account: https://myaccount.google.com
2. ไปที่ Security → App Passwords
3. เลือก Mail & Windows PC
4. Google จะสร้าง Password 16 ตัวให้ → Copy
5. ใส่ใน EMAIL_PASSWORD

### 4. Frontend Setup

Frontend ไม่ต้องติดตั้งอะไร เพราะเป็น HTML/CSS/JS ธรรมดา

## 🚀 วิธีการรัน

### Terminal 1: รัน Backend Server
```bash
cd C:\Users\YourUsername\Downloads\Ticket-System\backend
npm start
```

ควรเห็นข้อความ:
```
Server is running on port 5000
```

**อย่าปิด Terminal นี้!**

### Browser 1: หน้า Form สำหรับลูกค้า
1. เปิด File Explorer
2. ไปที่ `Ticket-System\frontend`
3. Right-click `index.html`
4. เลือก "Open with" → "Your Browser"

หรือใช้ VS Code Live Server:
- ในไฟล์ `index.html` → Right-click → "Open with Live Server"

URL: `http://localhost:5500` (Live Server) หรือเปิดไฟล์โดยตรง

### Browser 2: หน้า Admin Login
1. เปิด File Explorer
2. ไปที่ `Ticket-System\frontend`
3. Right-click `login.html`
4. เลือก "Open with" → "Your Browser"

Login ด้วย:
- Username: `admin`
- Password: `admin123`

จากนั้นจะสามารถเห็น Dashboard ได้

## 🧪 ทดสอบระบบ

### ทดสอบ Form
1. เปิด `index.html`
2. กรอกข้อมูล:
   - Company: ABC Company
   - Name: สมชาย
   - Email: test@company.com
   - Subject: ปัญหาเข้าไม่ได้ระบบ
   - Detail: ข้อความ error: Access Denied
3. Click "ส่งรายงานปัญหา"
4. ควรเห็น Ticket ID และ Success message

### ทดสอบ Admin Dashboard
1. เปิด `login.html`
2. ใส่ admin / admin123
3. ดู Dashboard:
   - ชื่อลูกค้า สถานะ priority เป็นต้น
4. Click "View" เพื่อดูรายละเอียด
5. เปลี่ยน Status และ Save

## 🗄️ Database ที่สร้าง

### Tables:
- **tickets** - เก็บข้อมูล ticket ทั้งหมด
- **companies** - เก็บรายชื่อบริษัท + company code
- **admins** - เก็บข้อมูล admin account

### Ticket ID Format:
- `01-0001` : Company 01, Ticket #1
- `01-0002` : Company 01, Ticket #2  
- `02-0001` : Company 02, Ticket #1
- เป็นต้น

## ❌ แก้ปัญหาทั่วไป

### "Cannot connect to database"
**สาเหตุ:** PostgreSQL ไม่ทำงาน
**วิธีแก้:**
1. Windows: services.msc → ค้นหา PostgreSQL
2. ตรวจสอบว่า status = "Running"
3. ถ้าไม่ใช่ ให้ Right-click → "Start"

### "Port 5000 already in use"
**วิธีแก้:** เปลี่ยน PORT ใน .env
```env
PORT=5001
```

### "No emails are sending"
**ตรวจสอบ:**
1. EMAIL_USER, EMAIL_PASSWORD ถูกต้องไหม
2. ถ้า Gmail ต้องใช้ App Password ไม่ใช่ password ปกติ
3. ดู logs ใน backend console

### "Admin login ไม่ได้"
- ตรวจสอบ database ถูกสร้างแล้ว
- รันไฟล์ schema.sql ใหม่

```bash
psql -U postgres -d ticket_system -f 'path/to/schema.sql'
```

## 📱 ขั้นตอนการใช้

### สำหรับลูกค้า:
1. เข้า `index.html`
2. กรอกแบบฟอร์ม
3. ส่งแบบฟอร์ม
4. รับ Ticket ID + Email ยืนยัน ✅

### สำหรับ Admin:
1. เข้า `login.html`
2. ล็อกอิน
3. ดูสถิติ Dashboard
4. Filter ticket
5. Click "View" เพื่อแก้ไลยนนต้อ
6. เปลี่ยน Status → Save

## 🔐 ความปลอดภัย

### ต้องเปลี่ยนก่อนใช้จริง:
1. Admin password (`UPDATE admins SET ...`)
2. JWT_SECRET ใน `.env` (ให้ยาวและสุ่ม)
3. EMAIL_PASSWORD ไม่ควรเห็นใคร

## 📞 ติดต่อ

หากพบปัญหา:
1. ดู Browser Console (F12)
2. ดู Backend Console
3. ตรวจสอบ Database ใน pgAdmin

---

**ส่วนสำคัญ:** 
- ✅ PostgreSQL ต้องรัน
- ✅ Backend (npm start) ต้องรัน
- ✅ Frontend เปิดได้เมื่อ backend พร้อม

สำเร็จแล้วครับ! 🎉
