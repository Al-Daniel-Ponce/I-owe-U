// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'home.dart'; // imports Borrower, Repayment, LoanStatus, AppColors, sampleBorrowers

// ─── HISTORY ENTRY MODEL ──────────────────────────────────────────────────────

enum HistoryType { loanCreated, paymentReceived, fullPaid, reminderSent }

class HistoryEntry {
  final String id;
  final String borrowerId;
  final String borrowerName;
  final String borrowerEmoji;
  final HistoryType type;
  final double amount;
  final String note;
  final DateTime date;

  HistoryEntry({
    required this.id,
    required this.borrowerId,
    required this.borrowerName,
    required this.borrowerEmoji,
    required this.type,
    required this.amount,
    required this.note,
    required this.date,
  });

  String get typeLabel {
    switch (type) {
      case HistoryType.loanCreated:      return 'New loan added';
      case HistoryType.paymentReceived:  return 'Partial payment received';
      case HistoryType.fullPaid:         return 'Fully paid! 🎉';
      case HistoryType.reminderSent:     return 'Due date reminder sent';
    }
  }

  bool get isCredit =>
      type == HistoryType.paymentReceived || type == HistoryType.fullPaid;

  Color get accentColor {
    switch (type) {
      case HistoryType.loanCreated:     return const Color(0xFFFF6B6B);
      case HistoryType.paymentReceived: return const Color(0xFF06D6A0);
      case HistoryType.fullPaid:        return const Color(0xFF06D6A0);
      case HistoryType.reminderSent:    return const Color(0xFFFF9F1C);
    }
  }

  Color get accentBg {
    switch (type) {
      case HistoryType.loanCreated:     return const Color(0xFFFFE8E8);
      case HistoryType.paymentReceived: return const Color(0xFFE0FFF8);
      case HistoryType.fullPaid:        return const Color(0xFFE0FFF8);
      case HistoryType.reminderSent:    return const Color(0xFFFFF3E0);
    }
  }

  String get amountLabel {
    final formatted = '₱${amount.toStringAsFixed(2)}';
    return isCredit ? '+$formatted' : '-$formatted';
  }
}

// ─── SAMPLE HISTORY DATA ─────────────────────────────────────────────────────

final List<HistoryEntry> sampleHistory = [
  HistoryEntry(
    id: 'h1',
    borrowerId: '1',
    borrowerName: 'Juan dela Cruz',
    borrowerEmoji: '🐶',
    type: HistoryType.paymentReceived,
    amount: 500,
    note: 'Partial payment',
    date: DateTime.now().subtract(const Duration(hours: 2)),
  ),
  HistoryEntry(
    id: 'h2',
    borrowerId: '4',
    borrowerName: 'Anna Lim',
    borrowerEmoji: '🦋',
    type: HistoryType.loanCreated,
    amount: 2000,
    note: 'Grocery money',
    date: DateTime.now().subtract(const Duration(hours: 5)),
  ),
  HistoryEntry(
    id: 'h3',
    borrowerId: '2',
    borrowerName: 'Maria Santos',
    borrowerEmoji: '🦊',
    type: HistoryType.fullPaid,
    amount: 2450,
    note: 'Full payment received',
    date: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
  ),
  HistoryEntry(
    id: 'h4',
    borrowerId: '3',
    borrowerName: 'Carlo Reyes',
    borrowerEmoji: '🐼',
    type: HistoryType.reminderSent,
    amount: 2500,
    note: 'Business capital - due soon',
    date: DateTime.now().subtract(const Duration(days: 1, hours: 6)),
  ),
  HistoryEntry(
    id: 'h5',
    borrowerId: '1',
    borrowerName: 'Juan dela Cruz',
    borrowerEmoji: '🐶',
    type: HistoryType.loanCreated,
    amount: 5000,
    note: 'Emergency fund',
    date: DateTime.now().subtract(const Duration(days: 1, hours: 10)),
  ),
  HistoryEntry(
    id: 'h6',
    borrowerId: '1',
    borrowerName: 'Juan dela Cruz',
    borrowerEmoji: '🐶',
    type: HistoryType.paymentReceived,
    amount: 1000,
    note: 'First installment',
    date: DateTime.now().subtract(const Duration(days: 3)),
  ),
  HistoryEntry(
    id: 'h7',
    borrowerId: '2',
    borrowerName: 'Maria Santos',
    borrowerEmoji: '🦊',
    type: HistoryType.loanCreated,
    amount: 2450,
    note: 'Tuition loan',
    date: DateTime.now().subtract(const Duration(days: 5)),
  ),
];

// ─── FILTER ENUM ─────────────────────────────────────────────────────────────

enum HistoryFilter { all, overdue, paid, onTrack }

// ─── HISTORY SCREEN ──────────────────────────────────────────────────────────

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  HistoryFilter _activeFilter = HistoryFilter.all;
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // ── FILTERING ───────────────────────────────────────────────────────────────

  List<HistoryEntry> get _filtered {
    return sampleHistory.where((e) {
      // Search filter
      final q = _searchQuery.toLowerCase();
      final matchesSearch = q.isEmpty ||
          e.borrowerName.toLowerCase().contains(q) ||
          e.note.toLowerCase().contains(q) ||
          e.typeLabel.toLowerCase().contains(q);

      // Tab filter
      bool matchesTab = true;
      switch (_activeFilter) {
        case HistoryFilter.all:
          matchesTab = true;
          break;
        case HistoryFilter.paid:
          matchesTab = e.type == HistoryType.fullPaid ||
              e.type == HistoryType.paymentReceived;
          break;
        case HistoryFilter.overdue:
          matchesTab = e.type == HistoryType.loanCreated;
          break;
        case HistoryFilter.onTrack:
          matchesTab = e.type == HistoryType.reminderSent;
          break;
      }

      return matchesSearch && matchesTab;
    }).toList();
  }

  // ── GROUP BY DATE ────────────────────────────────────────────────────────────

  Map<String, List<HistoryEntry>> get _grouped {
    final Map<String, List<HistoryEntry>> map = {};
    for (final entry in _filtered) {
      final key = _dateGroupLabel(entry.date);
      map.putIfAbsent(key, () => []).add(entry);
    }
    return map;
  }

  String _dateGroupLabel(DateTime date) {
    final now = DateTime.now();
    final today    = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final entryDay  = DateTime(date.year, date.month, date.day);

    if (entryDay == today)     return 'Today';
    if (entryDay == yesterday) return 'Yesterday';
    return '${_month(date.month)} ${date.day}, ${date.year}';
  }

  // ── BUILD ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final grouped = _grouped;
    final groupKeys = grouped.keys.toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeader()),
          SliverToBoxAdapter(child: _buildSearchBar()),
          SliverToBoxAdapter(child: _buildFilterChips()),

          if (_filtered.isEmpty)
            SliverFillRemaining(child: _buildEmpty())
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, sectionIndex) {
                  final key     = groupKeys[sectionIndex];
                  final entries = grouped[key]!;
                  return _buildSection(key, entries);
                },
                childCount: groupKeys.length,
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  // ── HEADER ───────────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Stack(
      children: [
        ClipPath(
          clipper: _WaveClipper(),
          child: Container(height: 180, color: AppColors.primary),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'History',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'All your loan records 📋',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── SEARCH BAR ───────────────────────────────────────────────────────────────

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: TextField(
          controller: _searchCtrl,
          onChanged: (val) => setState(() => _searchQuery = val),
          decoration: InputDecoration(
            hintText: 'Search borrower or reason...',
            hintStyle: const TextStyle(color: AppColors.textLight, fontSize: 14),
            prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textLight),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded, color: AppColors.textLight),
                    onPressed: () {
                      _searchCtrl.clear();
                      setState(() => _searchQuery = '');
                    },
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
    );
  }

  // ── FILTER CHIPS ─────────────────────────────────────────────────────────────

  Widget _buildFilterChips() {
    final filters = [
      (HistoryFilter.all,     'All'),
      (HistoryFilter.overdue, 'Loans Added'),
      (HistoryFilter.paid,    'Payments'),
      (HistoryFilter.onTrack, 'Reminders'),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: filters.map((f) {
            final isActive = _activeFilter == f.$1;
            return GestureDetector(
              onTap: () => setState(() => _activeFilter = f.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.primary : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isActive ? AppColors.primary : const Color(0xFFE0D8D0),
                  ),
                  boxShadow: isActive
                      ? [BoxShadow(
                          color: AppColors.primary.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        )]
                      : [],
                ),
                child: Text(
                  f.$2,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.normal,
                    color: isActive ? Colors.white : AppColors.textMid,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // ── DATE SECTION ─────────────────────────────────────────────────────────────

  Widget _buildSection(String label, List<HistoryEntry> entries) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
          child: Row(
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMid,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(height: 1, color: const Color(0xFFEEEEEE)),
              ),
            ],
          ),
        ),
        ...entries.map(_buildHistoryCard),
      ],
    );
  }

  // ── HISTORY CARD ─────────────────────────────────────────────────────────────

  Widget _buildHistoryCard(HistoryEntry entry) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Left colored accent bar
            Container(
              width: 5,
              height: 76,
              decoration: BoxDecoration(
                color: entry.accentColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
            ),

            const SizedBox(width: 12),

            // Avatar
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: entry.accentBg,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(entry.borrowerEmoji, style: const TextStyle(fontSize: 22)),
              ),
            ),

            const SizedBox(width: 12),

            // Text info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.borrowerName,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      entry.typeLabel,
                      style: const TextStyle(fontSize: 11, color: AppColors.textMid),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _timeLabel(entry.date),
                      style: const TextStyle(fontSize: 10, color: AppColors.textLight),
                    ),
                  ],
                ),
              ),
            ),

            // Amount
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                entry.amountLabel,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: entry.accentColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── EMPTY STATE ───────────────────────────────────────────────────────────────

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🗂️', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 16),
          const Text(
            'No records found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isNotEmpty
                ? 'Try a different search term'
                : 'Your loan activity will appear here',
            style: const TextStyle(fontSize: 13, color: AppColors.textMid),
          ),
        ],
      ),
    );
  }

  // ── HELPERS ──────────────────────────────────────────────────────────────────

  String _timeLabel(DateTime date) {
    final now  = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 60)  return '${diff.inMinutes}m ago';
    if (diff.inHours   < 24)  return '${diff.inHours}h ago  •  ${_formatTime(date)}';
    return _formatTime(date);
  }

  String _formatTime(DateTime d) {
    final h  = d.hour > 12 ? d.hour - 12 : (d.hour == 0 ? 12 : d.hour);
    final m  = d.minute.toString().padLeft(2, '0');
    final ap = d.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $ap';
  }

  String _month(int m) =>
      ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][m - 1];
}

// ─── WAVE CLIPPER ─────────────────────────────────────────────────────────────

class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 40);
    path.quadraticBezierTo(size.width / 2, size.height + 20, size.width, size.height - 40);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(_) => false;
}