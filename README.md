# Ticket Support System

ระบบแจ้งรายงานปัญหา (Open Ticket System) ที่สมบูรณ์พร้อมระบบ Admin Dashboard

## Features

✅ **Landing Page - Open Ticket Form**
- ฟอร์มรับรายงานปัญหาจากลูกค้า
- ข้อมูล: Company Name, Customer Name, Email, Phone, Priority, Subject, Detail
- ส่ง Confirmation Email อัตโนมัติ
- สร้าง Ticket ID อัตโนมัติ (CCCCTTTT format)

✅ **Ticket ID Generation System**
- CCCC: Company Code (01, 02, 03... ตามลำดับบริษัท)
- TTTT: Ticket Number (0001, 0002, 0003... ต่อบริษัท)
- ตัวอย่าง: 01-0001, 01-0002, 02-0001 เป็นต้น

✅ **Admin Dashboard**
- Login Authentication (JWT)
- View Dashboard Statistics (Open, In Progress, Remediation, Closed)
- Filter Tickets by Status & Company
- View Ticket Details
- Update Ticket Status & Add Notes
- Pagination Support

✅ **PostgreSQL Database**
- Schema สำเร็จรูป
- Default Admin Account
- Comprehensive Indexes

## Installation

### 1. System Requirements
- Node.js v14+ 
- PostgreSQL 10+
- Windows/Mac/Linux

### 2. Install PostgreSQL
**Windows:**
- ดาวน์โหลด: https://www.postgresql.org/download/windows/
- ติดตั้งแล้วจำ password สำหรับ postgres user

**Mac:**
```bash
brew install postgresql@15
```

**Linux (Ubuntu):**
```bash
sudo apt-get install postgresql postgresql-contrib
```

### 3. สร้าง Database
เปิด PostgreSQL Command Line (psql):

**Windows:**
1. ค้นหา "psql" ใน Start Menu
2. หรือเปิด Command Prompt แล้วพิมพ์:
```bash
psql -U postgres
```

**Mac/Linux:**
```bash
psql -U postgres
```

เมื่อเข้าสู่ psql แล้ว รันไฟล์ schema:
```bash
\i 'C:/Users/yourname/Downloads/Ticket-System/database/schema.sql'
```

ตรวจสอบ database:
```bash
\l
```

ออกจาก psql:
```bash
\q
```

### 4. Backend Setup

```bash
# ไปที่โฟลเดอร์ backend
cd Ticket-System\backend

# ติดตั้ง dependencies
npm install

# ตั้งค่า Environment Variables
# - เปิดไฟล์ .env
# - แก้ไข DATABASE_URL, EMAIL_USER, EMAIL_PASSWORD ตามของคุณ
# - JWT_SECRET เปลี่ยนเป็นค่าสุ่มที่ยาวกว่า
```

**ตั้งค่า Email (สำหรับส่ง Confirmation Email):**

ถ้าใช้ Gmail:
1. เปิด: https://myaccount.google.com/apppasswords
2. สร้าง App Password
3. ใส่ใน .env:
   ```
   EMAIL_USER=your_email@gmail.com
   EMAIL_PASSWORD=your_16_digit_app_password
   ```

### 5. Frontend Setup

ไม่ต้องติดตั้งอะไร แค่เปิดไฟล์ HTML ใน Browser หรือใช้ Live Server:

**ใน VS Code:**
1. ติดตั้ง "Live Server" extension
2. คลิก index.html → Right click → "Open with Live Server"

หรือใช้ Python server:
```bash
cd frontend
python -m http.server 3000
```

### 6. Running the System

**Terminal 1 - Start Backend:**
```bash
cd backend
npm start
```
Server จะรัน: http://localhost:5000

**Browser 1 - Open Customer Form:**
http://localhost:3000/index.html

**Browser 2 - Admin Login:**
http://localhost:3000/login.html
- Default Username: `admin`
- Default Password: `admin123`

## API Endpoints

### Tickets API
- `POST /api/tickets/create` - สร้าง ticket ใหม่
- `GET /api/tickets/all` - ดูทุก ticket (Admin)
- `GET /api/tickets/:ticketId` - ดูรายละเอียด ticket
- `PUT /api/tickets/:ticketId/status` - อัปเดต ticket status

### Admin API
- `POST /api/admin/login` - Login
- `GET /api/admin/dashboard/stats` - Dashboard Statistics
- `GET /api/admin/tickets/filtered` - Filter tickets

## Project Structure

```
Ticket-System/
├── backend/
│   ├── config/
│   │   └── database.js
│   ├── controllers/
│   │   ├── ticketController.js
│   │   └── adminController.js
│   ├── middleware/
│   │   └── auth.js
│   ├── routes/
│   │   ├── tickets.js
│   │   └── admin.js
│   ├── .env
│   ├── server.js
│   └── package.json
├── frontend/
│   ├── index.html (Customer Form)
│   ├── login.html (Admin Login)
│   ├── dashboard.html (Admin Dashboard)
│   ├── css/
│   │   └── styles.css
│   └── js/
│       ├── app.js
│       ├── login.js
│       └── dashboard.js
├── database/
│   └── schema.sql
└── README.md
```

## Database Schema

### companies table
- id (PK)
- company_name (UNIQUE)
- company_code (01, 02, 03...)
- created_at

### tickets table
- id (PK)
- ticket_id (UNIQUE, e.g., 01-0001)
- subject
- detail
- customer_name
- email
- phone
- company_name (FK)
- priority (Low, Normal, High, Critical)
- status (Open, In Progress, Remediation, Closed)
- admin_notes
- created_at
- updated_at

### admins table
- id (PK)
- username (UNIQUE)
- password_hash
- email
- created_at

## Troubleshooting

### Database Connection Error
```
Error: connect ECONNREFUSED 127.0.0.1:5432
```
Solution:
1. ตรวจสอบ PostgreSQL ทำงานอยู่: `services.msc` → PostgreSQL service
2. ตรวจสอบ DATABASE_URL ใน .env ถูกต้อง
3. ตรวจสอบ username, password ถูกต้อง

### Email Not Sending
- ตรวจสอบ EMAIL_USER, EMAIL_PASSWORD ถูกต้อง
- ถ้าใช้ Gmail ต้องใช้ App Password ไม่ใช่ password ปกติ
- เปิด "Less Secure App" หรือ "2-Step Verification"

### Port Already in Use
```
Error: listen EADDRINUSE :::5000
```
Solution:
- เปลี่ยนค่า PORT ใน .env
- หรือ kill process ที่ใช้ port 5000

## Development Tips

### Modify Admin Password
```bash
# ใน PostgreSQL
psql -U postgres -d ticket_system

# Generate new password hash (bcrypt)
# ใช้ Node.js:
node -e "const bcrypt = require('bcryptjs'); console.log(bcrypt.hashSync('newpassword', 10));"

# Update
UPDATE admins SET password_hash = 'new_hash' WHERE username = 'admin';
```

### Export Tickets to CSV
```sql
COPY (
  SELECT ticket_id, subject, customer_name, company_name, status, created_at 
  FROM tickets 
  ORDER BY created_at DESC
) TO STDOUT WITH CSV HEADER;
```

## Security Notes

⚠️ Production Checklist:
- [ ] เปลี่ยน JWT_SECRET เป็นค่าสุ่มยาว 32+ characters
- [ ] เปลี่ยน Admin Password
- [ ] ตั้งค่า CORS ให้จำกัด domain จริง
- [ ] ใช้ HTTPS
- [ ] ตั้งค่า Database Backup
- [ ] ตั้งค่า Rate Limiting
- [ ] ติดตั้ง SSL Certificate

## License

นี้เป็น template สำหรับ Ticket Support System ทั่วไป

## Support

หากพบปัญหา:
1. ตรวจสอบ logs ใน console
2. ตรวจสอบ Network tab ใน Browser DevTools
3. ตรวจสอบ Database connection
4. ลบ node_modules และรัน npm install ใหม่

---

Happy Ticketing! 🎫
