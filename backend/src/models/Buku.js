const { DataTypes } = require('sequelize');
const { getSequelize } = require('../config/db');

const sequelize = getSequelize();

const Buku = sequelize.define('Buku', {
  id_buku: {
    type: DataTypes.STRING,
    primaryKey: true,
  },
  judul: {
    type: DataTypes.STRING,
    allowNull: false,
  },
  penulis: {
    type: DataTypes.STRING,
    allowNull: false,
  },
  kategori: {
    type: DataTypes.STRING,
    allowNull: false,
  },
  stok: {
    type: DataTypes.INTEGER,
    defaultValue: 1,
  },
  lokasi_rak: {
    type: DataTypes.STRING,
    allowNull: true,
  },
  // Compatibility columns for the existing frontend integration
  coverColor: {
    type: DataTypes.STRING,
    allowNull: true,
  },
  coverUrl: {
    type: DataTypes.TEXT,
    allowNull: true,
  },
  year: {
    type: DataTypes.INTEGER,
    allowNull: true,
  },
  synopsis: {
    type: DataTypes.TEXT,
    allowNull: true,
  },
  isAvailable: {
    type: DataTypes.BOOLEAN,
    defaultValue: true,
  },
  rating: {
    type: DataTypes.DOUBLE,
    defaultValue: 4.5,
  },
  totalPages: {
    type: DataTypes.INTEGER,
    allowNull: true,
  },
  publisher: {
    type: DataTypes.STRING,
    allowNull: true,
  },
}, {
  tableName: 'buku',
  timestamps: true,
});

module.exports = Buku;
