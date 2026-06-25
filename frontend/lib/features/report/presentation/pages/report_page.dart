import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:home_finance_manager/core/network/api_client.dart';
import 'package:home_finance_manager/core/network/api_endpoints.dart';
import 'package:home_finance_manager/core/widgets/app_drawer.dart';
import 'package:intl/intl.dart';

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  final _currencyFormatter = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);

  bool _isLoading = true;
  String _reportType = 'monthly'; // 'daily', 'weekly', 'monthly', 'yearly'
  int _selectedYear = DateTime.now().year;

  double _totalIncome = 0;
  double _totalExpense = 0;
  double _netSavings = 0;
  List<dynamic> _breakdown = [];

  final List<String> _reportTypes = ['daily', 'weekly', 'monthly', 'yearly'];
  final List<String> _reportLabels = ['Harian', 'Mingguan', 'Bulanan', 'Tahunan'];

  @override
  void initState() {
    super.initState();
    _fetchReportData();
  }

  Future<void> _fetchReportData() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiClient.instance.dio.get(
        ApiEndpoints.reports,
        queryParameters: {
          'type': _reportType,
          'year': _selectedYear,
        },
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        setState(() {
          _totalIncome = (data['total_income'] as num).toDouble();
          _totalExpense = (data['total_expense'] as num).toDouble();
          _netSavings = (data['net_savings'] as num).toDouble();
          _breakdown = data['breakdown'] ?? [];
        });
      }
    } catch (e) {
      // Error
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _exportReport(String format) async {
    final endpoint = format == 'pdf' ? ApiEndpoints.exportPdf : ApiEndpoints.exportExcel;
    try {
      final response = await ApiClient.instance.dio.get(
        endpoint,
        options: Options(responseType: ResponseType.bytes),
      );

      if (response.statusCode == 200 && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Laporan $format berhasil diunduh.'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengekspor laporan: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('HFM - Laporan Keuangan')),
      drawer: const AppDrawer(currentRoute: '/reports'),
      body: Column(
        children: [
          // Filter section
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _reportType,
                    decoration: const InputDecoration(labelText: 'Jenis Laporan'),
                    items: List.generate(4, (index) {
                      return DropdownMenuItem<String>(
                        value: _reportTypes[index],
                        child: Text(_reportLabels[index]),
                      );
                    }),
                    onChanged: (val) {
                      setState(() => _reportType = val!);
                      _fetchReportData();
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _selectedYear,
                    decoration: const InputDecoration(labelText: 'Tahun'),
                    items: List.generate(5, (index) {
                      final y = DateTime.now().year - 2 + index;
                      return DropdownMenuItem<int>(
                        value: y,
                        child: Text(y.toString()),
                      );
                    }),
                    onChanged: (val) {
                      setState(() => _selectedYear = val!);
                      _fetchReportData();
                    },
                  ),
                ),
              ],
            ),
          ),

          // Summary section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    title: 'Total Pemasukan',
                    value: _totalIncome,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildSummaryCard(
                    title: 'Total Pengeluaran',
                    value: _totalExpense,
                    color: Colors.red,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildSummaryCard(
                    title: 'Sisa Tabungan',
                    value: _netSavings,
                    color: theme.primaryColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Export panel
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  ),
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: const Text('Export PDF'),
                  onPressed: () => _exportReport('pdf'),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  ),
                  icon: const Icon(Icons.table_chart_outlined),
                  label: const Text('Export Excel'),
                  onPressed: () => _exportReport('xlsx'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Breakdown table
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _breakdown.isEmpty
                    ? const Center(child: Text('Tidak ada data laporan ditemukan.'))
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        scrollDirection: Axis.vertical,
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: DataTable(
                            headingRowColor: WidgetStateProperty.all(theme.primaryColor.withOpacity(0.05)),
                            columns: [
                              DataColumn(label: Text(_reportType == 'daily'
                                  ? 'Tanggal'
                                  : _reportType == 'weekly'
                                      ? 'Periode'
                                      : _reportType == 'monthly'
                                          ? 'Bulan'
                                          : 'Tahun')),
                              const DataColumn(label: Text('Pemasukan', style: TextStyle(color: Colors.green))),
                              const DataColumn(label: Text('Pengeluaran', style: TextStyle(color: Colors.red))),
                              const DataColumn(label: Text('Sisa')),
                            ],
                            rows: _breakdown.map((item) {
                              double inc = (item['income'] as num).toDouble();
                              double exp = (item['expense'] as num).toDouble();
                              double net = inc - exp;

                              String label = '';
                              if (_reportType == 'daily') {
                                label = DateFormat('dd MMM yyyy').format(DateTime.parse(item['tanggal']));
                              } else if (_reportType == 'weekly') {
                                label = item['minggu'] ?? '';
                              } else if (_reportType == 'monthly') {
                                label = item['bulan'] ?? '';
                              } else {
                                label = (item['tahun'] as num).toInt().toString();
                              }

                              return DataRow(
                                cells: [
                                  DataCell(Text(label)),
                                  DataCell(Text(_currencyFormatter.format(inc), style: const TextStyle(color: Colors.green))),
                                  DataCell(Text(_currencyFormatter.format(exp), style: const TextStyle(color: Colors.red))),
                                  DataCell(Text(_currencyFormatter.format(net),
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: net >= 0 ? Colors.green : Colors.red))),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({required String title, required double value, required Color color}) {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 10, color: Colors.blueGrey, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              _currencyFormatter.format(value),
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
