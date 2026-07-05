import 'package:flutter/material.dart';
import 'package:rentledg/screens/profile_screen.dart';
import 'package:rentledg/services/rent_overview_service.dart';
import 'package:rentledg/widgets/action_button.dart';
import 'package:rentledg/widgets/add_ledger_dialog.dart';
import 'package:rentledg/widgets/ledger_entry_card.dart';
import 'package:rentledg/widgets/profile_bottom_sheet.dart';

class RentLedgeHome extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final ThemeMode currentThemeMode;
  final Future<void> Function() onLogout;

  const RentLedgeHome({
    super.key,
    required this.onToggleTheme,
    required this.currentThemeMode,
    required this.onLogout,
  });

  @override
  State<RentLedgeHome> createState() => _RentLedgeHomeState();
}

class _RentLedgeHomeState extends State<RentLedgeHome> {
  final List<Map<String, dynamic>> _transactions = [
    {
      'tenant': 'Aarav Sharma',
      'property': 'Apt 4B - Oakridge',
      'amount': 15000.00,
      'date': 'June 25, 2026',
      'status': 'Paid',
    },
    {
      'tenant': 'Bhavya Mehta',
      'property': 'Apt 12A - Pine Heights',
      'amount': 18000.00,
      'date': 'June 24, 2026',
      'status': 'Paid',
    },
    {
      'tenant': 'Chirag Verma',
      'property': 'House 3 - Sunset Hills',
      'amount': 8500.00,
      'date': 'June 10, 2026',
      'status': 'Overdue',
    },
    {
      'tenant': 'Diya Patel',
      'property': 'Apt 7C - Metropolis',
      'amount': 21000.00,
      'date': 'June 01, 2026',
      'status': 'Pending',
    },
    {
      'tenant': 'Eshaan Rao',
      'property': 'Villa 2 - Green Park',
      'amount': 24000.00,
      'date': 'May 28, 2026',
      'status': 'Paid',
    },
    {
      'tenant': 'Falguni Kapoor',
      'property': 'Flat 8 - Gulmohar Lane',
      'amount': 12000.00,
      'date': 'May 20, 2026',
      'status': 'Pending',
    },
    {
      'tenant': 'Gaurav Nair',
      'property': 'Studio 1 - Lotus Homes',
      'amount': 9000.00,
      'date': 'May 15, 2026',
      'status': 'Paid',
    },
    {
      'tenant': 'Himanshi Joshi',
      'property': 'Apt 9D - Serenity Towers',
      'amount': 16500.00,
      'date': 'May 10, 2026',
      'status': 'Overdue',
    },
    {
      'tenant': 'Ishaan Bhatia',
      'property': 'Townhouse 3 - River View',
      'amount': 19500.00,
      'date': 'April 30, 2026',
      'status': 'Pending',
    },
  ];

  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  double _collectedAmount = 0;
  double _pendingAmount = 0;
  bool _isLoadingOverview = true;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadRentOverview();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredTransactions {
    if (_searchQuery.isEmpty) {
      return _transactions;
    }
    final query = _searchQuery.toLowerCase();
    return _transactions.where((t) {
      final tenant = (t['tenant'] ?? '').toString().toLowerCase();
      final property = (t['property'] ?? '').toString().toLowerCase();
      return tenant.contains(query) || property.contains(query);
    }).toList();
  }

  Future<void> _loadRentOverview() async {
    try {
      final overview = await RentOverviewService().fetchOverview(userId: '1');
      if (!mounted) return;
      setState(() {
        _collectedAmount = overview.collected;
        _pendingAmount = overview.pending;
        _isLoadingOverview = false;
      });
    } catch (error) {
      debugPrint('Failed to load rent overview: $error');
      if (!mounted) return;
      setState(() {
        _isLoadingOverview = false;
      });
    }
  }

  void _addNewTransaction(
    String tenant,
    String property,
    double amount,
    String status,
  ) {
    setState(() {
      _transactions.insert(0, {
        'tenant': tenant,
        'property': property,
        'amount': amount,
        'date': 'Today',
        'status': status,
      });
    });
  }

  void _showAddTransactionDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AddLedgerDialog(onAdd: _addNewTransaction);
      },
    );
  }

  void _showProfileBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return const ProfileBottomSheet();
      },
    );
  }

  void _navigateToProfile() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ProfileScreen(
          onLogout: widget.onLogout,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          if (index == 3) {
            _navigateToProfile();
            return;
          }

          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: theme.colorScheme.primary,
        unselectedItemColor: theme.colorScheme.onSurfaceVariant,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.business_outlined),
            activeIcon: Icon(Icons.business),
            label: 'Properties',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_outline),
            activeIcon: Icon(Icons.people),
            label: 'Tenants',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
      body: _selectedIndex == 3
          ? const SizedBox.shrink()
          : SafeArea(
              child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [

            // Summary cards
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              theme.colorScheme.primary,
                              theme.colorScheme.secondary,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: theme.colorScheme.primary.withOpacity(0.25),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'TOTAL COLLECTED',
                              style: TextStyle(
                                color: theme.colorScheme.onPrimary.withOpacity(0.8),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _isLoadingOverview
                                ? const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    '₹${_collectedAmount.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      color: theme.colorScheme.onPrimary,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: theme.colorScheme.shadow.withOpacity(0.08),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'PENDING AMOUNT',
                              style: TextStyle(
                                color: theme.colorScheme.onSurface.withOpacity(0.7),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _isLoadingOverview
                                ? const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : Text(
                                    '₹${_pendingAmount.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      color: theme.colorScheme.onSurface,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Quick Actions Title
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Text(
                  'Quick Actions',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            // Quick action buttons
            SliverToBoxAdapter(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    ActionButton(
                      icon: Icons.add_circle_outline,
                      label: 'Log Rent',
                      color: theme.colorScheme.primary,
                      onTap: _showAddTransactionDialog,
                    ),
                    ActionButton(
                      icon: Icons.business,
                      label: 'New Unit',
                      color: Colors.teal,
                      onTap: () {},
                    ),
                    ActionButton(
                      icon: Icons.people_outline,
                      label: 'Add Tenant',
                      color: Colors.orange,
                      onTap: () {},
                    ),
                    ActionButton(
                      icon: Icons.insert_chart_outlined,
                      label: 'Reports',
                      color: Colors.purple,
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ),

            // Transactions Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Recent Ledger Entries',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(onPressed: () {}, child: const Text('View All')),
                  ],
                ),
              ),
            ),

            // Search Input Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search tenants or properties...',
                    hintStyle: TextStyle(
                      color: theme.colorScheme.onSurface.withOpacity(0.45),
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: theme.colorScheme.primary,
                    ),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: theme.colorScheme.onSurface.withOpacity(0.05),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: theme.colorScheme.outline.withOpacity(0.12),
                        width: 1,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: theme.colorScheme.primary.withOpacity(0.5),
                        width: 1.5,
                      ),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
              ),
            ),

            // List or Empty state
            if (_filteredTransactions.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.search_off_rounded,
                        size: 64,
                        color: theme.colorScheme.onSurface.withOpacity(0.2),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No Matching Entries',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Try searching with a different name or unit number.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.4),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              // List of Transactions
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final item = _filteredTransactions[index];
                    return LedgerEntryCard(
                      tenant: item['tenant'] ?? '',
                      property: item['property'] ?? '',
                      amount: item['amount'] ?? 0.0,
                      date: item['date'] ?? '',
                      status: item['status'] ?? 'Pending',
                    );
                  }, childCount: _filteredTransactions.length),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ],
        ),
      ),
    );
  }
}
