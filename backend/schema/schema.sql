-- Schema for SmartReminder MySQL Database

CREATE DATABASE IF NOT EXISTS `smartreminder_db`;
USE `smartreminder_db`;

-- 1. Table: mahasiswa
CREATE TABLE IF NOT EXISTS `mahasiswa` (
  `id_mahasiswa` CHAR(36) NOT NULL,
  `NIM` VARCHAR(255) DEFAULT NULL,
  `nama` VARCHAR(255) NOT NULL,
  `email` VARCHAR(255) NOT NULL UNIQUE,
  `password` VARCHAR(255) NOT NULL,
  `avatarInitials` VARCHAR(255) DEFAULT NULL,
  `memberSince` VARCHAR(255) DEFAULT NULL,
  `activeBorrowings` INTEGER DEFAULT 0,
  `totalBorrowed` INTEGER DEFAULT 0,
  `wishlistCount` INTEGER DEFAULT 0,
  `createdAt` DATETIME NOT NULL,
  `updatedAt` DATETIME NOT NULL,
  PRIMARY KEY (`id_mahasiswa`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. Table: buku
CREATE TABLE IF NOT EXISTS `buku` (
  `id_buku` VARCHAR(255) NOT NULL,
  `judul` VARCHAR(255) NOT NULL,
  `penulis` VARCHAR(255) NOT NULL,
  `kategori` VARCHAR(255) NOT NULL,
  `stok` INTEGER DEFAULT 1,
  `lokasi_rak` VARCHAR(255) DEFAULT NULL,
  `coverColor` VARCHAR(255) DEFAULT NULL,
  `year` INTEGER DEFAULT NULL,
  `synopsis` TEXT DEFAULT NULL,
  `isAvailable` BOOLEAN DEFAULT TRUE,
  `rating` DOUBLE DEFAULT 4.5,
  `totalPages` INTEGER DEFAULT NULL,
  `publisher` VARCHAR(255) DEFAULT NULL,
  `createdAt` DATETIME NOT NULL,
  `updatedAt` DATETIME NOT NULL,
  PRIMARY KEY (`id_buku`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. Table: peminjaman
CREATE TABLE IF NOT EXISTS `peminjaman` (
  `id_peminjaman` CHAR(36) NOT NULL,
  `id_mahasiswa` CHAR(36) NOT NULL,
  `id_buku` VARCHAR(255) NOT NULL,
  `tgl_pinjam` DATETIME NOT NULL,
  `tgl_jatuh_tempo` DATETIME NOT NULL,
  `status` VARCHAR(255) NOT NULL DEFAULT 'dipinjam',
  `tgl_kembali` DATETIME DEFAULT NULL,
  `createdAt` DATETIME NOT NULL,
  `updatedAt` DATETIME NOT NULL,
  PRIMARY KEY (`id_peminjaman`),
  CONSTRAINT `fk_peminjaman_mahasiswa` FOREIGN KEY (`id_mahasiswa`) REFERENCES `mahasiswa` (`id_mahasiswa`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_peminjaman_buku` FOREIGN KEY (`id_buku`) REFERENCES `buku` (`id_buku`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. Table: smart_reminder
CREATE TABLE IF NOT EXISTS `smart_reminder` (
  `id_reminder` CHAR(36) NOT NULL,
  `id_peminjaman` CHAR(36) NOT NULL,
  `tipe_konteks` VARCHAR(255) NOT NULL,
  `lokasi_terdeteksi` VARCHAR(255) DEFAULT NULL,
  `waktu_trigger` DATETIME NOT NULL,
  `status_kirim` VARCHAR(255) NOT NULL DEFAULT 'sukses',
  `createdAt` DATETIME NOT NULL,
  `updatedAt` DATETIME NOT NULL,
  PRIMARY KEY (`id_reminder`),
  CONSTRAINT `fk_smart_reminder_peminjaman` FOREIGN KEY (`id_peminjaman`) REFERENCES `peminjaman` (`id_peminjaman`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. Table: wishlist
CREATE TABLE IF NOT EXISTS `wishlist` (
  `id_wishlist` CHAR(36) NOT NULL,
  `id_mahasiswa` CHAR(36) NOT NULL,
  `id_buku` VARCHAR(255) NOT NULL,
  `createdAt` DATETIME NOT NULL,
  `updatedAt` DATETIME NOT NULL,
  PRIMARY KEY (`id_wishlist`),
  CONSTRAINT `fk_wishlist_mahasiswa` FOREIGN KEY (`id_mahasiswa`) REFERENCES `mahasiswa` (`id_mahasiswa`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_wishlist_buku` FOREIGN KEY (`id_buku`) REFERENCES `buku` (`id_buku`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. Table: geofence_log
CREATE TABLE IF NOT EXISTS `geofence_log` (
  `id_log` CHAR(36) NOT NULL,
  `event` VARCHAR(255) NOT NULL,
  `latitude` DOUBLE NOT NULL,
  `longitude` DOUBLE NOT NULL,
  `createdAt` DATETIME NOT NULL,
  `updatedAt` DATETIME NOT NULL,
  PRIMARY KEY (`id_log`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. Table: Reminders
CREATE TABLE IF NOT EXISTS `Reminders` (
  `id` CHAR(36) NOT NULL,
  `userId` CHAR(36) NOT NULL,
  `title` VARCHAR(255) NOT NULL,
  `dateTime` DATETIME NOT NULL,
  `category` ENUM('pengembalian', 'pickup', 'info', 'lainnya') NOT NULL,
  `isActive` BOOLEAN DEFAULT TRUE,
  `bookId` VARCHAR(255) DEFAULT NULL,
  `bookTitle` VARCHAR(255) DEFAULT NULL,
  `notes` TEXT DEFAULT NULL,
  `createdAt` DATETIME NOT NULL,
  `updatedAt` DATETIME NOT NULL,
  PRIMARY KEY (`id`),
  CONSTRAINT `fk_reminders_mahasiswa` FOREIGN KEY (`userId`) REFERENCES `mahasiswa` (`id_mahasiswa`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 8. Table: Notifications
CREATE TABLE IF NOT EXISTS `Notifications` (
  `id` CHAR(36) NOT NULL,
  `userId` CHAR(36) NOT NULL,
  `title` VARCHAR(255) NOT NULL,
  `message` TEXT NOT NULL,
  `type` ENUM('reminder', 'info', 'promo') NOT NULL,
  `isRead` BOOLEAN DEFAULT FALSE,
  `iconData` VARCHAR(255) DEFAULT NULL,
  `createdAt` DATETIME NOT NULL,
  `updatedAt` DATETIME NOT NULL,
  PRIMARY KEY (`id`),
  CONSTRAINT `fk_notifications_mahasiswa` FOREIGN KEY (`userId`) REFERENCES `mahasiswa` (`id_mahasiswa`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
