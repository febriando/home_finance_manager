import 'package:flutter/material.dart';
import 'package:home_finance_manager/core/network/api_client.dart';
import 'package:home_finance_manager/core/network/api_endpoints.dart';
import 'package:home_finance_manager/core/widgets/app_drawer.dart';
import 'package:intl/intl.dart';

class SavingPage extends StatefulWidget {
  const SavingPage({super.key});

  @override
  State<SavingPage> createState() => _SavingPageState();
}

class _SavingPageState extends State<SavingPage> {
  final _currencyFormatter = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);

  bool _isLoading = true;
  List<dynamic> _savings = [];

  // Form Fields
  final _namaTargetController = TextEditingController();
  final _targetNominalController = TextEditingController();
  final _terkumpulController = TextEditingController();
  DateTime _selectedDeadline = DateTime.now().add(const Duration(days: 30));

  @override
  void initState() {
    super.initState();
    _fetchSavings();
  }

  @override
  void dispose() {
    _namaTargetController.dispose();
    _targetNominalController.dispose();
    _terkumpulController.dispose();
    super.dispose();
  }

  Future<void> _fetchSavings() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiClient.instance.dio.get(ApiEndpoints.savings);
      if (response.statusCode == 200 && response.data['success'] == true) {
        setState(() {
          _savings = response.data['data'] ?? [];
        });
      }
    } catch (e) {
      // Error
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showForm({Map<String, dynamic>? saving}) {
    if (saving != null) {
      _namaTargetController.text = saving['nama_target'] ?? '';
      _targetNominalController.text = (saving['target_nominal'] as num).toInt().toString();
      _terkumpulController.text = (saving['terkumpul'] as num).toInt().toString();
      _selectedDeadline = DateTime.parse(saving['deadline']);
    } else {
      _namaTargetController.clear();
      _targetNominalController.clear();
      _terkumpulController.text = '0';
      _selectedDeadline = DateTime.now().add(const Duration(days: 30));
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
                    saving != null ? 'Edit Target Tabungan' : 'Tambah Target Tabungan',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _namaTargetController,
                    decoration: const InputDecoration(labelText: 'Nama Target Tabungan'),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _targetNominalController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Nominal Target',
                      prefixText: 'Rp ',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _terkumpulController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Jumlah Terkumpul Saat Ini',
                      prefixText: 'Rp ',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Deadline: ${DateFormat('yyyy-MM-dd').format(_selectedDeadline)}',
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: _selectedDeadline,
                            firstDate: DateTime.now().subtract(const Duration(days: 1)),
                            lastDate: DateTime(2100),
                            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                          );
                          if (date != null) {
                            setModalState(() => _selectedDeadline = date);
                          }
                        },
                        child: const Text('PILIH DEADLINE'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => _saveSaving(id: saving?['id']),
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

  Future<void> _saveSaving({int? id}) async {
    if (_namaTargetController.text.isEmpty || _targetNominalController.text.isEmpty) return;

    final data = {
      'nama_target': _namaTargetController.text,
      'target_nominal': double.parse(_targetNominalController.text),
      'terkumpul': double.parse(_terkumpulController.text.isEmpty ? '0' : _terkumpulController.text),
      'deadline': DateFormat('yyyy-MM-dd').format(_selectedDeadline),
    };

    try {
      if (id != null) {
        await ApiClient.instance.dio.put('${ApiEndpoints.savings}/$id', data: data);
      } else {
        await ApiClient.instance.dio.post(ApiEndpoints.savings, data: data);
      }
      if (mounted) {
        Navigator.pop(context);
        _fetchSavings();
      }
    } catch (e) {
      // Error
    }
  }

  Future<void> _addFunds(Map<String, dynamic> saving) async {
    final amountController = TextEditingController();
    final confirm = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(4))),
        title: Text('Tambahkan Tabungan: ${saving['nama_target']}'),
        content: TextField(
          controller: amountController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Jumlah Nominal Tambahan',
            prefixText: 'Rp ',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, null), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))),
            onPressed: () {
              if (amountController.text.isNotEmpty) {
                Navigator.pop(context, double.parse(amountController.text));
              } else {
                Navigator.pop(context, null);
              }
            },
            child: const Text('Tambahkan'),
          ),
        ],
      ),
    );

    if (confirm != null && confirm > 0) {
      final currentTerkumpul = (saving['terkumpul'] as num).toDouble();
      final newTerkumpul = currentTerkumpul + confirm;

      final data = {
        'nama_target': saving['nama_target'],
        'target_nominal': saving['target_nominal'],
        'terkumpul': newTerkumpul,
        'deadline': saving['deadline'].substring(0, 10),
      };

      try {
        await ApiClient.instance.dio.put('${ApiEndpoints.savings}/${saving['id']}', data: data);
        _fetchSavings();
      } catch (e) {
        // Error
      }
    }
  }

  Future<void> _deleteSaving(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(4))),
        title: const Text('Hapus Target'),
        content: const Text('Apakah Anda yakin ingin menghapus target tabungan ini?'),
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
        await ApiClient.instance.dio.delete('${ApiEndpoints.savings}/$id');
        _fetchSavings();
      } catch (e) {
        // Error
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('HFM - Target Tabungan')),
      drawer: const AppDrawer(currentRoute: '/savings'),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _savings.isEmpty
              ? const Center(child: Text('Belum ada target tabungan yang diatur.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _savings.length,
                  itemBuilder: (context, index) {
                    final sv = _savings[index];
                    final target = (sv['target_nominal'] as num).toDouble();
                    final terkumpul = (sv['terkumpul'] as num).toDouble();
                    final progressPct = (sv['progress'] as num).toDouble();
                    final deadline = DateTime.parse(sv['deadline']);

                    final isReached = terkumpul >= target;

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
                                Expanded(
                                  child: Text(
                                    sv['nama_target'] ?? '',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit_outlined, size: 20),
                                      onPressed: () => _showForm(saving: sv),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
                                      onPressed: () => _deleteSaving(sv['id']),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Deadline: ${DateFormat('dd MMM yyyy').format(deadline)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: deadline.isBefore(DateTime.now()) && !isReached ? Colors.red : Colors.slate,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Terkumpul: ${_currencyFormatter.format(terkumpul)}'),
                                Text(
                                  isReached ? 'Tercapai!' : 'Kekurangan: ${_currencyFormatter.format(target - terkumpul)}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isReached ? Colors.green : theme.primaryColor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: (terkumpul / target).clamp(0.0, 1.0),
                              backgroundColor: const Color(0xFFE2E8F0),
                              valueColor: AlwaysStoppedAnimation(
                                isReached ? Colors.green : theme.primaryColor,
                              ),
                              minHeight: 8,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Target: ${_currencyFormatter.format(target)}',
                                  style: const TextStyle(fontSize: 12, color: Colors.slate),
                                ),
                                Text(
                                  '${progressPct.toStringAsFixed(0)}%',
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            if (!isReached) ...[
                              const SizedBox(height: 12),
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: theme.primaryColor.withOpacity(0.1),
                                  foregroundColor: theme.primaryColor,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                ),
                                icon: const Icon(Icons.add),
                                label: const Text('TABUNG SEKARANG'),
                                onPressed: () => _addFunds(sv),
                              ),
                            ]
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
