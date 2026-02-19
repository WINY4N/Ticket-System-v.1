const pool = require('../config/database');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');

// Admin login
const adminLogin = async (req, res) => {
  const { username, password } = req.body;

  try {
    if (!username || !password) {
      return res.status(400).json({
        message: 'Username and password are required',
      });
    }

    const query = 'SELECT * FROM admins WHERE username = $1';
    const result = await pool.query(query, [username]);

    if (result.rows.length === 0) {
      return res.status(401).json({
        message: 'Invalid credentials',
      });
    }

    const admin = result.rows[0];

    // Check password
    const isPasswordValid = await bcrypt.compare(password, admin.password_hash);

    if (!isPasswordValid) {
      return res.status(401).json({
        message: 'Invalid credentials',
      });
    }

    // Generate JWT token
    const token = jwt.sign(
      { id: admin.id, username: admin.username },
      process.env.JWT_SECRET,
      { expiresIn: '24h' }
    );

    res.status(200).json({
      message: 'Login successful',
      token,
      admin: {
        id: admin.id,
        username: admin.username,
        email: admin.email,
      },
    });
  } catch (error) {
    console.error('Error during login:', error);
    res.status(500).json({
      message: 'Error during login',
      error: error.message,
    });
  }
};

// Get dashboard statistics
const getDashboardStats = async (req, res) => {
  try {
    // Get total tickets
    const totalResult = await pool.query('SELECT COUNT(*) FROM tickets');

    // Get open tickets
    const openResult = await pool.query(
      "SELECT COUNT(*) FROM tickets WHERE status = 'Open'"
    );

    // Get in progress tickets
    const inProgressResult = await pool.query(
      "SELECT COUNT(*) FROM tickets WHERE status = 'In Progress'"
    );

    // Get closed tickets
    const closedResult = await pool.query(
      "SELECT COUNT(*) FROM tickets WHERE status = 'Closed'"
    );

    // Get remediation tickets
    const remediationResult = await pool.query(
      "SELECT COUNT(*) FROM tickets WHERE status = 'Remediation'"
    );

    // Get tickets by company
    const companyResult = await pool.query(`
      SELECT company_name, COUNT(*) as count
      FROM tickets
      GROUP BY company_name
      ORDER BY count DESC
    `);

    // Get recent tickets
    const recentResult = await pool.query(`
      SELECT ticket_id, subject, customer_name, company_name, status, created_at
      FROM tickets
      ORDER BY created_at DESC
      LIMIT 10
    `);

    res.status(200).json({
      message: 'Dashboard stats retrieved successfully',
      stats: {
        total: parseInt(totalResult.rows[0].count),
        open: parseInt(openResult.rows[0].count),
        inProgress: parseInt(inProgressResult.rows[0].count),
        remediation: parseInt(remediationResult.rows[0].count),
        closed: parseInt(closedResult.rows[0].count),
        byCompany: companyResult.rows,
        recent: recentResult.rows,
      },
    });
  } catch (error) {
    console.error('Error getting dashboard stats:', error);
    res.status(500).json({
      message: 'Error getting dashboard stats',
      error: error.message,
    });
  }
};

// Get tickets with filters
const getTicketsFiltered = async (req, res) => {
  const { status, company, page = 1, limit = 10 } = req.query;

  try {
    let query = 'SELECT * FROM tickets WHERE 1=1';
    const params = [];

    if (status) {
      query += ' AND status = $' + (params.length + 1);
      params.push(status);
    }

    if (company) {
      query += ' AND company_name = $' + (params.length + 1);
      params.push(company);
    }

    query += ' ORDER BY created_at DESC';

    // Add pagination
    const offset = (page - 1) * limit;
    query += ' LIMIT $' + (params.length + 1) + ' OFFSET $' + (params.length + 2);
    params.push(limit, offset);

    const result = await pool.query(query, params);

    // Get total count
    let countQuery = 'SELECT COUNT(*) FROM tickets WHERE 1=1';
    const countParams = [];

    if (status) {
      countQuery += ' AND status = $' + (countParams.length + 1);
      countParams.push(status);
    }

    if (company) {
      countQuery += ' AND company_name = $' + (countParams.length + 1);
      countParams.push(company);
    }

    const countResult = await pool.query(countQuery, countParams);

    res.status(200).json({
      message: 'Filtered tickets retrieved successfully',
      tickets: result.rows,
      total: parseInt(countResult.rows[0].count),
      page: parseInt(page),
      limit: parseInt(limit),
    });
  } catch (error) {
    console.error('Error retrieving filtered tickets:', error);
    res.status(500).json({
      message: 'Error retrieving filtered tickets',
      error: error.message,
    });
  }
};

module.exports = {
  adminLogin,
  getDashboardStats,
  getTicketsFiltered,
};
