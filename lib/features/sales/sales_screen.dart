import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';
import '../../core/utils.dart';
import '../debts/debts_screen.dart';
import 'checkout_screen.dart';
import 'sale_detail_screen.dart';

class SalesScreen extends ConsumerWidget {
  const SalesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(salesProvider);
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: const Color.fromARGB(255, 221, 133, 1),
          foregroundColor: Colors.white,
          title: const Text(
            'Sales',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            IconButton(
              tooltip: 'Outstanding debts',
              icon: const Icon(Icons.account_balance_wallet_outlined),
              color: Colors.white,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DebtsScreen()),
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
            backgroundColor: const Color.fromARGB(255, 221, 133, 1),
            foregroundColor: Colors.white,
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const CheckoutScreen())),
            icon: const Icon(Icons.add),
            label: const Text('New sale')),
        body: s.when(
            data: (rows) => rows.isEmpty
                ? const Center(child: Text('No sales yet'))
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: rows.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (c, i) {
                      final x = rows[i];
                      return Card(
                          color: Colors.orange,
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ListTile(
                              onTap: () => Navigator.push(
                                  c,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          SaleDetailScreen(sale: x))),
                              title: Text(
                                x.invoiceNumber,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                shortDate(x.createdAt),
                                style: const TextStyle(color: Colors.white70),
                              ),
                              trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(money(x.total),
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold)),
                                    Text(x.status,
                                        style: const TextStyle(
                                            color: Colors.white70))
                                  ])));
                    }),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('$e')));
  }
}
