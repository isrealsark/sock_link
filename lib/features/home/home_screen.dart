import 'package:flutter/material.dart';
import '../../core/database/app_database.dart';
import '../dashboard/dashboard_screen.dart';
import '../products/products_screen.dart';
import '../sales/sales_screen.dart';
import '../people/people_screen.dart';
import '../more/more_screen.dart';
import 'dart:async';

class HomeScreen extends StatefulWidget {
  final BusinessData business;
  final VoidCallback onLock;
  const HomeScreen({super.key, required this.business, required this.onLock});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> _backgroundImages = [
    'assets/H1.jpg',
    'assets/H2.png',
    'assets/H3.png',
    'assets/H4.png',
    'assets/H5.png',
    'assets/Home5.png',
  ];
  int _currentIndex = 0;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _startBackgroundTimer();
  }

  void _startBackgroundTimer() {
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _currentIndex = (_currentIndex + 1) % _backgroundImages.length;
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Responsive sizing
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final double buttonWidth = screenWidth * 0.30;
    final double buttonHeight = screenHeight * 0.28;

    return Scaffold(
      appBar: PreferredSize(
          preferredSize: const Size.fromHeight(80), // 👈 custom height
          child: ClipRRect(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(30), // 👈 rounded bottom corners
              bottomRight: Radius.circular(30),
            ),
            child: AppBar(
              title: const Text(
                "Market Tracker", // 👈 updated branding
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 40,
                ),
              ),
              backgroundColor: Colors.orange,
              toolbarHeight: 80,
              centerTitle: true,
              actions: [
                IconButton(
                  icon: const Icon(Icons.lock, color: Colors.white),
                  iconSize: 30,
                  onPressed: widget.onLock,
                ),
              ],
            ),
          )),
      body: Stack(
        children: [
          // Background slideshow
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: const Duration(seconds: 1),
              transitionBuilder: (child, animation) {
                return FadeTransition(opacity: animation, child: child);
              },
              child: Image.asset(
                _backgroundImages[_currentIndex],
                key: ValueKey(_currentIndex),
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              ),
            ),
          ),

          // Overlay tint
          Container(color: Colors.black.withOpacity(0.3)),

          // Foreground grid of buttons
          Center(
            child: Padding(
              padding: const EdgeInsets.only(
                top: 60, // 👈 pushes grid down from AppBar
                left: 80,
                right: 80,
              ),
              child: GridView.extent(
                shrinkWrap: true,
                maxCrossAxisExtent: buttonWidth,
                mainAxisExtent: buttonHeight,
                crossAxisSpacing: 300,
                mainAxisSpacing: 50,
                children: [
                  _buildSquareButton(
                      Icons.dashboard, "Dashboard", buttonWidth, buttonHeight,
                      () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              DashboardScreen(business: widget.business)),
                    );
                  }),
                  _buildSquareButton(
                      Icons.inventory_2, "Products", buttonWidth, buttonHeight,
                      () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ProductsScreen()),
                    );
                  }),
                  _buildSquareButton(
                      Icons.point_of_sale, "Sales", buttonWidth, buttonHeight,
                      () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SalesScreen()),
                    );
                  }),
                  _buildSquareButton(
                      Icons.people, "People", buttonWidth, buttonHeight, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PeopleScreen()),
                    );
                  }),
                  _buildSquareButton(
                      Icons.more_horiz, "More", buttonWidth, buttonHeight, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MoreScreen(
                          business: widget.business,
                          onLock: widget.onLock,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ✅ Helper method
  Widget _buildSquareButton(IconData icon, String label, double width,
      double height, VoidCallback onTap) {
    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.orange.withOpacity(0.9),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.all(8),
        ),
        onPressed: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: Colors.white),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
