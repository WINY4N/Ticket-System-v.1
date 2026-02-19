# ✓ VISUAL CHECKLIST - ทำตามปุ่มแบบง่ายๆ

**ทำตามข้อต่อไปนี้ ปุ่มแบบระบบ (ขีดถูก เมื่อทำเสร็จ)**

---

## DAY 1: ติดตั้ง

### ☐ ติดตั้ง Git
- [ ] ดาวน์โหลด: https://git-scm.com/download/win
- [ ] Double-click ไฟล์ที่ดาวน์โหลด
- [ ] "Next, Next, Next, Finish"
- [ ] ตรวจสอบ: เปิด Command prompt พิมพ์ `git --version` (ควรเห็นหมายเลข version)
- [ ] ✅ เสร็จ

### ☐ ติดตั้ง Node.js
- [ ] ดาวน์โหลด: https://nodejs.org/en/ (เลือก LTS)
- [ ] Double-click ไฟล์ที่ดาวน์โหลด
- [ ] "Next, Next, Next, Finish"
- [ ] ตรวจสอบ: เปิด Command prompt พิมพ์ `node --version` (ควรเห็นหมายเลข version)
- [ ] ✅ เสร็จ

### ☐ ติดตั้ง PostgreSQL
- [ ] ดาวน์โหลด: https://www.postgresql.org/download/windows/
- [ ] Double-click ไฟล์ที่ดาวน์โหลด
- [ ] "Next, Next, Next"
- [ ] **จำ Password ที่ตั้ง!!**
- [ ] "Next, Next, Finish"
- [ ] ตรวจสอบ: Windows Services ดู "PostgreSQL" เป็น Running
- [ ] ✅ เสร็จ

---

## DAY 2: เตรียม Folder Project

### ☐ เลือก Folder Project
- [ ] ค้นหา Ticket-System folder (ปกติอยู่ที่ Downloads)
- [ ] Right-click folder
- [ ] เลือก "Open in Terminal" หรือ "Open PowerShell here"
- [ ] ✅ เสร็จ (ควรเห็น prompt เปลี่ยนเป็น folder นั้น)

---

## DAY 3: สร้าง Database

### ☐ สร้าง Database `ticket_system`
- [ ] ใน Terminal ที่เปิด พิมพ์:
  ```
  psql -U postgres
  ```
- [ ] ถาม password: ใส่ password ที่ตั้งตอนติดตั้ง postgres
- [ ] ควรเห็น `postgres=#` prompt
- [ ] พิมพ์:
  ```
  CREATE DATABASE ticket_system;
  ```
- [ ] Press Enter - ควรเห็น `CREATE DATABASE`
- [ ] ✅ เสร็จ

### ☐ Import Database Schema
- [ ] ยังอยู่ใน psql ป้อมพ์:
  ```
  \c ticket_system
  ```
- [ ] ควรเห็น `ticket_system=#`
- [ ] พิมพ์:
  ```
  \q
  ```
- [ ] ออก psql

### ☐ Import Schema Files
- [ ] ใน Terminal (ที่ Ticket-System folder) พิมพ์:
  ```
  cd database
  ```
- [ ] พิมพ์:
  ```
  psql -U postgres -d ticket_system -f schema.sql
  ```
- [ ] ถาม password: ใส่ password postgres ใหม่
- [ ] ตรวจสอบ: ไม่มี ERROR มักแดง
- [ ] ✅ เสร็จ

---

## DAY 4: ติดตั้ง Backend

### ☐ ไปที่ Backend Folder
- [ ] ใน Terminal พิมพ์:
  ```
  cd ..\backend
  ```
- [ ] ควรเห็น `...\backend>` ใน prompt
- [ ] ✅ เสร็จ

### ☐ ติดตั้ง Node Packages
- [ ] พิมพ์:
  ```
  npm install
  ```
- [ ] **รอประมาณ 1-2 นาที** กำลังดาวน์โหลด
- [ ] ตรวจสอบ: สิ้นสุด ด้วย `added X packages` (ไม่มี ERROR สีแดง)
- [ ] ✅ เสร็จ

### ☐ แก้ไข .env File
**ส่วนนี้ชาญฉลาด:**
1. [ ] เปิด File Explorer ไปที่ `Ticket-System\backend`
2. [ ] หา `.env` (ต้องแสดง "All files" ใน File Explorer)
3. [ ] Right-click → "Open with" → Notepad
4. [ ] ดูสองบรรทัด:
   ```
   DB_PASSWORD=password
   ```
   เปลี่ยนเป็น:
   ```
   DB_PASSWORD=YOUR_POSTGRES_PASSWORD
   ```
   (ใส่ password ที่ตั้งตอนติดตั้ง postgres)

5. [ ] หา:
   ```
   JWT_SECRET=your_jwt_secret_key_change_this
   ```
   เปลี่ยนเป็น:
   ```
   JWT_SECRET=MySecureKey12345678910
   ```

6. [ ] Save ไฟล์ (Ctrl+S)
7. [ ] ✅ เสร็จ

---

## DAY 5: รัน Server

### ☐ รัน Backend Server
- [ ] ใน Terminal (backend folder) พิมพ์:
  ```
  npm start
  ```
- [ ] ตรวจสอบ: ควรเห็น
  ```
  Server is running on port 5000
  Environment: development
  ```
- [ ] **❌ อย่าปิด Terminal นี้!** ปล่อยให้ทำงาน
- [ ] ✅ เสร็จ

---

## DAY 6: ทดสอบ Server (Browser ใหม่)

### ☐ ทดสอบ Health Check
- [ ] เปิด Browser ใหม่ (Chrome, Firefox, Edge)
- [ ] ใส่ URL:
  ```
  http://localhost:5000/api/health
  ```
- [ ] ตรวจสอบ: ควรเห็น
  ```json
  {"message":"Server is running"}
  ```
- [ ] ✅ Server ทำงาน!

---

## DAY 7: ทดสอบ Customer Form

### ☐ เปิด Customer Form
- [ ] File Explorer → `Ticket-System\frontend`
- [ ] Double-click `index.html`
- [ ] ควรเห็น: หน้ฟอร์มสีน้ำเงิน "Ticket Support System"
- [ ] ✅ เสร็จ

### ☐ ทดสอบสร้าง Ticket
- [ ] กรอก Form ดังนี้:
  - Company: `Test Company`
  - Customer Name: `Test User`
  - Email: `test@test.com`
  - Phone: `081234567`
  - Priority: `Normal`
  - Subject: `Test Problem`
  - Detail: `This is a test problem`
- [ ] Click ปุ่ม "ส่งรายงานปัญหา"
- [ ] ตรวจสอบ: ควรเห็น ✓ Success message + **Ticket ID: 01-0001**
- [ ] ✅ เสร็จ

---

## DAY 8: ทดสอบ Admin Dashboard

### ☐ เปิด Admin Login
- [ ] File Explorer → `Ticket-System\frontend`
- [ ] Double-click `login.html`
- [ ] ควรเห็น: หน้า Login สีน้ำเงิน
- [ ] ✅ เสร็จ

### ☐ Login ไป Dashboard
- [ ] ใส่:
  - Username: `admin`
  - Password: `admin123`
- [ ] Click "เข้าสู่ระบบ"
- [ ] ตรวจสอบ: ควรเห็น Dashboard ที่มี:
  - Statistics (Total, Open, In Progress, etc.)
  - Table ของ Tickets
  - Filter options
- [ ] ✅ เสร็จ

### ☐ ทดสอบ View Ticket
- [ ] ใน Dashboard ดู Table ของ Tickets
- [ ] Click ปุ่ม "View" ที่ Ticket แรก
- [ ] ตรวจสอบ: Modal popup แสดง Ticket Details
- [ ] ✅ เสร็จ

### ☐ ทดสอบ Update Status
- [ ] ยังใน Ticket Details Modal
- [ ] ดู "Update Status" dropdown
- [ ] เปลี่ยนจาก "Open" เป็น "In Progress"
- [ ] กรอก "Admin Notes": `Testing`
- [ ] Click "Save Changes"
- [ ] ตรวจสอบ: Alert "Ticket status updated successfully"
- [ ] ✅ เสร็จ

### ☐ ตรวจสอบ Dashboard Updated
- [ ] ปิด Modal (Click X)
- [ ] ดู Table ควรเห็น Status เปลี่ยนเป็น "In Progress"
- [ ] ✅ เสร็จ

---

## DAY 9: ทดสอบ Multiple Companies

### ☐ สร้าง Ticket ตัวที่ 2 (Company อื่น)
- [ ] ไปที่ `index.html`
- [ ] กรอก Form:
  - Company: `Another Corp` (ต่างจากครั้งแรก)
  - Customer Name: `Another User`
  - Email: `another@test.com`
  - Subject: `Another Issue`
  - Detail: `Different problem`
- [ ] Click Submit
- [ ] ตรวจสอบ: Ticket ID ควรเป็น `02-0001` (company code เพิ่มขึ้น)
- [ ] ✅ เสร็จ

### ☐ ตรวจสอบ Dashboard
- [ ] ไปที่ Admin Dashboard
- [ ] ตรวจสอบ: ควรเห็น 2 Tickets
- [ ] Total ควรเป็น 2
- [ ] Filter by Company: `Test Company` (ควรเห็น 1 ticket)
- [ ] Filter by Company: `Another Corp` (ควรเห็น 1 ticket)
- [ ] ✅ เสร็จ

---

## 🎉 DONE! ระบบ Ticket ทำงาน 100%

### สรุป:
- ✅ Database สร้างแล้ว
- ✅ Backend Server รัน
- ✅ Frontend Form ทำงาน
- ✅ Admin Dashboard ทำงาน
- ✅ Ticket ID generation ถูกต้อง
- ✅ Status update ทำงาน
- ✅ Multiple companies ทำงาน

---

## 📋 Troubleshooting Checklist

### โปรแกรมไม่ติดตั้ง?
- [ ] Download ใหม่จาก official website
- [ ] ติดตั้งให้ครบทั้ง 3 โปรแกรม

### PostgreSQL Error?
- [ ] Services.msc → ตรวจสอบ PostgreSQL Status = Running
- [ ] ถ้า Stop → Right-click → Start
- [ ] .env password ถูกต้อง?

### Server ไม่รัน?
- [ ] Terminal ยังอยู่ใน backend folder?
- [ ] Node.js ติดตั้งแล้ว?
- [ ] npm install เสร็จแล้ว?

### Form ไม่ส่งได้?
- [ ] Server รัน? (ขั้นตอนที่ 5)
- [ ] Health check พาส? (ขั้นตอนที่ 6)
- [ ] Browser reload (F5)

### Login ไม่ได้?
- [ ] Username: `admin`, Password: `admin123`
- [ ] Backend ทำงาน?
- [ ] Cookie/Cache clear (Ctrl+Shift+Del)

---

## 🎯 ขั้นตอนถัดไป (Optional)

- ✅ Email Setup (ส่ง confirmation email จริง)
- ✅ Change Admin Password
- ✅ Deploy ไป Server
- ✅ Add Features

---

**ทำตามขั้นตอนนี้ สำเร็จ 100%!** 👶✅
