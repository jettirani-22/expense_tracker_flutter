import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/expense.dart';
import '../providers/auth_provider.dart';
import '../providers/expense_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/animated_background_waves.dart';
import '../widgets/animated_counter_text.dart';
import '../widgets/animated_donut_chart.dart';
import '../widgets/animated_income_expense_bar_chart.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/dashboard_sidebar.dart';
import '../widgets/hover_card.dart';
import 'add_expense_screen.dart';
import 'budgets_screen.dart';
import 'expense_detail_screen.dart';
import 'placeholder_view_screen.dart';
import 'settings_screen.dart';
import 'summary_screen.dart';
import 'transactions_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  int _selectedSidebarIndex = 0;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  late final AnimationController _staggerController;
  late final List<Animation<double>> _cardFades;
  late final List<Animation<Offset>> _cardSlides;

  final List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  @override
  void initState() {
    super.initState();
    _staggerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    // Staggered entrances for 4 summary cards
    _cardFades = List.generate(4, (i) {
      final start = (i * 0.15).clamp(0.0, 1.0);
      final end = (start + 0.45).clamp(0.0, 1.0);
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _staggerController,
          curve: Interval(start, end, curve: Curves.easeOut),
        ),
      );
    });

    _cardSlides = List.generate(4, (i) {
      final start = (i * 0.15).clamp(0.0, 1.0);
      final end = (start + 0.45).clamp(0.0, 1.0);
      return Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
        CurvedAnimation(
          parent: _staggerController,
          curve: Interval(start, end, curve: Curves.easeOutCubic),
        ),
      );
    });

    _staggerController.forward();
  }

  @override
  void dispose() {
    _staggerController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 900;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor(isDark),
      body: Row(
        children: [
          // Fixed Left Sidebar for Web/Desktop
          if (isDesktop)
            DashboardSidebar(
              selectedIndex: _selectedSidebarIndex,
              onDestinationSelected: (index) {
                if (index == 2) {
                  // Add Expense route
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
                  );
                } else {
                  setState(() => _selectedSidebarIndex = index);
                }
              },
            ),

          // Main View Content Area
          Expanded(
            child: AnimatedBackgroundWaves(
              child: Column(
                children: [
                  // Top Navbar Header
                  DashboardHeader(
                    searchController: _searchController,
                    onSearchChanged: (val) => setState(() => _searchQuery = val.trim()),
                  ),

                  // Dynamic Body according to Sidebar tab
                  Expanded(
                    child: _buildCurrentTabContent(isDesktop, isDark),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      // Mobile Drawer fallback
      drawer: isDesktop
          ? null
          : Drawer(
              child: DashboardSidebar(
                selectedIndex: _selectedSidebarIndex,
                onDestinationSelected: (index) {
                  Navigator.pop(context); // close drawer
                  if (index == 2) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
                    );
                  } else {
                    setState(() => _selectedSidebarIndex = index);
                  }
                },
              ),
            ),
      bottomNavigationBar: isDesktop
          ? null
          : NavigationBar(
              selectedIndex: _selectedSidebarIndex > 2 ? 0 : _selectedSidebarIndex,
              onDestinationSelected: (idx) {
                if (idx == 2) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
                  );
                } else {
                  setState(() => _selectedSidebarIndex = idx);
                }
              },
              destinations: const [
                NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Dashboard'),
                NavigationDestination(icon: Icon(Icons.receipt_long), label: 'Transactions'),
                NavigationDestination(icon: Icon(Icons.add_circle_outline), label: 'Add Expense'),
              ],
            ),
    );
  }

  Widget _buildCurrentTabContent(bool isDesktop, bool isDark) {
    final provider = context.watch<ExpenseProvider>();

    switch (_selectedSidebarIndex) {
      case 1:
        return const TransactionsScreen();
      case 3:
        return BudgetsScreen(
          monthlyBudget: provider.monthlyBudget,
          currentExpense: provider.selectedMonthExpense,
          onSaveBudget: (val) => provider.setBudget(categoryName: 'Overall', amount: val),
        );
      case 4:
        return const SummaryScreen();
      case 5:
        return const PlaceholderViewScreen(
          title: 'Custom Categories',
          description: 'Manage personalized categories with custom icons and color tags. Predefined categories are pre-loaded in your Supabase database.',
          icon: Icons.grid_view_rounded,
        );
      case 6:
        return const SettingsScreen();
      case 7:
        return const PlaceholderViewScreen(
          title: 'Help & Support',
          description: 'Need assistance? Reach out to support or browse documentation to optimize your budget tracking and security settings.',
          icon: Icons.help_outline_rounded,
        );
      case 0:
      default:
        return _buildDashboardMain(isDesktop, isDark);
    }
  }

  Widget _buildDashboardMain(bool isDesktop, bool isDark) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.chartPurple),
          );
        }

        final auth = context.watch<AuthProvider>();
        final userName = auth.displayName;

        // REAL DATA CALCULATIONS
        final totalBalance = provider.totalBalance;
        final selectedMonthIncome = provider.selectedMonthIncome;
        final selectedMonthExpense = provider.selectedMonthExpense;
        final monthlyBudget = provider.monthlyBudget;
        final budgetPercent = monthlyBudget > 0
            ? ((selectedMonthExpense / monthlyBudget) * 100).clamp(0, 100).toInt()
            : 0;

        // Recent expenses filtering
        var recent = provider.expenses.toList();
        if (_searchQuery.isNotEmpty) {
          recent = recent
              .where((e) =>
                  e.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                  e.category.toLowerCase().contains(_searchQuery.toLowerCase()))
              .toList();
        }

        final monthlyChartData = provider.getLast6MonthsSummary();

        return ListView(
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 28 : 16,
            vertical: 12,
          ),
          children: [
            // Welcome Greeting Banner + Real Month Selector
            _buildWelcomeBanner(userName, provider, isDark),
            const SizedBox(height: 22),

            // Row 1: Four Summary Cards (Real Values)
            _buildSummaryCardsRow(
              isDesktop: isDesktop,
              isDark: isDark,
              balance: totalBalance,
              income: selectedMonthIncome,
              expense: selectedMonthExpense,
              budget: monthlyBudget,
              budgetPercent: budgetPercent,
            ),
            const SizedBox(height: 22),

            // Row 2: Real Charts (Income vs Expense Bar Chart + Expense by Category Donut)
            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 6,
                    child: HoverCard(
                      child: SizedBox(
                        height: 270,
                        child: AnimatedIncomeExpenseBarChart(
                          monthlyData: monthlyChartData,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 22),
                  Expanded(
                    flex: 4,
                    child: HoverCard(
                      child: SizedBox(
                        height: 270,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: AppColors.cardBorderColor(isDark),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.donut_large_rounded,
                                    size: 16,
                                    color: AppColors.chartPurple,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Expense by Category',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textHeadingColor(isDark),
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            AnimatedDonutChart(
                              categoryTotals: provider.categoryTotals,
                              totalSpent: selectedMonthExpense,
                            ),
                            const Spacer(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              )
            else ...[
              HoverCard(
                child: SizedBox(
                  height: 260,
                  child: AnimatedIncomeExpenseBarChart(
                    monthlyData: monthlyChartData,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              HoverCard(
                child: SizedBox(
                  height: 260,
                  child: AnimatedDonutChart(
                    categoryTotals: provider.categoryTotals,
                    totalSpent: selectedMonthExpense,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 22),

            // Row 3: Recent Transactions + Budget Promo Card
            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Recent Transactions List
                  Expanded(
                    flex: 6,
                    child: HoverCard(
                      child: _buildRecentTransactionsSection(recent, isDark),
                    ),
                  ),
                  const SizedBox(width: 22),
                  // Budget Promo Card
                  Expanded(
                    flex: 4,
                    child: HoverCard(
                      child: _buildPromoGoalCard(isDark),
                    ),
                  ),
                ],
              )
            else ...[
              HoverCard(
                child: _buildRecentTransactionsSection(recent, isDark),
              ),
              const SizedBox(height: 18),
              HoverCard(
                child: _buildPromoGoalCard(isDark),
              ),
            ],
            const SizedBox(height: 28),
          ],
        );
      },
    );
  }

  Widget _buildWelcomeBanner(String userName, ExpenseProvider provider, bool isDark) {
    final curDate = provider.selectedDate;
    final monthStr = '${_months[curDate.month - 1]} ${curDate.year}';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Good Evening, $userName! 👋',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textHeadingColor(isDark),
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Here's your spending overview for $monthStr.",
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textMutedColor(isDark),
              ),
            ),
          ],
        ),

        // Interactive Month Picker
        PopupMenuButton<DateTime>(
          tooltip: 'Select Month',
          onSelected: (date) => provider.setSelectedDate(date),
          offset: const Offset(0, 44),
          color: AppColors.cardSurfaceColor(isDark),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          itemBuilder: (ctx) {
            final now = DateTime.now();
            return List.generate(6, (i) {
              final d = DateTime(now.year, now.month - i, 1);
              final label = '${_months[d.month - 1]} ${d.year}';
              return PopupMenuItem(
                value: d,
                child: Text(label, style: TextStyle(color: AppColors.textHeadingColor(isDark))),
              );
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.cardSurfaceColor(isDark),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.cardBorderColor(isDark)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.cardShadowColor(isDark),
                  offset: const Offset(0, 4),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_month_rounded, size: 16, color: AppColors.chartPurple),
                const SizedBox(width: 8),
                Text(
                  monthStr,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textHeadingColor(isDark),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: AppColors.textMutedColor(isDark)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCardsRow({
    required bool isDesktop,
    required bool isDark,
    required double balance,
    required double income,
    required double expense,
    required double budget,
    required int budgetPercent,
  }) {
    final cards = [
      // Card 1: Total Balance (Purple Gradient Hero)
      HoverCard(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.balanceGradStart, AppColors.balanceGradEnd],
        ),
        border: Border.all(color: Colors.transparent),
        child: Stack(
          children: [
            const Positioned(
              top: 0,
              right: 0,
              child: Icon(Icons.workspace_premium_rounded, color: Color(0xFFFBBF24), size: 22),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(46),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.account_balance_wallet_rounded, color: Colors.white, size: 16),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Total Balance',
                      style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AnimatedCounterText(
                  value: balance,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.balanceBadgeBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        balance >= 0 ? '✓ In Surplus' : '⚠️ Deficit',
                        style: const TextStyle(
                          color: AppColors.balanceBadgeText,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'All-time net',
                      style: TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),

      // Card 2: Income Card
      HoverCard(
        backgroundColor: AppColors.incomeCardBgColor(isDark),
        border: Border.all(color: isDark ? const Color(0xFF164E33) : const Color(0xFFD1FAE5)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: AppColors.incomeIconBgColor(isDark),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.arrow_downward_rounded, color: AppColors.incomeGreen, size: 16),
                ),
                const SizedBox(width: 8),
                Text(
                  'Income',
                  style: TextStyle(color: AppColors.textHeadingColor(isDark), fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AnimatedCounterText(
              value: income,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textHeadingColor(isDark),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.incomeIconBgColor(isDark),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'This Month',
                    style: TextStyle(
                      color: AppColors.incomeGreen,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'verified',
                  style: TextStyle(color: AppColors.textMutedColor(isDark), fontSize: 11),
                ),
              ],
            ),
          ],
        ),
      ),

      // Card 3: Expense Card
      HoverCard(
        backgroundColor: AppColors.expenseCardBgColor(isDark),
        border: Border.all(color: isDark ? const Color(0xFF4C1D24) : const Color(0xFFFFE4E6)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: AppColors.expenseIconBgColor(isDark),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.arrow_upward_rounded, color: AppColors.expenseRose, size: 16),
                ),
                const SizedBox(width: 8),
                Text(
                  'Expense',
                  style: TextStyle(color: AppColors.textHeadingColor(isDark), fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AnimatedCounterText(
              value: expense,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textHeadingColor(isDark),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.expenseIconBgColor(isDark),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'This Month',
                    style: TextStyle(
                      color: AppColors.expenseRose,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'recorded',
                  style: TextStyle(color: AppColors.textMutedColor(isDark), fontSize: 11),
                ),
              ],
            ),
          ],
        ),
      ),

      // Card 4: Budget Card
      HoverCard(
        backgroundColor: AppColors.budgetCardBgColor(isDark),
        border: Border.all(color: isDark ? const Color(0xFF31245A) : const Color(0xFFEDE9FE)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: AppColors.budgetIconBgColor(isDark),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.track_changes_rounded, color: AppColors.budgetPurple, size: 16),
                ),
                const SizedBox(width: 8),
                Text(
                  'Budget',
                  style: TextStyle(color: AppColors.textHeadingColor(isDark), fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AnimatedCounterText(
              value: budget,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textHeadingColor(isDark),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: (budgetPercent / 100).clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: isDark ? const Color(0xFF2B2050) : const Color(0xFFDDD8F5),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        budgetPercent > 100 ? AppColors.expenseRose : AppColors.chartPurple,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  budget > 0 ? '$budgetPercent% used' : 'No limit set',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textHeadingColor(isDark),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ];

    if (isDesktop) {
      return Row(
        children: List.generate(cards.length, (i) {
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: i < cards.length - 1 ? 16 : 0,
              ),
              child: SlideTransition(
                position: _cardSlides[i],
                child: FadeTransition(
                  opacity: _cardFades[i],
                  child: cards[i],
                ),
              ),
            ),
          );
        }),
      );
    } else {
      return Column(
        children: cards.map((c) => Padding(padding: const EdgeInsets.only(bottom: 12), child: c)).toList(),
      );
    }
  }

  Widget _buildRecentTransactionsSection(List<Expense> recent, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.cardBorderColor(isDark),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.format_list_bulleted_rounded,
                    size: 16,
                    color: AppColors.chartPurple,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Recent Transactions',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textHeadingColor(isDark),
                  ),
                ),
              ],
            ),
            GestureDetector(
              onTap: () => setState(() => _selectedSidebarIndex = 1),
              child: Row(
                children: const [
                  Text(
                    'View All',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.chartPurple,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.arrow_forward_rounded, size: 14, color: AppColors.chartPurple),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        if (recent.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            alignment: Alignment.center,
            child: Column(
              children: [
                Icon(Icons.inbox_rounded, size: 40, color: AppColors.textMutedColor(isDark)),
                const SizedBox(height: 8),
                Text(
                  'No transactions recorded yet in your account',
                  style: TextStyle(color: AppColors.textMutedColor(isDark), fontSize: 13),
                ),
              ],
            ),
          )
        else
          ...recent.take(3).map((expense) {
            return _buildTransactionItem(expense, isDark);
          }),
      ],
    );
  }

  Widget _buildTransactionItem(Expense expense, bool isDark) {
    IconData iconData = Icons.receipt_long;
    Color iconColor = const Color(0xFFF97316);
    Color iconBg = isDark ? const Color(0xFF3E2210) : const Color(0xFFFFEDD5);

    final cat = expense.category.toLowerCase();
    if (cat.contains('food') || cat.contains('dining') || cat.contains('grocer')) {
      iconData = Icons.restaurant_rounded;
      iconColor = const Color(0xFFF97316);
      iconBg = isDark ? const Color(0xFF3E2210) : const Color(0xFFFFEDD5);
    } else if (cat.contains('travel') || cat.contains('transport') || cat.contains('bus')) {
      iconData = Icons.directions_car_rounded;
      iconColor = const Color(0xFF3B82F6);
      iconBg = isDark ? const Color(0xFF142B4E) : const Color(0xFFDBEAFE);
    } else if (expense.isIncome || cat.contains('salary') || cat.contains('scholarship')) {
      iconData = Icons.school_rounded;
      iconColor = const Color(0xFF10B981);
      iconBg = isDark ? const Color(0xFF0F3223) : const Color(0xFFD1FAE5);
    }

    final isInc = expense.isIncome;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ExpenseDetailScreen(expense: expense)),
          );
        },
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(12)),
                child: Icon(iconData, color: iconColor, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expense.title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textHeadingColor(isDark),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${expense.date.day}/${expense.date.month}/${expense.date.year} • ${expense.category}',
                      style: TextStyle(fontSize: 12, color: AppColors.textMutedColor(isDark)),
                    ),
                  ],
                ),
              ),
              Text(
                '${isInc ? "+ " : "- "}₹ ${expense.amount.round()}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isInc ? AppColors.incomeGreen : AppColors.expenseRose,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPromoGoalCard(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Track. Save. Achieve. 🎯',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textHeadingColor(isDark),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Stay on top of your expenses, follow your budget and reach your financial goals!',
          style: TextStyle(fontSize: 13, color: AppColors.textMutedColor(isDark), height: 1.4),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            FilledButton.icon(
              onPressed: () {
                setState(() => _selectedSidebarIndex = 3);
              },
              icon: const Text('Set a Budget', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              label: const Icon(Icons.arrow_forward_rounded, size: 16),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.chartPurple,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF281C4C) : const Color(0xFFF2EEFF),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.savings_rounded, color: AppColors.chartPurple, size: 30),
            ),
          ],
        ),
      ],
    );
  }
}
