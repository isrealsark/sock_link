import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/app_database.dart';
import '../../core/providers.dart';
import '../../core/utils.dart';

class SaleDetailScreen extends ConsumerWidget {
  final SaleData sale;
  const SaleDetailScreen({super.key, required this.sale});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(databaseProvider);
    final textColor = Color.fromARGB(255, 221, 133, 1);
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: const Color.fromARGB(255, 221, 133, 1),
          foregroundColor: Colors.white,
          title: Text(
            sale.invoiceNumber,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: FutureBuilder(
            future: Future.wait(
                [db.saleItemsFor(sale.id), db.paymentsFor(sale.id)]),
            builder: (c, s) {
              if (!s.hasData)
                return const Center(child: CircularProgressIndicator());
              final items = s.data![0] as List<SaleItemData>;
              final pays = s.data![1] as List<PaymentData>;
              return ListView(padding: const EdgeInsets.all(16), children: [
                Text(shortDate(sale.createdAt),
                    style: TextStyle(color: textColor)),
                const SizedBox(height: 16),
                ...items.map((i) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title:
                        Text(i.productName, style: TextStyle(color: textColor)),
                    subtitle: Text('${i.quantity} × ${money(i.unitPrice)}',
                        style: TextStyle(color: textColor)),
                    trailing: Text(money(i.total),
                        style: TextStyle(color: textColor)))),
                const Divider(),
                _line('Subtotal', sale.subtotal, color: textColor),
                _line('Discount', sale.discount, color: textColor),
                _line('Tax', sale.tax, color: textColor),
                _line('Total', sale.total, b: true, color: textColor),
                _line('Paid', sale.paid, color: textColor),
                _line('Balance', sale.total - sale.paid, color: textColor),
                const SizedBox(height: 20),
                Text('Payments',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: textColor)),
                ...pays.map((p) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(p.method.toUpperCase(),
                        style: TextStyle(color: textColor)),
                    subtitle: Text(
                        [p.network, p.phone, p.reference]
                            .whereType<String>()
                            .where((e) => e.isNotEmpty)
                            .join(' • '),
                        style: TextStyle(color: textColor)),
                    trailing: Text(money(p.amount),
                        style: TextStyle(color: textColor))))
              ]);
            }));
  }
}

Widget _line(String a, double v, {bool b = false, Color? color}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(a, style: TextStyle(color: color)),
      Text(money(v),
          style: (b
                  ? const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)
                  : const TextStyle())
              .copyWith(color: color))
    ]));
