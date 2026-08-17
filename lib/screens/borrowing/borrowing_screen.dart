import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert';
import '../../core/services/api_service.dart';
import '../../models/book_model.dart';

// ─── Colour palette (navy theme) ─────────────────────────────────────────────
const _navy       = Color(0xFF1A2B5E);
const _navyDark   = Color(0xFF0F1C3F); // dark solid navy for buttons/filters
const _white      = Color(0xFFFFFFFF);
const _bgGrey     = Color(0xFFF4F6FB);
const _cardGrey   = Color(0xFFECF0F8);
const _textDark   = Color(0xFF0E1B40);
const _textMid    = Color(0xFF4A5679);
const _textLight  = Color(0xFF9BA4BE);
const _redBadge   = Color(0xFFE53935);
const _greenOk    = Color(0xFF27AE60);
const _blueTag    = Color(0xFFE3F2FD);
const _blueText   = Color(0xFF1E88E5);

class BorrowingScreen extends StatefulWidget {
  const BorrowingScreen({super.key});

  @override
  State<BorrowingScreen> createState() => _BorrowingScreenState();
}

class _BorrowingScreenState extends State<BorrowingScreen> {
  String _selectedTab = 'Semua Buku';
  String _selectedCategory = 'Semua';
  String _selectedSort = 'Abjad A-Z';
  String _searchQuery = '';
  final _searchController = TextEditingController();
  List<BookModel> _allBooks = [];
  bool _isLoading = false;

  final List<String> _tabs = ['Semua Buku', 'Tersedia', 'Populer', 'Kategori'];
  final List<String> _categories = ['Semua', 'Fiksi', 'Sains', 'Sejarah', 'Self-Help', 'Sci-Fi', 'Filsafat'];
  final List<String> _sortOptions = ['Abjad A-Z', 'Abjad Z-A', 'Rating', 'Tahun'];

  @override
  void initState() {
    super.initState();
    _fetchBooks();
  }

  Future<void> _fetchBooks() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.get('/books');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _allBooks = data.map((json) => BookModel.fromJson(json)).toList();
        });
      }
    } catch (e) {
      debugPrint('Error fetching books: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  List<BookModel> get _filteredBooks {
    var list = _allBooks.toList();

    // 1. Search Query Filter
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((b) =>
          b.title.toLowerCase().contains(q) ||
          b.author.toLowerCase().contains(q) ||
          b.genre.toLowerCase().contains(q)).toList();
    }

    // 2. Tab Filter
    if (_selectedTab == 'Tersedia') {
      list = list.where((b) => b.isAvailable).toList();
    } else if (_selectedTab == 'Populer') {
      // Populer represents high-rated books
      list = list.where((b) => b.rating >= 4.7).toList();
    } else if (_selectedTab == 'Kategori') {
      if (_selectedCategory != 'Semua') {
        list = list.where((b) => b.genre.toLowerCase() == _selectedCategory.toLowerCase()).toList();
      }
    }

    // 3. Sorting Filter
    if (_selectedSort == 'Abjad A-Z') {
      list.sort((a, b) => a.title.compareTo(b.title));
    } else if (_selectedSort == 'Abjad Z-A') {
      list.sort((a, b) => b.title.compareTo(a.title));
    } else if (_selectedSort == 'Rating') {
      list.sort((a, b) => b.rating.compareTo(a.rating));
    } else if (_selectedSort == 'Tahun') {
      list.sort((a, b) => b.year.compareTo(a.year));
    }

    return list;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgGrey,
      body: _isLoading && _allBooks.isEmpty
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(_navy),
              ),
            )
          : RefreshIndicator(
              onRefresh: _fetchBooks,
              color: _navy,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                slivers: [
                  SliverToBoxAdapter(child: _buildCurvedHeader(context)),
                  SliverToBoxAdapter(child: _buildSearchAndFilterBar()),
                  SliverToBoxAdapter(child: _buildHeroBanner()),
                  SliverToBoxAdapter(child: _buildTabsRow()),
                  if (_selectedTab == 'Kategori')
                    SliverToBoxAdapter(child: _buildCategorySubRow()),
                  SliverToBoxAdapter(child: _buildResultsHeader()),
                  _buildBooksList(),
                  const SliverToBoxAdapter(child: SizedBox(height: 32)),
                ],
              ),
            ),
    );
  }

  // ─── Header ──────────────────────────────────────────────────────────────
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
            icon: const Icon(Icons.arrow_back, color: _white, size: 24),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Peminjaman Buku',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: _white,
              ),
            ),
          ),
        ],
      ).animate().fadeIn(duration: 450.ms).slideY(begin: -0.05),
    );
  }

  // ─── Search and Filter Bar ───────────────────────────────────────────────
  Widget _buildSearchAndFilterBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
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
                  hintText: 'Cari judul buku, penulis, atau genre...',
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

  // ─── Hero Banner ─────────────────────────────────────────────────────────
  Widget _buildHeroBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      height: 140,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0F1C3F),
            Color(0xFF1A2B5E),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A2B5E).withValues(alpha: 0.15),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background decorative circle
          Positioned(
            top: -20,
            left: -20,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _white.withValues(alpha: 0.04),
              ),
            ),
          ),
          // Blended illustration image on the right side
          Positioned(
            right: 0,
            bottom: 0,
            top: 0,
            width: 145,
            child: ClipRRect(
              borderRadius: const BorderRadius.horizontal(
                  right: Radius.circular(20)),
              child: ShaderMask(
                shaderCallback: (rect) {
                  return const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Colors.transparent, Colors.white],
                    stops: [0.0, 0.4],
                  ).createShader(rect);
                },
                blendMode: BlendMode.dstIn,
                child: Image.asset(
                  'assets/homee.jpg',
                  fit: BoxFit.cover,
                  alignment: Alignment.centerLeft,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: _white.withValues(alpha: 0.05),
                      child: const Icon(Icons.image_not_supported_rounded,
                          color: Colors.white30, size: 30),
                    );
                  },
                ),
              ),
            ),
          ),
          // Text content on the left side
          Positioned(
            left: 20,
            top: 16,
            right: 140,
            bottom: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'LAYANAN PERPUSTAKAAN',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: _white.withValues(alpha: 0.6),
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Eksplorasi Koleksi',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Cari buku referensi terbaikmu dan lakukan peminjaman secara instan di sini.',
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    color: _white.withValues(alpha: 0.8),
                    height: 1.35,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05);
  }

  // ─── Tabs selector ───────────────────────────────────────────────────────
  Widget _buildTabsRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: _tabs.map((tab) {
          final isSelected = _selectedTab == tab;
          return GestureDetector(
            onTap: () => setState(() => _selectedTab = tab),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? _navy : _white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: isSelected ? _navy : _cardGrey),
              ),
              child: Text(
                tab,
                style: GoogleFonts.poppins(
                  color: isSelected ? _white : _textMid,
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // Sub-row for category selection (when tab "Kategori" is selected)
  Widget _buildCategorySubRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Row(
        children: _categories.map((cat) {
          final isSelected = _selectedCategory == cat;
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = cat),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF8E99F3).withValues(alpha: 0.15) : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? const Color(0xFF8E99F3) : Colors.transparent,
                  width: 1.2,
                ),
              ),
              child: Text(
                cat,
                style: GoogleFonts.poppins(
                  color: isSelected ? const Color(0xFF8E99F3) : _textMid,
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    ).animate().fadeIn(duration: 300.ms);
  }

  // ─── Results Header ──────────────────────────────────────────────────────
  Widget _buildResultsHeader() {
    final filteredCount = _filteredBooks.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hasil Pencarian',
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: _textDark,
                ),
              ),
              Text(
                'Menampilkan $filteredCount buku',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: _textLight,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Books List ──────────────────────────────────────────────────────────
  Widget _buildBooksList() {
    final filtered = _filteredBooks;

    if (filtered.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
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
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final book = filtered[index];
            final Color coverColor = Color(int.parse('FF${book.coverColor}', radix: 16));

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
                    Stack(
                      children: [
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
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [coverColor, coverColor.withValues(alpha: 0.6)],
                                    ),
                                  ),
                                  child: const Center(
                                    child: Icon(Icons.menu_book_rounded, color: _white, size: 24),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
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
                              fontSize: 13,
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
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: _blueTag,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              book.genre,
                              style: GoogleFonts.poppins(
                                color: _blueText,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tahun Terbit: ${book.year}',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: _textLight,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            book.synopsis,
                            style: GoogleFonts.poppins(
                              fontSize: 9.5,
                              color: _textMid,
                              height: 1.45,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Right status and buttons
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: book.isAvailable
                                ? _greenOk.withValues(alpha: 0.10)
                                : _redBadge.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                book.isAvailable
                                    ? Icons.check_circle_outline_rounded
                                    : Icons.remove_circle_outline_rounded,
                                size: 11,
                                color: book.isAvailable ? _greenOk : _redBadge,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                book.isAvailable ? 'Tersedia' : 'Kosong',
                                style: GoogleFonts.poppins(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: book.isAvailable ? _greenOk : _redBadge,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(Icons.star_rounded, size: 13, color: Colors.amber),
                            const SizedBox(width: 3),
                            Text(
                              book.rating.toString(),
                              style: GoogleFonts.poppins(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: _textDark,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        GestureDetector(
                          onTap: book.isAvailable ? () => _showBorrowConfirmation(book) : null,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: book.isAvailable ? _navyDark : _textLight,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  'Pinjam Buku',
                                  style: GoogleFonts.poppins(
                                    color: _white,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.chevron_right_rounded, size: 14, color: _white),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ).animate(delay: (index * 50).ms).fadeIn(duration: 400.ms).slideY(begin: 0.08);
          },
          childCount: filtered.length,
        ),
      ),
    );
  }

  void _showBorrowConfirmation(BookModel book) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Konfirmasi Peminjaman',
          style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: _textDark),
        ),
        content: Text(
          'Apakah Anda yakin ingin meminjam buku\n"${book.title}"?',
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
              _borrowBook(book);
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

  Future<void> _borrowBook(BookModel book) async {
    setState(() => _isLoading = true);
    try {
      final now = DateTime.now();
      final dueDate = now.add(const Duration(days: 7));
      final response = await ApiService.post('/peminjaman', {
        'id_buku': book.id,
        'tgl_pinjam': now.toIso8601String(),
        'tgl_jatuh_tempo': dueDate.toIso8601String(),
      });

      if (response.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: _greenOk,
              content: Text(
                '✅ Peminjaman "${book.title}" berhasil diajukan!',
                style: GoogleFonts.poppins(color: _white, fontWeight: FontWeight.w600),
              ),
            ),
          );
        }
        _fetchBooks();
      } else {
        final data = jsonDecode(response.body);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: _redBadge,
              content: Text(data['message'] ?? 'Gagal meminjam buku.'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: _redBadge,
            content: Text('Terjadi kesalahan koneksi saat meminjam.'),
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }
}
