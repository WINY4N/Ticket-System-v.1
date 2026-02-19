# วิธีเพิ่มฟีเจอร์เพิ่มเติม

## 1. เพิ่ม Admin Account ใหม่

### ผ่าน psql:
```bash
psql -U postgres -d ticket_system
```

สร้าง bcrypt hash สำหรับ password:
```bash
node -e "const bcrypt = require('bcryptjs'); console.log(bcrypt.hashSync('newpassword', 10));"
```

เพิ่ม admin:
```sql
INSERT INTO admins (username, password_hash, email) 
VALUES ('newadmin', '$2a$10/...', 'newadmin@company.com');
```

---

## 2. สร้างหน้า Report/Statistics ใหม่

### 1. สร้าง API endpoint ใน `backend/controllers/adminController.js`:

```javascript
const generateReport = async (req, res) => {
  const { startDate, endDate } = req.query;
  
  try {
    const query = `
      SELECT 
        DATE(created_at) as date,
        COUNT(*) as total,
        status,
        COUNT(CASE WHEN priority = 'High' THEN 1 END) as high_priority
      FROM tickets
      WHERE created_at BETWEEN $1 AND $2
      GROUP BY DATE(created_at), status
      ORDER BY date DESC
    `;
    
    const result = await pool.query(query, [startDate, endDate]);
    res.json({ report: result.rows });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};
```

### 2. เพิ่ม route ใน `backend/routes/admin.js`:

```javascript
router.get('/report/generate', authMiddleware, generateReport);
```

### 3. เรียก API จาก Frontend:

```javascript
const response = await fetch(
  `/api/admin/report/generate?startDate=2026-01-01&endDate=2026-12-31`,
  { headers: getAuthHeader() }
);
```

---

## 3. เพิ่มการส่ง Email แจ้งลูกค้าเมื่อ Status เปลี่ยน

แก้ไข `backend/controllers/ticketController.js`:

```javascript
const updateTicketStatus = async (req, res) => {
  const { ticketId } = req.params;
  const { status, notes } = req.body;

  try {
    // Update ticket
    const result = await pool.query(
      'UPDATE tickets SET status = $1, updated_at = NOW() WHERE ticket_id = $2 RETURNING *',
      [status, ticketId]
    );

    const ticket = result.rows[0];

    // ส่ง Email แจ้งลูกค้า
    if (status === 'Closed') {
      await transporter.sendMail({
        from: process.env.EMAIL_USER,
        to: ticket.email,
        subject: `Ticket ${ticketId} ได้รับการแก้ไขแล้ว`,
        html: `
          <h2>ปัญหาของท่านได้รับการแก้ไข</h2>
          <p>Ticket ID: <strong>${ticketId}</strong></p>
          <p>สถานะ: <strong>ปิด</strong></p>
          <p>ขอบคุณที่ติดต่อเรา</p>
        `,
      });
    }

    res.json({ message: 'Updated', ticket });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};
```

---

## 4. เพิ่มการ Upload File/Attachment ใน Ticket

### 1. Update database schema:

```sql
ALTER TABLE tickets ADD COLUMN attachments JSONB;

-- ตัวอย่าง: 
-- {"files": [{"name": "error.log", "path": "/uploads/01-0001_error.log"}]}
```

### 2. ติดตั้ง multer:

```bash
cd backend
npm install multer
```

### 3. สร้าง upload middleware:

```javascript
// backend/middleware/upload.js
const multer = require('multer');
const path = require('path');

const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, 'uploads/');
  },
  filename: (req, file, cb) => {
    const ticketId = req.body.ticketId || 'temp';
    cb(null, `${ticketId}_${Date.now()}${path.extname(file.originalname)}`);
  },
});

module.exports = multer({ storage });
```

### 4. เพิ่ม route:

```javascript
const upload = require('../middleware/upload');

router.post('/upload', upload.single('file'), (req, res) => {
  res.json({ filename: req.file.filename });
});
```

### 5. เพิ่ม form ใน HTML:

```html
<input type="file" id="attachment" accept=".pdf,.jpg,.png,.log,.txt">
```

---

## 5. เพิ่ม Notification/Webhook

ตัวอย่าง: ส่ง Slack notification เมื่อมี ticket ใหม่

### ติดตั้ง slack SDK:

```bash
npm install @slack/web-api
```

### สร้างไฟล์ notification:

```javascript
// backend/services/slackNotifier.js
const { WebClient } = require('@slack/web-api');

const slack = new WebClient(process.env.SLACK_TOKEN);

async function notifySlack(ticketId, subject, customerName) {
  try {
    await slack.chat.postMessage({
      channel: '#support-tickets',
      text: `🎫 New Ticket: ${ticketId} - ${subject} (${customerName})`,
    });
  } catch (error) {
    console.error('Slack notification failed:', error);
  }
}

module.exports = { notifySlack };
```

### ใช้ใน Controller:

```javascript
const { notifySlack } = require('../services/slackNotifier');

const createTicket = async (req, res) => {
  // ... existing code ...
  
  // Send to Slack
  await notifySlack(ticketId, subject, customerName);
  
  // ... rest of code ...
};
```

---

## 6. เพิ่ม Auto-Reply Email Template

สร้างไฟล์ template:

```javascript
// backend/services/emailTemplates.js

const confirmationTemplate = (ticketId, companyName) => `
  <html>
    <body style="font-family: Arial, sans-serif;">
      <h2 style="color: #3498db;">ขอบคุณที่ติดต่อเรา</h2>
      <p>เราได้รับรายงานของท่านแล้ว</p>
      <div style="background-color: #ecf0f1; padding: 15px; border-radius: 5px;">
        <p><strong>Ticket ID:</strong> ${ticketId}</p>
        <p><strong>บริษัท:</strong> ${companyName}</p>
      </div>
      <p>ทีม Support จะติดต่อท่านในเร็วๆนี้</p>
    </body>
  </html>
`;

module.exports = { confirmationTemplate };
```

---

## 7. เพิ่ม Advanced Filter ใน Dashboard

### 1. แก้ไข `frontend/dashboard.html`:

```html
<select id="priorityFilter" onchange="applyFilters()">
  <option value="">All Priority</option>
  <option value="Low">Low</option>
  <option value="Normal">Normal</option>
  <option value="High">High</option>
  <option value="Critical">Critical</option>
</select>

<input type="date" id="dateFilter" onchange="applyFilters()">
```

### 2. แก้ไข `frontend/js/dashboard.js`:

```javascript
function applyFilters() {
  currentStatus = document.getElementById('statusFilter').value;
  currentCompany = document.getElementById('companyFilter').value;
  const priority = document.getElementById('priorityFilter').value;
  const date = document.getElementById('dateFilter').value;
  
  let url = `${API_BASE_URL}/admin/tickets/filtered?page=1`;
  
  if (currentStatus) url += `&status=${currentStatus}`;
  if (currentCompany) url += `&company=${currentCompany}`;
  if (priority) url += `&priority=${priority}`;
  if (date) url += `&date=${date}`;
  
  loadTickets(1);
}
```

---

## 8. Backup Database

```bash
# Backup
pg_dump -U postgres -d ticket_system > ticket_system_backup.sql

# Restore
psql -U postgres -d ticket_system < ticket_system_backup.sql
```

---

## 9. Deploy ไป Production

### ใช้ Heroku:

```bash
# ติดตั้ง Heroku CLI
# เข้า folder project
heroku create your-app-name
heroku config:set JWT_SECRET=your_long_secret
heroku config:set EMAIL_USER=your_email@gmail.com
git push heroku main
```

### ใช้ DigitalOcean:

```bash
# SSH เข้า server
ssh root@your_server_ip

# ติดตั้ง Node.js, PostgreSQL
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt-get install nodejs postgresql

# Git clone project
git clone your_repo
cd Ticket-System/backend
npm install
npm start
```

---

## 10. Monitoring & Logging

ติดตั้ง Winston logger:

```bash
npm install winston
```

```javascript
// backend/utils/logger.js
const winston = require('winston');

const logger = winston.createLogger({
  level: 'info',
  format: winston.format.json(),
  transports: [
    new winston.transports.File({ filename: 'error.log', level: 'error' }),
    new winston.transports.File({ filename: 'combined.log' }),
  ],
});

module.exports = logger;
```

ใช้ใน code:

```javascript
const logger = require('../utils/logger');

try {
  // do something
} catch (error) {
  logger.error('Error message', { error });
}
```

---

## Tools ที่อาจช่วย

- **pgAdmin** - GUI สำหรับ PostgreSQL
- **Insomnia/Postman** - ทดสอบ API
- **Git** - Version control
- **Docker** - Container
- **PM2** - Process manager สำหรับ Node.js

---

**Happy Developing! 🚀**
