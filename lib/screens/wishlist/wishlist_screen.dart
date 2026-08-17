import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../models/book_model.dart';

// ─── Colour palette (navy theme consistency) ─────────────────────────────────
const _navy       = Color(0xFF1A2B5E);
const _navyLight  = Color(0xFF2E4080);
const _navyDark   = Color(0xFF0F1C3F); // dark solid navy for buttons/filters
const _white      = Color(0xFFFFFFFF);
const _bgGrey     = Color(0xFFF4F6FB);
const _cardGrey   = Color(0xFFECF0F8);
const _textDark   = Color(0xFF0E1B40);
const _textMid    = Color(0xFF4A5679);
const _textLight  = Color(0xFF9BA4BE);
const _redBadge   = Color(0xFFE53935);
const _greenOk    = Color(0xFF27AE60);



class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  String _searchQuery = '';
  final _searchController = TextEditingController();

  // Ambil beberapa buku sampel sebagai default favorit
  final List<BookModel> _wishlistItems = [
    const BookModel(
      id: '1',
      title: 'Laut Bercerita',
      author: 'Leila S. Chudori',
      genre: 'Novel',
      coverColor: '004D40',
      year: 2017,
      synopsis: 'Kisah tentang cinta, kehilangan, dan perjalanan pulang.',
      isAvailable: true,
      rating: 4.8,
      totalPages: 379,
      publisher: 'Gramedia',
    ),
    const BookModel(
      id: '3',
      title: 'Sapiens',
      author: 'Yuval Noah Harari',
      genre: 'Sejarah',
      coverColor: '0D47A1',
      year: 2011,
      synopsis: 'Sejarah singkat umat manusia dari masa lalu hingga sekarang.',
      isAvailable: true,
      rating: 4.7,
      totalPages: 443,
      publisher: 'Harper',
    ),
    const BookModel(
      id: '4',
      title: 'Atomic Habits',
      author: 'James Clear',
      genre: 'Pengembangan Diri',
      coverColor: 'E65100',
      year: 2018,
      synopsis: 'Perubahan kecil yang memberikan hasil luar biasa.',
      isAvailable: true,
      rating: 4.6,
      totalPages: 320,
      publisher: 'Avery',
    ),
    const BookModel(
      id: '6',
      title: 'Rangkuman Filsafat Barat',
      author: 'Bernard Williams',
      genre: 'Filsafat',
      coverColor: '1B5E20',
      year: 1999,
      synopsis: 'Ringkasan pemikiran filsuf-filsuf Barat secara ringkas dan mudah dipahami.',
      isAvailable: true,
      rating: 4.5,
      totalPages: 256,
      publisher: 'Gramedia',
    ),
  ];

  void _confirmDelete(BookModel book, int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Hapus dari Favorit?',
          style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: _textDark),
        ),
        content: Text(
          'Apakah Anda yakin ingin menghapus buku\n"${book.title}" dari Favorit?',
          style: GoogleFonts.poppins(fontSize: 13, color: _textMid),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal', style: GoogleFonts.poppins(color: _textLight, fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _redBadge,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              _removeItem(index);
            },
            child: Text(
              'Hapus',
              style: GoogleFonts.poppins(color: _white, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  void _removeItem(int index) {
    if (index < 0 || index >= _wishlistItems.length) return;
    final book = _wishlistItems[index];
    setState(() {
      _wishlistItems.removeAt(index);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${book.title}" dihapus dari Favorit'),
        action: SnackBarAction(
          label: 'Batal',
          textColor: Colors.pinkAccent,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            if (index >= 0 && index <= _wishlistItems.length) {
              setState(() {
                _wishlistItems.insert(index, book);
              });
            }
          },
        ),
      ),
    );
  }
  String _selectedSort = 'Abjad A-Z';
  final List<String> _sortOptions = ['Abjad A-Z', 'Abjad Z-A', 'Rating', 'Tahun'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildCurvedHeader(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      margin: EdgeInsets.fromLTRB(16, top + 10, 16, 8),
      decoration: BoxDecoration(
        color: _navy,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Favorit',
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgGrey,
      body: Column(
        children: [
          _buildCurvedHeader(context),
          _buildSearchAndFilterBar(),
          const SizedBox(height: 12),
          Expanded(
            child: _wishlistItems.isEmpty ? _buildEmptyState() : _buildWishlistList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilterBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: _white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFDCDFE6), width: 1.2),
        ),
        child: Row(
          children: [
            const SizedBox(width: 16),
            const Icon(Icons.search_rounded, color: _textLight, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(
                  hintText: 'Cari judul, penulis, atau kategori...',
                  hintStyle: GoogleFonts.poppins(color: _textLight, fontSize: 12.5),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  fillColor: Colors.transparent,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                setState(() => _selectedSort = value);
              },
              itemBuilder: (context) {
                return _sortOptions.map((opt) {
                  return PopupMenuItem<String>(
                    value: opt,
                    child: Text(opt, style: GoogleFonts.poppins(fontSize: 13)),
                  );
                }).toList();
              },
              icon: const Icon(Icons.tune_rounded, color: _navy, size: 20),
            ),
            const SizedBox(width: 6),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.favorite_border_rounded,
              size: 80,
              color: AppColors.textLight.withValues(alpha: 0.5),
            ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
            const SizedBox(height: 16),
            const Text(
              'Wishlist Kosong',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Jelajahi perpustakaan dan tambahkan buku favoritmu ke sini untuk dibaca nanti.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.search),
              child: const Text('Cari Buku'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWishlistList() {
    var filtered = _wishlistItems
        .where((b) =>
            b.title.toString().toLowerCase().contains(_searchQuery.toString().toLowerCase()) ||
            b.author.toString().toLowerCase().contains(_searchQuery.toString().toLowerCase()) ||
            b.genre.toString().toLowerCase().contains(_searchQuery.toString().toLowerCase()))
        .toList();

    if (_selectedSort == 'Abjad A-Z') {
      filtered.sort((a, b) => a.title.compareTo(b.title));
    } else if (_selectedSort == 'Abjad Z-A') {
      filtered.sort((a, b) => b.title.compareTo(a.title));
    } else if (_selectedSort == 'Rating') {
      filtered.sort((a, b) => b.rating.compareTo(a.rating));
    } else if (_selectedSort == 'Tahun') {
      filtered.sort((a, b) => b.year.compareTo(a.year));
    }

    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off_rounded, size: 48, color: _textLight),
            const SizedBox(height: 12),
            Text(
              'Buku tidak ditemukan',
              style: GoogleFonts.poppins(color: _textMid, fontSize: 13),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      physics: const BouncingScrollPhysics(),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final book = filtered[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: _white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: _navy.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Cover image section
                Container(
                  width: 62,
                  height: 84,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      'assets/homee.jpg',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          decoration: const BoxDecoration(
                            color: _navyLight,
                          ),
                          child: const Center(
                            child: Icon(Icons.menu_book_rounded, color: _white, size: 24),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                // Book details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.title,
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: _textDark,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        book.author,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: _textMid,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.bookmark_outline_rounded, size: 12, color: _textLight),
                          const SizedBox(width: 4),
                          Text(book.genre, style: GoogleFonts.poppins(fontSize: 10, color: _textMid)),
                          const SizedBox(width: 16),
                          const Icon(Icons.check_circle_outline_rounded, size: 12, color: _greenOk),
                          const SizedBox(width: 4),
                          Text(book.isAvailable ? 'Tersedia' : 'Dipinjam',
                              style: GoogleFonts.poppins(fontSize: 10, color: book.isAvailable ? _greenOk : _redBadge)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        book.synopsis,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: _textMid,
                          height: 1.45,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                // Right buttons
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: () => _confirmDelete(book, _wishlistItems.indexOf(book)),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: _cardGrey,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.bookmark_rounded, color: _navy, size: 18),
                      ),
                    ),
                    const SizedBox(height: 20),
                    GestureDetector(
                      onTap: () => _showBorrowConfirmation(book.title),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: _navyDark,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Pinjam',
                          style: GoogleFonts.poppins(
                            color: _white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showBorrowConfirmation(String title) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Konfirmasi Peminjaman',
          style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: _textDark),
        ),
        content: Text(
          'Apakah Anda yakin ingin meminjam buku\n"$title"?',
          style: GoogleFonts.poppins(fontSize: 13, color: _textMid),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal', style: GoogleFonts.poppins(color: _textLight)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _navy,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: _greenOk,
                  content: Text(
                    '✅ Peminjaman "$title" berhasil diajukan!',
                    style: GoogleFonts.poppins(color: _white, fontWeight: FontWeight.w600),
                  ),
                ),
              );
            },
            child: Text(
              'Ya, Pinjam',
              style: GoogleFonts.poppins(color: _white, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
