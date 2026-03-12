// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'home.dart';

// ─── STATS SCREEN ─────────────────────────────────────────────────────────────

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  // ── MOCK DATA (replace with real data later) ─────────────────────────────────
  static const double _totalLent        = 12450.00;
  static const double _totalCollected   = 4400.00;
  static const double _totalOutstanding = 8050.00;
  static const double _collectionRate   = 0.354;
  static const int    _overdueCount     = 1;
  static const int    _paidCount        = 1;
  static const int    _soonCount        = 1;
  static const int    _onTrackCount     = 1;

  static const List<_BarData> _monthlyData = [
    _BarData('Oct', 0),
    _BarData('Nov', 0),
    _BarData('Dec', 0),
    _BarData('Jan', 5000),
    _BarData('Feb', 5450),
    _BarData('Mar', 2000),
  ];

  static const List<_TopBorrower> _topBorrowers = [
    _TopBorrower('Juan dela Cruz', '🐶', 3500, 5000, LoanStatus.overdue),
    _TopBorrower('Carlo Reyes',    '🐼', 2500, 3000, LoanStatus.soon),
    _TopBorrower('Anna Lim',       '🦋', 2000, 2000, LoanStatus.onTrack),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeader()),
          SliverToBoxAdapter(child: _buildOverviewCards()),
          SliverToBoxAdapter(child: _buildCollectionRateCard()),
          SliverToBoxAdapter(child: _buildStatusBreakdown()),
          SliverToBoxAdapter(child: _buildTopBorrowers()),
          SliverToBoxAdapter(child: _buildMonthlyChart()),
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
                  'Stats',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Your lending overview 📊',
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

  // ── OVERVIEW CARDS ───────────────────────────────────────────────────────────

  Widget _buildOverviewCards() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Total Lent',
                  value: '₱${_totalLent.toStringAsFixed(2)}',
                  sub: '4 borrowers',
                  icon: '💸',
                  color: AppColors.primary,
                  bgColor: const Color(0xFFFFE8E8),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  label: 'Collected',
                  value: '₱${_totalCollected.toStringAsFixed(2)}',
                  sub: '${(_collectionRate * 100).toStringAsFixed(0)}% rate',
                  icon: '✅',
                  color: AppColors.green,
                  bgColor: const Color(0xFFE0FFF8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Outstanding',
                  value: '₱${_totalOutstanding.toStringAsFixed(2)}',
                  sub: 'still owed to you',
                  icon: '⏳',
                  color: AppColors.orange,
                  bgColor: const Color(0xFFFFF3E0),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  label: 'Overdue',
                  value: '$_overdueCount',
                  sub: _overdueCount == 1 ? 'borrower' : 'borrowers',
                  icon: '🚨',
                  color: AppColors.red,
                  bgColor: const Color(0xFFFFE0E7),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── COLLECTION RATE CARD ─────────────────────────────────────────────────────

  Widget _buildCollectionRateCard() {
    const pct   = _collectionRate;
    const label = '⚠️ Needs attention';
    const color = AppColors.orange;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Collection Rate',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${(_collectionRate * 100).toStringAsFixed(1)}%',
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    color: color,
                    height: 1,
                  ),
                ),
                const SizedBox(width: 8),
                const Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Text(
                    'of ₱12,450 recovered',
                    style: TextStyle(fontSize: 12, color: AppColors.textMid),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: const LinearProgressIndicator(
                value: pct,
                minHeight: 10,
                backgroundColor: Color(0xFFF0F0F0),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── STATUS BREAKDOWN ─────────────────────────────────────────────────────────

  Widget _buildStatusBreakdown() {
    const total = _paidCount + _overdueCount + _soonCount + _onTrackCount;

    final segments = [
      (LoanStatus.paid,    _paidCount),
      (LoanStatus.onTrack, _onTrackCount),
      (LoanStatus.soon,    _soonCount),
      (LoanStatus.overdue, _overdueCount),
    ].where((s) => s.$2 > 0).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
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
            const Text(
              'Borrower Status',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              '$total borrowers total',
              style: TextStyle(fontSize: 12, color: AppColors.textMid),
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                height: 14,
                child: Row(
                  children: segments.map((seg) {
                    return Flexible(
                      flex: seg.$2,
                      child: Container(color: AppColors.statusColor(seg.$1)),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 10,
              children: segments.map((seg) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppColors.statusColor(seg.$1),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${AppColors.statusLabel(seg.$1)}  ${seg.$2}',
                      style: const TextStyle(fontSize: 12, color: AppColors.textMid),
                    ),
                  ],
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  // ── TOP BORROWERS ─────────────────────────────────────────────────────────────

  Widget _buildTopBorrowers() {
    const medals = ['🥇', '🥈', '🥉'];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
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
            const Text(
              'Highest Balance',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Borrowers with most remaining',
              style: TextStyle(fontSize: 12, color: AppColors.textMid),
            ),
            const SizedBox(height: 16),
            ..._topBorrowers.asMap().entries.map((e) {
              final rank     = e.key;
              final b        = e.value;
              final progress = b.remaining / b.total;

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  children: [
                    Text(medals[rank], style: const TextStyle(fontSize: 22)),
                    const SizedBox(width: 10),
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.statusBg(b.status),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(b.emoji, style: const TextStyle(fontSize: 18)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            b.name,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 5,
                              backgroundColor: const Color(0xFFF0F0F0),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.statusColor(b.status)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '₱${b.remaining.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  // ── MONTHLY BAR CHART ─────────────────────────────────────────────────────────

  Widget _buildMonthlyChart() {
    const maxVal    = 5450.0;
    const curMonth  = 'Mar'; // hardcoded for UI; wire up later

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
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
            const Text(
              'Monthly Lending',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Amount lent per month',
              style: TextStyle(fontSize: 12, color: AppColors.textMid),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 130,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: _monthlyData.map((d) {
                  final frac      = (d.value / maxVal).clamp(0.04, 1.0);
                  final isCurrent = d.label == curMonth;

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (d.value > 0)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                _shortAmount(d.value),
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: isCurrent
                                      ? AppColors.primary
                                      : AppColors.textLight,
                                ),
                              ),
                            ),
                          Flexible(
                            child: FractionallySizedBox(
                              heightFactor: frac,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: isCurrent
                                      ? AppColors.primary
                                      : const Color(0xFFFFD0D0),
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(6),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            d.label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: isCurrent
                                  ? FontWeight.w800
                                  : FontWeight.normal,
                              color: isCurrent
                                  ? AppColors.primary
                                  : AppColors.textMid,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── HELPERS ──────────────────────────────────────────────────────────────────

  static String _shortAmount(double v) =>
      v >= 1000 ? '${(v / 1000).toStringAsFixed(1)}k' : v.toStringAsFixed(0);
}

// ─── INTERNAL DATA CLASSES ────────────────────────────────────────────────────

class _BarData {
  final String label;
  final double value;
  const _BarData(this.label, this.value);
}

class _TopBorrower {
  final String name;
  final String emoji;
  final double remaining;
  final double total;
  final LoanStatus status;
  const _TopBorrower(this.name, this.emoji, this.remaining, this.total, this.status);
}

// ─── STAT CARD WIDGET ─────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  final String icon;
  final Color color;
  final Color bgColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.sub,
    required this.icon,
    required this.color,
    required this.bgColor,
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
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(icon, style: const TextStyle(fontSize: 16)),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  style: const TextStyle(fontSize: 11, color: AppColors.textMid),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            sub,
            style: const TextStyle(fontSize: 10, color: AppColors.textLight),
          ),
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
    path.quadraticBezierTo(
        size.width / 2, size.height + 20, size.width, size.height - 40);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(_) => false;
}