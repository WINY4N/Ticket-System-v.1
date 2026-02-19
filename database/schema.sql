-- Create database
CREATE DATABASE ticket_system;

-- Connect to database
\c ticket_system

-- Create companies table
CREATE TABLE companies (
  id SERIAL PRIMARY KEY,
  company_name VARCHAR(255) NOT NULL UNIQUE,
  company_code VARCHAR(2) NOT NULL UNIQUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create tickets table
CREATE TABLE tickets (
  id SERIAL PRIMARY KEY,
  ticket_id VARCHAR(8) NOT NULL UNIQUE,
  subject VARCHAR(255) NOT NULL,
  detail TEXT NOT NULL,
  customer_name VARCHAR(255) NOT NULL,
  email VARCHAR(255) NOT NULL,
  phone VARCHAR(20),
  company_name VARCHAR(255) NOT NULL,
  priority VARCHAR(20) DEFAULT 'Normal',
  status VARCHAR(20) DEFAULT 'Open',
  admin_notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (company_name) REFERENCES companies(company_name)
);

-- Create admins table
CREATE TABLE admins (
  id SERIAL PRIMARY KEY,
  username VARCHAR(100) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  email VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert default admin user (username: admin, password: admin123)
INSERT INTO admins (username, password_hash, email) VALUES
('admin', '$2a$10$fP8jI7x0fZpJ0pFjdVQV8O5PzD7h0QZ5Zy5QqL0X1K5M5N0Q5Y7X0', 'admin@ticketsystem.com');

-- Create indexes for better performance
CREATE INDEX idx_ticket_id ON tickets(ticket_id);
CREATE INDEX idx_company_name ON tickets(company_name);
CREATE INDEX idx_status ON tickets(status);
CREATE INDEX idx_email ON tickets(email);
CREATE INDEX idx_created_at ON tickets(created_at);
CREATE INDEX idx_admin_username ON admins(username);

-- Create view for ticket statistics
CREATE VIEW ticket_statistics AS
SELECT 
  COUNT(*) as total_tickets,
  COUNT(CASE WHEN status = 'Open' THEN 1 END) as open_tickets,
  COUNT(CASE WHEN status = 'In Progress' THEN 1 END) as in_progress_tickets,
  COUNT(CASE WHEN status = 'Remediation' THEN 1 END) as remediation_tickets,
  COUNT(CASE WHEN status = 'Closed' THEN 1 END) as closed_tickets,
  COUNT(DISTINCT company_name) as total_companies
FROM tickets;
