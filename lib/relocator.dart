// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:iou/profile.dart';
import 'package:iou/stats.dart';
import 'home.dart';
import 'history.dart';

// ─── RELOCATOR (Bottom Navigation) ───────────────────────────────────────────
// This is the main entry point of the app's navigation.
// All screens are managed here.

class Relocator extends StatefulWidget {
  const Relocator({super.key});

  @override
  State<Relocator> createState() => _RelocatorState();
}

class _RelocatorState extends State<Relocator> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const HistoryScreen(),
    const SizedBox(), // Placeholder for FAB (Add)
    const StatsScreen(),
    const ProfileScreen(),
  ];

  void _onTabTapped(int index) {
    if (index == 2) return; // FAB handles this
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: _buildBottomNav(),
      floatingActionButton: _buildFAB(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  // ── BOTTOM NAV BAR ──────────────────────────────────────────────────────────

  Widget _buildBottomNav() {
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      color: Colors.white,
      elevation: 12,
      height: 64,
      padding: EdgeInsets.zero,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _NavItem(
            icon: Icons.home_rounded,
            label: 'Home',
            active: _currentIndex == 0,
            onTap: () => _onTabTapped(0),
          ),
          _NavItem(
            icon: Icons.assignment_rounded,
            label: 'History',
            active: _currentIndex == 1,
            onTap: () => _onTabTapped(1),
          ),
          const SizedBox(width: 56),
          _NavItem(
            icon: Icons.bar_chart_rounded,
            label: 'Stats',
            active: _currentIndex == 3,
            onTap: () => _onTabTapped(3),
          ),
          _NavItem(
            icon: Icons.person_rounded,
            label: 'Profile',
            active: _currentIndex == 4,
            onTap: () => _onTabTapped(4),
          ),
        ],
      ),
    );
  }

  // ── FAB ─────────────────────────────────────────────────────────────────────

  Widget _buildFAB() {
    return FloatingActionButton(
      onPressed: () => _showAddBorrowerSheet(context),
      backgroundColor: const Color(0xFFFF6B6B),
      elevation: 6,
      shape: const CircleBorder(),
      child: const Text('➕', style: TextStyle(fontSize: 22)),
    );
  }

  // ── ADD BORROWER SHEET ───────────────────────────────────────────────────────

  void _showAddBorrowerSheet(BuildContext context) {
    final nameCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final reasonCtrl = TextEditingController();
    DateTime? selectedDue;
    String selectedEmoji = '🐶';
    final emojis = ['🐶', '🦊', '🐼', '🦋', '🐬', '🦄', '🐧', '🦉', '🐸', '🐙'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                const Text(
                  'Add Borrower 💸',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2D2D2D),
                  ),
                ),
                const SizedBox(height: 20),

                // Emoji picker
                const Text(
                  'Pick an avatar',
                  style: TextStyle(fontSize: 13, color: Color(0xFF7A7A7A)),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 50,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: emojis.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final isSelected = emojis[i] == selectedEmoji;
                      return GestureDetector(
                        onTap: () => setModal(() => selectedEmoji = emojis[i]),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFFFF6B6B).withOpacity(0.15)
                                : Colors.grey[100],
                            shape: BoxShape.circle,
                            border: isSelected
                                ? Border.all(color: const Color(0xFFFF6B6B), width: 2)
                                : null,
                          ),
                          child: Center(
                            child: Text(emojis[i], style: const TextStyle(fontSize: 24)),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),

                _buildTextField(nameCtrl, 'Full Name', '👤'),
                const SizedBox(height: 12),
                _buildTextField(amountCtrl, 'Amount (₱)', '💰', isNumber: true),
                const SizedBox(height: 12),
                _buildTextField(reasonCtrl, 'Reason for loan', '📝'),
                const SizedBox(height: 12),

                // Due date picker
                GestureDetector(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: DateTime.now().add(const Duration(days: 7)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                      builder: (ctx, child) => Theme(
                        data: Theme.of(ctx).copyWith(
                          colorScheme: const ColorScheme.light(
                            primary: Color(0xFFFF6B6B),
                          ),
                        ),
                        child: child!,
                      ),
                    );
                    if (picked != null) setModal(() => selectedDue = picked);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Row(
                      children: [
                        const Text('📅', style: TextStyle(fontSize: 20)),
                        const SizedBox(width: 12),
                        Text(
                          selectedDue != null
                              ? 'Due: ${_formatDate(selectedDue!)}'
                              : 'Set due date (optional)',
                          style: TextStyle(
                            fontSize: 15,
                            color: selectedDue != null
                                ? const Color(0xFF2D2D2D)
                                : const Color(0xFFBBBBBB),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Submit button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF6B6B),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () {
                      if (nameCtrl.text.isNotEmpty && amountCtrl.text.isNotEmpty) {
                        Navigator.pop(ctx);
                        
                        // e.g. Provider, Riverpod, BLoC, etc.
                      }
                    },
                    child: const Text(
                      'Add Borrower 🚀',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── HELPERS ─────────────────────────────────────────────────────────────────

  Widget _buildTextField(
    TextEditingController ctrl,
    String hint,
    String icon, {
    bool isNumber = false,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFFBBBBBB)),
        prefixText: '$icon  ',
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFFF6B6B), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }

  String _formatDate(DateTime d) =>
      '${_month(d.month)} ${d.day}, ${d.year}';

  String _month(int m) =>
      ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][m - 1];
}

// ─── NAV ITEM WIDGET ──────────────────────────────────────────────────────────

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  static const _activeColor   = Color(0xFFFF6B6B);
  static const _inactiveColor = Color(0xFFBBBBBB);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 72,
        height: 64, // matches BottomAppBar height — no overflow
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: active ? _activeColor.withOpacity(0.12) : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 22,
                color: active ? _activeColor : _inactiveColor,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: active ? FontWeight.w700 : FontWeight.normal,
                color: active ? _activeColor : _inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}



