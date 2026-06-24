import 'package:flutter/material.dart';
import 'package:home_finance_manager/core/network/api_client.dart';
import 'package:home_finance_manager/core/network/api_endpoints.dart';
import 'package:home_finance_manager/core/widgets/app_drawer.dart';
import 'package:intl/intl.dart';

class IncomePage extends StatefulWidget {
  const IncomePage({super.key});

  @override
  State<IncomePage> createState() => _IncomePageState();
}

class _IncomePageState extends State<IncomePage> {
  final _currencyFormatter = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);
  final _searchController = TextEditingController();

  bool _isLoading = true;
  List<dynamic> _incomes = [];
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
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _fetchCategories();
    _fetchIncomes();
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
          // Filter only income type categories
          _categories = (response.data['data'] as List)
              .where((cat) => cat['type'] == 'income')
              .toList();
        });
      }
    } catch (e) {
      // Error
    }
  }

  Future<void> _fetchIncomes() async {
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
        ApiEndpoints.incomes,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        setState(() {
          _incomes = data['items'] ?? [];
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

  void _showForm({Map<String, dynamic>? income}) {
    if (income != null) {
      _nominalController.text = (income['nominal'] as num).toInt().toString();
      _catatanController.text = income['catatan'] ?? '';
      _selectedFormCategoryID = income['category']['id'];
      _selectedDate = DateTime.parse(income['tanggal']);
    } else {
      _nominalController.clear();
      _catatanController.clear();
      _selectedFormCategoryID = _categories.isNotEmpty ? _categories.first['id'] : null;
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
                    income != null ? 'Edit Pemasukan' : 'Tambah Pemasukan Baru',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  if (_categories.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8.0),
                      child: Text(
                        'Silakan buat kategori tipe Pemasukan terlebih dahulu.',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  DropdownButtonFormField<int>(
                    value: _selectedFormCategoryID,
                    decoration: const InputDecoration(labelText: 'Kategori Pemasukan'),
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
                    onPressed: _categories.isEmpty ? null : () => _saveIncome(id: income?['id']),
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

  Future<void> _saveIncome({int? id}) async {
    if (_nominalController.text.isEmpty || _selectedFormCategoryID == null) return;

    final data = {
      'category_id': _selectedFormCategoryID,
      'nominal': double.parse(_nominalController.text),
      'tanggal': DateFormat('yyyy-MM-dd').format(_selectedDate),
      'catatan': _catatanController.text,
    };

    try {
      if (id != null) {
        await ApiClient.instance.dio.put('${ApiEndpoints.incomes}/$id', data: data);
      } else {
        await ApiClient.instance.dio.post(ApiEndpoints.incomes, data: data);
      }
      if (mounted) {
        Navigator.pop(context);
        _fetchIncomes();
      }
    } catch (e) {
      // Error
    }
  }

  Future<void> _deleteIncome(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(4))),
        title: const Text('Hapus Catatan'),
        content: const Text('Apakah Anda yakin ingin menghapus catatan pemasukan ini?'),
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
        await ApiClient.instance.dio.delete('${ApiEndpoints.incomes}/$id');
        _fetchIncomes();
      } catch (e) {
        // Error
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('HFM - Pemasukan')),
      drawer: const AppDrawer(currentRoute: '/incomes'),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          // Filter/Search bar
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
                        _fetchIncomes();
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
                          _fetchIncomes();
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
                          _fetchIncomes();
                        } else if (_startDate != null) {
                          // Clear range
                          setState(() {
                            _startDate = null;
                            _endDate = null;
                            _page = 1;
                          });
                          _fetchIncomes();
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Incomes list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _incomes.isEmpty
                    ? const Center(child: Text('Tidak ada catatan pemasukan ditemukan.'))
                    : ListView.builder(
                        itemCount: _incomes.length,
                        itemBuilder: (context, index) {
                          final inc = _incomes[index];
                          final category = inc['category'] ?? {};
                          final color = _parseHexColor(category['color'] ?? '#0F2C59');
                          final date = DateTime.parse(inc['tanggal']);

                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            child: ListTile(
                              leading: Container(
                                width: 40,
                                height: 40,
                                color: color.withOpacity(0.1),
                                child: Icon(Icons.arrow_upward, color: color),
                              ),
                              title: Text(
                                _currencyFormatter.format(inc['nominal']),
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                '${category['name']} • ${DateFormat('dd MMM yyyy').format(date)}${inc['catatan'] != '' ? '\n' + inc['catatan'] : ''}',
                              ),
                              isThreeLine: inc['catatan'] != '',
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined, size: 20),
                                    onPressed: () => _showForm(income: inc),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
                                    onPressed: () => _deleteIncome(inc['id']),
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
                            _fetchIncomes();
                          }
                        : null,
                  ),
                  Text('Halaman $_page dari ${(_total / _limit).ceil()}'),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: _page < (_total / _limit).ceil()
                        ? () {
                            setState(() => _page++);
                            _fetchIncomes();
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
