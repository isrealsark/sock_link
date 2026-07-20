import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/app_database.dart';
import '../../core/providers.dart';
import '../../core/utils.dart';
import '../debts/debts_screen.dart';
import '../expenses/expenses_screen.dart';
import '../inventory/inventory_screen.dart';
import '../reports/reports_screen.dart';

class MoreScreen extends ConsumerWidget {
  final BusinessData business;
  final VoidCallback onLock;
  const MoreScreen({super.key, required this.business, required this.onLock});
  @override
  Widget build(BuildContext c, WidgetRef ref) => Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 221, 133, 1),
        foregroundColor: Colors.white,
        title: const Text(
          'More',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _menuCard(c, Icons.swap_vert, 'Inventory movements',
              () => go(c, const InventoryScreen())),
          const SizedBox(height: 8),
          _menuCard(
              c, Icons.credit_score, 'Debts', () => go(c, const DebtsScreen())),
          const SizedBox(height: 8),
          _menuCard(c, Icons.receipt_long, 'Expenses',
              () => go(c, const ExpensesScreen())),
          const SizedBox(height: 8),
          _menuCard(c, Icons.bar_chart, 'Reports',
              () => go(c, const ReportsScreen())),
          const SizedBox(height: 8),
          _menuCard(c, Icons.business, 'Business settings',
              () => _settings(c, ref, business)),
          const SizedBox(height: 8),
          _menuCard(c, Icons.lock, 'Lock app', onLock)
        ],
      ));

  void go(BuildContext c, Widget w) =>
      Navigator.push(c, MaterialPageRoute(builder: (_) => w));
  Future<void> _settings(BuildContext c, WidgetRef ref, BusinessData b) async {
    final name = TextEditingController(text: b.name),
        owner = TextEditingController(text: b.ownerName),
        phone = TextEditingController(text: b.phone),
        loc = TextEditingController(text: b.location),
        tax = TextEditingController(text: b.taxRate.toString()),
        pin = TextEditingController();
    await showDialog(
        context: c,
        builder: (d) => AlertDialog(
                title: const Text(
                  'Business settings',
                  style: TextStyle(
                    color: Color.fromARGB(255, 221, 133, 1),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                content: SizedBox(
                    width: 500,
                    child: SingleChildScrollView(
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                      TextField(
                        controller: name,
                        decoration: InputDecoration(
                          labelText: 'Business name',
                          labelStyle: const TextStyle(
                            color: Color.fromARGB(255, 221, 133, 1),
                            fontWeight: FontWeight.bold,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 221, 133, 1),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 221, 133, 1),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 221, 133, 1),
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: owner,
                        decoration: InputDecoration(
                          labelText: 'Owner',
                          labelStyle: const TextStyle(
                            color: Color.fromARGB(255, 221, 133, 1),
                            fontWeight: FontWeight.bold,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 221, 133, 1),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 221, 133, 1),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 221, 133, 1),
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: phone,
                        decoration: InputDecoration(
                          labelText: 'Phone',
                          labelStyle: const TextStyle(
                            color: Color.fromARGB(255, 221, 133, 1),
                            fontWeight: FontWeight.bold,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 221, 133, 1),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 221, 133, 1),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 221, 133, 1),
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: loc,
                        decoration: InputDecoration(
                          labelText: 'Location',
                          labelStyle: const TextStyle(
                            color: Color.fromARGB(255, 221, 133, 1),
                            fontWeight: FontWeight.bold,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 221, 133, 1),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 221, 133, 1),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 221, 133, 1),
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: tax,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Tax rate (%)',
                          labelStyle: const TextStyle(
                            color: Color.fromARGB(255, 221, 133, 1),
                            fontWeight: FontWeight.bold,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 221, 133, 1),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 221, 133, 1),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 221, 133, 1),
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: pin,
                        maxLength: 4,
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'New PIN (leave blank to keep current)',
                          labelStyle: const TextStyle(
                            color: Color.fromARGB(255, 221, 133, 1),
                            fontWeight: FontWeight.bold,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 221, 133, 1),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 221, 133, 1),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 221, 133, 1),
                              width: 2,
                            ),
                          ),
                        ),
                      )
                    ]))),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(d),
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
                      onPressed: () async {
                        final db = ref.read(databaseProvider);
                        await (db.update(db.businesses)
                              ..where((t) => t.id.equals(b.id)))
                            .write(BusinessesCompanion(
                                name: Value(name.text.trim()),
                                ownerName: Value(owner.text.trim()),
                                phone: Value(phone.text.trim()),
                                location: Value(loc.text.trim()),
                                taxRate: Value(double.tryParse(tax.text) ?? 0),
                                pinHash: pin.text.isEmpty
                                    ? const Value.absent()
                                    : Value(hashPin(pin.text))));
                        if (d.mounted) Navigator.pop(d);
                      },
                      child: const Text('Save'))
                ]));
    for (final x in [name, owner, phone, loc, tax, pin]) x.dispose();
  }

  Widget _menuCard(
      BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return Card(
      color: Colors.orange,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.white),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        trailing: const Icon(Icons.arrow_forward, color: Colors.white),
        onTap: onTap,
      ),
    );
  }
}
