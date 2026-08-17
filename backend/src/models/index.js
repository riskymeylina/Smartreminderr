const Mahasiswa = require('./Mahasiswa');
const Buku = require('./Buku');
const Peminjaman = require('./Peminjaman');
const SmartReminder = require('./SmartReminder');
const Wishlist = require('./Wishlist');
const GeofenceLog = require('./GeofenceLog');
const Reminder = require('./Reminder');
const Notification = require('./Notification');

// Relations for existing features
Mahasiswa.hasMany(Reminder, { foreignKey: 'userId', as: 'reminders', onDelete: 'CASCADE' });
Reminder.belongsTo(Mahasiswa, { foreignKey: 'userId', as: 'mahasiswa' });

Mahasiswa.hasMany(Notification, { foreignKey: 'userId', as: 'notifications', onDelete: 'CASCADE' });
Notification.belongsTo(Mahasiswa, { foreignKey: 'userId', as: 'mahasiswa' });

// Relations for the new tables
Mahasiswa.hasMany(Peminjaman, { foreignKey: 'id_mahasiswa', as: 'peminjamans', onDelete: 'CASCADE' });
Peminjaman.belongsTo(Mahasiswa, { foreignKey: 'id_mahasiswa', as: 'mahasiswa' });

Buku.hasMany(Peminjaman, { foreignKey: 'id_buku', as: 'peminjamans', onDelete: 'CASCADE' });
Peminjaman.belongsTo(Buku, { foreignKey: 'id_buku', as: 'buku' });

Peminjaman.hasMany(SmartReminder, { foreignKey: 'id_peminjaman', as: 'reminders', onDelete: 'CASCADE' });
SmartReminder.belongsTo(Peminjaman, { foreignKey: 'id_peminjaman', as: 'peminjaman' });

Mahasiswa.hasMany(Wishlist, { foreignKey: 'id_mahasiswa', as: 'wishlists', onDelete: 'CASCADE' });
Wishlist.belongsTo(Mahasiswa, { foreignKey: 'id_mahasiswa', as: 'mahasiswa' });

Buku.hasMany(Wishlist, { foreignKey: 'id_buku', as: 'wishlists', onDelete: 'CASCADE' });
Wishlist.belongsTo(Buku, { foreignKey: 'id_buku', as: 'buku' });

module.exports = {
  Mahasiswa,
  Buku,
  Peminjaman,
  SmartReminder,
  Wishlist,
  GeofenceLog,
  Reminder,
  Notification,
};
