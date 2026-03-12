// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

// ─── MODELS ───────────────────────────────────────────────────────────────────

enum LoanStatus { overdue, paid, soon, onTrack }

class Repayment {
  final double amount;
  final DateTime date;
  final String note;

  Repayment({required this.amount, required this.date, required this.note});
}

class Borrower {
  final String id;
  final String name;
  final String emoji;
  final double totalAmount;
  final double paidAmount;
  final String reason;
  final DateTime borrowedDate;
  final DateTime? dueDate;
  final List<Repayment> repayments;

  Borrower({
    required this.id,
    required this.name,
    required this.emoji,
    required this.totalAmount,
    required this.paidAmount,
    required this.reason,
    required this.borrowedDate,
    this.dueDate,
    this.repayments = const [],
  });

  double get remainingAmount => totalAmount - paidAmount;
  double get repaymentProgress => totalAmount == 0 ? 0 : paidAmount / totalAmount;

  LoanStatus get status {
    if (paidAmount >= totalAmount) return LoanStatus.paid;
    if (dueDate == null) return LoanStatus.onTrack;
    final days = dueDate!.difference(DateTime.now()).inDays;
    if (days < 0) return LoanStatus.overdue;
    if (days <= 3) return LoanStatus.soon;
    return LoanStatus.onTrack;
  }
}

// ─── SAMPLE DATA ──────────────────────────────────────────────────────────────

final List<Borrower> sampleBorrowers = [
  Borrower(
    id: '1',
    name: 'Juan dela Cruz',
    emoji: '🐶',
    totalAmount: 5000,
    paidAmount: 1500,
    reason: 'Emergency fund',
    borrowedDate: DateTime(2024, 2, 10),
    dueDate: DateTime.now().subtract(const Duration(days: 2)),
    repayments: [
      Repayment(amount: 1500, date: DateTime(2024, 2, 20), note: 'Partial payment'),
    ],
  ),
  Borrower(
    id: '2',
    name: 'Maria Santos',
    emoji: '🦊',
    totalAmount: 2450,
    paidAmount: 2450,
    reason: 'Tuition loan',
    borrowedDate: DateTime(2024, 1, 5),
    dueDate: DateTime.now().add(const Duration(days: 10)),
    repayments: [
      Repayment(amount: 2450, date: DateTime(2024, 2, 1), note: 'Full payment'),
    ],
  ),
  Borrower(
    id: '3',
    name: 'Carlo Reyes',
    emoji: '🐼',
    totalAmount: 3000,
    paidAmount: 500,
    reason: 'Business capital',
    borrowedDate: DateTime(2024, 2, 15),
    dueDate: DateTime.now().add(const Duration(days: 2)),
    repayments: [
      Repayment(amount: 500, date: DateTime(2024, 2, 28), note: 'Initial pay'),
    ],
  ),
  Borrower(
    id: '4',
    name: 'Anna Lim',
    emoji: '🦋',
    totalAmount: 2000,
    paidAmount: 0,
    reason: 'Grocery money',
    borrowedDate: DateTime(2024, 3, 1),
    dueDate: DateTime.now().add(const Duration(days: 30)),
    repayments: [],
  ),
];

// ─── THEME CONSTANTS ──────────────────────────────────────────────────────────

class AppColors {
  static const primary    = Color(0xFFFF6B6B);
  static const accent     = Color(0xFF4ECDC4);
  static const background = Color(0xFFFFF8F0);
  static const cardBg     = Colors.white;
  static const textDark   = Color(0xFF2D2D2D);
  static const textMid    = Color(0xFF7A7A7A);
  static const textLight  = Color(0xFFBBBBBB);
  static const green      = Color(0xFF06D6A0);
  static const red        = Color(0xFFFF4D6D);
  static const orange     = Color(0xFFFF9F1C);

  static Color statusColor(LoanStatus s) {
    switch (s) {
      case LoanStatus.overdue:  return red;
      case LoanStatus.paid:     return green;
      case LoanStatus.soon:     return orange;
      case LoanStatus.onTrack:  return accent;
    }
  }

  static Color statusBg(LoanStatus s) {
    switch (s) {
      case LoanStatus.overdue:  return const Color(0xFFFFE0E7);
      case LoanStatus.paid:     return const Color(0xFFE0FFF8);
      case LoanStatus.soon:     return const Color(0xFFFFF3E0);
      case LoanStatus.onTrack:  return const Color(0xFFE8FFFE);
    }
  }

  static String statusLabel(LoanStatus s) {
    switch (s) {
      case LoanStatus.overdue:  return '🚨 Overdue';
      case LoanStatus.paid:     return '✅ Fully Paid';
      case LoanStatus.soon:     return '🔥 Due Soon';
      case LoanStatus.onTrack:  return '📅 On Track';
    }
  }
}

// ─── HOME SCREEN ──────────────────────────────────────────────────────────────
// ⚠️ No bottomNavigationBar or FAB here — those are managed by relocator.dart

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Borrower> borrowers = sampleBorrowers;

  double get totalOwed =>
      borrowers.fold(0, (sum, b) => sum + b.remainingAmount);

  double get totalOverdue => borrowers
      .where((b) => b.status == LoanStatus.overdue)
      .fold(0, (sum, b) => sum + b.remainingAmount);

  int get overdueCount =>
      borrowers.where((b) => b.status == LoanStatus.overdue).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeader()),
          SliverToBoxAdapter(child: _buildSummaryCards()),
          SliverToBoxAdapter(child: _buildSectionLabel()),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _buildBorrowerCard(borrowers[index]),
              childCount: borrowers.length,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  // ── HEADER ──────────────────────────────────────────────────────────────────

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
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'I OWE U',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Track who owes you 💸',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE66D),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text('😊', style: TextStyle(fontSize: 22)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── SUMMARY CARDS ───────────────────────────────────────────────────────────

  Widget _buildSummaryCards() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Row(
        children: [
          Expanded(
            child: _SummaryCard(
              label: 'Total Owed',
              amount: totalOwed,
              subtitle: '${borrowers.length} borrowers',
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _SummaryCard(
              label: 'Overdue',
              amount: totalOverdue,
              subtitle: '$overdueCount overdue',
              color: AppColors.red,
            ),
          ),
        ],
      ),
    );
  }

  // ── SECTION LABEL ───────────────────────────────────────────────────────────

  Widget _buildSectionLabel() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Borrowers',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
          TextButton(
            onPressed: () {},
            child: const Text(
              'See all →',
              style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // ── BORROWER CARD ───────────────────────────────────────────────────────────

  Widget _buildBorrowerCard(Borrower b) {
    final status      = b.status;
    final statusColor = AppColors.statusColor(status);
    final statusBg    = AppColors.statusBg(status);
    final daysLeft    = b.dueDate?.difference(DateTime.now()).inDays;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: GestureDetector(
        onTap: () => _showBorrowerDetail(b),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(color: statusBg, shape: BoxShape.circle),
                    child: Center(
                      child: Text(b.emoji, style: const TextStyle(fontSize: 24)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(b.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: AppColors.textDark,
                          )),
                        const SizedBox(height: 2),
                        Text(b.reason,
                          style: const TextStyle(fontSize: 12, color: AppColors.textMid)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      AppColors.statusLabel(status),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _AmountChip(label: 'Total', value: b.totalAmount, color: AppColors.textDark),
                  const SizedBox(width: 16),
                  _AmountChip(label: 'Paid',  value: b.paidAmount,  color: AppColors.green),
                  const SizedBox(width: 16),
                  _AmountChip(label: 'Left',  value: b.remainingAmount, color: AppColors.primary),
                ],
              ),
              const SizedBox(height: 10),
              if (b.dueDate != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    daysLeft != null && daysLeft < 0
                        ? '📅 Due: ${_formatDate(b.dueDate!)} (${daysLeft.abs()}d ago)'
                        : '📅 Due: ${_formatDate(b.dueDate!)}${daysLeft != null ? ' ($daysLeft days left)' : ''}',
                    style: TextStyle(
                      fontSize: 11,
                      color: daysLeft != null && daysLeft < 0 ? AppColors.red : AppColors.textMid,
                      fontWeight: daysLeft != null && daysLeft < 0 ? FontWeight.w700 : FontWeight.normal,
                    ),
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: b.repaymentProgress,
                        minHeight: 8,
                        backgroundColor: const Color(0xFFF0F0F0),
                        valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${(b.repaymentProgress * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textLight,
                      fontWeight: FontWeight.w600,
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

  // ── BORROWER DETAIL SHEET ────────────────────────────────────────────────────

  void _showBorrowerDetail(Borrower b) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        builder: (_, ctrl) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.statusBg(b.status),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Text(b.emoji, style: const TextStyle(fontSize: 40)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(b.name,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                          Text(b.reason,
                            style: const TextStyle(fontSize: 13, color: AppColors.textMid)),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.statusColor(b.status),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(AppColors.statusLabel(b.status),
                              style: const TextStyle(
                                fontSize: 11, color: Colors.white, fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    _DetailAmountTile(label: 'Total',     amount: b.totalAmount,     color: AppColors.textDark),
                    _DetailAmountTile(label: 'Paid',      amount: b.paidAmount,      color: AppColors.green),
                    _DetailAmountTile(label: 'Remaining', amount: b.remainingAmount, color: AppColors.primary),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: b.repaymentProgress,
                    minHeight: 10,
                    backgroundColor: const Color(0xFFF0F0F0),
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.statusColor(b.status)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Repayment History',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: b.repayments.isEmpty
                    ? const Center(
                        child: Text('No repayments yet 😅',
                          style: TextStyle(color: AppColors.textMid)))
                    : ListView.builder(
                        controller: ctrl,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        itemCount: b.repayments.length,
                        itemBuilder: (_, i) {
                          final r = b.repayments[i];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.green.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                const Text('💚', style: TextStyle(fontSize: 20)),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(r.note,
                                    style: const TextStyle(fontSize: 13, color: AppColors.textMid)),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text('₱${r.amount.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.green)),
                                    Text(_formatDate(r.date),
                                      style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.green,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                      elevation: 0,
                    ),
                    onPressed: () {},
                    child: const Text('Log a Payment 💚',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── HELPERS ─────────────────────────────────────────────────────────────────

  String _formatDate(DateTime d) => '${_month(d.month)} ${d.day}, ${d.year}';

  String _month(int m) =>
      ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][m - 1];
}

// ─── REUSABLE WIDGETS ─────────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  final String label;
  final double amount;
  final String subtitle;
  final Color color;

  const _SummaryCard({
    required this.label,
    required this.amount,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textMid)),
          const SizedBox(height: 6),
          Text('₱${amount.toStringAsFixed(2)}',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
        ],
      ),
    );
  }
}

class _AmountChip extends StatelessWidget {
  final String label;
  final double value;
  final Color color;

  const _AmountChip({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
        Text('₱${value.toStringAsFixed(2)}',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
      ],
    );
  }
}

class _DetailAmountTile extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;

  const _DetailAmountTile({required this.label, required this.amount, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textMid)),
          const SizedBox(height: 4),
          Text('₱${amount.toStringAsFixed(2)}',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }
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