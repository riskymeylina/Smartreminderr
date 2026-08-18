import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert';
import '../../models/book_model.dart';
import '../../models/book_detail_arguments.dart';
import '../../core/services/api_service.dart';

// ─── Theme Colors ────────────────────────────────────────────────────────────
const _navy = Color(0xFF1A2B5E);
const _white = Color(0xFFFFFFFF);
const _bgGrey = Color(0xFFF4F6FB);
const _textDark = Color(0xFF0E1B40);
const _textMid = Color(0xFF4A5679);
const _textLight = Color(0xFF9BA4BE);
const _greenOk = Color(0xFF27AE60);
const _redBadge = Color(0xFFE53935);
const _amberBadge = Color(0xFFF59E0B);
const _blueTag = Color(0xFFE3F2FD);
const _blueText = Color(0xFF1E88E5);

class BookDetailScreen extends StatefulWidget {
  final BookModel? book;
  final BookDetailOrigin origin;
  final Map<String, dynamic>? borrowingData;

  const BookDetailScreen({
    super.key,
    this.book,
    this.origin = BookDetailOrigin.home,
    this.borrowingData,
  });

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  bool _synopsisExpanded = false;
  bool _isWishlisted = false;
  late BookModel _book;
  bool _isSubmitting = false;

  Color get _coverColor {
    try {
      return Color(int.parse('FF${_book.coverColor}', radix: 16));
    } catch (_) {
      return _navy;
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.book != null) {
      _book = widget.book!;
    } else if (widget.borrowingData != null && widget.borrowingData!['buku'] != null) {
      final b = widget.borrowingData!['buku'];
      _book = BookModel.fromJson(Map<String, dynamic>.from(b as Map));
    } else {
      _book = BookData.sampleBooks.first;
    }
  }

  DateTime _parseDate(dynamic val) {
    if (val == null) return DateTime.now();
    try {
      return DateTime.parse(val.toString());
    } catch (_) {
      return DateTime.now();
    }
  }

  String _formatDate(DateTime d) {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgGrey,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildSliverAppBar(),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoCard(),
                if (widget.origin != BookDetailOrigin.home && widget.borrowingData != null)
                  _buildBorrowingInfoCard(),
                _buildSynopsisCard(),
                _buildShelfLocationCard(),
                _buildContextActionButton(),
                const SizedBox(height: 36),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Sliver App Bar ────────────────────────────────────────────────────────
  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 290,
      pinned: true,
      backgroundColor: _coverColor,
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 20),
      ),
      actions: [
        IconButton(
          onPressed: () {
            setState(() => _isWishlisted = !_isWishlisted);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  _isWishlisted
                      ? 'Buku ditambahkan ke Wishlist'
                      : 'Buku dihapus dari Wishlist',
                  style: GoogleFonts.poppins(color: _white),
                ),
                backgroundColor: _navy,
                duration: const Duration(seconds: 1),
              ),
            );
          },
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Icon(
              _isWishlisted ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              key: ValueKey(_isWishlisted),
              color: _isWishlisted ? const Color(0xFFFF5252) : Colors.white,
              size: 24,
            ),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Hero(
          tag: 'book_cover_${_book.id}',
          child: _book.coverUrl.isNotEmpty
              ? Image.network(
                  _book.coverUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _buildCoverPlaceholder(),
                  loadingBuilder: (_, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return _buildCoverPlaceholder();
                  },
                )
              : _buildCoverPlaceholder(),
        ),
      ),
    );
  }

  Widget _buildCoverPlaceholder() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_coverColor, _coverColor.withValues(alpha: 0.75)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -30,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 50),
                const Icon(Icons.menu_book_rounded, color: Colors.white60, size: 54),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    _book.title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      shadows: const [Shadow(blurRadius: 8, color: Colors.black26)],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Main Info Card ────────────────────────────────────────────────────────
  Widget _buildInfoCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _navy.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title & Author
          Text(
            _book.title,
            style: GoogleFonts.poppins(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: _textDark,
              height: 1.3,
            ),
          ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.08),
          const SizedBox(height: 4),
          Text(
            'Penulis: ${_book.author}',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: _textMid,
              fontWeight: FontWeight.w500,
            ),
          ).animate(delay: 50.ms).fadeIn(duration: 400.ms),
          const SizedBox(height: 14),

          // Availability Badge & Rating
          Row(
            children: [
              _buildAvailabilityBadge(),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 16),
                    const SizedBox(width: 4),
                    Text(
                      _book.rating.toStringAsFixed(1),
                      style: GoogleFonts.poppins(
                        color: const Color(0xFFB45309),
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Color(0xFFEEF1F8), height: 1),
          const SizedBox(height: 14),

          // Detail chips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _infoChip(Icons.category_outlined, _book.genre),
              _infoChip(Icons.calendar_today_outlined, '${_book.year}'),
              _infoChip(Icons.auto_stories_outlined, '${_book.totalPages} halaman'),
              _infoChip(Icons.apartment_rounded, _book.publisher),
              _infoChip(Icons.shelves, _book.shelfLocation),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAvailabilityBadge() {
    final isAvail = _book.isAvailable;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isAvail
            ? _greenOk.withValues(alpha: 0.12)
            : _redBadge.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: isAvail ? _greenOk : _redBadge,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            isAvail ? 'Tersedia untuk Dipinjam' : 'Sedang Tidak Tersedia',
            style: GoogleFonts.poppins(
              color: isAvail ? _greenOk : _redBadge,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    if (label.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _bgGrey,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: _navy),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11.5,
              color: _textMid,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Borrowing Information Card (for Peminjaman & Pengembalian) ───────────
  Widget _buildBorrowingInfoCard() {
    final data = widget.borrowingData!;
    final borrowDate = _parseDate(data['tgl_pinjam']);
    final dueDate = _parseDate(data['tgl_jatuh_tempo']);
    final now = DateTime.now();
    final statusStr = (data['status'] ?? '').toString().toLowerCase();

    final bool isReturned = statusStr == 'dikembalikan';
    final bool isOverdue = statusStr == 'terlambat' || (statusStr == 'dipinjam' && now.isAfter(dueDate));

    int lateDays = 0;
    int fine = 0;
    if (isOverdue) {
      lateDays = now.difference(dueDate).inDays;
      if (lateDays <= 0) lateDays = 1;
      fine = lateDays * 2000;
    }

    final int daysLeft = dueDate.difference(now).inDays;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isOverdue ? _redBadge.withValues(alpha: 0.3) : const Color(0xFFE2E8F4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: _navy.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isOverdue
                      ? _redBadge.withValues(alpha: 0.12)
                      : _navy.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isOverdue ? Icons.warning_amber_rounded : Icons.assignment_outlined,
                  color: isOverdue ? _redBadge : _navy,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Informasi Peminjaman',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: _textDark,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isReturned
                      ? _greenOk.withValues(alpha: 0.12)
                      : (isOverdue ? _redBadge.withValues(alpha: 0.12) : _blueTag),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isReturned
                      ? 'Dikembalikan'
                      : (isOverdue ? 'Terlambat' : 'Sedang Dipinjam'),
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: isReturned
                        ? _greenOk
                        : (isOverdue ? _redBadge : _blueText),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Date rows
          _buildInfoRow('Tanggal Peminjaman', _formatDate(borrowDate), Icons.calendar_month_outlined),
          const SizedBox(height: 8),
          _buildInfoRow(
            'Batas Jatuh Tempo',
            _formatDate(dueDate),
            Icons.event_busy_outlined,
            isHighlight: isOverdue,
          ),

          if (!isReturned) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isOverdue
                    ? _redBadge.withValues(alpha: 0.08)
                    : (daysLeft <= 3 ? _amberBadge.withValues(alpha: 0.10) : _bgGrey),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    isOverdue
                        ? Icons.error_outline_rounded
                        : (daysLeft <= 3 ? Icons.access_time_filled_rounded : Icons.info_outline_rounded),
                    color: isOverdue ? _redBadge : (daysLeft <= 3 ? const Color(0xFFD97706) : _textMid),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isOverdue
                          ? 'Terlambat $lateDays hari (Estimasi Denda: Rp ${fine.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')})'
                          : (daysLeft <= 0
                              ? 'Jatuh tempo hari ini! Harap segera kembalikan.'
                              : 'Sisa waktu peminjaman: $daysLeft hari lagi.'),
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: isOverdue ? _redBadge : (daysLeft <= 3 ? const Color(0xFFD97706) : _textDark),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon, {bool isHighlight = false}) {
    return Row(
      children: [
        Icon(icon, size: 16, color: isHighlight ? _redBadge : _textLight),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.poppins(fontSize: 12, color: _textMid),
        ),
        const Spacer(),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: isHighlight ? _redBadge : _textDark,
          ),
        ),
      ],
    );
  }

  // ─── Shelf Location Card ─────────────────────────────────────────────────
  Widget _buildShelfLocationCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _navy.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _navy.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.place_rounded, color: _navy, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lokasi Rak Buku',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: _textLight,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  _book.shelfLocation.isNotEmpty ? _book.shelfLocation : 'Rak Utama',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _textDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Synopsis Card ───────────────────────────────────────────────────────
  Widget _buildSynopsisCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _navy.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sinopsis Buku',
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 10),
          AnimatedCrossFade(
            firstChild: Text(
              _book.synopsis.isNotEmpty ? _book.synopsis : 'Tidak ada sinopsis untuk buku ini.',
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                color: _textMid,
                height: 1.6,
              ),
            ),
            secondChild: Text(
              _book.synopsis.isNotEmpty ? _book.synopsis : 'Tidak ada sinopsis untuk buku ini.',
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                color: _textMid,
                height: 1.6,
              ),
            ),
            crossFadeState: _synopsisExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
          ),
          if (_book.synopsis.length > 150) ...[
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () => setState(() => _synopsisExpanded = !_synopsisExpanded),
              child: Text(
                _synopsisExpanded ? 'Tampilkan lebih sedikit ▲' : 'Baca selengkapnya ▼',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: _navy,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ─── Context-Specific Action Buttons ──────────────────────────────────────
  Widget _buildContextActionButton() {
    switch (widget.origin) {
      case BookDetailOrigin.home:
        return _buildHomeActionSection();
      case BookDetailOrigin.borrowing:
        return _buildBorrowingActionSection();
      case BookDetailOrigin.returnBook:
        return _buildReturnActionSection();
    }
  }

  // Context: Home (Show "Pinjam Sekarang" if available, NO Return button)
  Widget _buildHomeActionSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
      child: Column(
        children: [
          GestureDetector(
            onTap: _isSubmitting
                ? null
                : (_book.isAvailable ? () => _showBorrowConfirmationDialog() : null),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              height: 52,
              decoration: BoxDecoration(
                color: _book.isAvailable
                    ? (_isSubmitting ? _textLight : _navy)
                    : const Color(0xFFD5DBE8),
                borderRadius: BorderRadius.circular(14),
                boxShadow: _book.isAvailable && !_isSubmitting
                    ? [
                        BoxShadow(
                          color: _navy.withValues(alpha: 0.30),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ]
                    : [],
              ),
              child: Center(
                child: _isSubmitting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _book.isAvailable
                                ? Icons.library_add_rounded
                                : Icons.lock_clock_rounded,
                            color: _book.isAvailable ? Colors.white : _textMid,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _book.isAvailable ? 'Pinjam Sekarang' : 'Buku Sedang Dipinjam',
                            style: GoogleFonts.poppins(
                              color: _book.isAvailable ? Colors.white : _textMid,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
          if (_book.isAvailable)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Masa peminjaman standar: 7 hari kerja',
                style: GoogleFonts.poppins(fontSize: 11, color: _textLight),
              ),
            ),
        ],
      ),
    );
  }

  // Context: Peminjaman (Read-only, NO Pinjam and NO Return button)
  Widget _buildBorrowingActionSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFE8EEFC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFCAD8F8)),
        ),
        child: Row(
          children: [
            const Icon(Icons.info_rounded, color: _navy, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Buku ini sedang dalam masa peminjaman aktif Anda. Untuk pengembalian, silakan gunakan menu Pengembalian.',
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  color: _navy,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Context: Pengembalian (Show "Kembalikan Buku", NO Pinjam button)
  Widget _buildReturnActionSection() {
    final statusStr = (widget.borrowingData?['status'] ?? '').toString().toLowerCase();
    final bool isReturned = statusStr == 'dikembalikan';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
      child: GestureDetector(
        onTap: (_isSubmitting || isReturned) ? null : () => _showReturnConfirmationDialog(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          height: 52,
          decoration: BoxDecoration(
            color: isReturned
                ? const Color(0xFFD5DBE8)
                : (_isSubmitting ? _textLight : _navy),
            borderRadius: BorderRadius.circular(14),
            boxShadow: !isReturned && !_isSubmitting
                ? [
                    BoxShadow(
                      color: _navy.withValues(alpha: 0.30),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : [],
          ),
          child: Center(
            child: _isSubmitting
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isReturned ? Icons.check_circle_rounded : Icons.assignment_return_rounded,
                        color: isReturned ? _textMid : Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isReturned ? 'Buku Telah Dikembalikan' : 'Kembalikan Buku',
                        style: GoogleFonts.poppins(
                          color: isReturned ? _textMid : Colors.white,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  // ─── Borrow Action Execution ─────────────────────────────────────────────
  void _showBorrowConfirmationDialog() {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  color: _navy,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.library_add_rounded, color: _white, size: 28),
              ),
              const SizedBox(height: 18),
              Text(
                'Konfirmasi Peminjaman',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 10),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: GoogleFonts.poppins(fontSize: 13, color: _textMid, height: 1.5),
                  children: [
                    const TextSpan(text: 'Anda akan meminjam buku\n'),
                    TextSpan(
                      text: '"${_book.title}"',
                      style: const TextStyle(fontWeight: FontWeight.w700, color: _navy),
                    ),
                    const TextSpan(text: ' untuk durasi 7 hari.'),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFD5DBE8)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () => Navigator.pop(ctx),
                      child: Text('Batal', style: GoogleFonts.poppins(color: _textMid, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _navy,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        _executeBorrowBook();
                      },
                      child: Text('Ya, Pinjam', style: GoogleFonts.poppins(color: _white, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _executeBorrowBook() async {
    setState(() => _isSubmitting = true);
    try {
      final now = DateTime.now();
      final dueDate = now.add(const Duration(days: 7));

      final response = await ApiService.post('/peminjaman', {
        'id_buku': _book.id,
        'tgl_pinjam': now.toIso8601String(),
        'tgl_jatuh_tempo': dueDate.toIso8601String(),
      });

      if (response.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Buku "${_book.title}" berhasil dipinjam!',
                style: GoogleFonts.poppins(color: _white, fontWeight: FontWeight.w600),
              ),
              backgroundColor: _greenOk,
            ),
          );

          setState(() {
            _book = _book.copyWith(isAvailable: false);
          });

          // Return true so caller knows to reload
          Navigator.pop(context, true);
        }
      } else {
        final error = jsonDecode(response.body);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                error['message'] ?? 'Gagal meminjam buku.',
                style: GoogleFonts.poppins(color: _white),
              ),
              backgroundColor: _redBadge,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error executing borrow: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Terjadi kesalahan koneksi saat meminjam buku.',
              style: GoogleFonts.poppins(color: _white),
            ),
            backgroundColor: _redBadge,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  // ─── Return Action Execution ─────────────────────────────────────────────
  void _showReturnConfirmationDialog() {
    final borrowId = widget.borrowingData?['id_peminjaman']?.toString() ?? '';
    if (borrowId.isEmpty) return;

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  color: _navy,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.assignment_return_rounded, color: _white, size: 28),
              ),
              const SizedBox(height: 18),
              Text(
                'Konfirmasi Pengembalian',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 10),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: GoogleFonts.poppins(fontSize: 13, color: _textMid, height: 1.5),
                  children: [
                    const TextSpan(text: 'Apakah Anda yakin ingin mengembalikan buku\n'),
                    TextSpan(
                      text: '"${_book.title}"',
                      style: const TextStyle(fontWeight: FontWeight.w700, color: _navy),
                    ),
                    const TextSpan(text: '?'),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFD5DBE8)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () => Navigator.pop(ctx),
                      child: Text('Batal', style: GoogleFonts.poppins(color: _textMid, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _navy,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        _executeReturnBook(borrowId);
                      },
                      child: Text('Ya, Kembalikan', style: GoogleFonts.poppins(color: _white, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _executeReturnBook(String borrowId) async {
    setState(() => _isSubmitting = true);
    try {
      final response = await ApiService.put('/peminjaman/$borrowId/return', {});

      if (response.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Buku "${_book.title}" berhasil dikembalikan!',
                style: GoogleFonts.poppins(color: _white, fontWeight: FontWeight.w600),
              ),
              backgroundColor: _greenOk,
            ),
          );

          // Return true so caller knows to reload
          Navigator.pop(context, true);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Gagal memperbarui status pengembalian.',
                style: GoogleFonts.poppins(color: _white),
              ),
              backgroundColor: _redBadge,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error executing return: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Terjadi kesalahan koneksi saat pengembalian.',
              style: GoogleFonts.poppins(color: _white),
            ),
            backgroundColor: _redBadge,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
}
