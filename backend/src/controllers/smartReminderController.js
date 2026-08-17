const { SmartReminder, Peminjaman, Buku, Notification } = require('../models');

/**
 * POST /api/smart-reminder/trigger
 * Called when user enters the geofence zone.
 * 1. Looks up all active borrowings for this user
 * 2. Creates a SmartReminder record for each borrow that is due within 3 days / overdue
 * 3. Creates an in-app Notification for context-aware alert
 * 4. Returns context details to client for local push notification
 */
exports.triggerGeofence = async (req, res) => {
  try {
    const userId = req.user.id;
    const { lokasi_terdeteksi, latitude, longitude } = req.body;
    const now = new Date();
    const threeDaysLater = new Date(now.getTime() + 3 * 24 * 60 * 60 * 1000);

    // ── 1. Context check: find active borrowings due soon or overdue ──
    const activeBorrowings = await Peminjaman.findAll({
      where: { id_mahasiswa: userId, status: 'dipinjam' },
      include: [{ model: Buku, as: 'buku', attributes: ['id_buku', 'judul', 'penulis'] }],
    });

    const alerts = [];

    for (const p of activeBorrowings) {
      const dueDate = new Date(p.tgl_jatuh_tempo);
      const isOverdue = dueDate < now;
      const isDueSoon = dueDate <= threeDaysLater && !isOverdue;

      if (!isOverdue && !isDueSoon) continue;

      const judul = p.buku ? p.buku.judul : 'buku Anda';
      const daysLeft = Math.ceil((dueDate - now) / (1000 * 60 * 60 * 24));
      const tipe = isOverdue ? 'TERLAMBAT' : 'JATUH_TEMPO';

      // ── 2. Create SmartReminder record ─────────────────────────────
      await SmartReminder.create({
        id_peminjaman: p.id_peminjaman,
        tipe_konteks: 'lokasi',
        lokasi_terdeteksi: lokasi_terdeteksi || `${latitude},${longitude}`,
        waktu_trigger: now,
        status_kirim: 'sukses',
      });

      // ── 3. Create in-app Notification ──────────────────────────────
      const notifTitle = isOverdue
        ? `⚠️ Buku Terlambat!`
        : `🔔 Jatuh Tempo dalam ${daysLeft} hari`;

      const notifMessage = isOverdue
        ? `"${judul}" sudah melewati batas pengembalian. Kembalikan sekarang di meja petugas.`
        : `"${judul}" harus dikembalikan dalam ${daysLeft} hari. Kamu sedang di perpustakaan — kembalikan sekarang!`;

      await Notification.create({
        userId,
        title: notifTitle,
        message: notifMessage,
        type: 'reminder',
        isRead: false,
      });

      alerts.push({
        id_peminjaman: p.id_peminjaman,
        judul,
        tipe,
        daysLeft: isOverdue ? daysLeft : daysLeft,
        isOverdue,
        title: notifTitle,
        message: notifMessage,
      });
    }

    res.json({
      triggered: alerts.length > 0,
      context: alerts.length > 0 ? 'borrowing_due' : 'no_action',
      alerts,
      message: alerts.length > 0
        ? `${alerts.length} notifikasi konteks lokasi dibuat.`
        : 'Tidak ada peminjaman aktif yang mendekati jatuh tempo.',
    });
  } catch (error) {
    res.status(500).json({ message: 'Gagal memproses trigger geofence.', error: error.message });
  }
};

/**
 * GET /api/smart-reminder/history
 * Fetch all SmartReminder entries linked to this user's borrowings
 */
exports.getHistory = async (req, res) => {
  try {
    const userId = req.user.id;
    const borrowings = await Peminjaman.findAll({
      where: { id_mahasiswa: userId },
      attributes: ['id_peminjaman'],
    });
    const ids = borrowings.map(b => b.id_peminjaman);
    if (ids.length === 0) return res.json([]);

    const { Op } = require('sequelize');
    const history = await SmartReminder.findAll({
      where: { id_peminjaman: { [Op.in]: ids } },
      order: [['waktu_trigger', 'DESC']],
      limit: 30,
    });
    res.json(history);
  } catch (error) {
    res.status(500).json({ message: 'Gagal mengambil history reminder.', error: error.message });
  }
};
