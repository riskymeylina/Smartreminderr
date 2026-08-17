const express = require('express');
const router = express.Router();
const ctrl = require('../controllers/smartReminderController');
const auth = require('../middlewares/auth');

// POST /api/smart-reminder/trigger — context-aware geofence trigger
router.post('/trigger', auth, ctrl.triggerGeofence);

// GET /api/smart-reminder/history — fetch user's reminder history
router.get('/history', auth, ctrl.getHistory);

module.exports = router;
