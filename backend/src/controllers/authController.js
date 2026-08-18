const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { Op } = require('sequelize');
const { Mahasiswa } = require('../models');
require('dotenv').config();

const getInitials = (name) => {
  const parts = name.trim().split(' ');
  if (parts.length >= 2) {
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
  return parts[0] ? parts[0][0].toUpperCase() : 'SR';
};

exports.register = async (req, res) => {
  try {
    const { name, email, password } = req.body;
    const npm = (req.body.npm || req.body.nim || '').toString().trim();

    if (!name || !npm || !email || !password) {
      return res.status(400).json({ message: 'Nama, NPM/NIM, Email, dan Password wajib diisi.' });
    }

    // Check if NIM already exists
    const existingNIM = await Mahasiswa.findOne({ where: { NIM: npm } });
    if (existingNIM) {
      return res.status(400).json({ message: 'NPM/NIM sudah terdaftar.' });
    }

    // Check if email already exists
    const existingEmail = await Mahasiswa.findOne({ where: { email } });
    if (existingEmail) {
      return res.status(400).json({ message: 'Email sudah terdaftar.' });
    }

    // Hash password
    const salt = await bcrypt.genSalt(10);
    const hashedPassword = await bcrypt.hash(password, salt);

    // Create student
    const avatarInitials = getInitials(name);
    const user = await Mahasiswa.create({
      NIM: npm,
      nama: name,
      email,
      password: hashedPassword,
      avatarInitials,
    });

    // Create token using id_mahasiswa
    const token = jwt.sign({ id: user.id_mahasiswa }, process.env.JWT_SECRET || 'supersecretkey', {
      expiresIn: '7d',
    });

    res.status(201).json({
      token,
      user: {
        id: user.id_mahasiswa,
        name: user.nama,
        email: user.email,
        nim: user.NIM || npm,
        avatarInitials: user.avatarInitials,
        memberSince: user.memberSince,
        activeBorrowings: user.activeBorrowings,
        totalBorrowed: user.totalBorrowed,
        wishlistCount: user.wishlistCount,
      },
    });
  } catch (error) {
    res.status(500).json({ message: 'Terjadi kesalahan server.', error: error.message });
  }
};

exports.login = async (req, res) => {
  try {
    const npm = (req.body.npm || req.body.nim || req.body.email || '').toString().trim();
    const { password } = req.body;

    if (!npm || !password) {
      return res.status(400).json({ message: 'NPM/NIM dan password wajib diisi.' });
    }

    // Find student by NIM (or fallback email for backward compatibility)
    const user = await Mahasiswa.findOne({
      where: {
        [Op.or]: [
          { NIM: npm },
          { email: npm },
        ],
      },
    });

    if (!user) {
      return res.status(400).json({ message: 'NPM/NIM atau password salah.' });
    }

    // Verify password
    const isMatch = await bcrypt.compare(password, user.password);
    if (!isMatch) {
      return res.status(400).json({ message: 'NPM/NIM atau password salah.' });
    }

    // Create token using id_mahasiswa
    const token = jwt.sign({ id: user.id_mahasiswa }, process.env.JWT_SECRET || 'supersecretkey', {
      expiresIn: '7d',
    });

    res.json({
      token,
      user: {
        id: user.id_mahasiswa,
        name: user.nama,
        email: user.email,
        nim: user.NIM || '',
        avatarInitials: user.avatarInitials,
        memberSince: user.memberSince,
        activeBorrowings: user.activeBorrowings,
        totalBorrowed: user.totalBorrowed,
        wishlistCount: user.wishlistCount,
        prodi: user.prodi || '',
        telepon: user.telepon || '',
        alamat: user.alamat || '',
        fotoUrl: user.fotoUrl || '',
      },
    });
  } catch (error) {
    res.status(500).json({ message: 'Terjadi kesalahan server.', error: error.message });
  }
};

exports.getProfile = async (req, res) => {
  try {
    const user = await Mahasiswa.findByPk(req.user.id);
    if (!user) {
      return res.status(404).json({ message: 'Mahasiswa tidak ditemukan.' });
    }

    res.json({
      id: user.id_mahasiswa,
      name: user.nama,
      email: user.email,
      avatarInitials: user.avatarInitials,
      memberSince: user.memberSince,
      activeBorrowings: user.activeBorrowings,
      totalBorrowed: user.totalBorrowed,
      wishlistCount: user.wishlistCount,
      nim: user.NIM || '',
      prodi: user.prodi || '',
      telepon: user.telepon || '',
      alamat: user.alamat || '',
      fotoUrl: user.fotoUrl || '',
    });
  } catch (error) {
    res.status(500).json({ message: 'Terjadi kesalahan server.', error: error.message });
  }
};

exports.updateProfile = async (req, res) => {
  try {
    const user = await Mahasiswa.findByPk(req.user.id);
    if (!user) {
      return res.status(404).json({ message: 'Mahasiswa tidak ditemukan.' });
    }

    const { name, nim, prodi, telepon, email, alamat, password, fotoUrl } = req.body;

    if (name) {
      user.nama = name;
      user.avatarInitials = getInitials(name);
    }
    if (nim !== undefined) user.NIM = nim;
    if (prodi !== undefined) user.prodi = prodi;
    if (telepon !== undefined) user.telepon = telepon;
    if (email) user.email = email;
    if (alamat !== undefined) user.alamat = alamat;
    if (fotoUrl !== undefined) user.fotoUrl = fotoUrl;

    if (password && password.trim() !== '') {
      const salt = await bcrypt.genSalt(10);
      user.password = await bcrypt.hash(password, salt);
    }

    await user.save();

    res.json({
      message: 'Profil berhasil diperbarui.',
      user: {
        id: user.id_mahasiswa,
        name: user.nama,
        email: user.email,
        avatarInitials: user.avatarInitials,
        memberSince: user.memberSince,
        activeBorrowings: user.activeBorrowings,
        totalBorrowed: user.totalBorrowed,
        wishlistCount: user.wishlistCount,
        nim: user.NIM || '',
        prodi: user.prodi || '',
        telepon: user.telepon || '',
        alamat: user.alamat || '',
        fotoUrl: user.fotoUrl || '',
      }
    });
  } catch (error) {
    res.status(500).json({ message: 'Terjadi kesalahan server.', error: error.message });
  }
};
