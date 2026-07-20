import 'package:flutter/material.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';
import '../../core/utils.dart';
import '../../core/database/app_database.dart';
import '../home/home_screen.dart';

class AuthGate extends ConsumerStatefulWidget {
  const AuthGate({super.key});
  @override
  ConsumerState<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends ConsumerState<AuthGate> {
  BusinessData? business;
  bool loading = true;
  bool unlocked = false;
  String? error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final b = await ref.read(databaseProvider).getBusiness();
      if (mounted)
        setState(() {
          business = b;
          loading = false;
        });
    } catch (e) {
      if (mounted)
        setState(() {
          error = e.toString();
          loading = false;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (error != null)
      return Scaffold(
          body: Center(
              child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('Database error:\n$error'))));
    if (business == null)
      return RegistrationScreen(
          onDone: (b) => setState(() {
                business = b;
                unlocked = true;
              }));
    if (!unlocked)
      return LoginScreen(
          business: business!, onDone: () => setState(() => unlocked = true));
    return HomeScreen(
        business: business!, onLock: () => setState(() => unlocked = false));
  }
}

class RegistrationScreen extends ConsumerStatefulWidget {
  final ValueChanged<BusinessData> onDone;
  const RegistrationScreen({super.key, required this.onDone});
  @override
  ConsumerState<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends ConsumerState<RegistrationScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(),
      owner = TextEditingController(),
      phone = TextEditingController(),
      location = TextEditingController(),
      pin = TextEditingController(),
      confirm = TextEditingController();
  bool busy = false;
  @override
  void dispose() {
    for (final c in [name, owner, phone, location, pin, confirm]) c.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    setState(() => busy = true);
    final db = ref.read(databaseProvider);
    final id = await db.into(db.businesses).insert(BusinessesCompanion.insert(
        name: name.text.trim(),
        ownerName: owner.text.trim(),
        phone: phone.text.trim(),
        location: Value(location.text.trim()),
        pinHash: hashPin(pin.text)));
    final b = await (db.select(db.businesses)..where((t) => t.id.equals(id)))
        .getSingle();
    widget.onDone(b);
  }

  @override
  Widget build(BuildContext context) => Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage("assets/H8.jpeg"), // 👈 your image
          fit: BoxFit.cover, // fills the entire screen
        ),
      ),
      child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
              child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context).copyWith(
                    scrollbars: false, // 👈 hides the scrollbar
                  ),
                  child: Center(
                      child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 520),
                              child: Form(
                                  key: form,
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Icon(Icons.storefront,
                                            size: 72, color: Colors.white),
                                        const SizedBox(height: 12),
                                        Text('Set up SokoLink',
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineMedium,
                                            textAlign: TextAlign.center),
                                        const SizedBox(height: 24),
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 16),
                                          child: TextFormField(
                                            controller:
                                                name, // 👈 unique controller
                                            style:
                                                const TextStyle(fontSize: 18),
                                            decoration: InputDecoration(
                                              labelText: 'Business name',
                                              contentPadding:
                                                  const EdgeInsets.symmetric(
                                                vertical: 20,
                                                horizontal: 16,
                                              ),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                              ),
                                              enabledBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                borderSide: const BorderSide(
                                                    color: Colors.white),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                borderSide: const BorderSide(
                                                    color: Colors.white,
                                                    width: 2),
                                              ),
                                            ),
                                            validator: req,
                                          ),
                                        ),
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 16),
                                          child: TextFormField(
                                            controller:
                                                owner, // 👈 different controller
                                            style:
                                                const TextStyle(fontSize: 18),
                                            decoration: InputDecoration(
                                              labelText: 'Owner / Manager name',
                                              contentPadding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 20,
                                                      horizontal: 16),
                                              border: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          14)),
                                              enabledBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                borderSide: const BorderSide(
                                                    color: Colors.white),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                borderSide: const BorderSide(
                                                    color: Colors.white,
                                                    width: 2),
                                              ),
                                            ),
                                            validator: req,
                                          ),
                                        ),
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 16),
                                          child: TextFormField(
                                            controller:
                                                phone, // 👈 unique controller
                                            style:
                                                const TextStyle(fontSize: 18),
                                            decoration: InputDecoration(
                                              labelText: 'Phone number',
                                              contentPadding:
                                                  const EdgeInsets.symmetric(
                                                vertical: 20,
                                                horizontal: 16,
                                              ),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                              ),
                                              enabledBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                borderSide: const BorderSide(
                                                    color: Colors.white),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                borderSide: const BorderSide(
                                                    color: Colors.white,
                                                    width: 2),
                                              ),
                                            ),
                                            validator: req,
                                          ),
                                        ),
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 16),
                                          child: TextFormField(
                                            controller:
                                                location, // 👈 unique controller
                                            style:
                                                const TextStyle(fontSize: 18),
                                            decoration: InputDecoration(
                                              labelText: 'Location (optional)',
                                              contentPadding:
                                                  const EdgeInsets.symmetric(
                                                vertical: 20,
                                                horizontal: 16,
                                              ),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                              ),
                                              enabledBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                borderSide: const BorderSide(
                                                    color: Colors.white),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                borderSide: const BorderSide(
                                                    color: Colors.white,
                                                    width: 2),
                                              ),
                                            ),
                                            validator: req,
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              bottom:
                                                  16), // space below each field
                                          child: TextFormField(
                                            controller: pin,
                                            obscureText: true,
                                            keyboardType: TextInputType.number,
                                            maxLength: 4,
                                            style: const TextStyle(
                                                fontSize: 18), // text size
                                            decoration: InputDecoration(
                                              labelText: 'Create 4-digit PIN',
                                              contentPadding:
                                                  const EdgeInsets.symmetric(
                                                vertical:
                                                    20, // increases height
                                                horizontal:
                                                    16, // left/right padding
                                              ),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        14), // rounded corners
                                              ),
                                              enabledBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                borderSide: const BorderSide(
                                                    color: Colors
                                                        .white), // normal border
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                borderSide: const BorderSide(
                                                    color: Colors.white,
                                                    width: 2), // active border
                                              ),
                                            ),
                                            validator: (v) => RegExp(r'^\d{4}$')
                                                    .hasMatch(v ?? '')
                                                ? null
                                                : 'Enter exactly 4 digits',
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              bottom:
                                                  16), // space below each field
                                          child: TextFormField(
                                            controller: confirm,
                                            obscureText: true,
                                            keyboardType: TextInputType.number,
                                            maxLength: 4,
                                            style:
                                                const TextStyle(fontSize: 18),
                                            decoration: InputDecoration(
                                              labelText: 'Confirm PIN',
                                              contentPadding:
                                                  const EdgeInsets.symmetric(
                                                vertical:
                                                    20, // increases height
                                                horizontal:
                                                    16, // left/right padding
                                              ),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        14), // rounded corners
                                              ),
                                              enabledBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                borderSide: const BorderSide(
                                                    color: Colors
                                                        .white), // normal border
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                borderSide: const BorderSide(
                                                    color: Colors.white,
                                                    width: 2), // active border
                                              ),
                                            ),
                                            validator: (v) => v == pin.text
                                                ? null
                                                : 'PINs do not match',
                                          ),
                                        ),
                                        const SizedBox(height: 20),
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 16),
                                          child: Align(
                                            alignment: Alignment
                                                .center, // space below button
                                            child: SizedBox(
                                              width: 250, // full width
                                              height: 60, // fixed height
                                              child: FilledButton(
                                                onPressed: busy ? null : save,
                                                style: FilledButton.styleFrom(
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            14), // rounded corners
                                                  ),
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    vertical: 14,
                                                    horizontal: 12,
                                                  ),
                                                  textStyle: const TextStyle(
                                                      fontSize: 18),
                                                ),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Icon(
                                                      Icons
                                                          .person_add, // 👈 your icon
                                                      size:
                                                          24, // 👈 smaller than default (24)
                                                    ),
                                                    const SizedBox(
                                                        width:
                                                            8), // spacing between icon and text
                                                    Text(
                                                      busy
                                                          ? 'Creating...'
                                                          : 'Create account',
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        )
                                      ])))))))));
}

class LoginScreen extends StatefulWidget {
  final BusinessData business;
  final VoidCallback onDone;
  const LoginScreen({super.key, required this.business, required this.onDone});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final pin = TextEditingController();
  String? error;

  @override
  void dispose() {
    pin.dispose();
    super.dispose();
  }

  void login() {
    if (hashPin(pin.text) == widget.business.pinHash) {
      widget.onDone();
    } else {
      setState(() => error = 'Incorrect PIN');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color.fromARGB(255, 212, 128, 1), // 👈 orange background
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.lock_outline, size: 80, color: Colors.white),
                const SizedBox(height: 20),
                Text(
                  "Market Tracker",
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white, // 👈 white text
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Enter your 4-digit PIN',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 30),
                TextField(
                  controller: pin,
                  autofocus: true,
                  obscureText: true,
                  maxLength: 4,
                  keyboardType: TextInputType.number,
                  onSubmitted: (_) => login(),
                  style: const TextStyle(color: Colors.white, fontSize: 20),
                  decoration: InputDecoration(
                    labelText: 'PIN',
                    labelStyle: const TextStyle(color: Colors.white),
                    errorText: error,
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.2),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Colors.white),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide:
                          const BorderSide(color: Colors.white, width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white, // 👈 white button
                    foregroundColor: Colors.orange, // 👈 orange text/icon
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: login,
                  child: const Text(
                    'Unlock',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String? req(String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null;
