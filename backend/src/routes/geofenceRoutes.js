const express = require('express');
const router = express.Router();
const geofenceController = require('../controllers/geofenceController');
const auth = require('../middlewares/auth');

// POST /api/geofence/log — log a geofence event
router.post('/log', auth, geofenceController.logEvent);

// GET /api/geofence/logs — get logs
router.get('/logs', auth, geofenceController.getLogs);

module.exports = router;
