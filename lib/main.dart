
import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CityGoAddisApp());
}

// ============================================================
// CITY GO ADDIS — BLUE & GOLD PREMIUM DESIGN SYSTEM
// ============================================================

const Color navy = Color(0xFF082B70);
const Color blue = Color(0xFF063B91);
const Color brightBlue = Color(0xFF0864E8);
const Color teal = brightBlue;
const Color gold = Color(0xFFFFC928);
const Color coral = Color(0xFFE92732);
const Color bg = Color(0xFFF2F4F8);
const Color white = Colors.white;
const Color green = Color(0xFF159447);

class CityGoAddisApp extends StatelessWidget {
  const CityGoAddisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CITY GO ADDIS',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: blue,
          primary: blue,
          secondary: gold,
          surface: white,
          error: coral,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: white,
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: white,
          elevation: 2,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: Color(0xFFDCE3EF),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: brightBlue,
              width: 2,
            ),
          ),
        ),
      ),
      home: const WelcomePage(),
    );
  }
}

// ============================================================
// WELCOME SCREEN
// ============================================================

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF082B70),
              Color(0xFF063B91),
              Color(0xFF07152D),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(height: 20),
                Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: const Color(0xFFFFC928),
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.location_city,
                        color: Color(0xFFFFC928),
                        size: 65,
                      ),
                    ),
                    const SizedBox(height: 25),
                    const Text(
                      'WELCOME TO',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFFFFC928),
                        fontWeight: FontWeight.bold,
                        letterSpacing: 4,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'CITY GO ADDIS',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Modern Premium 🏆',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Your City. Your Journey. Your Choice.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
                Column(
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.local_taxi,
                          color: Color(0xFFFFC928),
                          size: 32,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'CITY GO',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFFFC928),
                          foregroundColor: const Color(0xFF082B70),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => const CityGoIntroPage(),
                            ),
                          );
                        },
                        child: const Text(
                          'GET STARTED  →',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'ADDIS ABABA • ETHIOPIA',
                      style: TextStyle(
                        color: Colors.white,
                        letterSpacing: 2,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// CITY GO — INTRODUCTION
// ============================================================

class CityGoIntroPage extends StatelessWidget {
  const CityGoIntroPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: navy,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF082B70),
              Color(0xFF063B91),
              Color(0xFF07152D),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                const Spacer(),
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(35),
                    border: Border.all(
                      color: gold,
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.local_taxi,
                    size: 100,
                    color: gold,
                  ),
                ),
                const SizedBox(height: 30),
                const Text(
                  'CITY GO ADDIS',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: white,
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Your trusted city transportation service.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: white,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: gold.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: gold),
                  ),
                  child: const Text(
                    'FAST  •  SAFE  •  CONVENIENT',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: gold,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 58,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: gold,
                      foregroundColor: navy,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(17),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => const CityGoHomeEntry(),
                        ),
                      );
                    },
                    child: const Text(
                      'EXPLORE SERVICES  →',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'ADDIS ABABA • ETHIOPIA',
                  style: TextStyle(
                    color: white,
                    letterSpacing: 2,
                    fontSize: 11,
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

// ============================================================
// PART 2 — CITY GO ADDIS MAIN HOME
// ============================================================

// ============================================================
// PART 2 — CITY GO ADDIS MAIN HOME
// ============================================================

class CityGoHomeEntry extends StatefulWidget {
  const CityGoHomeEntry({super.key});

  @override
  State<CityGoHomeEntry> createState() => _CityGoHomeEntryState();
}

class _CityGoHomeEntryState extends State<CityGoHomeEntry> {
  int selectedTab = 0;
  String? activeService;

  final List<Map<String, dynamic>> services = [
    {
      'title': 'CITY GO',
      'subtitle': 'City rides & advance booking',
      'image': 'assets/images/sedan.jpg',
      'icon': Icons.directions_car,
    },
    {
      'title': 'Minibus',
      'subtitle': 'Minibus transportation',
      'image': 'assets/images/minibus.jpg',
      'icon': Icons.airport_shuttle,
    },
    {
      'title': 'Shared Ride',
      'subtitle': 'Share your journey',
      'image': 'assets/images/minibus.jpg',
      'icon': Icons.people_alt,
    },
    {
      'title': 'People Transport',
      'subtitle': 'Group transportation',
      'image': 'assets/images/minibus.jpg',
      'icon': Icons.groups,
    },
    {
      'title': 'Light Vehicles',
      'subtitle': 'Sedan, SUV, 4x4, pickup & van',
      'image': 'assets/images/suv.jpg',
      'icon': Icons.directions_car_filled,
    },
    {
      'title': 'Cargo Transport',
      'subtitle': 'Small & large cargo',
      'image': 'assets/images/large_cargo.jpg',
      'icon': Icons.local_shipping,
    },
    {
      'title': 'Machinery Rental',
      'subtitle': 'Construction & industrial machines',
      'image': 'assets/images/excavator.jpg',
      'icon': Icons.precision_manufacturing,
    },
    {
      'title': 'Heavy Truck Rental',
      'subtitle': 'Heavy trucks & trailers',
      'image': 'assets/images/tipper_truck.jpg',
      'icon': Icons.fire_truck,
    },
  ];

  void openService(String service) {
    setState(() {
      activeService = service;
    });
  }

  void goBackHome() {
    setState(() {
      activeService = null;
      selectedTab = 0;
    });
  }

  Widget serviceCard(Map<String, dynamic> service) {
    final String title = service['title'] as String;
    final String subtitle = service['subtitle'] as String;
    final String image = service['image'] as String;
    final IconData icon = service['icon'] as IconData;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => openService(title),
      child: Card(
        clipBehavior: Clip.antiAlias,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: activeService == title ? gold : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    image,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: const Color(0xFFE7EDF7),
                        child: Icon(
                          icon,
                          size: 58,
                          color: navy,
                        ),
                      );
                    },
                  ),
                  Positioned(
                    right: 9,
                    top: 9,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: navy.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        icon,
                        color: gold,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(11, 10, 11, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: navy,
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget homePage() {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: Container(
              height: 190,
              width: double.infinity,
              decoration: BoxDecoration(
                color: navy,
                borderRadius: BorderRadius.circular(22),
                image: const DecorationImage(
                  image: AssetImage('assets/images/addis_modern.png'),
                  fit: BoxFit.cover,
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: LinearGradient(
                    colors: [
                      navy.withValues(alpha: 0.88),
                      navy.withValues(alpha: 0.25),
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
                padding: const EdgeInsets.all(20),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'CITY GO ADDIS',
                      style: TextStyle(
                        color: gold,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                    SizedBox(height: 9),
                    Text(
                      'Your City.\nYour Journey.',
                      style: TextStyle(
                        color: white,
                        fontSize: 27,
                        height: 1.1,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 9),
                    Text(
                      'Ride • Transport • Machinery • Cargo',
                      style: TextStyle(
                        color: white,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Explore Our Services',
                    style: TextStyle(
                      color: navy,
                      fontWeight: FontWeight.w900,
                      fontSize: 19,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: gold.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'ADDIS ABABA',
                    style: TextStyle(
                      color: navy,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        SliverPadding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 18),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (context, index) => serviceCard(services[index]),
              childCount: services.length,
            ),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.92,
            ),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: SizedBox(
              height: 54,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: gold,
                  foregroundColor: navy,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () => openService('CITY GO'),
                icon: const Icon(Icons.directions_car),
                label: const Text(
                  'ሲቲጎ መጥራት',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget selectedPage() {
    if (activeService != null) {
      return ServiceMarketplacePage(
        service: activeService!,
        onBack: goBackHome,
      );
    }

    switch (selectedTab) {
      case 0:
        return homePage();
      case 1:
        return const _CityGoSimplePage(
          title: 'Calendar',
          subtitle: 'Ethiopian • Gregorian • Hijri Calendar',
          icon: Icons.calendar_month,
        );
      case 2:
        return const _CityGoSimplePage(
          title: 'History',
          subtitle: 'Your previous rides and service requests',
          icon: Icons.history,
        );
      case 3:
        return const _CityGoSimplePage(
          title: 'Safety',
          subtitle: 'Safety information and emergency reporting',
          icon: Icons.shield_outlined,
        );
      case 4:
        return const _CityGoSimplePage(
          title: 'Profile',
          subtitle: 'Your account and personal information',
          icon: Icons.person_outline,
        );
      default:
        return homePage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: navy,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CITY GO ADDIS',
              style: TextStyle(
                color: white,
                fontWeight: FontWeight.w900,
                fontSize: 18,
                letterSpacing: 1,
              ),
            ),
            Text(
              'Modern Premium 🏆',
              style: TextStyle(
                color: gold,
                fontSize: 10,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Notifications will be connected later.'),
                ),
              );
            },
            icon: const Icon(
              Icons.notifications_none,
              color: white,
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: selectedPage(),
      bottomNavigationBar: NavigationBar(
        backgroundColor: white,
        indicatorColor: gold.withValues(alpha: 0.30),
        selectedIndex: selectedTab,
        onDestinationSelected: (index) {
          setState(() {
            selectedTab = index;
            activeService = null;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: navy),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month, color: navy),
            label: 'Calendar',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            selectedIcon: Icon(Icons.history, color: navy),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.shield_outlined),
            selectedIcon: Icon(Icons.shield, color: navy),
            label: 'Safety',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: navy),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

// ============================================================
// TEMPORARY TAB FOUNDATION
// Calendar, History, Safety and Profile will be expanded
// in their dedicated implementation sections.
// ============================================================

class _CityGoSimplePage extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _CityGoSimplePage({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: gold.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Icon(
                icon,
                size: 58,
                color: navy,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(
                color: navy,
                fontSize: 25,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// PART 3 — SERVICE MARKETPLACE AND CATEGORY PAGES
// ============================================================
