const { DataTypes } = require('sequelize');
const { getSequelize } = require('../config/db');

const sequelize = getSequelize();

const SmartReminder = sequelize.define('SmartReminder', {
  id_reminder: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true,
  },
  id_peminjaman: {
    type: DataTypes.UUID,
    allowNull: false,
  },
  tipe_konteks: {
    type: DataTypes.STRING, // e.g., 'lokasi', 'waktu'
    allowNull: false,
  },
  lokasi_terdeteksi: {
    type: DataTypes.STRING,
    allowNull: true,
  },
  waktu_trigger: {
    type: DataTypes.DATE,
    allowNull: false,
  },
  status_kirim: {
    type: DataTypes.STRING, // e.g., 'sukses', 'gagal'
    allowNull: false,
    defaultValue: 'sukses',
  },
}, {
  tableName: 'smart_reminder',
  timestamps: true,
});

module.exports = SmartReminder;
