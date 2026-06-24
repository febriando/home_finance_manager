import 'package:flutter/material.dart';
import 'package:home_finance_manager/core/network/api_client.dart';
import 'package:home_finance_manager/core/network/api_endpoints.dart';
import 'package:home_finance_manager/core/widgets/app_drawer.dart';
import 'package:intl/intl.dart';

class ExpensePage extends StatefulWidget {
  const ExpensePage({super.key});

  @override
  State<ExpensePage> createState() => _ExpensePageState();
}

class _ExpensePageState extends State<ExpensePage> {
  final _currencyFormatter = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);
  final _searchController = TextEditingController();

  bool _isLoading = true;
  List<dynamic> _expenses = [];
  List<dynamic> _categories = [];

  int _page = 1;
  int _limit = 10;
  int _total = 0;

  // Filters
  int? _selectedFilterCategoryID;
  DateTime? _startDate;
  DateTime? _endDate;

  // Form Fields
  final _nominalController = TextEditingController();
  final _catatanController = TextEditingController();
  int? _selectedFormCategoryID;
  String _selectedPaymentMethod = 'Tunai';
  DateTime _selectedDate = DateTime.now();

  final List<String> _paymentMethods = ['Tunai', 'Transfer Bank', 'Kartu Kredit', 'E-Wallet', 'Lainnya'];

  @override
  void initState() {
    super.initState();
    _fetchCategories();
    _fetchExpenses();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _nominalController.dispose();
    _catatanController.dispose();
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

  Future<void> _fetchExpenses() async {
    setState(() => _isLoading = true);
    try {
      final queryParams = {
        'page': _page,
        'limit': _limit,
        'search': _searchController.text,
      };

      if (_selectedFilterCategoryID != null) {
        queryParams['category_id'] = _selectedFilterCategoryID!;
      }
      if (_startDate != null) {
        queryParams['start_date'] = DateFormat('yyyy-MM-dd').format(_startDate!);
      }
      if (_endDate != null) {
        queryParams['end_date'] = DateFormat('yyyy-MM-dd').format(_endDate!);
      }

      final response = await ApiClient.instance.dio.get(
        ApiEndpoints.expenses,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        setState(() {
          _expenses = data['items'] ?? [];
          _total = data['total'] ?? 0;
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

  void _showForm({Map<String, dynamic>? expense}) {
    if (expense != null) {
      _nominalController.text = (expense['nominal'] as num).toInt().toString();
      _catatanController.text = expense['catatan'] ?? '';
      _selectedFormCategoryID = expense['category']['id'];
      _selectedPaymentMethod = expense['metode_pembayaran'] ?? 'Tunai';
      _selectedDate = DateTime.parse(expense['tanggal']);
    } else {
      _nominalController.clear();
      _catatanController.clear();
      _selectedFormCategoryID = _categories.isNotEmpty ? _categories.first['id'] : null;
      _selectedPaymentMethod = 'Tunai';
      _selectedDate = DateTime.now();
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
                    expense != null ? 'Edit Pengeluaran' : 'Tambah Pengeluaran Baru',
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
                      labelText: 'Nominal',
                      prefixText: 'Rp ',
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedPaymentMethod,
                    decoration: const InputDecoration(labelText: 'Metode Pembayaran'),
                    items: _paymentMethods.map<DropdownMenuItem<String>>((method) {
                      return DropdownMenuItem<String>(
                        value: method,
                        child: Text(method),
                      );
                    }).toList(),
                    onChanged: (val) => setModalState(() => _selectedPaymentMethod = val!),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Tanggal: ${DateFormat('yyyy-MM-dd').format(_selectedDate)}',
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: _selectedDate,
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                          );
                          if (date != null) {
                            setModalState(() => _selectedDate = date);
                          }
                        },
                        child: const Text('PILIH TANGGAL'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _catatanController,
                    decoration: const InputDecoration(labelText: 'Catatan'),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _categories.isEmpty ? null : () => _saveExpense(id: expense?['id']),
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

  Future<void> _saveExpense({int? id}) async {
    if (_nominalController.text.isEmpty || _selectedFormCategoryID == null) return;

    final data = {
      'category_id': _selectedFormCategoryID,
      'nominal': double.parse(_nominalController.text),
      'tanggal': DateFormat('yyyy-MM-dd').format(_selectedDate),
      'metode_pembayaran': _selectedPaymentMethod,
      'catatan': _catatanController.text,
    };

    try {
      if (id != null) {
        await ApiClient.instance.dio.put('${ApiEndpoints.expenses}/$id', data: data);
      } else {
        await ApiClient.instance.dio.post(ApiEndpoints.expenses, data: data);
      }
      if (mounted) {
        Navigator.pop(context);
        _fetchExpenses();
      }
    } catch (e) {
      // Error
    }
  }

  Future<void> _deleteExpense(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(4))),
        title: const Text('Hapus Catatan'),
        content: const Text('Apakah Anda yakin ingin menghapus catatan pengeluaran ini?'),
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
        await ApiClient.instance.dio.delete('${ApiEndpoints.expenses}/$id');
        _fetchExpenses();
      } catch (e) {
        // Error
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('HFM - Pengeluaran')),
      drawer: const AppDrawer(currentRoute: '/expenses'),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          // Filters bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: 'Cari catatan...',
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.search),
                      onPressed: () {
                        setState(() => _page = 1);
                        _fetchExpenses();
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int?>(
                        value: _selectedFilterCategoryID,
                        decoration: const InputDecoration(labelText: 'Filter Kategori'),
                        items: [
                          const DropdownMenuItem<int?>(value: null, child: Text('Semua Kategori')),
                          ..._categories.map((cat) => DropdownMenuItem<int?>(
                                value: cat['id'],
                                child: Text(cat['name']),
                              )),
                        ],
                        onChanged: (val) {
                          setState(() {
                            _selectedFilterCategoryID = val;
                            _page = 1;
                          });
                          _fetchExpenses();
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                      ),
                      icon: const Icon(Icons.date_range),
                      label: Text(_startDate == null ? 'Rentang Tanggal' : 'Aktif'),
                      onPressed: () async {
                        final range = await showDateRangePicker(
                          context: context,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                          initialDateRange: _startDate != null && _endDate != null
                              ? DateTimeRange(start: _startDate!, end: _endDate!)
                              : null,
                          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                        );
                        if (range != null) {
                          setState(() {
                            _startDate = range.start;
                            _endDate = range.end;
                            _page = 1;
                          });
                          _fetchExpenses();
                        } else if (_startDate != null) {
                          setState(() {
                            _startDate = null;
                            _endDate = null;
                            _page = 1;
                          });
                          _fetchExpenses();
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Expenses list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _expenses.isEmpty
                    ? const Center(child: Text('Tidak ada catatan pengeluaran ditemukan.'))
                    : ListView.builder(
                        itemCount: _expenses.length,
                        itemBuilder: (context, index) {
                          final exp = _expenses[index];
                          final category = exp['category'] ?? {};
                          final color = _parseHexColor(category['color'] ?? '#0F2C59');
                          final date = DateTime.parse(exp['tanggal']);

                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            child: ListTile(
                              leading: Container(
                                width: 40,
                                height: 40,
                                color: color.withOpacity(0.1),
                                child: Icon(Icons.arrow_downward, color: color),
                              ),
                              title: Text(
                                _currencyFormatter.format(exp['nominal']),
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                '${category['name']} • ${DateFormat('dd MMM yyyy').format(date)}\nMetode: ${exp['metode_pembayaran']}${exp['catatan'] != '' ? ' • ' + exp['catatan'] : ''}',
                              ),
                              isThreeLine: true,
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined, size: 20),
                                    onPressed: () => _showForm(expense: exp),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
                                    onPressed: () => _deleteExpense(exp['id']),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),

          // Pagination bar
          if (_total > _limit)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: _page > 1
                        ? () {
                            setState(() => _page--);
                            _fetchExpenses();
                          }
                        : null,
                  ),
                  Text('Halaman $_page dari ${(_total / _limit).ceil()}'),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: _page < (_total / _limit).ceil()
                        ? () {
                            setState(() => _page++);
                            _fetchExpenses();
                          }
                        : null,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
