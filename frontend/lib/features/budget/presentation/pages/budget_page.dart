import 'package:flutter/material.dart';
import 'package:home_finance_manager/core/network/api_client.dart';
import 'package:home_finance_manager/core/network/api_endpoints.dart';
import 'package:home_finance_manager/core/widgets/app_drawer.dart';
import 'package:intl/intl.dart';

class BudgetPage extends StatefulWidget {
  const BudgetPage({super.key});

  @override
  State<BudgetPage> createState() => _BudgetPageState();
}

class _BudgetPageState extends State<BudgetPage> {
  final _currencyFormatter = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);

  bool _isLoading = true;
  List<dynamic> _budgetsProgress = [];
  List<dynamic> _categories = [];

  // Form Fields
  final _nominalController = TextEditingController();
  int? _selectedFormCategoryID;
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  final List<String> _months = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];

  @override
  void initState() {
    super.initState();
    _fetchCategories();
    _fetchBudgetsProgress();
  }

  @override
  void dispose() {
    _nominalController.dispose();
    super.dispose();
  }

  Future<void> _fetchCategories() async {
    try {
      final response = await ApiClient.instance.dio.get(ApiEndpoints.categories);
      if (response.statusCode == 200 && response.data['success'] == true) {
        setState(() {
          _categories = (response.data['data'] as List)
              .where((cat) => cat['type'] == 'expense')
              .toList();
        });
      }
    } catch (e) {
      // Error
    }
  }

  Future<void> _fetchBudgetsProgress() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiClient.instance.dio.get(
        ApiEndpoints.budgetProgress,
        queryParameters: {
          'month': _selectedMonth,
          'year': _selectedYear,
        },
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        setState(() {
          _budgetsProgress = response.data['data'] ?? [];
        });
      }
    } catch (e) {
      // Error
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Color _parseHexColor(String hex) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }

  void _showForm({Map<String, dynamic>? budget}) {
    if (budget != null) {
      _nominalController.text = (budget['limit'] as num).toInt().toString();
      _selectedFormCategoryID = budget['category']['id'];
    } else {
      _nominalController.clear();
      _selectedFormCategoryID = _categories.isNotEmpty ? _categories.first['id'] : null;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (context) {
        final theme = Theme.of(context);
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    budget != null ? 'Edit Budget' : 'Tambah Budget Baru',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  if (_categories.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8.0),
                      child: Text(
                        'Silakan buat kategori tipe Pengeluaran terlebih dahulu.',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  DropdownButtonFormField<int>(
                    value: _selectedFormCategoryID,
                    decoration: const InputDecoration(labelText: 'Kategori Pengeluaran'),
                    items: _categories.map<DropdownMenuItem<int>>((cat) {
                      return DropdownMenuItem<int>(
                        value: cat['id'],
                        child: Text(cat['name']),
                      );
                    }).toList(),
                    onChanged: _categories.isEmpty
                        ? null
                        : (val) => setModalState(() => _selectedFormCategoryID = val),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _nominalController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Nominal Limit',
                      prefixText: 'Rp ',
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _categories.isEmpty ? null : () => _saveBudget(categoryId: budget?['category_id']),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                    ),
                    child: const Text('SIMPAN'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _saveBudget({int? categoryId}) async {
    if (_nominalController.text.isEmpty || _selectedFormCategoryID == null) return;

    final data = {
      'category_id': _selectedFormCategoryID,
      'nominal': double.parse(_nominalController.text),
      'bulan': _selectedMonth,
      'tahun': _selectedYear,
    };

    try {
      if (categoryId != null) {
        // GORM DB find by id or composite update. In our handler, PUT /budgets/:id is implemented.
        // We'll fetch budgets for the month and get the budget ID to perform PUT.
        final budgetsResponse = await ApiClient.instance.dio.get(
          ApiEndpoints.budgets,
          queryParameters: {'month': _selectedMonth, 'year': _selectedYear},
        );
        int? budgetID;
        if (budgetsResponse.statusCode == 200 && budgetsResponse.data['success'] == true) {
          final list = budgetsResponse.data['data'] as List;
          for (var b in list) {
            if (b['category']['id'] == categoryId) {
              budgetID = b['id'];
              break;
            }
          }
        }

        if (budgetID != null) {
          await ApiClient.instance.dio.put('${ApiEndpoints.budgets}/$budgetID', data: data);
        }
      } else {
        await ApiClient.instance.dio.post(ApiEndpoints.budgets, data: data);
      }

      if (mounted) {
        Navigator.pop(context);
        _fetchBudgetsProgress();
      }
    } catch (e) {
      // Error
    }
  }

  Future<void> _deleteBudget(int categoryId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(4))),
        title: const Text('Hapus Budget'),
        content: const Text('Apakah Anda yakin ingin menghapus budget untuk kategori ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final budgetsResponse = await ApiClient.instance.dio.get(
          ApiEndpoints.budgets,
          queryParameters: {'month': _selectedMonth, 'year': _selectedYear},
        );
        int? budgetID;
        if (budgetsResponse.statusCode == 200 && budgetsResponse.data['success'] == true) {
          final list = budgetsResponse.data['data'] as List;
          for (var b in list) {
            if (b['category']['id'] == categoryId) {
              budgetID = b['id'];
              break;
            }
          }
        }

        if (budgetID != null) {
          await ApiClient.instance.dio.delete('${ApiEndpoints.budgets}/$budgetID');
          _fetchBudgetsProgress();
        }
      } catch (e) {
        // Error
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('HFM - Budget Bulanan')),
      drawer: const AppDrawer(currentRoute: '/budgets'),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          // Month Year selector
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _selectedMonth,
                    decoration: const InputDecoration(labelText: 'Bulan'),
                    items: List.generate(12, (index) {
                      return DropdownMenuItem<int>(
                        value: index + 1,
                        child: Text(_months[index]),
                      );
                    }),
                    onChanged: (val) {
                      setState(() => _selectedMonth = val!);
                      _fetchBudgetsProgress();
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
                      _fetchBudgetsProgress();
                    },
                  ),
                ),
              ],
            ),
          ),

          // Budget progress list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _budgetsProgress.isEmpty
                    ? const Center(child: Text('Belum ada anggaran yang diatur untuk bulan ini.'))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _budgetsProgress.length,
                        itemBuilder: (context, index) {
                          final bgt = _budgetsProgress[index];
                          final category = bgt['category'] ?? {};
                          final color = _parseHexColor(category['color'] ?? '#0F2C59');
                          final limit = (bgt['limit'] as num).toDouble();
                          final spent = (bgt['spent'] as num).toDouble();
                          final remaining = (bgt['remaining'] as num).toDouble();
                          final progressPct = (bgt['progress'] as num).toDouble();

                          final isCritical = progressPct >= 100;
                          final isWarning = progressPct >= 90 && progressPct < 100;

                          Color progressColor = theme.primaryColor;
                          if (isCritical) {
                            progressColor = Colors.red;
                          } else if (isWarning) {
                            progressColor = Colors.amber;
                          }

                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            width: 12,
                                            height: 12,
                                            color: color,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            category['name'] ?? '',
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                          ),
                                        ],
                                      ),
                                      Row(
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.edit_outlined, size: 20),
                                            onPressed: () => _showForm(budget: bgt),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
                                            onPressed: () => _deleteBudget(bgt['category_id']),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('Terpakai: ${_currencyFormatter.format(spent)}'),
                                      Text(
                                        spent > limit
                                            ? 'Over: ${_currencyFormatter.format(spent - limit)}'
                                            : 'Sisa: ${_currencyFormatter.format(remaining)}',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: spent > limit ? Colors.red : Colors.green,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  LinearProgressIndicator(
                                    value: (spent / limit).clamp(0.0, 1.0),
                                    backgroundColor: const Color(0xFFE2E8F0),
                                    valueColor: AlwaysStoppedAnimation(progressColor),
                                    minHeight: 8,
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Limit: ${_currencyFormatter.format(limit)}',
                                        style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
                                      ),
                                      Text(
                                        '${progressPct.toStringAsFixed(0)}% terpakai',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: progressColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
