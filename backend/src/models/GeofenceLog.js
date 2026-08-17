const { DataTypes } = require('sequelize');
const { getSequelize } = require('../config/db');

const sequelize = getSequelize();

const GeofenceLog = sequelize.define('GeofenceLog', {
  id_log: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true,
  },
  event: {
    type: DataTypes.STRING,
    allowNull: false, // e.g., 'ENTER'
  },
  latitude: {
    type: DataTypes.DOUBLE,
    allowNull: false,
  },
  longitude: {
    type: DataTypes.DOUBLE,
    allowNull: false,
  },
}, {
  tableName: 'geofence_log',
  timestamps: true,
});

module.exports = GeofenceLog;
