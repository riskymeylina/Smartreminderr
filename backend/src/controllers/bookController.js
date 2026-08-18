const { Buku } = require('../models');

const mapBukuToBook = (buku) => {
  if (!buku) return null;
  return {
    id: buku.id_buku,
    title: buku.judul,
    author: buku.penulis,
    genre: buku.kategori,
    coverColor: buku.coverColor,
    coverUrl: buku.coverUrl,
    year: buku.year,
    synopsis: buku.synopsis,
    isAvailable: buku.isAvailable,
    rating: buku.rating,
    totalPages: buku.totalPages,
    publisher: buku.publisher,
    stok: buku.stok,
    lokasi_rak: buku.lokasi_rak || 'Rak A-1',
    shelfLocation: buku.lokasi_rak || 'Rak A-1',
  };
};

exports.getAllBooks = async (req, res) => {
  try {
    const books = await Buku.findAll();
    res.json(books.map(mapBukuToBook));
  } catch (error) {
    res.status(500).json({ message: 'Gagal mengambil data buku.', error: error.message });
  }
};

exports.getBookById = async (req, res) => {
  try {
    const book = await Buku.findByPk(req.params.id);
    if (!book) {
      return res.status(404).json({ message: 'Buku tidak ditemukan.' });
    }
    res.json(mapBukuToBook(book));
  } catch (error) {
    res.status(500).json({ message: 'Gagal mengambil detail buku.', error: error.message });
  }
};
