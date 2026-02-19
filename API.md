# API Documentation

## Base URL
```
http://localhost:5000/api
```

## Authentication
ใช้ JWT Token ใน Header:
```
Authorization: Bearer your_jwt_token
```

---

## Endpoints

### 1. สร้าง Ticket (ฝั่งลูกค้า)
**POST** `/tickets/create`

**ไม่ต้องมี Authentication**

**Request Body:**
```json
{
  "subject": "ปัญหาเข้าไม่ได้ระบบ",
  "detail": "ได้ข้อความ error: Access Denied เมื่อลองเข้า",
  "customerName": "สมชาย",
  "email": "somchai@company.com",
  "phone": "02-1234567",
  "companyName": "ABC Company",
  "priority": "High"
}
```

**Response (201):**
```json
{
  "message": "Ticket created successfully",
  "ticket": {
    "id": 1,
    "ticket_id": "01-0001",
    "subject": "ปัญหาเข้าไม่ได้ระบบ",
    "detail": "ได้ข้อความ error: Access Denied เมื่อลองเข้า",
    "customer_name": "สมชาย",
    "email": "somchai@company.com",
    "phone": "02-1234567",
    "company_name": "ABC Company",
    "priority": "High",
    "status": "Open",
    "created_at": "2026-02-19T10:30:00Z"
  },
  "emailSent": true
}
```

---

### 2. Login Admin
**POST** `/admin/login`

**ไม่ต้องมี Authentication**

**Request Body:**
```json
{
  "username": "admin",
  "password": "admin123"
}
```

**Response (200):**
```json
{
  "message": "Login successful",
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "admin": {
    "id": 1,
    "username": "admin",
    "email": "admin@ticketsystem.com"
  }
}
```

**Response (401):**
```json
{
  "message": "Invalid credentials"
}
```

---

### 3. ดู Dashboard Statistics
**GET** `/admin/dashboard/stats`

**ต้องมี Authentication**

**Response (200):**
```json
{
  "message": "Dashboard stats retrieved successfully",
  "stats": {
    "total": 45,
    "open": 12,
    "inProgress": 8,
    "remediation": 15,
    "closed": 10,
    "byCompany": [
      {
        "company_name": "ABC Company",
        "count": "25"
      },
      {
        "company_name": "XYZ Corp",
        "count": "20"
      }
    ],
    "recent": [
      {
        "ticket_id": "01-0001",
        "subject": "ปัญหาเข้าไม่ได้ระบบ",
        "customer_name": "สมชาย",
        "company_name": "ABC Company",
        "status": "Open",
        "created_at": "2026-02-19T10:30:00Z"
      }
    ]
  }
}
```

---

### 4. ดูทั้งหมด Tickets
**GET** `/tickets/all`

**ต้องมี Authentication**

**Response (200):**
```json
{
  "message": "Tickets retrieved successfully",
  "tickets": [...],
  "total": 45
}
```

---

### 5. ดูรายละเอียด Ticket
**GET** `/tickets/:ticketId`

**ต้องมี Authentication**

**Example:** `/tickets/01-0001`

**Response (200):**
```json
{
  "message": "Ticket retrieved successfully",
  "ticket": {
    "id": 1,
    "ticket_id": "01-0001",
    "subject": "ปัญหาเข้าไม่ได้ระบบ",
    "detail": "ได้ข้อความ error: Access Denied เมื่อลองเข้า",
    "customer_name": "สมชาย",
    "email": "somchai@company.com",
    "phone": "02-1234567",
    "company_name": "ABC Company",
    "priority": "High",
    "status": "Open",
    "admin_notes": null,
    "created_at": "2026-02-19T10:30:00Z",
    "updated_at": "2026-02-19T10:30:00Z"
  }
}
```

---

### 6. อัปเดต Ticket Status
**PUT** `/tickets/:ticketId/status`

**ต้องมี Authentication**

**Request Body:**
```json
{
  "status": "In Progress",
  "notes": "กำลังตรวจสอบปัญหา"
}
```

**Status Options:**
- `Open` - เปิด
- `In Progress` - กำลังดำเนินการ
- `Remediation` - ซ่อมแซม
- `Closed` - ปิด

**Response (200):**
```json
{
  "message": "Ticket status updated successfully",
  "ticket": {
    "id": 1,
    "ticket_id": "01-0001",
    "status": "In Progress",
    "admin_notes": "กำลังตรวจสอบปัญหา",
    "updated_at": "2026-02-19T11:00:00Z"
  }
}
```

---

### 7. Filter Tickets
**GET** `/admin/tickets/filtered?status=Open&company=ABC%20Company&page=1&limit=10`

**ต้องมี Authentication**

**Query Parameters:**
- `status` - Open, In Progress, Remediation, Closed
- `company` - Company Name
- `page` - Page number (default: 1)
- `limit` - Items per page (default: 10)

**Response (200):**
```json
{
  "message": "Filtered tickets retrieved successfully",
  "tickets": [...],
  "total": 25,
  "page": 1,
  "limit": 10
}
```

---

## Error Responses

### 400 Bad Request
```json
{
  "message": "Missing required fields"
}
```

### 401 Unauthorized
```json
{
  "message": "Invalid token"
}
```

### 404 Not Found
```json
{
  "message": "Ticket not found"
}
```

### 500 Internal Server Error
```json
{
  "message": "Error creating ticket",
  "error": "Connection refused"
}
```

---

## Ticket ID Format

Format: `CCCCTTTT`
- CCCC = Company Code (01, 02, 03...)
- TTTT = Ticket Number (0001, 0002, 0003...)

**Examples:**
- `01-0001` : Company ABC, Ticket #1
- `01-0002` : Company ABC, Ticket #2
- `02-0001` : Company XYZ, Ticket #1

---

## Priority Levels

- `Low` - ต่ำ
- `Normal` - ปกติ
- `High` - สูง
- `Critical` - วิกฤต

---

## Status Lifecycle

```
Open (เปิด)
    ↓
In Progress (กำลังดำเนินการ)
    ↓
Remediation (ซ่อมแซม) OR Close (ปิด)
    ↓
Closed (ปิด)
```

---

## CORS Headers

Frontend รีเควส ต้องมี:
```
Origin: http://localhost:3000
```

Backend ตอบ:
```
Access-Control-Allow-Origin: http://localhost:3000
```

---

## ตัวอย่าง JavaScript Code

### สร้าง Ticket
```javascript
const response = await fetch('http://localhost:5000/api/tickets/create', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json'
  },
  body: JSON.stringify({
    subject: 'ปัญหา',
    detail: 'รายละเอียด',
    customerName: 'สมชาย',
    email: 'test@company.com',
    companyName: 'ABC Company',
    priority: 'High'
  })
});

const data = await response.json();
console.log('Ticket ID:', data.ticket.ticket_id);
```

### Login
```javascript
const response = await fetch('http://localhost:5000/api/admin/login', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json'
  },
  body: JSON.stringify({
    username: 'admin',
    password: 'admin123'
  })
});

const data = await response.json();
localStorage.setItem('token', data.token);
```

### GET with Auth
```javascript
const response = await fetch('http://localhost:5000/api/admin/dashboard/stats', {
  headers: {
    'Authorization': `Bearer ${localStorage.getItem('token')}`
  }
});

const data = await response.json();
console.log(data.stats);
```

---

## Troubleshooting API

### "No token provided"
- ตรวจสอบ Token ถูค generate หรือเปล่า
- ตรวจสอบ Header: `Authorization: Bearer token`

### "Invalid token"
- Token หมดอายุ ให้ login ใหม่
- เช็ค JWT_SECRET ให้ตรง

### "CORS error"
- ตรวจสอบ FRONTEND_URL ใน .env
- ตรวจสอบ Browser Console ว่า Request ถูก send หรือเปล่า

---
