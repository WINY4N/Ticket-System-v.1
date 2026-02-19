# Quick Start Guide - 5 นาที

## เหล่นวิธีเร็ว ๆ

### ขั้นตอนที่ 1: เตรียม Database (PostgreSQL)

ถ้ายังไม่มี PostgreSQL:
```bash
# Windows: ดาวน์โหลดจาก https://www.postgresql.org/download/windows/
# Mac: brew install postgresql@15
# Linux: sudo apt install postgresql
```

เมื่อติดตั้งเสร็จ เปิด psql:
```bash
psql -U postgres
```

ใส่ password ที่ตั้งไว้ตอนติดตั้ง

รัน SQL script:
```bash
\i 'C:/path/to/Ticket-System/database/schema.sql'
```

ตรวจสอบสำเร็จ:
```bash
\c ticket_system
\dt
```

ควรเห็น 3 tables: admins, companies, tickets

ออก:
```bash
\q
```

### ขั้นตอนที่ 2: ตั้งค่า Backend

```bash
cd Ticket-System/backend
npm install
```

แก้ไข `.env`:
```env
DB_PASSWORD=your_postgres_password
JWT_SECRET=random_long_secret_string_here
EMAIL_USER=your_email@gmail.com
EMAIL_PASSWORD=your_app_password
```

### ขั้นตอนที่ 3: รัน Server

```bash
npm start
```

ควรเห็น:
```
Server is running on port 5000
```

### ขั้นตอนที่ 4: เปิด Frontend

เปิด Browser:
- Customer Form: เปิดไฟล์ `frontend/index.html` โดยตรง
- Admin Login: เปิดไฟล์ `frontend/login.html` โดยตรง

Default Admin:
- Username: `admin`
- Password: `admin123`

## ✅ ทดสอบให้แน่ใจทำงาน

### 1. ทดสอบ Form
1. เปิด index.html
2. กรอกข้อมูลกำลังสุ่ม
3. Click "ส่งรายงานปัญหา"
4. ควรเห็น Ticket ID

### 2. ทดสอบ Admin
1. เปิด login.html
2. ใส่ admin / admin123
3. ควรเห็น Dashboard

### 3. ดู Database
```bash
psql -U postgres -d ticket_system

SELECT * FROM tickets LIMIT 5;
SELECT * FROM companies;
```

---

**Done! 🎉 ระบบพร้อมใช้งานแล้ว**
