const { Reminder } = require('../models');

exports.getReminders = async (req, res) => {
  try {
    const reminders = await Reminder.findAll({
      where: { userId: req.user.id },
      order: [['dateTime', 'ASC']],
    });
    res.json(reminders);
  } catch (error) {
    res.status(500).json({ message: 'Gagal mengambil data pengingat.', error: error.message });
  }
};

exports.createReminder = async (req, res) => {
  try {
    const { title, dateTime, category, bookId, bookTitle, notes } = req.body;

    if (!title || !dateTime || !category) {
      return res.status(400).json({ message: 'Title, dateTime, dan category wajib diisi.' });
    }

    const reminder = await Reminder.create({
      userId: req.user.id,
      title,
      dateTime,
      category,
      bookId,
      bookTitle,
      notes,
    });

    res.status(201).json(reminder);
  } catch (error) {
    res.status(500).json({ message: 'Gagal membuat pengingat.', error: error.message });
  }
};

exports.updateReminder = async (req, res) => {
  try {
    const { title, dateTime, category, isActive, bookId, bookTitle, notes } = req.body;
    const reminder = await Reminder.findOne({
      where: { id: req.params.id, userId: req.user.id },
    });

    if (!reminder) {
      return res.status(404).json({ message: 'Pengingat tidak ditemukan.' });
    }

    await reminder.update({
      title: title !== undefined ? title : reminder.title,
      dateTime: dateTime !== undefined ? dateTime : reminder.dateTime,
      category: category !== undefined ? category : reminder.category,
      isActive: isActive !== undefined ? isActive : reminder.isActive,
      bookId: bookId !== undefined ? bookId : reminder.bookId,
      bookTitle: bookTitle !== undefined ? bookTitle : reminder.bookTitle,
      notes: notes !== undefined ? notes : reminder.notes,
    });

    res.json(reminder);
  } catch (error) {
    res.status(500).json({ message: 'Gagal memperbarui pengingat.', error: error.message });
  }
};

exports.deleteReminder = async (req, res) => {
  try {
    const reminder = await Reminder.findOne({
      where: { id: req.params.id, userId: req.user.id },
    });

    if (!reminder) {
      return res.status(404).json({ message: 'Pengingat tidak ditemukan.' });
    }

    await reminder.destroy();
    res.json({ message: 'Pengingat berhasil dihapus.' });
  } catch (error) {
    res.status(500).json({ message: 'Gagal menghapus pengingat.', error: error.message });
  }
};
