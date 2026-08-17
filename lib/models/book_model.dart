class BookModel {
  final String id;
  final String title;
  final String author;
  final String genre;
  final String coverColor; // hex color for placeholder gradient
  final int year;
  final String synopsis;
  final bool isAvailable;
  final double rating;
  final int totalPages;
  final String publisher;

  const BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.genre,
    required this.coverColor,
    required this.year,
    required this.synopsis,
    required this.isAvailable,
    required this.rating,
    required this.totalPages,
    required this.publisher,
  });

  BookModel copyWith({
    String? id,
    String? title,
    String? author,
    String? genre,
    String? coverColor,
    int? year,
    String? synopsis,
    bool? isAvailable,
    double? rating,
    int? totalPages,
    String? publisher,
  }) {
    return BookModel(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      genre: genre ?? this.genre,
      coverColor: coverColor ?? this.coverColor,
      year: year ?? this.year,
      synopsis: synopsis ?? this.synopsis,
      isAvailable: isAvailable ?? this.isAvailable,
      rating: rating ?? this.rating,
      totalPages: totalPages ?? this.totalPages,
      publisher: publisher ?? this.publisher,
    );
  }

  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      author: json['author'] ?? '',
      genre: json['genre'] ?? '',
      coverColor: json['coverColor'] ?? '1A237E',
      year: json['year'] ?? 2000,
      synopsis: json['synopsis'] ?? '',
      isAvailable: json['isAvailable'] ?? true,
      rating: (json['rating'] ?? 4.5).toDouble(),
      totalPages: json['totalPages'] ?? 0,
      publisher: json['publisher'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'genre': genre,
      'coverColor': coverColor,
      'year': year,
      'synopsis': synopsis,
      'isAvailable': isAvailable,
      'rating': rating,
      'totalPages': totalPages,
      'publisher': publisher,
    };
  }
}

// Mock data
class BookData {
  static const List<BookModel> sampleBooks = [
    BookModel(
      id: '1',
      title: 'Laskar Pelangi',
      author: 'Andrea Hirata',
      genre: 'Fiksi',
      coverColor: '1A237E',
      year: 2005,
      synopsis:
          'Kisah inspiratif tentang sepuluh anak Belitung yang berjuang untuk mendapatkan pendidikan meski dalam keterbatasan. Novel ini menggambarkan semangat, persahabatan, dan mimpi-mimpi besar yang tak pernah padam.',
      isAvailable: true,
      rating: 4.8,
      totalPages: 529,
      publisher: 'Bentang Pustaka',
    ),
    BookModel(
      id: '2',
      title: 'Bumi Manusia',
      author: 'Pramoedya Ananta Toer',
      genre: 'Sejarah',
      coverColor: '7B1FA2',
      year: 1980,
      synopsis:
          'Roman pertama dari Tetralogi Buru yang mengisahkan Minke, seorang pemuda Indonesia di era kolonial Belanda, dan perjuangannya melawan penindasan melalui jurnalisme dan pemikiran.',
      isAvailable: false,
      rating: 4.9,
      totalPages: 535,
      publisher: 'Hasta Mitra',
    ),
    BookModel(
      id: '3',
      title: 'Sapiens',
      author: 'Yuval Noah Harari',
      genre: 'Sains',
      coverColor: 'E91E8C',
      year: 2011,
      synopsis:
          'Sebuah narasi singkat tentang sejarah umat manusia dari zaman batu hingga era modern, mengeksplorasi bagaimana Homo Sapiens menjadi spesies paling dominan di bumi.',
      isAvailable: true,
      rating: 4.7,
      totalPages: 443,
      publisher: 'Harper',
    ),
    BookModel(
      id: '4',
      title: 'Atomic Habits',
      author: 'James Clear',
      genre: 'Self-Help',
      coverColor: '283593',
      year: 2018,
      synopsis:
          'Panduan praktis dan terbukti untuk membangun kebiasaan baik dan menghilangkan kebiasaan buruk. Buku ini menjelaskan bagaimana perubahan kecil yang konsisten dapat menghasilkan hasil yang luar biasa.',
      isAvailable: true,
      rating: 4.6,
      totalPages: 320,
      publisher: 'Avery',
    ),
    BookModel(
      id: '5',
      title: 'Negeri 5 Menara',
      author: 'Ahmad Fuadi',
      genre: 'Fiksi',
      coverColor: '4A148C',
      year: 2009,
      synopsis:
          'Kisah enam sahabat dari sebuah pesantren di Jawa Barat yang bermimpi meraih dunia. Dengan semangat "man jadda wajada", mereka berjuang mewujudkan mimpi-mimpi besar mereka.',
      isAvailable: true,
      rating: 4.5,
      totalPages: 423,
      publisher: 'Gramedia',
    ),
    BookModel(
      id: '6',
      title: 'The Alchemist',
      author: 'Paulo Coelho',
      genre: 'Fiksi',
      coverColor: '880E4F',
      year: 1988,
      synopsis:
          'Novel filosofis tentang seorang gembala muda Spanyol yang berkelana ke Mesir setelah bermimpi tentang harta karun. Sebuah perjalanan spiritual yang mengajarkan tentang makna hidup dan mengikuti "Legenda Pribadi" kita.',
      isAvailable: false,
      rating: 4.7,
      totalPages: 197,
      publisher: 'HarperOne',
    ),
    BookModel(
      id: '7',
      title: 'Dune',
      author: 'Frank Herbert',
      genre: 'Sci-Fi',
      coverColor: '1565C0',
      year: 1965,
      synopsis:
          'Epik fiksi ilmiah tentang planet gurun Arrakis, satu-satunya sumber rempah paling berharga di alam semesta. Mengikuti petualangan Paul Atreides dalam labirin politik, agama, dan ekologi.',
      isAvailable: true,
      rating: 4.8,
      totalPages: 896,
      publisher: 'Chilton Books',
    ),
    BookModel(
      id: '8',
      title: 'Filosofi Teras',
      author: 'Henry Manampiring',
      genre: 'Filsafat',
      coverColor: '6A1B9A',
      year: 2018,
      synopsis:
          'Pengenalan filsafat Stoa dalam bahasa Indonesia yang ringan dan aplikatif. Mengajarkan cara hidup tenang dan bahagia di tengah dunia yang penuh stres dan ketidakpastian.',
      isAvailable: true,
      rating: 4.6,
      totalPages: 256,
      publisher: 'Kompas',
    ),
  ];
}
