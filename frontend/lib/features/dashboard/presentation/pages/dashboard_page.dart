import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_finance_manager/core/network/api_client.dart';
import 'package:home_finance_manager/core/network/api_endpoints.dart';
import 'package:home_finance_manager/core/widgets/app_drawer.dart';
import 'package:intl/intl.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  final _currencyFormatter = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);

  bool _isLoading = true;
  double _totalSaldo = 0;
  double _totalPemasukan = 0;
  double _totalPengeluaran = 0;
  double _budgetBulan = 0;
  double _sisaBudget = 0;

  List<dynamic> _recentTransactions = [];
  List<dynamic> _categoryStats = [];
  List<dynamic> _monthlyChart = [];
  List<dynamic> _dailyChart = [];

  List<dynamic> _notifications = [];

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  Future<void> _fetchDashboardData() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiClient.instance.dio.get(ApiEndpoints.dashboard);
      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        setState(() {
          _totalSaldo = (data['total_saldo'] as num).toDouble();
          _totalPemasukan = (data['total_pemasukan'] as num).toDouble();
          _totalPengeluaran = (data['total_pengeluaran'] as num).toDouble();
          _budgetBulan = (data['budget_bulan'] as num).toDouble();
          _sisaBudget = (data['sisa_budget'] as num).toDouble();
          _recentTransactions = data['ringkasan_transaksi'] ?? [];
          _categoryStats = data['statistik_pengeluaran'] ?? [];
          _monthlyChart = data['grafik_bulanan'] ?? [];
          _dailyChart = data['grafik_harian'] ?? [];
        });
      }

      // Fetch notifications
      final notifResponse = await ApiClient.instance.dio.get('/notifications');
      if (notifResponse.statusCode == 200 && notifResponse.data['success'] == true) {
        setState(() {
          _notifications = notifResponse.data['data'] ?? [];
        });
      }
    } catch (e) {
      // Ignore or log error
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showNotifications() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (context) {
        final theme = Theme.of(context);
        return Container(
          padding: const EdgeInsets.all(16),
          color: theme.scaffoldBackgroundColor,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Pemberitahuan',
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(color: Color(0xFFE2E8F0)),
              Expanded(
                child: _notifications.isEmpty
                    ? const Center(child: Text('Tidak ada notifikasi baru'))
                    : ListView.builder(
                        itemCount: _notifications.length,
                        itemBuilder: (context, index) {
                          final notif = _notifications[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            child: ListTile(
                              leading: Icon(
                                notif['type'] == 'budget_warning'
                                    ? Icons.warning_amber_rounded
                                    : Icons.check_circle_outline,
                                color: notif['type'] == 'budget_warning'
                                    ? Colors.amber.shade700
                                    : Colors.green,
                              ),
                              title: Text(notif['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text(notif['message'] ?? ''),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Colors mapping helper
    Color parseHexColor(String hex) {
      hex = hex.replaceAll('#', '');
      if (hex.length == 6) hex = 'FF$hex';
      return Color(int.parse(hex, radix: 16));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('HFM - Dashboard'),
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: _notifications.isNotEmpty,
              label: Text(_notifications.length.toString()),
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: _showNotifications,
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: const AppDrawer(currentRoute: '/'),
      body: RefreshIndicator(
        onRefresh: _fetchDashboardData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Balance summary widget
              _buildBalanceCard(theme),
              const SizedBox(height: 16),

              // Budget Progress summary card
              _buildBudgetCard(theme),
              const SizedBox(height: 20),

              // Grid Charts
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 800;
                  return Flex(
                    direction: isWide ? Axis.horizontal : Axis.vertical,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: isWide ? 1 : 0,
                        child: _buildExpenseBreakdownCard(theme, parseHexColor),
                      ),
                      if (isWide) const SizedBox(width: 16),
                      if (!isWide) const SizedBox(height: 16),
                      Expanded(
                        flex: isWide ? 1 : 0,
                        child: _buildTrendChartCard(theme),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),

              // Recent Transactions Card
              _buildRecentTransactionsCard(theme, parseHexColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceCard(ThemeData theme) {
    return Card(
      color: theme.primaryColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'TOTAL SALDO',
              style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1),
            ),
            const SizedBox(height: 4),
            Text(
              _currencyFormatter.format(_totalSaldo),
              style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.arrow_upward, color: Colors.green, size: 16),
                          SizedBox(width: 4),
                          Text('Pemasukan', style: TextStyle(color: Colors.white70, fontSize: 11)),
                        ],
                      ),
                      Text(
                        _currencyFormatter.format(_totalPemasukan),
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                Container(width: 1.5, height: 40, color: Colors.white24),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.arrow_downward, color: Colors.red, size: 16),
                          SizedBox(width: 4),
                          Text('Pengeluaran', style: TextStyle(color: Colors.white70, fontSize: 11)),
                        ],
                      ),
                      Text(
                        _currencyFormatter.format(_totalPengeluaran),
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBudgetCard(ThemeData theme) {
    final progress = _budgetBulan > 0 ? ((_budgetBulan - _sisaBudget) / _budgetBulan) : 0.0;
    final isCritical = progress >= 0.9;

    return Card(
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color: isCritical ? Colors.red.shade400 : const Color(0xFFE2E8F0),
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Anggaran Bulanan',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  'Sisa: ${_currencyFormatter.format(_sisaBudget)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isCritical ? Colors.red : Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              backgroundColor: const Color(0xFFE2E8F0),
              valueColor: AlwaysStoppedAnimation(
                isCritical ? Colors.red : theme.primaryColor,
              ),
              minHeight: 8,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Limit: ${_currencyFormatter.format(_budgetBulan)}',
                  style: const TextStyle(color: Colors.blueGrey, fontSize: 12),
                ),
                Text(
                  '${(progress * 100).toStringAsFixed(0)}% terpakai',
                  style: const TextStyle(color: Colors.blueGrey, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpenseBreakdownCard(ThemeData theme, Color Function(String) colorParser) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Statistik Pengeluaran Kategori',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              child: _categoryStats.isEmpty
                  ? const Center(child: Text('Belum ada data pengeluaran'))
                  : PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 40,
                        sections: _categoryStats.map((stat) {
                          final color = colorParser(stat['color'] ?? '#0F2C59');
                          return PieChartSectionData(
                            color: color,
                            value: (stat['nominal'] as num).toDouble(),
                            title: '${(stat['percentage'] as num).toStringAsFixed(0)}%',
                            radius: 50,
                            titleStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          );
                        }).toList(),
                      ),
                    ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: _categoryStats.map((stat) {
                final color = colorParser(stat['color'] ?? '#0F2C59');
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 12, height: 12, color: color),
                    const SizedBox(width: 6),
                    Text(
                      '${stat['name']} (${_currencyFormatter.format(stat['nominal'])})',
                      style: const TextStyle(fontSize: 11, color: Colors.blueGrey),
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

  Widget _buildTrendChartCard(ThemeData theme) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Grafik Pengeluaran Harian',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              child: _dailyChart.isEmpty
                  ? const Center(child: Text('Belum ada data harian'))
                  : BarChart(
                      BarChartData(
                        gridData: FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                int index = value.toInt();
                                if (index >= 0 && index < _dailyChart.length) {
                                  return SideTitleWidget(
                                    axisSide: meta.axisSide,
                                    child: Text(
                                      _dailyChart[index]['label'] ?? '',
                                      style: const TextStyle(fontSize: 9, color: Colors.blueGrey),
                                    ),
                                  );
                                }
                                return const SizedBox();
                              },
                            ),
                          ),
                        ),
                        barGroups: _dailyChart.asMap().entries.map((entry) {
                          int idx = entry.key;
                          double val = (entry.value['value'] as num).toDouble();
                          return BarChartGroupData(
                            x: idx,
                            barRods: [
                              BarChartRodData(
                                toY: val,
                                color: theme.primaryColor,
                                width: 16,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentTransactionsCard(ThemeData theme, Color Function(String) colorParser) {
    final textTheme = theme.textTheme;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Ringkasan Transaksi',
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                GestureDetector(
                  onTap: () => context.go('/expenses'),
                  child: Text(
                    'Lihat Semua',
                    style: TextStyle(
                      color: theme.primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(color: Color(0xFFE2E8F0), height: 24),
            _recentTransactions.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Center(child: Text('Belum ada transaksi baru')),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _recentTransactions.length,
                    separatorBuilder: (context, index) => const Divider(color: Color(0xFFF1F5F9)),
                    itemBuilder: (context, index) {
                      final trans = _recentTransactions[index];
                      final isIncome = trans['type'] == 'income';
                      final categoryColor = colorParser(trans['category_color'] ?? '#0F2C59');
                      final date = DateTime.parse(trans['tanggal']);

                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          width: 40,
                          height: 40,
                          color: categoryColor.withOpacity(0.1),
                          child: Icon(
                            isIncome ? Icons.add_circle_outline : Icons.remove_circle_outline,
                            color: categoryColor,
                          ),
                        ),
                        title: Text(
                          trans['category'] ?? 'Umum',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${DateFormat('dd MMM yyyy').format(date)} ${trans['catatan'] != "" ? "- " + trans['catatan'] : ""}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: Text(
                          '${isIncome ? '+' : '-'} ${_currencyFormatter.format(trans['nominal'])}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isIncome ? Colors.green : Colors.red,
                          ),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
