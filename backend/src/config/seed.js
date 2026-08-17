const { Buku } = require('../models');

const sampleBooks = [
  {
    id: '1',
    title: 'Laskar Pelangi',
    author: 'Andrea Hirata',
    genre: 'Fiksi',
    coverColor: '1A237E',
    year: 2005,
    synopsis: 'Kisah inspiratif tentang sepuluh anak Belitung yang berjuang untuk mendapatkan pendidikan meski dalam keterbatasan. Novel ini menggambarkan semangat, persahabatan, dan mimpi-mimpi besar yang tak pernah padam.',
    isAvailable: true,
    rating: 4.8,
    totalPages: 529,
    publisher: 'Bentang Pustaka',
  },
  {
    id: '2',
    title: 'Bumi Manusia',
    author: 'Pramoedya Ananta Toer',
    genre: 'Sejarah',
    coverColor: '7B1FA2',
    year: 1980,
    synopsis: 'Roman pertama dari Tetralogi Buru yang mengisahkan Minke, seorang pemuda Indonesia di era kolonial Belanda, dan perjuangannya melawan penindasan melalui jurnalisme and pemikiran.',
    isAvailable: false,
    rating: 4.9,
    totalPages: 535,
    publisher: 'Hasta Mitra',
  },
  {
    id: '3',
    title: 'Sapiens',
    author: 'Yuval Noah Harari',
    genre: 'Sains',
    coverColor: 'E91E8C',
    year: 2011,
    synopsis: 'Sebuah narasi singkat tentang sejarah umat manusia dari zaman batu hingga era modern, mengeksplorasi bagaimana Homo Sapiens menjadi spesies paling dominan di bumi.',
    isAvailable: true,
    rating: 4.7,
    totalPages: 443,
    publisher: 'Harper',
  },
  {
    id: '4',
    title: 'Atomic Habits',
    author: 'James Clear',
    genre: 'Self-Help',
    coverColor: '283593',
    year: 2018,
    synopsis: 'Panduan praktis dan terbukti untuk membangun kebiasaan baik dan menghilangkan kebiasaan buruk. Buku ini menjelaskan bagaimana perubahan kecil yang konsisten dapat menghasilkan hasil yang luar biasa.',
    isAvailable: true,
    rating: 4.6,
    totalPages: 320,
    publisher: 'Avery',
  },
  {
    id: '5',
    title: 'Negeri 5 Menara',
    author: 'Ahmad Fuadi',
    genre: 'Fiksi',
    coverColor: '4A148C',
    year: 2009,
    synopsis: 'Kisah enam sahabat dari sebuah pesantren di Jawa Barat yang bermimpi meraih dunia. Dengan semangat "man jadda wajada", mereka berjuang mewujudkan mimpi-mimpi besar mereka.',
    isAvailable: true,
    rating: 4.5,
    totalPages: 423,
    publisher: 'Gramedia',
  },
  {
    id: '6',
    title: 'The Alchemist',
    author: 'Paulo Coelho',
    genre: 'Fiksi',
    coverColor: '880E4F',
    year: 1988,
    synopsis: 'Novel filosofis tentang seorang gembala muda Spanyol yang berkelana ke Mesir setelah bermimpi tentang harta karun. Sebuah perjalanan spiritual yang mengajarkan tentang makna hidup dan mengikuti "Legenda Pribadi" kita.',
    isAvailable: false,
    rating: 4.7,
    totalPages: 197,
    publisher: 'HarperOne',
  },
  {
    id: '7',
    title: 'Dune',
    author: 'Frank Herbert',
    genre: 'Sci-Fi',
    coverColor: '1565C0',
    year: 1965,
    synopsis: 'Epik fiksi ilmiah tentang planet gurun Arrakis, satu-satunya sumber rempah paling berharga di alam semesta. Mengikuti petualangan Paul Atreides dalam labirin politik, agama, dan ekologi.',
    isAvailable: true,
    rating: 4.8,
    totalPages: 896,
    publisher: 'Chilton Books',
  },
  {
    id: '8',
    title: 'Filosofi Teras',
    author: 'Henry Manampiring',
    genre: 'Filsafat',
    coverColor: '6A1B9A',
    year: 2018,
    synopsis: 'Pengenalan filsafat Stoa dalam bahasa Indonesia yang ringan dan aplikatif. Mengajarkan cara hidup tenang dan bahagia di tengah dunia yang penuh stres dan ketidakpastian.',
    isAvailable: true,
    rating: 4.6,
    totalPages: 256,
    publisher: 'Kompas',
  },
];

async function seedDatabase() {
  try {
    const bookCount = await Buku.count();
    if (bookCount === 0) {
      const mappedBooks = sampleBooks.map(book => ({
        id_buku: book.id,
        judul: book.title,
        penulis: book.author,
        kategori: book.genre,
        coverColor: book.coverColor,
        year: book.year,
        synopsis: book.synopsis,
        isAvailable: book.isAvailable,
        rating: book.rating,
        totalPages: book.totalPages,
        publisher: book.publisher,
        stok: 5,
        lokasi_rak: 'Rak A-' + book.id,
      }));
      
      await Buku.bulkCreate(mappedBooks);
      console.log('Sample books successfully seeded into the database.');
    }
  } catch (error) {
    console.error('Failed to seed database:', error.message);
  }
}

module.exports = seedDatabase;
