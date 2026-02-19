# 📖 ขั้นตอน COMPLETE Quickstart - เด็ก 5 ขวบทำได้ 🎉

**ไม่มีส่วนอื่น แค่ทำตามขั้นตอนต่อไปนี้ โดยเรียงลำดับที่ 1 - 20 พอ ก็เสร็จ**

---

## ✅ ก่อนเริ่มต้น - ประมาณ 5 นาที

### สิ่งที่ต้องทำ ก่อนเริ่ม
1. มี Computer (Windows/Mac/Linux)
2. Folder `Ticket-System` (ดาวน์โหลดมาแล้ว)
3. Internet connection
4. **โปรแกรม 3 อย่างต้องติดตั้ง:**
   - Git (download: https://git-scm.com/download/win)
   - Node.js (download: https://nodejs.org/en/)
   - PostgreSQL (download: https://www.postgresql.org/download/windows/)

**ถ้ายังไม่ติดตั้ง ให้ติดตั้งให้เสร็จก่อน**

---

## 🚀 ขั้นตอนที่ 1: เปิด Folder Project

**ขอให้ทำ:**
1. เปิด File Explorer
2. ไปที่ `C:\Users\[ชื่อของคุณ]\Downloads`
3. เจอ folder `Ticket-System`
4. Right-click ที่ `Ticket-System`
5. เลือก "Open in Terminal" (หรือ "Open PowerShell here")

**ตอนนี้ดูควรเป็น:**
```
PowerShell
C:\Users\YourName\Downloads\Ticket-System>
```

---

## 🗄️ ขั้นตอนที่ 2: ตรวจสอบ PostgreSQL ทำงานอยู่

**ขอให้ทำ:**
1. ค้นหา "Services" ใน Windows Search (กด Windows + S)
2. เปิด "Services" 
3. หาคำว่า "PostgreSQL" (ประมาณ "postgresql-x64-15" หรือคล้ายๆ)
4. ตรวจสอบ Status = "Running" (ต้องเป็นสีเขียว)
5. ถ้านิ่ง ให้ Right-click → "Start"

**ถ้าไม่เห็น PostgreSQL:**
- ติดตั้ง PostgreSQL ก่อน: https://www.postgresql.org/download/windows/

---

## 🔐 ขั้นตอนที่ 3: สร้าง Database ใหม่

**โปรแกรม PostgreSQL ต้องสร้าง Database ชื่อ `ticket_system`**

### วิธีที่ 1: ใช้ Command (ง่ายที่สุด)
1. ค้นหา "pgAdmin 4" ใน Windows Search
2. เปิดมันขึ้นมา
3. ภาษา English ที่ขึ้นมา ให้ไป URL: http://localhost:80/browser/
4. ปกติจะขึ้น pgAdmin web page
5. Click "Servers" → "PostgreSQL 15" → right-click → "Create" → "Database"
6. ใส่ชื่อ: `ticket_system` แล้ว Save
7. ตรวจสอบชื่อ database ที่สร้าง ได้

### วิธีที่ 2: ใช้ psql (Command Line - ไม่น่ากลัวเท่าที่คิด)

**เมื่อ PostgreSQL ทำงานแล้ว:**
1. ค้นหา "psql" ใน Windows Search
2. ก็ Enter
3. ถามเบอร์ port: ปกติกด Enter (default = 5432)
4. ถาม username: ปกติ postgres กด Enter
5. ถาม password: ใส่ password ที่ตั้งตอนติดตั้ง

**ลงเข้า pgSQL command แล้ว ให้พิมพ์:**
```sql
CREATE DATABASE ticket_system;
```

**แล้ว Enter**

**ควรเห็น:**
```
CREATE DATABASE
```

**แล้วพิมพ์:**
```sql
\c ticket_system
```

**ออกจาก psql ให้พิมพ์:**
```sql
\q
```

---

## 📂 ขั้นตอนที่ 4: ทำให้ Database มี Tables (อิปอร์ต schema)

**ที่ Folder `Ticket-System` ใหม่:**

Windows PowerShell:
```bash
cd database
psql -U postgres -d ticket_system -f schema.sql
```

**หนึ่งครั้ง:**
1. ถาม password: ใส่ password ของ postgres
2. อย่างน้อยกำลังรันไฟล์ schema.sql
3. ถ้าเห็น "Error" ให้ตรวจสอบอีกครั้ง

**ถ้าเสร็จแล้ว ไม่มี Error:**
```bash
cd ..
```

(ออกจาก database folder)

---

## 📦 ขั้นตอนที่ 5: ติดตั้ง Backend Dependencies

**ใน Ticket-System folder ที่เปิด PowerShell:**
```bash
cd backend
```

**แล้วพิมพ์:**
```bash
npm install
```

**รอประมาณ 1-2 นาที** มันกำลังดาวน์โหลดแพคเกจทั้งหมด

**ควรเห็น:**
```
added 123 packages, ...
```

ถ้าเสร็จแล้วก็ดี!

---

## 🔧 ขั้นตอนที่ 6: ตั้งค่า .env File

**ใน folder `backend` ที่เปิด:**
1. ค้นหาไฟล์ชื่อ `.env` ใน folder
2. ใช้ Notepad เปิดมัน (Right-click → Open with → Notepad)
3. เที่ยว Lines ต่อไปนี้ ตรวจสอบให้ดี:

```env
PORT=5000
DATABASE_URL=postgresql://postgres:password@localhost:5432/ticket_system
DB_HOST=localhost
DB_USER=postgres
DB_PASSWORD=password          ← แก้ไขเป็น password ของ postgres ตรงที่นี่
DB_NAME=ticket_system
DB_PORT=5432
JWT_SECRET=your_jwt_secret_key_change_this  ← ให้ลบออก ใส่แบบนี้: MySecureSecretKey12345678910
EMAIL_USER=your_email@gmail.com  ← อันนี้ skip ไปก่อนได้ (ต้องมี Gmail สมาชิก)
EMAIL_PASSWORD=your_email_password  ← skip เหมือนกัน
NODE_ENV=development
FRONTEND_URL=http://localhost:3000
```

**ตัวอย่าง .env ที่แก้แล้ว:**
```env
PORT=5000
DATABASE_URL=postgresql://postgres:myPassword123@localhost:5432/ticket_system
DB_HOST=localhost
DB_USER=postgres
DB_PASSWORD=myPassword123
DB_NAME=ticket_system
DB_PORT=5432
JWT_SECRET=MySecureSecretKey12345678910
EMAIL_USER=noemail@example.com
EMAIL_PASSWORD=noemail
NODE_ENV=development
FRONTEND_URL=http://localhost:3000
```

**Save ไฟล์ (Ctrl+S)**

---

## 🚀 ขั้นตอนที่ 7: รัน Backend Server

**ใน PowerShell ที่อยู่ใน `backend` folder:**
```bash
npm start
```

**ถ้าสำเร็จ ควรเห็น:**
```
Server is running on port 5000
Environment: development
```

**❌ อย่าปิด PowerShell นี้!!** ปล่อยให้มันรันอยู่

---

## 🌐 ขั้นตอนที่ 8: เปิด Browser ใหม่ - ทดสอบ Server

**เปิด Browser อื่น (Chrome, Firefox, Edge):**
1. ใส่ URL: `http://localhost:5000/api/health`
2. Press Enter
3. ควรเห็น JSON:
```json
{"message":"Server is running"}
```

**ถ้าเห็น** ✅ Server ทำงาน!

---

## 📋 ขั้นตอนที่ 9: เปิด Frontend - ลูกค้า Form

**เปิด File Explorer ใหม่:**
1. ไปที่ `Ticket-System\frontend`
2. เจอไฟล์ `index.html`
3. Right-click → "Open with" → Chrome/Firefox
4. ควรเห็น หน้า form สีน้ำเงิน ชื่อ "Open Ticket Support System"

**ทดสอบ Form:**
1. กรอกข้อมูล:
   - Company: ABC Company
   - Name: Test User
   - Email: test@test.com
   - Subject: Test Issue
   - Detail: This is a test
2. Click "ส่งรายงานปัญหา"
3. ควรเห็น Success message + Ticket ID

---

## 🔐 ขั้นตอนที่ 10: เปิด Frontend - Admin Login

**เปิด File Explorer:**
1. ไปที่ `Ticket-System\frontend`
2. ล การ `login.html`
3. Right-click → "Open with" → Browser

**ข้อมูล Login Default:**
- Username: `admin`
- Password: `admin123`
- Click "เข้าสู่ระบบ"

**ควรเห็น** Admin Dashboard ที่มี:
- Statistics (Total, Open, In Progress, etc.)
- Table ที่มี Ticket ที่เพิ่งสร้าง
- Filter options

---

## ✨ ขั้นตอนที่ 11: ทดสอบ Dashboard

**ก็ลองทำการต่อไปนี้:**
1. Click "View" ที่ Ticket ที่เพิ่งสร้าง
2. Modal popup ขึ้นมา แสดง Ticket Details
3. เปลี่ยน Status: "Open" → "In Progress"
4. Type Notes: "Testing the system"
5. Click "Save Changes"
6. Back ไป Dashboard ตรวจสอบ Status เปลี่ยนแล้ว

---

## 🎉 ขั้นตอนที่ 12: ทดสอบ Multiple Tickets

**สร้าง Ticket ตัวที่ 2:**
1. ไปที่ `index.html` (Customer Form)
2. กรอก Form ใหม่ด้วยข้อมูลต่างจากอันแรก:
   - Company: XYZ Corporation
   - Name: Another Customer
   - Email: another@test.com
   - Subject: Different Issue
   - Detail: Another problem
3. Click Submit
4. ได้ Ticket ID ใหม่ (ควรเป็น 02-0001)

**ตรวจสอบใน Admin Dashboard:**
1. ไปข้อมูล dashboard
2. ควรเห็น 2 Tickets
3. Total ควร = 2

---

## 🚢 ขั้นตอนที่ 13: เตรียมสำหรับ Server VM

**ถ้าต้องการรัน บน Server (Virtual Machine) ตัวอื่น:**

### Windows Server VM:
1. ติดตั้ง Git, Node.js, PostgreSQL (เหมือนขั้นตอนที่ 1-3)
2. Copy folder `Ticket-System` ไปยัง VM
3. ทำขั้นตอนที่ 3-11 เหมือนเดิม

### Linux Server (Ubuntu):
```bash
# ติดตั้ง Node.js
sudo apt update
sudo apt install nodejs npm

# ติดตั้ง PostgreSQL
sudo apt install postgresql postgresql-contrib

# Start PostgreSQL
sudo systemctl start postgresql

# Copy project
git clone <repository-url> Ticket-System
cd Ticket-System/backend

# ติดตั้ง dependencies
npm install

# Setup database
sudo -u postgres psql -d ticket_system -f ../database/schema.sql

# ตั้งค่า .env
nano .env
# (แก้ไขเหมือนขั้นตอนที่ 6)

# รัน server
npm start
```

---

## 🔒 ขั้นตอนที่ 14: การเปลี่ยน Admin Password (Optional)

**ถ้าต้องการ เปลี่ยน Password จาก `admin123` เป็นอื่น:**

ใน psql:
```sql
\c ticket_system
UPDATE admins SET password_hash = '$2a$10$4KvqrccAEVCx7EO8mJPFVuzO5e8Rk.VuhH2NRh.kBhMvBgvVO5i3q' WHERE username = 'admin';
```

(Password ใหม่จะเป็น `newpassword123`)

---

## 🛑 ขั้นตอนที่ 15: หยุดระบบ (เมื่อต้องการปิด)

**ปิด Server:**
1. ไปที่ PowerShell ที่رن npm start
2. กด `Ctrl + C`
3. Confirm Yes

**ปิด PostgreSQL:**
1. ไปที่ Services 
2. หา PostgreSQL
3. Right-click → "Stop"

---

## ❌ ถ้ามีปัญหา

### Database Connection Error
```
Error: connect ECONNREFUSED 127.0.0.1:5432
```
**วิธีแก้:**
- ตัวจริง PostgreSQL ทำงาน? (ตรวจสอบ Services)
- .env ถูกต้อง? (DB_PASSWORD ตรงกัน)
- Database `ticket_system` มี? (psql → \l)

### Port 5000 ใช้แล้ว
```
Error: listen EADDRINUSE :::5000
```
**วิธีแก้:**
- ปิด PowerShell ที่รั npm start
- หรือเปลี่ยน PORT ใน .env เป็น 5001

### Form ไม่ส่งได้
**วิธีแก้:**
- เปิด Browser DevTools (F12)
- ไปที่ Console
- ดู Error message
- ตรวจสอบ Backend ทำงาน (ขั้นตอนที่ 8)

### Dashboard เข้าไม่ได้
```
Error: No token provided
```
**วิธีแก้:**
- Logout (Clear localStorage)
- Login ใหม่ด้วย admin / admin123

---

## 📊 ตรวจสอบ Database

**เข้า psql ตรวจสอบข้อมูล:**
```bash
psql -U postgres -d ticket_system
```

**ดูทั้งหมด Tickets:**
```sql
SELECT * FROM tickets;
```

**ดู Companies:**
```sql
SELECT * FROM companies;
```

**ออก:**
```sql
\q
```

---

## 🎯 สรุปสิ่งที่ได้

✅ **ที่บ้าน (Development):**
- Backend Server (localhost:5000)
- Frontend (index.html, login.html, dashboard.html)
- PostgreSQL Database
- Email confirmation (skip ได้ถ้าไม่มี Gmail setup)

✅ **สามารถใช้:**
- ลูกค้าสร้าง Ticket
- Admin จัดการ Ticket
- ทดสอบระบบทั้งหมด

✅ **พร้อม Deploy ไป Server:**
- Code เสร็จแล้ว
- Database Schema เสร็จแล้ว
- API พร้อมใช้
- Frontend พร้อมใช้

---

## 🚀 ขั้นตอนถัดไป (Advanced)

1. **Email Setup** - ตั้งค่า Gmail เพื่อส่ง Email จริง
2. **Deploy** - นำไป Hosting (Heroku, DigitalOcean, AWS)
3. **Custom Features** - เพิ่มฟีเจอร์ตามต้องการ
4. **Database Backup** - สำรองข้อมูล

---

## 👶 ความยาก: ⭐⭐⭐☆☆ (3/5 Stars)

**ขอบคุณที่ทำตามขั้นตอน!** 🎉

ถ้ามีปัญหา ให้กลับมาอ่านขั้นตอนที่เกี่ยวข้องใหม่ หรือตรวจสอบ Error ใน Console

**Happy Ticketing! 🎫**
