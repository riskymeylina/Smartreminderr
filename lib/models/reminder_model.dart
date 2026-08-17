enum ReminderCategory { pengembalian, pickup, info, lainnya }

class ReminderModel {
  final String id;
  final String title;
  final DateTime dateTime;
  final ReminderCategory category;
  bool isActive;
  final String? bookId;
  final String? bookTitle;
  final String? notes;

  ReminderModel({
    required this.id,
    required this.title,
    required this.dateTime,
    required this.category,
    this.isActive = true,
    this.bookId,
    this.bookTitle,
    this.notes,
  });

  factory ReminderModel.fromJson(Map<String, dynamic> json) {
    ReminderCategory cat;
    switch (json['category']) {
      case 'pengembalian':
        cat = ReminderCategory.pengembalian;
        break;
      case 'pickup':
        cat = ReminderCategory.pickup;
        break;
      case 'info':
        cat = ReminderCategory.info;
        break;
      default:
        cat = ReminderCategory.lainnya;
    }

    return ReminderModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      dateTime: DateTime.parse(json['dateTime'] ?? DateTime.now().toIso8601String()),
      category: cat,
      isActive: json['isActive'] ?? true,
      bookId: json['bookId'],
      bookTitle: json['bookTitle'],
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    String catStr;
    switch (category) {
      case ReminderCategory.pengembalian:
        catStr = 'pengembalian';
        break;
      case ReminderCategory.pickup:
        catStr = 'pickup';
        break;
      case ReminderCategory.info:
        catStr = 'info';
        break;
      case ReminderCategory.lainnya:
        catStr = 'lainnya';
        break;
    }

    return {
      'id': id,
      'title': title,
      'dateTime': dateTime.toIso8601String(),
      'category': catStr,
      'isActive': isActive,
      'bookId': bookId,
      'bookTitle': bookTitle,
      'notes': notes,
    };
  }

  String get categoryLabel {
    switch (category) {
      case ReminderCategory.pengembalian:
        return 'Pengembalian';
      case ReminderCategory.pickup:
        return 'Pengambilan';
      case ReminderCategory.info:
        return 'Info';
      case ReminderCategory.lainnya:
        return 'Lainnya';
    }
  }
}

// Mock Data
class ReminderData {
  static List<ReminderModel> sampleReminders = [
    ReminderModel(
      id: 'r1',
      title: 'Kembalikan Laskar Pelangi',
      dateTime: DateTime.now().add(const Duration(days: 2)),
      category: ReminderCategory.pengembalian,
      bookId: '1',
      bookTitle: 'Laskar Pelangi',
      notes: 'Kembalikan sebelum jam tutup perpustakaan pukul 17.00',
    ),
    ReminderModel(
      id: 'r2',
      title: 'Ambil Bumi Manusia',
      dateTime: DateTime.now().add(const Duration(days: 1)),
      category: ReminderCategory.pickup,
      bookId: '2',
      bookTitle: 'Bumi Manusia',
      notes: 'Buku sudah dipesan dan siap diambil',
    ),
    ReminderModel(
      id: 'r3',
      title: 'Jadwal Diskusi Buku',
      dateTime: DateTime.now().add(const Duration(days: 5)),
      category: ReminderCategory.info,
      notes: 'Diskusi buku Sapiens di aula perpustakaan lantai 2',
    ),
    ReminderModel(
      id: 'r4',
      title: 'Kembalikan Atomic Habits',
      dateTime: DateTime.now().add(const Duration(days: 7)),
      category: ReminderCategory.pengembalian,
      bookId: '4',
      bookTitle: 'Atomic Habits',
    ),
  ];
}
