import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/notification_model.dart';

import 'dart:convert';
import '../../core/services/api_service.dart';

// ─── Colour palette (navy theme consistency) ─────────────────────────────────
const _navy       = Color(0xFF1A2B5E);

const _white      = Color(0xFFFFFFFF);
const _bgGrey     = Color(0xFFF4F6FB);
const _cardGrey   = Color(0xFFECF0F8);
const _textDark   = Color(0xFF0E1B40);
const _textMid    = Color(0xFF4A5679);
const _textLight  = Color(0xFF9BA4BE);
const _redBadge   = Color(0xFFE53935);

const _blueTag    = Color(0xFFE3F2FD);
const _blueText   = Color(0xFF1E88E5);
const _orangeTag  = Color(0xFFFFF3E0);
const _orangeText = Color(0xFFE65100);

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<NotificationModel> _notifications = [];
  bool _isLoading = false;
  String _selectedTab = 'Semua';
  final List<String> _tabs = ['Semua', 'Reminder', 'Info', 'Promo'];

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
  }

  Future<void> _fetchNotifications() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.get('/notifications');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _notifications = data.map((json) => NotificationModel.fromJson(json)).toList();
        });
      }
    } catch (e) {
      debugPrint('Error loading notifications: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  List<NotificationModel> get _filteredList {
    if (_selectedTab == 'Semua') return _notifications;
    return _notifications.where((n) => n.typeLabel == _selectedTab).toList();
  }

  void _markAsRead(int index) async {
    final item = _filteredList[index];
    if (item.isRead) return;

    try {
      final response = await ApiService.put('/notifications/${item.id}/read', {});
      if (response.statusCode == 200) {
        setState(() {
          item.isRead = true;
        });
      }
    } catch (e) {
      debugPrint('Error marking notification as read: $e');
    }
  }

  void _deleteNotification(int index) {
    // Di backend opsional jika ingin menambahkan fitur hapus notifikasi, 
    // untuk sementara kita hapus dari local UI state demi UX yang lancar.
    final item = _filteredList[index];
    setState(() {
      _notifications.removeWhere((n) => n.id == item.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final list = _filteredList;
    final unreadCount = _notifications.where((n) => !n.isRead).length;

    return Scaffold(
      backgroundColor: _bgGrey,
      body: Column(
        children: [
          _buildCurvedHeader(context, unreadCount),
          _buildTabsRow(),
          const SizedBox(height: 8),
          Expanded(
            child: list.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    physics: const BouncingScrollPhysics(),
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      final item = list[index];
                      return Dismissible(
                        key: Key(item.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          decoration: BoxDecoration(
                            color: _redBadge,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Icon(Icons.delete_outline_rounded, color: _white, size: 26),
                        ),
                        onDismissed: (_) => _deleteNotification(index),
                        child: _buildNotificationCard(index, item),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // ─── Floating Curved Header ──────────────────────────────────────────────
  Widget _buildCurvedHeader(BuildContext context, int unreadCount) {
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
            icon: const Icon(Icons.arrow_back_ios_rounded, color: _white, size: 20),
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
                  'Notifikasi',
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: _white,
                  ),
                ),
                Text(
                  unreadCount > 0 ? '$unreadCount notifikasi baru' : 'Tidak ada notifikasi baru',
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

  // ─── Tabs selector ───────────────────────────────────────────────────────
  Widget _buildTabsRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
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

  Widget _buildNotificationCard(int index, NotificationModel item) {
    Color tagBg = _blueTag;
    Color tagText = _blueText;
    IconData icon = Icons.info_outline_rounded;

    if (item.type == NotificationType.reminder) {
      tagBg = _redBadge.withValues(alpha: 0.10);
      tagText = _redBadge;
      icon = Icons.alarm_rounded;
    } else if (item.type == NotificationType.promo) {
      tagBg = _orangeTag;
      tagText = _orangeText;
      icon = Icons.card_giftcard_rounded;
    }

    return GestureDetector(
      onTap: () => _markAsRead(index),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: item.isRead ? _white : _navy.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(18),
          border: item.isRead
              ? null
              : Border.all(color: _navy.withValues(alpha: 0.15), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: _navy.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: tagBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: tagText,
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        item.title,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: item.isRead ? FontWeight.w600 : FontWeight.w800,
                          color: _textDark,
                        ),
                      ),
                      if (!item.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: _navy,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.message,
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      color: _textMid,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.access_time_rounded, size: 12, color: _textLight),
                      const SizedBox(width: 4),
                      Text(
                        '${item.timestamp.hour.toString().padLeft(2, '0')}:${item.timestamp.minute.toString().padLeft(2, '0')}',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: _textLight,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          ],
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.08);
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.notifications_off_rounded, size: 48, color: _textLight),
          const SizedBox(height: 12),
          Text(
            'Tidak ada notifikasi',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _textMid,
            ),
          ),
        ],
      ),
    );
  }
}
