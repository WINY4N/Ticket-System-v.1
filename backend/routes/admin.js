const express = require('express');
const router = express.Router();
const {
  adminLogin,
  getDashboardStats,
  getTicketsFiltered,
} = require('../controllers/adminController');
const authMiddleware = require('../middleware/auth');

// Public route
router.post('/login', adminLogin);

// Protected routes
router.get('/dashboard/stats', authMiddleware, getDashboardStats);
router.get('/tickets/filtered', authMiddleware, getTicketsFiltered);

module.exports = router;
