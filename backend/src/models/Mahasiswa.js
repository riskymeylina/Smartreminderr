const { DataTypes } = require('sequelize');
const { getSequelize } = require('../config/db');

const sequelize = getSequelize();

const Mahasiswa = sequelize.define('Mahasiswa', {
  id_mahasiswa: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true,
  },
  NIM: {
    type: DataTypes.STRING,
    allowNull: true,
    unique: true,
  },
  nama: {
    type: DataTypes.STRING,
    allowNull: false,
  },
  email: {
    type: DataTypes.STRING,
    allowNull: false,
    unique: true,
    validate: {
      isEmail: true,
    },
  },
  password: {
    type: DataTypes.STRING,
    allowNull: false,
  },
  avatarInitials: {
    type: DataTypes.STRING,
    allowNull: true,
  },
  memberSince: {
    type: DataTypes.STRING,
    defaultValue: () => {
      const months = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
      const date = new Date();
      return `${months[date.getMonth()]} ${date.getFullYear()}`;
    },
  },
  activeBorrowings: {
    type: DataTypes.INTEGER,
    defaultValue: 0,
  },
  totalBorrowed: {
    type: DataTypes.INTEGER,
    defaultValue: 0,
  },
  wishlistCount: {
    type: DataTypes.INTEGER,
    defaultValue: 0,
  },
  prodi: {
    type: DataTypes.STRING,
    allowNull: true,
  },
  telepon: {
    type: DataTypes.STRING,
    allowNull: true,
  },
  alamat: {
    type: DataTypes.TEXT,
    allowNull: true,
  },
  fotoUrl: {
    type: DataTypes.TEXT,
    allowNull: true,
  },
}, {
  tableName: 'mahasiswa',
  timestamps: true,
});

module.exports = Mahasiswa;
