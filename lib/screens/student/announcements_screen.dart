import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/announcements_provider.dart';
import '../../models/announcement_model.dart';

class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final provider = context.watch<AnnouncementsProvider>();
    final allAnnouncements = user != null
        ? provider.getForCourses(user.courses)
        : <Announcement>[];
    final unreadAnnouncements =
        allAnnouncements.where((a) => !a.isRead).toList();
    final readAnnouncements =
        allAnnouncements.where((a) => a.isRead).toList();
    final hasUnread = unreadAnnouncements.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Announcements'),
            if (hasUnread) ...[
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A73E8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${unreadAnnouncements.length}',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (hasUnread)
            TextButton.icon(
              icon: const Icon(Icons.done_all_rounded, size: 18),
              label: Text('Mark All Read',
                  style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600)),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF1A73E8),
              ),
              onPressed: () async {
                await provider.markAllAsRead();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('All announcements marked as read',
                          style: GoogleFonts.inter()),
                      backgroundColor: const Color(0xFF43A047),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  );
                }
              },
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelStyle:
              GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700),
          unselectedLabelStyle:
              GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w400),
          labelColor: const Color(0xFF1A73E8),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFF1A73E8),
          indicatorWeight: 3,
          tabs: [
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Unread'),
                  if (hasUnread) ...[
                    const SizedBox(width: 6),
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF6B35),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          '${unreadAnnouncements.length}',
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Tab(text: 'All'),
          ],
        ),
      ),
      body: provider.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF1A73E8)))
          : TabBarView(
              controller: _tabController,
              children: [
                // Unread tab
                _AnnouncementList(
                  announcements: unreadAnnouncements,
                  emptyMessage: '🎉 You\'re all caught up!\nNo unread announcements.',
                  showDeleteHint: false,
                ),
                // All tab
                _AnnouncementList(
                  announcements: allAnnouncements,
                  emptyMessage:
                      '📭 No announcements yet.\nCheck back after class!',
                  showDeleteHint: allAnnouncements.isNotEmpty,
                ),
              ],
            ),
    );
  }
}

// ─── List widget ──────────────────────────────────────────────────────────────

class _AnnouncementList extends StatelessWidget {
  final List<Announcement> announcements;
  final String emptyMessage;
  final bool showDeleteHint;

  const _AnnouncementList({
    required this.announcements,
    required this.emptyMessage,
    this.showDeleteHint = false,
  });

  @override
  Widget build(BuildContext context) {
    if (announcements.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 32),
            Icon(Icons.notifications_none_rounded,
                size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              emptyMessage,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.grey.shade500,
                height: 1.6,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: announcements.length + (showDeleteHint ? 1 : 0),
      itemBuilder: (context, index) {
        if (showDeleteHint && index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8, top: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.swipe_left_rounded,
                    size: 14, color: Colors.grey.shade400),
                const SizedBox(width: 4),
                Text(
                  'Swipe left to delete',
                  style: GoogleFonts.inter(
                      fontSize: 11, color: Colors.grey.shade400),
                ),
              ],
            ),
          );
        }
        final announcement =
            announcements[showDeleteHint ? index - 1 : index];
        return _AnnouncementCard(announcement: announcement);
      },
    );
  }
}

// ─── Card with swipe-to-delete ────────────────────────────────────────────────

class _AnnouncementCard extends StatelessWidget {
  final Announcement announcement;

  const _AnnouncementCard({required this.announcement});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<AnnouncementsProvider>();

    return Dismissible(
      key: Key(announcement.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFEF5350),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.delete_rounded, color: Colors.white, size: 24),
            SizedBox(height: 4),
            Text('Delete',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text('Delete Announcement',
                style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
            content: Text(
              'Remove "${announcement.title}" from your announcements?',
              style: GoogleFonts.inter(fontSize: 14),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text('Cancel',
                    style: GoogleFonts.inter(color: Colors.grey)),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEF5350),
                  minimumSize: const Size(80, 36),
                ),
                child:
                    Text('Delete', style: GoogleFonts.inter(fontSize: 13)),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) async {
        await provider.deleteAnnouncement(announcement.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Announcement deleted',
                  style: GoogleFonts.inter(fontSize: 13)),
              backgroundColor: const Color(0xFF455A64),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              action: SnackBarAction(
                label: 'OK',
                textColor: Colors.white,
                onPressed: () {},
              ),
            ),
          );
        }
      },
      child: GestureDetector(
        onTap: () {
          if (!announcement.isRead) {
            provider.markAsRead(announcement.id);
          }
          _showAnnouncementDetail(context, announcement);
        },
        child: _AnnouncementTile(announcement: announcement),
      ),
    );
  }

  void _showAnnouncementDetail(BuildContext context, Announcement a) {
    final courseColor = _courseColorFromName(a.course);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        builder: (_, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          child: ListView(
            controller: scrollController,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: courseColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  a.course,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: courseColor,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                a.title,
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1A1A2E),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Posted by ${a.postedBy} • ${DateFormat('MMM d, yyyy h:mm a').format(a.postedAt)}',
                style: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              Text(
                a.message,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  color: const Color(0xFF1A1A2E),
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Tile widget ──────────────────────────────────────────────────────────────

class _AnnouncementTile extends StatelessWidget {
  final Announcement announcement;
  const _AnnouncementTile({required this.announcement});

  @override
  Widget build(BuildContext context) {
    final a = announcement;
    final courseColor = _courseColorFromName(a.course);
    final isUnread = !a.isRead;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isUnread ? Colors.white : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUnread
              ? const Color(0xFF1A73E8).withOpacity(0.3)
              : Colors.grey.shade200,
          width: isUnread ? 1.5 : 1,
        ),
        boxShadow: isUnread
            ? [
                BoxShadow(
                  color: const Color(0xFF1A73E8).withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Coloured left bar + unread dot
          Column(
            children: [
              if (isUnread)
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFF1A73E8),
                    shape: BoxShape.circle,
                  ),
                )
              else
                const SizedBox(width: 8, height: 8),
              const SizedBox(height: 4),
              Container(
                width: 4,
                height: 48,
                decoration: BoxDecoration(
                  color: courseColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Course chip
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: courseColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    a.course,
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: courseColor,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                // Title
                Text(
                  a.title,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight:
                        isUnread ? FontWeight.w700 : FontWeight.w500,
                    color: const Color(0xFF1A1A2E),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                // Message preview
                Text(
                  a.message,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    height: 1.4,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.person_outline_rounded,
                        size: 12, color: Colors.grey.shade400),
                    const SizedBox(width: 3),
                    Text(
                      a.postedBy,
                      style: GoogleFonts.inter(
                          fontSize: 11, color: Colors.grey.shade500),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.access_time_rounded,
                        size: 12, color: Colors.grey.shade400),
                    const SizedBox(width: 3),
                    Text(
                      DateFormat('MMM d, h:mm a').format(a.postedAt),
                      style: GoogleFonts.inter(
                          fontSize: 11, color: Colors.grey.shade500),
                    ),
                    if (isUnread) ...[
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A73E8).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'NEW',
                          style: GoogleFonts.inter(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF1A73E8),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.chevron_right_rounded,
              color: Colors.grey.shade300, size: 20),
        ],
      ),
    );
  }
}

// ─── Helpers ──────────────────────────────────────────────────────────────────

Color _courseColorFromName(String name) {
  final colors = [
    const Color(0xFF1A73E8),
    const Color(0xFF00BCD4),
    const Color(0xFFFF6B35),
    const Color(0xFF43A047),
    const Color(0xFF8E24AA),
    const Color(0xFFE53935),
    const Color(0xFFFFB300),
  ];
  return colors[name.hashCode.abs() % colors.length];
}
