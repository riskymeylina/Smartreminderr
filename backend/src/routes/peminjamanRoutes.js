const express = require('express');
const router = express.Router();
const { Peminjaman, Buku } = require('../models');
const auth = require('../middlewares/auth');

// GET /api/peminjaman — get active borrowings for the logged-in student
router.get('/', auth, async (req, res) => {
  try {
    const borrowings = await Peminjaman.findAll({
      where: { id_mahasiswa: req.user.id },
      include: [{ model: Buku, as: 'buku' }],
      order: [['tgl_jatuh_tempo', 'ASC']],
    });
    res.json(borrowings);
  } catch (error) {
    res.status(500).json({ message: 'Gagal mengambil data peminjaman.', error: error.message });
  }
});

// POST /api/peminjaman — create a new borrowing
router.post('/', auth, async (req, res) => {
  try {
    const { id_buku, tgl_pinjam, tgl_jatuh_tempo } = req.body;
    if (!id_buku || !tgl_pinjam || !tgl_jatuh_tempo) {
      return res.status(400).json({ message: 'id_buku, tgl_pinjam, dan tgl_jatuh_tempo wajib diisi.' });
    }
    const peminjaman = await Peminjaman.create({
      id_mahasiswa: req.user.id,
      id_buku,
      tgl_pinjam,
      tgl_jatuh_tempo,
      status: 'dipinjam',
    });
    res.status(201).json(peminjaman);
  } catch (error) {
    res.status(500).json({ message: 'Gagal membuat peminjaman.', error: error.message });
  }
});

// PUT /api/peminjaman/:id/return — mark as returned
router.put('/:id/return', auth, async (req, res) => {
  try {
    const p = await Peminjaman.findOne({
      where: { id_peminjaman: req.params.id, id_mahasiswa: req.user.id },
    });
    if (!p) return res.status(404).json({ message: 'Peminjaman tidak ditemukan.' });

    const now = new Date();
    const isLate = now > new Date(p.tgl_jatuh_tempo);
    await p.update({ status: isLate ? 'terlambat' : 'dikembalikan', tgl_kembali: now });
    res.json(p);
  } catch (error) {
    res.status(500).json({ message: 'Gagal memperbarui status peminjaman.', error: error.message });
  }
});

module.exports = router;
