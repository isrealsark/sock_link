import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/providers.dart';

class PeopleScreen extends ConsumerWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      const DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: Colors.white,
          appBar: _PeopleAppBar(),
          body: TabBarView(children: [_Customers(), _Suppliers()]),
        ),
      );
}

class _PeopleAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _PeopleAppBar();
  @override
  Size get preferredSize =>
      const Size.fromHeight(kToolbarHeight + kTextTabBarHeight);
  @override
  Widget build(BuildContext context) => AppBar(
        backgroundColor: const Color.fromARGB(255, 221, 133, 1),
        foregroundColor: Colors.white,
        title: const Text(
          'Customers & suppliers',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: const TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [Tab(text: 'Customers'), Tab(text: 'Suppliers')]),
      );
}

class _Customers extends ConsumerWidget {
  const _Customers();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = ref.watch(customersProvider).valueOrNull ?? [];
    return _PeopleList(
      label: 'Add customer',
      rows: rows.map((row) => (row.name, row.phone)).toList(),
      onAdd: () => _personDialog(context, ref, true),
    );
  }
}

class _Suppliers extends ConsumerWidget {
  const _Suppliers();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = ref.watch(suppliersProvider).valueOrNull ?? [];
    return _PeopleList(
      label: 'Add supplier',
      rows: rows.map((row) => (row.name, row.phone)).toList(),
      onAdd: () => _personDialog(context, ref, false),
    );
  }
}

class _PeopleList extends StatelessWidget {
  const _PeopleList(
      {required this.onAdd, required this.rows, required this.label});
  final VoidCallback onAdd;
  final List<(String, String)> rows;
  final String label;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.white,
        floatingActionButton: FloatingActionButton.extended(
            backgroundColor: const Color.fromARGB(255, 221, 133, 1),
            foregroundColor: Colors.white,
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: Text(label)),
        body: rows.isEmpty
            ? const Center(child: Text('No records yet'))
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: rows.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, index) => Card(
                  color: Colors.orange,
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                        backgroundColor: Colors.white.withOpacity(0.3),
                        child: Text(
                          rows[index].$1.substring(0, 1).toUpperCase(),
                          style: const TextStyle(color: Colors.white),
                        )),
                    title: Text(
                      rows[index].$1,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      rows[index].$2,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                ),
              ),
      );
}

Future<void> _personDialog(
        BuildContext context, WidgetRef ref, bool customer) =>
    showDialog<void>(
      context: context,
      builder: (dialogContext) => _PersonDialog(ref: ref, customer: customer),
    );

class _PersonDialog extends StatefulWidget {
  const _PersonDialog({required this.ref, required this.customer});

  final WidgetRef ref;
  final bool customer;

  @override
  State<_PersonDialog> createState() => _PersonDialogState();
}

class _PersonDialogState extends State<_PersonDialog> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();
  bool busy = false;

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(
          widget.customer ? 'Add customer' : 'Add supplier',
          style: const TextStyle(
            color: Color.fromARGB(255, 221, 133, 1),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Name')),
          const SizedBox(height: 10),
          TextField(
              controller: phone,
              decoration: const InputDecoration(labelText: 'Phone')),
          const SizedBox(height: 10),
          TextField(
              controller: address,
              decoration: const InputDecoration(labelText: 'Address')),
        ]),
        actions: [
          TextButton(
              onPressed: busy ? null : () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: Color.fromARGB(255, 221, 133, 1),
                ),
              )),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 221, 133, 1),
              foregroundColor: Colors.white,
            ),
            onPressed: busy ? null : _save,
            child: Text(busy ? 'Saving...' : 'Save'),
          ),
        ],
      );

  Future<void> _save() async {
    if (name.text.trim().isEmpty) return;
    setState(() => busy = true);
    try {
      final db = widget.ref.read(databaseProvider);
      if (widget.customer) {
        await db.into(db.customers).insert(CustomersCompanion.insert(
            name: name.text.trim(),
            phone: Value(phone.text.trim()),
            address: Value(address.text.trim())));
      } else {
        await db.into(db.suppliers).insert(SuppliersCompanion.insert(
            name: name.text.trim(),
            phone: Value(phone.text.trim()),
            address: Value(address.text.trim())));
      }
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      setState(() => busy = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$error')));
    }
  }
}
