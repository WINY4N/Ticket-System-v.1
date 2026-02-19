const express = require('express');
const router = express.Router();
const {
  createTicket,
  getAllTickets,
  getTicketById,
  updateTicketStatus,
} = require('../controllers/ticketController');
const authMiddleware = require('../middleware/auth');

// Public routes
router.post('/create', createTicket);

// Admin routes (require authentication)
router.get('/all', authMiddleware, getAllTickets);
router.get('/:ticketId', authMiddleware, getTicketById);
router.put('/:ticketId/status', authMiddleware, updateTicketStatus);

module.exports = router;
