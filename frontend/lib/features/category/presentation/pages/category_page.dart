import 'package:flutter/material.dart';
import 'package:home_finance_manager/core/network/api_client.dart';
import 'package:home_finance_manager/core/network/api_endpoints.dart';
import 'package:home_finance_manager/core/widgets/app_drawer.dart';

class CategoryPage extends StatefulWidget {
  const CategoryPage({super.key});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  bool _isLoading = true;
  List<dynamic> _categories = [];

  final _nameController = TextEditingController();
  String _selectedType = 'expense';
  String _selectedIcon = 'payment';
  String _selectedColor = '#0F2C59';

  final List<String> _colors = ['#0F2C59', '#4F709C', '#D8D9DA', '#D21312', '#22A699', '#F29727', '#6C3428', '#865DFF'];
  final List<String> _icons = ['payment', 'shopping_cart', 'restaurant', 'commute', 'home', 'school', 'work', 'volunteer_activism'];

  @override
  void initState() {
    super.initState();
    _fetchCategories();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _fetchCategories() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiClient.instance.dio.get(ApiEndpoints.categories);
      if (response.statusCode == 200 && response.data['success'] == true) {
        setState(() {
          _categories = response.data['data'] ?? [];
        });
      }
    } catch (e) {
      // Handle error
    } finally {
      setState(() => _isLoading = false);
    }
  }

  IconData _getIconData(String name) {
    switch (name) {
      case 'payment':
        return Icons.payment;
      case 'shopping_cart':
        return Icons.shopping_cart;
      case 'restaurant':
        return Icons.restaurant;
      case 'commute':
        return Icons.commute;
      case 'home':
        return Icons.home;
      case 'school':
        return Icons.school;
      case 'work':
        return Icons.work;
      default:
        return Icons.volunteer_activism;
    }
  }

  Color _parseHexColor(String hex) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }

  void _showForm({Map<String, dynamic>? category}) {
    if (category != null) {
      _nameController.text = category['name'] ?? '';
      _selectedType = category['type'] ?? 'expense';
      _selectedIcon = category['icon'] ?? 'payment';
      _selectedColor = category['color'] ?? '#0F2C59';
    } else {
      _nameController.clear();
      _selectedType = 'expense';
      _selectedIcon = 'payment';
      _selectedColor = '#0F2C59';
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
                    category != null ? 'Edit Kategori' : 'Tambah Kategori Baru',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Nama Kategori'),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedType,
                    decoration: const InputDecoration(labelText: 'Tipe'),
                    items: const [
                      DropdownMenuItem(value: 'income', child: Text('Pemasukan (Income)')),
                      DropdownMenuItem(value: 'expense', child: Text('Pengeluaran (Expense)')),
                    ],
                    onChanged: (val) => setModalState(() => _selectedType = val!),
                  ),
                  const SizedBox(height: 16),
                  Text('Pilih Warna', style: theme.textTheme.bodySmall),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _colors.length,
                      itemBuilder: (context, index) {
                        final colorHex = _colors[index];
                        final color = _parseHexColor(colorHex);
                        final isSelected = _selectedColor == colorHex;
                        return GestureDetector(
                          onTap: () => setModalState(() => _selectedColor = colorHex),
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            width: 40,
                            height: 40,
                            color: color,
                            child: isSelected ? const Icon(Icons.check, color: Colors.white) : null,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Pilih Ikon', style: theme.textTheme.bodySmall),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _icons.length,
                      itemBuilder: (context, index) {
                        final iconName = _icons[index];
                        final icon = _getIconData(iconName);
                        final isSelected = _selectedIcon == iconName;
                        return GestureDetector(
                          onTap: () => setModalState(() => _selectedIcon = iconName),
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isSelected ? theme.primaryColor : const Color(0xFFE2E8F0),
                                width: 2,
                              ),
                            ),
                            child: Icon(icon, color: isSelected ? theme.primaryColor : Colors.blueGrey),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => _saveCategory(id: category?['id']),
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

  Future<void> _saveCategory({int? id}) async {
    if (_nameController.text.isEmpty) return;

    final data = {
      'name': _nameController.text,
      'type': _selectedType,
      'icon': _selectedIcon,
      'color': _selectedColor,
    };

    try {
      if (id != null) {
        await ApiClient.instance.dio.put('${ApiEndpoints.categories}/$id', data: data);
      } else {
        await ApiClient.instance.dio.post(ApiEndpoints.categories, data: data);
      }
      if (mounted) {
        Navigator.pop(context);
        _fetchCategories();
      }
    } catch (e) {
      // Error logging
    }
  }

  Future<void> _deleteCategory(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(4))),
        title: const Text('Hapus Kategori'),
        content: const Text('Menghapus kategori akan berdampak pada laporan transaksi kategori ini. Yakin ingin menghapus?'),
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
        await ApiClient.instance.dio.delete('${ApiEndpoints.categories}/$id');
        _fetchCategories();
      } catch (e) {
        // Error handling
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('HFM - Kategori')),
      drawer: const AppDrawer(currentRoute: '/categories'),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _categories.isEmpty
              ? const Center(child: Text('Kategori kosong. Tambahkan kategori baru.'))
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 200,
                    childAspectRatio: 3 / 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final color = _parseHexColor(cat['color'] ?? '#0F2C59');
                    final icon = _getIconData(cat['icon'] ?? 'payment');

                    return Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  color: color.withOpacity(0.1),
                                  child: Icon(icon, color: color),
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit_outlined, size: 18),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      onPressed: () => _showForm(category: cat),
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      onPressed: () => _deleteCategory(cat['id']),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const Spacer(),
                            Text(
                              cat['name'] ?? '',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              cat['type'] == 'income' ? 'Pemasukan' : 'Pengeluaran',
                              style: TextStyle(
                                fontSize: 11,
                                color: cat['type'] == 'income' ? Colors.green : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
