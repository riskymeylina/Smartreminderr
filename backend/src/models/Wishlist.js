const { DataTypes } = require('sequelize');
const { getSequelize } = require('../config/db');

const sequelize = getSequelize();

const Wishlist = sequelize.define('Wishlist', {
  id_wishlist: {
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
}, {
  tableName: 'wishlist',
  timestamps: true,
});

module.exports = Wishlist;
