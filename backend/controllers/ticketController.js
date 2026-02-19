const pool = require('../config/database');
const nodemailer = require('nodemailer');

// Initialize email transporter
const transporter = nodemailer.createTransport({
  service: 'gmail',
  auth: {
    user: process.env.EMAIL_USER,
    pass: process.env.EMAIL_PASSWORD,
  },
});

// Get or create company code
async function getOrCreateCompanyCode(companyName) {
  try {
    // Check if company exists
    const result = await pool.query(
      'SELECT company_code FROM companies WHERE LOWER(company_name) = LOWER($1)',
      [companyName]
    );

    if (result.rows.length > 0) {
      return result.rows[0].company_code;
    }

    // Create new company with next code
    const countResult = await pool.query('SELECT COUNT(*) FROM companies');
    const nextCode = String(parseInt(countResult.rows[0].count) + 1).padStart(2, '0');

    await pool.query(
      'INSERT INTO companies (company_name, company_code) VALUES ($1, $2)',
      [companyName, nextCode]
    );

    return nextCode;
  } catch (error) {
    console.error('Error in getOrCreateCompanyCode:', error);
    throw error;
  }
}

// Generate Ticket ID
async function generateTicketId(companyName) {
  try {
    const companyCode = await getOrCreateCompanyCode(companyName);

    // Count tickets for this company
    const countResult = await pool.query(
      'SELECT COUNT(*) FROM tickets WHERE company_name = $1',
      [companyName]
    );

    const ticketNumber = String(parseInt(countResult.rows[0].count) + 1).padStart(4, '0');
    return `${companyCode}${ticketNumber}`;
  } catch (error) {
    console.error('Error in generateTicketId:', error);
    throw error;
  }
}

// Create new ticket
const createTicket = async (req, res) => {
  const {
    subject,
    detail,
    customerName,
    email,
    phone,
    companyName,
    priority,
  } = req.body;

  try {
    // Validate required fields
    if (!subject || !detail || !customerName || !email || !companyName) {
      return res.status(400).json({
        message: 'Missing required fields',
      });
    }

    // Generate ticket ID
    const ticketId = await generateTicketId(companyName);

    // Insert ticket into database
    const query = `
      INSERT INTO tickets (
        ticket_id, subject, detail, customer_name, email, phone, company_name, priority, status, created_at
      ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, NOW())
      RETURNING *
    `;

    const result = await pool.query(query, [
      ticketId,
      subject,
      detail,
      customerName,
      email,
      phone || null,
      companyName,
      priority || 'Normal',
      'Open',
    ]);

    const ticket = result.rows[0];

    // Send confirmation email
    try {
      await transporter.sendMail({
        from: process.env.EMAIL_USER,
        to: email,
        subject: `Ticket Created Successfully - ID: ${ticketId}`,
        html: `
          <h2>Thank you for submitting your ticket!</h2>
          <p>Your ticket has been successfully created.</p>
          <p><strong>Ticket ID:</strong> ${ticketId}</p>
          <p><strong>Subject:</strong> ${subject}</p>
          <p><strong>Company:</strong> ${companyName}</p>
          <p><strong>Status:</strong> Open</p>
          <p><strong>Created:</strong> ${new Date().toLocaleString()}</p>
          <p>We will review your request and get back to you soon.</p>
          <hr>
          <p>Please keep your ticket ID for reference.</p>
        `,
      });
    } catch (emailError) {
      console.error('Error sending email:', emailError);
      // Continue even if email fails
    }

    res.status(201).json({
      message: 'Ticket created successfully',
      ticket,
      emailSent: true,
    });
  } catch (error) {
    console.error('Error creating ticket:', error);
    res.status(500).json({
      message: 'Error creating ticket',
      error: error.message,
    });
  }
};

// Get all tickets (Admin)
const getAllTickets = async (req, res) => {
  try {
    const query = `
      SELECT * FROM tickets
      ORDER BY created_at DESC
    `;

    const result = await pool.query(query);

    res.status(200).json({
      message: 'Tickets retrieved successfully',
      tickets: result.rows,
      total: result.rows.length,
    });
  } catch (error) {
    console.error('Error retrieving tickets:', error);
    res.status(500).json({
      message: 'Error retrieving tickets',
      error: error.message,
    });
  }
};

// Get ticket by ID
const getTicketById = async (req, res) => {
  const { ticketId } = req.params;

  try {
    const query = 'SELECT * FROM tickets WHERE ticket_id = $1';
    const result = await pool.query(query, [ticketId]);

    if (result.rows.length === 0) {
      return res.status(404).json({
        message: 'Ticket not found',
      });
    }

    res.status(200).json({
      message: 'Ticket retrieved successfully',
      ticket: result.rows[0],
    });
  } catch (error) {
    console.error('Error retrieving ticket:', error);
    res.status(500).json({
      message: 'Error retrieving ticket',
      error: error.message,
    });
  }
};

// Update ticket status
const updateTicketStatus = async (req, res) => {
  const { ticketId } = req.params;
  const { status, notes } = req.body;

  try {
    const validStatuses = ['Open', 'In Progress', 'Remediation', 'Closed'];

    if (!validStatuses.includes(status)) {
      return res.status(400).json({
        message: 'Invalid status',
      });
    }

    const query = `
      UPDATE tickets 
      SET status = $1, updated_at = NOW(), admin_notes = $2
      WHERE ticket_id = $1
      RETURNING *
    `;

    const result = await pool.query(query, [ticketId, status, notes || null]);

    if (result.rows.length === 0) {
      return res.status(404).json({
        message: 'Ticket not found',
      });
    }

    res.status(200).json({
      message: 'Ticket status updated successfully',
      ticket: result.rows[0],
    });
  } catch (error) {
    console.error('Error updating ticket:', error);
    res.status(500).json({
      message: 'Error updating ticket',
      error: error.message,
    });
  }
};

module.exports = {
  createTicket,
  getAllTickets,
  getTicketById,
  updateTicketStatus,
};
