import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/database/app_database.dart';
import '../../core/payments/paystack_service.dart';
import '../../core/providers.dart';
import '../../core/utils.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});
  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final Map<int, double> cart = {};
  final paid = TextEditingController();
  final paymentPhone = TextEditingController();
  int? customer;
  double discount = 0;
  String method = 'cash';
  String? paystackReference;
  bool busy = false;

  @override
  void dispose() {
    paid.dispose();
    paymentPhone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productsProvider).valueOrNull ?? [];
    final customers = ref.watch(customersProvider).valueOrNull ?? [];
    final lines = cart.entries
        .where((entry) => entry.value > 0)
        .map((entry) => CartLine(
            products.firstWhere((product) => product.id == entry.key),
            entry.value))
        .toList();
    final subtotal = lines.fold<double>(
        0, (sum, line) => sum + line.quantity * line.product.sellingPrice);
    final total = (subtotal - discount).clamp(0, double.infinity).toDouble();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 221, 133, 1),
        foregroundColor: Colors.white,
        title: const Text(
          'Checkout',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        DropdownButtonFormField<int?>(
          initialValue: customer,
          dropdownColor: const Color.fromARGB(255, 221, 133, 1),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
          iconEnabledColor: Colors.white,
          decoration: InputDecoration(
            labelText: 'Customer (required for credit)',
            filled: true,
            fillColor: const Color.fromARGB(255, 221, 133, 1),
            labelStyle: const TextStyle(
              color: Colors.white,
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
          items: [
            const DropdownMenuItem<int?>(
              value: null,
              child: Text(
                'Walk-in customer',
                style: TextStyle(color: Colors.white),
              ),
            ),
            ...customers.map((item) => DropdownMenuItem<int?>(
                  value: item.id,
                  child: Text(
                    item.name,
                    style: const TextStyle(color: Colors.white),
                  ),
                )),
          ],
          onChanged: (value) => setState(() {
            customer = value;
            if (value != null) {
              paymentPhone.text =
                  customers.firstWhere((item) => item.id == value).phone;
            }
          }),
        ),
        const SizedBox(height: 16),
        Text(
          'Products',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: const Color.fromARGB(255, 221, 133, 1),
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        ...products.map((product) {
          final count = cart[product.id] ?? 0;
          return Card(
            color: Colors.orange,
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              title: Text(
                product.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                '${money(product.sellingPrice)} • Stock ${product.quantity}',
                style: const TextStyle(color: Colors.white70),
              ),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(
                  onPressed: count > 0
                      ? () => setState(() => cart[product.id] =
                          (count - 1).clamp(0, double.infinity))
                      : null,
                  icon: const Icon(Icons.remove, color: Colors.white),
                  color: Colors.white,
                ),
                Text('$count', style: const TextStyle(color: Colors.white)),
                IconButton(
                  onPressed: count < product.quantity
                      ? () => setState(() => cart[product.id] = count + 1)
                      : null,
                  icon: const Icon(Icons.add, color: Colors.white),
                  color: Colors.white,
                ),
              ]),
            ),
          );
        }),
        const SizedBox(height: 16),
        TextField(
          keyboardType: TextInputType.number,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
          decoration: InputDecoration(
            labelText: 'Discount',
            filled: true,
            fillColor: const Color.fromARGB(255, 221, 133, 1),
            labelStyle: const TextStyle(
              color: Colors.white,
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
          onChanged: (value) =>
              setState(() => discount = double.tryParse(value) ?? 0),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: method,
          dropdownColor: const Color.fromARGB(255, 221, 133, 1),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
          iconEnabledColor: Colors.white,
          decoration: InputDecoration(
            labelText: 'Payment method',
            filled: true,
            fillColor: const Color.fromARGB(255, 221, 133, 1),
            labelStyle: const TextStyle(
              color: Colors.white,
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
          items: const [
            DropdownMenuItem(
              value: 'cash',
              child: Text(
                'Cash',
                style: TextStyle(color: Colors.white),
              ),
            ),
            DropdownMenuItem(
              value: 'momo',
              child: Text(
                'Mobile Money / Paystack',
                style: TextStyle(color: Colors.white),
              ),
            ),
            DropdownMenuItem(
              value: 'credit',
              child: Text(
                'Credit',
                style: TextStyle(color: Colors.white),
              ),
            ),
            DropdownMenuItem(
              value: 'split',
              child: Text(
                'Split / partial',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
          onChanged: (value) => setState(() {
            method = value!;
            paystackReference = null;
          }),
        ),
        const SizedBox(height: 12),
        if (method == 'momo') ...[
          TextField(
            controller: paymentPhone,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: 'Customer mobile number',
              hintText: 'e.g. 024 123 4567',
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
          Text(
            paystackReference == null
                ? 'Paystack Checkout will open. Select Mobile Money and the customer network there.'
                : 'Complete payment in Paystack Checkout, then return and verify it.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: const Color.fromARGB(255, 221, 133, 1),
                ),
          ),
        ],
        if (method == 'split')
          TextField(
            controller: paid,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Amount paid now',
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
        const SizedBox(height: 18),
        Card(
          color: Colors.orange,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              _row('Subtotal', subtotal),
              _row('Discount', discount),
              const Divider(color: Colors.white70),
              _row('Total', total, bold: true)
            ]),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: const Color.fromARGB(255, 221, 133, 1),
            foregroundColor: Colors.white,
          ),
          onPressed:
              busy || lines.isEmpty ? null : () => _completeSale(lines, total),
          child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(busy
                  ? 'Please wait...'
                  : method == 'momo'
                      ? paystackReference == null
                          ? 'Open Paystack checkout'
                          : 'Verify payment & complete sale'
                      : 'Complete sale')),
        ),
      ]),
    );
  }

  Future<void> _completeSale(List<CartLine> lines, double total) async {
    setState(() => busy = true);
    try {
      PaystackVerification? paystackPayment;
      if (method == 'momo') {
        if (paymentPhone.text.replaceAll(RegExp(r'\D'), '').length < 9) {
          throw StateError('Enter a valid customer mobile number.');
        }
        final service = ref.read(paystackProvider);
        if (paystackReference == null) {
          final checkout = await service.initialize(
            phone: paymentPhone.text,
            amount: total,
            debtId: 0,
            saleId: 0,
          );
          paystackReference = checkout.reference;
          var opened = await launchUrl(
            checkout.authorizationUrl,
            mode: LaunchMode.inAppBrowserView,
          );
          if (!opened) {
            opened = await launchUrl(
              checkout.authorizationUrl,
              mode: LaunchMode.externalApplication,
            );
          }
          if (!opened) throw StateError('Could not open Paystack Checkout.');
          if (mounted) setState(() => busy = false);
          return;
        }
        paystackPayment = await service.verify(
          reference: paystackReference!,
          expectedAmount: total,
        );
        if (!paystackPayment.paid) {
          throw StateError('Payment is not successful yet.');
        }
      }
      final amount = method == 'credit'
          ? 0.0
          : method == 'split'
              ? double.tryParse(paid.text) ?? 0
              : total;
      final payments = amount > 0
          ? [
              PaymentInput(
                  method: paystackPayment == null
                      ? method == 'split'
                          ? 'cash'
                          : method
                      : 'paystack:${paystackPayment.channel ?? 'online'}',
                  amount: amount,
                  network: paystackPayment?.channel,
                  reference: paystackPayment?.reference)
            ]
          : <PaymentInput>[];
      await ref.read(databaseProvider).createSale(
          customerId: customer,
          lines: lines,
          discount: discount,
          taxRate: 0,
          paymentInputs: payments);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Sale completed')));
        Navigator.pop(context);
      }
    } catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$error')));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget _row(String label, double value, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child:
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white),
          ),
          Text(
            money(value),
            style: bold
                ? const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18)
                : const TextStyle(color: Colors.white),
          ),
        ]),
      );
}
