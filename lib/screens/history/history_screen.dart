import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

// ─── Colour palette (navy theme consistency) ─────────────────────────────────
const _navy       = Color(0xFF1A2B5E);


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

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _selectedTab = 'Semua';
  String _searchQuery = '';
  final _searchController = TextEditingController();

  final List<String> _tabs = ['Semua', 'Dikembalikan', 'Terlambat'];

  final List<Map<String, dynamic>> _historyData = [
    {
      'title': 'Bumi Manusia',
      'author': 'Pramoedya Ananta Toer',
      'tag': 'Sejarah',
      'borrowDate': DateTime(2026, 1, 12),
      'returnDate': DateTime(2026, 1, 26),
      'status': 'Dikembalikan',
      'overdueDays': 0,
      'isOverdue': false,
      'fine': 0,
      'coverGrad': [Color(0xFF7B1FA2), Color(0xFF4A148C)],
    },
    {
      'title': 'Sapiens',
      'author': 'Yuval Noah Harari',
      'tag': 'Sains',
      'borrowDate': DateTime(2025, 12, 25),
      'returnDate': DateTime(2026, 1, 10),
      'status': 'Terlambat',
      'overdueDays': 2,
      'isOverdue': true,
      'fine': 4000,
      'coverGrad': [Color(0xFFE91E8C), Color(0xFF880E4F)],
    },
    {
      'title': 'Atomic Habits',
      'author': 'James Clear',
      'tag': 'Self-Help',
      'borrowDate': DateTime(2025, 12, 1),
      'returnDate': DateTime(2025, 12, 15),
      'status': 'Dikembalikan',
      'overdueDays': 0,
      'isOverdue': false,
      'fine': 0,
      'coverGrad': [Color(0xFF283593), Color(0xFF1565C0)],
    },
    {
      'title': 'Laskar Pelangi',
      'author': 'Andrea Hirata',
      'tag': 'Fiksi',
      'borrowDate': DateTime(2025, 11, 10),
      'returnDate': DateTime(2025, 11, 24),
      'status': 'Dikembalikan',
      'overdueDays': 0,
      'isOverdue': false,
      'fine': 0,
      'coverGrad': [Color(0xFF1A237E), Color(0xFF283593)],
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgGrey,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _buildCurvedHeader(context)),
          SliverToBoxAdapter(child: _buildSearchAndFilterBar()),
          SliverToBoxAdapter(child: _buildTabsRow()),
          SliverToBoxAdapter(child: _buildResultsHeader()),
          _buildHistoryList(),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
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
                  'Riwayat Peminjaman',
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: _white,
                  ),
                ),
                Text(
                  'Daftar buku yang telah dikembalikan',
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    color: _white.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ).animate().fadeIn(duration: 450.ms).slideY(begin: -0.05),
    );
  }

  // ─── Search and Filter Bar ───────────────────────────────────────────────
  Widget _buildSearchAndFilterBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: _white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: _navy.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(
                  hintText: 'Cari riwayat pinjam...',
                  hintStyle: GoogleFonts.poppins(color: _textLight, fontSize: 12.5),
                  prefixIcon: const Icon(Icons.search_rounded, color: _textLight, size: 20),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 11),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: _white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _cardGrey),
            ),
            child: Row(
              children: [
                const Icon(Icons.tune_rounded, color: _textDark, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Filter',
                  style: GoogleFonts.poppins(
                    color: _textDark,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.keyboard_arrow_down_rounded, color: _textDark, size: 16),
              ],
            ),
          ),
        ],
      ),
    );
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

  // ─── Results Header ──────────────────────────────────────────────────────
  Widget _buildResultsHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Semua Transaksi',
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: _textDark,
            ),
          ),
          Row(
            children: [
              Text(
                'Urutan',
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  color: _textMid,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.swap_vert_rounded, color: _textMid, size: 18),
            ],
          ),
        ],
      ),
    );
  }

  // ─── History List ────────────────────────────────────────────────────────
  Widget _buildHistoryList() {
    final filtered = _historyData
        .where((item) =>
            (_selectedTab == 'Semua' || item['status'] == _selectedTab) &&
            (item['title'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
                item['author'].toString().toLowerCase().contains(_searchQuery.toLowerCase())))
        .toList();

    if (filtered.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.history_toggle_off_rounded, size: 48, color: _textLight),
              const SizedBox(height: 12),
              Text(
                'Tidak ada riwayat ditemukan',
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
            final title = item['title'] as String;
            final author = item['author'] as String;
            final tag = item['tag'] as String;
            final borrowDate = item['borrowDate'] as DateTime;
            final returnDate = item['returnDate'] as DateTime;
            final status = item['status'] as String;
            final isOverdue = item['isOverdue'] as bool;
            final fine = item['fine'] as int;
            final coverColors = item['coverGrad'] as List<Color>;
            final statusColor = isOverdue ? _redBadge : _greenOk;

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
                    // Cover image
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
                                  colors: coverColors,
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
                    const SizedBox(width: 14),
                    // Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: GoogleFonts.poppins(
                              fontSize: 13.5,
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
                                        Text('Tanggal Pinjam', style: GoogleFonts.poppins(fontSize: 9.5, color: _textLight)),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(_fmt(borrowDate), style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: _textDark)),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.calendar_today_outlined, size: 12, color: _textLight),
                                        const SizedBox(width: 4),
                                        Text('Tanggal Kembali', style: GoogleFonts.poppins(fontSize: 9.5, color: _textLight)),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(_fmt(returnDate), style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: _textDark)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Right status and details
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
                                status,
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
                        if (fine > 0) ...[
                          Row(
                            children: [
                              const Icon(Icons.access_time_rounded, size: 13, color: _textLight),
                              const SizedBox(width: 4),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Denda Terbayar', style: GoogleFonts.poppins(fontSize: 9, color: _textLight)),
                                  Text(
                                    'Rp $fine',
                                    style: GoogleFonts.poppins(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: _redBadge,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                        ],
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: _cardGrey,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Selesai',
                            style: GoogleFonts.poppins(
                              color: _textMid,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ).animate(delay: (index * 90).ms).fadeIn(duration: 400.ms).slideY(begin: 0.08);
          },
          childCount: filtered.length,
        ),
      ),
    );
  }

  String _fmt(DateTime d) =>
      '${d.day} ${_months[d.month - 1]} ${d.year}';

  static const _months = [
    'Mei','Jun','Jul','Agu','Sep','Okt','Nov','Des','Jan','Feb','Mar','Apr'
  ];
}
