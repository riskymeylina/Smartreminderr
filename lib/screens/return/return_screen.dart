import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert';
import '../../core/services/api_service.dart';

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

class ReturnScreen extends StatefulWidget {
  const ReturnScreen({super.key});

  @override
  State<ReturnScreen> createState() => _ReturnScreenState();
}

class _ReturnScreenState extends State<ReturnScreen> {
  String _selectedTab = 'Semua Buku';
  String _selectedSort = 'Tenggat Terdekat';
  String _searchQuery = '';
  final _searchController = TextEditingController();
  List<dynamic> _borrowings = [];
  bool _isLoading = false;

  final List<String> _tabs = ['Semua Buku', 'Terlambat', 'Akan Jatuh Tempo', 'Dikembalikan'];
  final List<String> _sortOptions = ['Tenggat Terdekat', 'Tenggat Terjauh', 'Abjad A-Z', 'Abjad Z-A'];

  DateTime _safeParseDate(dynamic val) {
    if (val == null) return DateTime.now();
    try {
      return DateTime.parse(val.toString());
    } catch (_) {
      return DateTime.now();
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchBorrowings();
  }

  Future<void> _fetchBorrowings() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.get('/peminjaman');
      if (response.statusCode == 200) {
        setState(() {
          _borrowings = jsonDecode(response.body);
        });
      }
    } catch (e) {
      debugPrint('Error loading borrowings: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  List<dynamic> get _filteredBorrowings {
    var list = _borrowings.toList();

    // 1. Search Query Filter
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((item) {
        final b = item['buku'] ?? {};
        final title = (b['title'] ?? '').toString().toLowerCase();
        final author = (b['author'] ?? '').toString().toLowerCase();
        return title.contains(q) || author.contains(q);
      }).toList();
    }

    // 2. Tab Filter
    final now = DateTime.now();
    if (_selectedTab == 'Terlambat') {
      list = list.where((item) {
        final status = (item['status'] ?? '').toString().toLowerCase();
        if (status == 'terlambat') return true;
        if (status == 'dipinjam') {
          final due = _safeParseDate(item['tgl_jatuh_tempo']);
          return now.isAfter(due);
        }
        return false;
      }).toList();
    } else if (_selectedTab == 'Akan Jatuh Tempo') {
      list = list.where((item) {
        final status = (item['status'] ?? '').toString().toLowerCase();
        if (status == 'dipinjam') {
          final due = _safeParseDate(item['tgl_jatuh_tempo']);
          final diff = due.difference(now).inDays;
          return diff >= 0 && diff <= 3;
        }
        return false;
      }).toList();
    } else if (_selectedTab == 'Dikembalikan') {
      list = list.where((item) => (item['status'] ?? '').toString().toLowerCase() == 'dikembalikan').toList();
    } else {
      // Semua Buku tab should show active borrowings (not yet returned)
      list = list.where((item) => (item['status'] ?? '').toString().toLowerCase() != 'dikembalikan').toList();
    }

    // 3. Sorting Filter
    if (_selectedSort == 'Tenggat Terdekat') {
      list.sort((a, b) {
        final da = _safeParseDate(a['tgl_jatuh_tempo']);
        final db = _safeParseDate(b['tgl_jatuh_tempo']);
        return da.compareTo(db);
      });
    } else if (_selectedSort == 'Tenggat Terjauh') {
      list.sort((a, b) {
        final da = _safeParseDate(a['tgl_jatuh_tempo']);
        final db = _safeParseDate(b['tgl_jatuh_tempo']);
        return db.compareTo(da);
      });
    } else if (_selectedSort == 'Abjad A-Z') {
      list.sort((a, b) {
        final ta = ((a['buku'] ?? {})['title'] ?? '').toString();
        final tb = ((b['buku'] ?? {})['title'] ?? '').toString();
        return ta.compareTo(tb);
      });
    } else if (_selectedSort == 'Abjad Z-A') {
      list.sort((a, b) {
        final ta = ((a['buku'] ?? {})['title'] ?? '').toString();
        final tb = ((b['buku'] ?? {})['title'] ?? '').toString();
        return tb.compareTo(ta);
      });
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
      body: _isLoading && _borrowings.isEmpty
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(_navy),
              ),
            )
          : RefreshIndicator(
              onRefresh: _fetchBorrowings,
              color: _navy,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                slivers: [
                  SliverToBoxAdapter(child: _buildCurvedHeader(context)),
                  SliverToBoxAdapter(child: _buildSearchAndFilterBar()),
                  SliverToBoxAdapter(child: _buildHeroBanner()),
                  SliverToBoxAdapter(child: _buildTabsRow()),
                  SliverToBoxAdapter(child: _buildResultsHeader()),
                  _buildBooksList(),
                  const SliverToBoxAdapter(child: SizedBox(height: 32)),
                ],
              ),
            ),
    );
  }

  // ─── Floating Curved Header ──────────────────────────────────────────────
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Pengembalian Buku',
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: _white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ).animate().fadeIn(duration: 450.ms).slideY(begin: -0.05),
    );
  }

  Widget _buildSearchAndFilterBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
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
                  hintText: 'Cari judul buku, penulis, atau ISBN...',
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
                  'Pengembalian Buku',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Pantau jatuh tempo peminjaman dan selesaikan pengembalian buku Anda dengan mudah.',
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

  Widget _buildResultsHeader() {
    final count = _filteredBorrowings.length;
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
                'Menampilkan $count buku',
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
    final filtered = _filteredBorrowings;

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
            final item = filtered[index];
            final b = item['buku'] ?? {};
            final title = b['title'] ?? 'Tanpa Judul';
            final author = b['author'] ?? 'Anonim';
            final tag = b['genre'] ?? 'Buku';
            final isbn = 'Tahun Terbit: ${b['year'] ?? 2000}';
            final coverColorHex = b['coverColor'] ?? '1A237E';
            final Color coverColor = Color(int.parse('FF$coverColorHex', radix: 16));

            final due = _safeParseDate(item['tgl_jatuh_tempo']);
            final borrowDate = _safeParseDate(item['tgl_pinjam']);
            final now = DateTime.now();

            final statusStr = (item['status'] ?? '').toString().toLowerCase();
            final bool isReturned = statusStr == 'dikembalikan';
            final bool isOverdue = statusStr == 'terlambat' || (statusStr == 'dipinjam' && now.isAfter(due));

            int fine = 0;
            if (isOverdue) {
              fine = now.difference(due).inDays * 2000;
              if (fine <= 0) fine = 2000; // Minimum fine if overdue
            }

            final String overdueText = isReturned
                ? 'Dikembalikan'
                : (isOverdue ? 'Terlambat ${now.difference(due).inDays} hari' : 'Aktif');

            final Color statusColor = isReturned
                ? _greenOk
                : (isOverdue ? _redBadge : _navy);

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
                            title,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: _textDark,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            author,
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
                              tag,
                              style: GoogleFonts.poppins(
                                color: _blueText,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isbn,
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: _textLight,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.calendar_today_outlined, size: 12, color: _textLight),
                                        const SizedBox(width: 4),
                                        Text('Jatuh Tempo', style: GoogleFonts.poppins(fontSize: 9.5, color: _textLight)),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(_fmt(due), style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: _textDark)),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.access_time_rounded, size: 12, color: _textLight),
                                        const SizedBox(width: 4),
                                        Text('Denda', style: GoogleFonts.poppins(fontSize: 9.5, color: _textLight)),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      fine > 0 ? 'Rp ${fine.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}' : 'Rp 0',
                                      style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: fine > 0 ? _redBadge : _greenOk,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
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
                            color: statusColor.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(isOverdue ? Icons.error_outline : Icons.check_circle_outline, size: 11, color: statusColor),
                              const SizedBox(width: 4),
                              Text(
                                overdueText,
                                style: GoogleFonts.poppins(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: statusColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_outlined, size: 12, color: _textLight),
                            const SizedBox(width: 4),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Tanggal Pinjam', style: GoogleFonts.poppins(fontSize: 8.5, color: _textLight)),
                                Text(
                                  _fmt(borrowDate),
                                  style: GoogleFonts.poppins(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: _textDark,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        GestureDetector(
                          onTap: isReturned ? null : () => _showReturnConfirmation(item),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: isReturned ? _textLight : _navyDark,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  isReturned ? 'Selesai' : 'Kembalikan Buku',
                                  style: GoogleFonts.poppins(
                                    color: _white,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                if (!isReturned) const Icon(Icons.chevron_right_rounded, size: 14, color: _white),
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

  String _fmt(DateTime d) =>
      '${d.day} ${_months[d.month - 1]} ${d.year}';

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
  ];

  void _showReturnConfirmation(dynamic item) {
    final title = (item['buku'] ?? {})['title'] ?? 'Buku';
    final id = item['id_peminjaman'].toString();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Konfirmasi Pengembalian',
          style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: _textDark),
        ),
        content: Text(
          'Apakah Anda yakin ingin mengembalikan buku\n"$title"?',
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
              _returnBook(id, title);
            },
            child: Text(
              'Ya, Kembalikan',
              style: GoogleFonts.poppins(color: _white, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _returnBook(String id, String title) async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.put('/peminjaman/$id/return', {});
      if (response.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: _greenOk,
              content: Text(
                '✅ Buku "$title" berhasil dikembalikan!',
                style: GoogleFonts.poppins(color: _white, fontWeight: FontWeight.w600),
              ),
            ),
          );
        }
        _fetchBorrowings();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: _redBadge,
              content: Text('Gagal memperbarui status pengembalian.'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: _redBadge,
            content: Text('Terjadi kesalahan koneksi saat pengembalian.'),
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }
}
