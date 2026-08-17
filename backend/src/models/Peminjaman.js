const { DataTypes } = require('sequelize');
const { getSequelize } = require('../config/db');

const sequelize = getSequelize();

const Peminjaman = sequelize.define('Peminjaman', {
  id_peminjaman: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true,
  },
  id_mahasiswa: {
    type: DataTypes.UUID,
    allowNull: false,
  },
  id_buku: {
    type: DataTypes.STRING,
    allowNull: false,
  },
  tgl_pinjam: {
    type: DataTypes.DATE,
    allowNull: false,
  },
  tgl_jatuh_tempo: {
    type: DataTypes.DATE,
    allowNull: false,
  },
  status: {
    type: DataTypes.STRING, // e.g., 'dipinjam', 'dikembalikan', 'terlambat'
    allowNull: false,
    defaultValue: 'dipinjam',
  },
  tgl_kembali: {
    type: DataTypes.DATE,
    allowNull: true,
  },
}, {
  tableName: 'peminjaman',
  timestamps: true,
});

module.exports = Peminjaman;
