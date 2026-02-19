-- Export Tickets to CSV
-- รันคำสั่งนี้ใน PostgreSQL เพื่อดึงข้อมูล tickets ออกเป็น CSV

COPY (
  SELECT 
    ticket_id,
    subject,
    detail,
    customer_name,
    email,
    phone,
    company_name,
    priority,
    status,
    admin_notes,
    created_at,
    updated_at
  FROM tickets
  ORDER BY created_at DESC
) TO STDOUT WITH CSV HEADER;

-- ถ้าต้องการบันทึกเป็นไฟล์:
-- COPY (...) TO '/tmp/tickets.csv' WITH CSV HEADER;

-- ดึง Tickets ตามสถานะ
COPY (
  SELECT * FROM tickets 
  WHERE status = 'Closed'
  ORDER BY created_at DESC
) TO STDOUT WITH CSV HEADER;

-- ดึง Tickets ตามบริษัท
COPY (
  SELECT * FROM tickets 
  WHERE company_name = 'ABC Company'
  ORDER BY created_at DESC
) TO STDOUT WITH CSV HEADER;

-- สรุปสถิติ
SELECT 
  company_name,
  COUNT(*) as total_tickets,
  COUNT(CASE WHEN status = 'Open' THEN 1 END) as open_count,
  COUNT(CASE WHEN status = 'In Progress' THEN 1 END) as in_progress_count,
  COUNT(CASE WHEN status = 'Closed' THEN 1 END) as closed_count
FROM tickets
GROUP BY company_name
ORDER BY total_tickets DESC;
