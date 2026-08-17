enum NotificationType { reminder, info, promo }

class NotificationModel {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final NotificationType type;
  bool isRead;
  final String? iconData;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.type,
    this.isRead = false,
    this.iconData,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    NotificationType typeVal;
    switch (json['type']) {
      case 'reminder':
        typeVal = NotificationType.reminder;
        break;
      case 'promo':
        typeVal = NotificationType.promo;
        break;
      default:
        typeVal = NotificationType.info;
    }

    return NotificationModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      timestamp: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      type: typeVal,
      isRead: json['isRead'] ?? false,
      iconData: json['iconData'],
    );
  }

  Map<String, dynamic> toJson() {
    String typeStr;
    switch (type) {
      case NotificationType.reminder:
        typeStr = 'reminder';
        break;
      case NotificationType.promo:
        typeStr = 'promo';
        break;
      case NotificationType.info:
        typeStr = 'info';
        break;
    }

    return {
      'id': id,
      'title': title,
      'message': message,
      'createdAt': timestamp.toIso8601String(),
      'type': typeStr,
      'isRead': isRead,
      'iconData': iconData,
    };
  }

  String get typeLabel {
    switch (type) {
      case NotificationType.reminder:
        return 'Reminder';
      case NotificationType.info:
        return 'Info';
      case NotificationType.promo:
        return 'Promo';
    }
  }
}

// Mock Data
class NotificationData {
  static List<NotificationModel> sampleNotifications = [
    NotificationModel(
      id: 'n1',
      title: 'Jatuh Tempo Besok!',
      message: 'Buku "Laskar Pelangi" harus dikembalikan besok sebelum pkl 17.00.',
      timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
      type: NotificationType.reminder,
      isRead: false,
    ),
    NotificationModel(
      id: 'n2',
      title: 'Buku Siap Diambil',
      message: '"Bumi Manusia" yang Anda pesan sudah tersedia. Segera ambil dalam 2 hari.',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      type: NotificationType.info,
      isRead: false,
    ),
    NotificationModel(
      id: 'n3',
      title: 'Festival Buku Nasional 🎉',
      message: 'Dapatkan diskon denda 50% untuk anggota aktif selama bulan Agustus!',
      timestamp: DateTime.now().subtract(const Duration(hours: 5)),
      type: NotificationType.promo,
      isRead: false,
    ),
    NotificationModel(
      id: 'n4',
      title: 'Peminjaman Berhasil',
      message: 'Anda berhasil meminjam "Sapiens". Batas pengembalian 14 hari ke depan.',
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      type: NotificationType.info,
      isRead: true,
    ),
    NotificationModel(
      id: 'n5',
      title: 'Pengingat Pengembalian',
      message: '"Atomic Habits" harus dikembalikan dalam 3 hari lagi.',
      timestamp: DateTime.now().subtract(const Duration(days: 2)),
      type: NotificationType.reminder,
      isRead: true,
    ),
    NotificationModel(
      id: 'n6',
      title: 'Koleksi Baru Tersedia',
      message: '25 judul buku baru telah ditambahkan. Cek koleksi terbaru sekarang!',
      timestamp: DateTime.now().subtract(const Duration(days: 3)),
      type: NotificationType.promo,
      isRead: true,
    ),
  ];
}
