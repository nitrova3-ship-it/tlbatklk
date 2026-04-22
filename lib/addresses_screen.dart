import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_theme.dart';
import 'api_service.dart';
import 'providers.dart';
import 'address_form_screen.dart';

class AddressesScreen extends StatefulWidget {
  final bool selectMode;
  const AddressesScreen({super.key, this.selectMode = false});

  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
  final ApiService _api = ApiService();
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Map<String, dynamic>>> _load() async {
    final token = context.read<AuthProvider>().token;
    if (token == null) return [];
    return _api.fetchAddresses(token);
  }

  Future<void> _addOrEdit({Map<String, dynamic>? item}) async {
    final res = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddressFormScreen(address: item)),
    );
    if (res != null) setState(() => _future = _load());
  }

  Future<void> _delete(String id) async {
    final token = context.read<AuthProvider>().token;
    if (token == null) return;
    await _api.deleteAddress(token, id);
    setState(() => _future = _load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('عناويني'), backgroundColor: AppTheme.surface, elevation: 0),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addOrEdit(),
        backgroundColor: AppTheme.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snapshot.data ?? [];
          if (list.isEmpty) return const Center(child: Text('لا توجد عناوين'));
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (context, i) {
              final a = list[i];
              final landmark = a['landmark']?.toString();
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text(a['label']?.toString().isNotEmpty == true ? a['label'].toString() : 'عنوان'),
                  subtitle: Text(
                    [a['address']?.toString(), landmark?.isNotEmpty == true ? 'أقرب علامة: $landmark' : null]
                        .where((e) => e != null && e.toString().isNotEmpty)
                        .join(' • '),
                  ),
                  onTap: widget.selectMode ? () => Navigator.pop(context, a) : null,
                  trailing: widget.selectMode
                      ? const Icon(Icons.check_circle_outline, color: AppTheme.primary)
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(icon: const Icon(Icons.edit), onPressed: () => _addOrEdit(item: a)),
                            IconButton(icon: const Icon(Icons.delete_outline, color: AppTheme.error), onPressed: () => _delete(a['id'].toString())),
                          ],
                        ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
