import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';
import '../services/database_helper.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({Key? key}) : super(key: key);

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  List<TransactionModel> _expenses = [];
  Map<String, double> _categoryTotals = {};
  double _totalExpense = 0.0;
  bool _isLoading = true;
  String _selectedPeriod = 'ALL TIME';
  int _touchedIndex = -1;

  final List<String> _periods = ['1M', '6M', '1Y', 'ALL TIME'];

  final List<Color> _chartColors = [
    const Color(0xFF5DADE2),
    const Color(0xFFFFC0CB),
    const Color(0xFF9B59B6),
    const Color(0xFFE74C3C),
    const Color(0xFF2ECC71),
    const Color(0xFFF39C12),
    const Color(0xFF34495E),
    const Color(0xFF1ABC9C),
  ];

  @override
  void initState() {
    super.initState();
    _loadExpenseData();
  }

  Future<void> _loadExpenseData() async {
    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('userId');

      if (userId != null) {
        final allTransactions = await DatabaseHelper.instance.getTransactionsByUserId(userId);
        final expenses = allTransactions.where((t) => t.type == 'expense').toList();

        // Filter by selected period
        final filteredExpenses = _filterByPeriod(expenses);

        // Calculate category totals
        final categoryTotals = <String, double>{};
        double total = 0.0;

        for (var expense in filteredExpenses) {
          categoryTotals[expense.category] = (categoryTotals[expense.category] ?? 0) + expense.amount;
          total += expense.amount;
        }

        // Sort categories by amount
        final sortedEntries = categoryTotals.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        setState(() {
          _expenses = filteredExpenses;
          _categoryTotals = Map.fromEntries(sortedEntries);
          _totalExpense = total;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading expense data: $e');
      setState(() => _isLoading = false);
    }
  }

  List<TransactionModel> _filterByPeriod(List<TransactionModel> transactions) {
    final now = DateTime.now();
    DateTime cutoffDate;

    switch (_selectedPeriod) {
      case '1M':
        cutoffDate = DateTime(now.year, now.month - 1, now.day);
        break;
      case '6M':
        cutoffDate = DateTime(now.year, now.month - 6, now.day);
        break;
      case '1Y':
        cutoffDate = DateTime(now.year - 1, now.month, now.day);
        break;
      default:
        return transactions;
    }

    return transactions.where((t) => t.date.isAfter(cutoffDate)).toList();
  }

  void _downloadStatement() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Successfully Download!'),
        content: const Text('Statement Downloaded'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
              decoration: BoxDecoration(
                color: const Color(0xFF5DADE2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Continue',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFFAFAFA),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF5DADE2)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: const BoxDecoration(
                color: Color(0xFFFFE5EC),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Color(0xFF2C3E50)),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const Text(
                    'Statistics',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.file_download_outlined, color: Color(0xFF2C3E50)),
                    onPressed: _downloadStatement,
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Period Selector
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: _periods.map((period) {
                        return GestureDetector(
                          onTap: () {
                            setState(() => _selectedPeriod = period);
                            _loadExpenseData();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            decoration: BoxDecoration(
                              color: _selectedPeriod == period
                                  ? const Color(0xFF5DADE2)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              period,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: _selectedPeriod == period
                                    ? Colors.white
                                    : const Color(0xFF7F8C8D),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 30),

                    // Pie Chart
                    if (_categoryTotals.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(40),
                          child: Column(
                            children: [
                              Icon(
                                Icons.pie_chart_outline,
                                size: 64,
                                color: Colors.grey[300],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No expenses in this period',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[400],
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      Column(
                        children: [
                          Container(
                            height: 250,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Stack(
                              children: [
                                PieChart(
                                  PieChartData(
                                    pieTouchData: PieTouchData(
                                      touchCallback: (FlTouchEvent event, pieTouchResponse) {
                                        setState(() {
                                          if (!event.isInterestedForInteractions ||
                                              pieTouchResponse == null ||
                                              pieTouchResponse.touchedSection == null) {
                                            _touchedIndex = -1;
                                            return;
                                          }
                                          _touchedIndex = pieTouchResponse
                                              .touchedSection!.touchedSectionIndex;
                                        });
                                      },
                                    ),
                                    borderData: FlBorderData(show: false),
                                    sectionsSpace: 2,
                                    centerSpaceRadius: 60,
                                    sections: _buildPieChartSections(),
                                  ),
                                ),
                                Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        _selectedPeriod,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF7F8C8D),
                                        ),
                                      ),
                                      const Text(
                                        'TOTAL EXPENSES',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Color(0xFF7F8C8D),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'RM${_totalExpense.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF2C3E50),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Legend
                          Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            children: _buildLegendItems(),
                          ),
                        ],
                      ),
                    const SizedBox(height: 30),

                    // Top Expenses
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Top Expenses',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2C3E50),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.sort, size: 20, color: Color(0xFF7F8C8D)),
                          onPressed: () {},
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    if (_categoryTotals.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            'No expenses to show',
                            style: TextStyle(color: Colors.grey[400]),
                          ),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _categoryTotals.length,
                        itemBuilder: (context, index) {
                          final entry = _categoryTotals.entries.elementAt(index);
                          final percentage = (_totalExpense > 0)
                              ? (entry.value / _totalExpense * 100)
                              : 0.0;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.1),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: _chartColors[index % _chartColors.length]
                                        .withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    _getCategoryIcon(entry.key),
                                    color: _chartColors[index % _chartColors.length],
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        entry.key,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF2C3E50),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${percentage.toStringAsFixed(1)}% of total',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF7F8C8D),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '- RM ${entry.value.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFE74C3C),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<PieChartSectionData> _buildPieChartSections() {
    return _categoryTotals.entries.map((entry) {
      final index = _categoryTotals.keys.toList().indexOf(entry.key);
      final isTouched = index == _touchedIndex;
      final radius = isTouched ? 65.0 : 55.0;
      final percentage = (_totalExpense > 0) ? (entry.value / _totalExpense * 100) : 0.0;

      return PieChartSectionData(
        color: _chartColors[index % _chartColors.length],
        value: entry.value,
        title: '${percentage.toStringAsFixed(0)}%',
        radius: radius,
        titleStyle: TextStyle(
          fontSize: isTouched ? 14 : 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  List<Widget> _buildLegendItems() {
    return _categoryTotals.entries.map((entry) {
      final index = _categoryTotals.keys.toList().indexOf(entry.key);
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: _chartColors[index % _chartColors.length],
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            entry.key,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF2C3E50),
            ),
          ),
        ],
      );
    }).toList();
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return Icons.restaurant;
      case 'transport':
        return Icons.directions_car;
      case 'shopping':
        return Icons.shopping_bag;
      case 'entertainment':
        return Icons.movie;
      case 'bills':
        return Icons.receipt;
      case 'healthcare':
        return Icons.local_hospital;
      case 'education':
        return Icons.school;
      default:
        return Icons.category;
    }
  }
}