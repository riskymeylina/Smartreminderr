const { GeofenceLog } = require('../models');

// POST /api/geofence/log — log a geofence event (ENTER/EXIT)
exports.logEvent = async (req, res) => {
  try {
    const { event, latitude, longitude } = req.body;

    if (!event || latitude === undefined || longitude === undefined) {
      return res.status(400).json({ message: 'Field event, latitude, dan longitude wajib diisi.' });
    }

    const log = await GeofenceLog.create({ event, latitude, longitude });
    res.status(201).json(log);
  } catch (error) {
    res.status(500).json({ message: 'Gagal menyimpan log geofence.', error: error.message });
  }
};

// GET /api/geofence/logs — get all geofence logs
exports.getLogs = async (req, res) => {
  try {
    const logs = await GeofenceLog.findAll({ order: [['createdAt', 'DESC']], limit: 50 });
    res.json(logs);
  } catch (error) {
    res.status(500).json({ message: 'Gagal mengambil log geofence.', error: error.message });
  }
};
