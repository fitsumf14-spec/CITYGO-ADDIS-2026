
import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CityGoAddisApp());
}

// ============================================================
// CITY GO ADDIS — MODERN PREMIUM BLUE & GOLD DESIGN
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
// CITY GO ADDIS — PREMIUM WELCOME SCREEN
// ============================================================

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: navy,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF0864E8),
                      Color(0xFF082B70),
                      Color(0xFF04132F),
                    ],
                  ),
                ),
              ),
            ),

            Positioned(
              top: 35,
              right: -55,
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: gold.withValues(alpha: 0.08),
                ),
              ),
            ),

            Positioned(
              bottom: 80,
              left: -60,
              child: Container(
                width: 210,
                height: 210,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: white.withValues(alpha: 0.05),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 22,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(height: 8),

                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          Container(
                            width: 105,
                            height: 105,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [gold, Color(0xFFFFE477)],
                              ),
                              borderRadius: BorderRadius.circular(32),
                              boxShadow: [
                                BoxShadow(
                                  color: gold.withValues(alpha: 0.25),
                                  blurRadius: 25,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.location_city_rounded,
                              color: navy,
                              size: 62,
                            ),
                          ),

                          const SizedBox(height: 30),

                          const Text(
                            'WELCOME TO',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: gold,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 4,
                            ),
                          ),

                          const SizedBox(height: 12),

                          const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'CITY GO ADDIS',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: white,
                                fontSize: 36,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ),

                          const SizedBox(height: 18),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: gold,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: const Text(
                              'MODERN PREMIUM 🏆',
                              style: TextStyle(
                                color: navy,
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1,
                              ),
                            ),
                          ),

                          const SizedBox(height: 22),

                          const Text(
                            'Your City.\nYour Journey.\nYour Choice.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: white,
                              fontSize: 23,
                              height: 1.35,
                              fontWeight: FontWeight.w700,
                            ),
                          ),

                          const SizedBox(height: 28),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _serviceIcon(Icons.directions_car_rounded),
                              const SizedBox(width: 12),
                              _serviceIcon(Icons.local_shipping_rounded),
                              const SizedBox(width: 12),
                              _serviceIcon(Icons.construction_rounded),
                              const SizedBox(width: 12),
                              _serviceIcon(Icons.fire_truck_rounded),
                            ],
                          ),

                          const SizedBox(height: 10),

                          const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _serviceLabel('CITY GO'),
                              SizedBox(width: 15),
                              _serviceLabel('CARGO'),
                              SizedBox(width: 15),
                              _serviceLabel('MACHINERY'),
                              SizedBox(width: 15),
                              _serviceLabel('TRUCKS'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: gold,
                        foregroundColor: navy,
                        elevation: 6,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => const CityGoIntroPage(),
                          ),
                        );
                      },
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'GET STARTED',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1,
                            ),
                          ),
                          SizedBox(width: 14),
                          Icon(Icons.arrow_forward_rounded, size: 26),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  const Text(
                    'ADDIS ABABA • ETHIOPIA',
                    style: TextStyle(
                      color: white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2,
                    ),
                  ),

                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _serviceIcon(IconData icon) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0864E8), navy],
        ),
        shape: BoxShape.circle,
        border: Border.all(
          color: gold,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: gold.withValues(alpha: 0.12),
            blurRadius: 12,
          ),
        ],
      ),
      child: Icon(
        icon,
        color: white,
        size: 25,
      ),
    );
  }
}

class _serviceLabel extends StatelessWidget {
  final String label;

  const _serviceLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: white,
        fontSize: 9,
        fontWeight: FontWeight.bold,
      ),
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
      return const EthiopianCalendarPage();

    case 2:
      return const _CityGoSimplePage(
        title: 'History',
        subtitle: 'Your previous rides and service requests',
        icon: Icons.history,
      );

    case 3:
      return const CityGoSafetyPage();

    case 4:
      return const CityGoProfilePage();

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

 // ============================================================
// PART 3 — SERVICE MARKETPLACE AND CATEGORY PAGES
// ============================================================

class ServiceMarketplacePage extends StatelessWidget {
  final String service;
  final VoidCallback onBack;

  const ServiceMarketplacePage({
    super.key,
    required this.service,
    required this.onBack,
  });

  static const Map<String, List<Map<String, dynamic>>> serviceCategories = {
    'Machinery Rental': [
      {'name': 'Excavator', 'icon': Icons.precision_manufacturing, 'image': 'assets/images/excavator.jpg'},
      {'name': 'Bulldozer', 'icon': Icons.agriculture, 'image': 'assets/images/bulldozer.jpg'},
      {'name': 'Wheel Loader', 'icon': Icons.construction, 'image': 'assets/images/Wheel Loader.jpg'},
      {'name': 'Grader', 'icon': Icons.construction, 'image': 'assets/images/grader.jpg'},
      {'name': 'Backhoe Loader', 'icon': Icons.agriculture, 'image': 'assets/images/backhoe_loader.jpg'},
      {'name': 'Road Roller', 'icon': Icons.construction, 'image': 'assets/images/road_roller.jpg'},
      {'name': 'Crane', 'icon': Icons.precision_manufacturing, 'image': 'assets/images/crane.jpg'},
      {'name': 'Forklift', 'icon': Icons.local_shipping, 'image': 'assets/images/forklift.jpg'},
      {'name': 'Tractor', 'icon': Icons.agriculture, 'image': 'assets/images/tractor.jpg'},
      {'name': 'Combine Harvester', 'icon': Icons.agriculture, 'image': 'assets/images/combine_harvester.jpg'},
      {'name': 'Generator', 'icon': Icons.electrical_services, 'image': 'assets/images/generator.jpg'},
      {'name': 'Air Compressor', 'icon': Icons.air, 'image': 'assets/images/air_compressor.jpg'},
      {'name': 'Concrete Pump', 'icon': Icons.water, 'image': 'assets/images/concrete_pump.jpg'},
      {'name': 'Water Tanker', 'icon': Icons.water_drop, 'image': 'assets/images/water_tanker.jpg'},
      {'name': 'Drilling Machine', 'icon': Icons.build, 'image': 'assets/images/drilling_machine.jpg'},
    ],
    'Heavy Truck Rental': [
      {'name': 'Tipper / Dump Truck', 'icon': Icons.local_shipping, 'image': 'assets/images/tipper_truck.jpg'},
      {'name': 'Flatbed', 'icon': Icons.local_shipping, 'image': 'assets/images/flatbed_truck.jpg'},
      {'name': 'Trailer', 'icon': Icons.fire_truck, 'image': 'assets/images/trailer_truck.jpg'},
      {'name': 'Container Truck', 'icon': Icons.local_shipping, 'image': 'assets/images/container_truck.jpg'},
      {'name': 'Fuel Tanker', 'icon': Icons.local_gas_station, 'image': 'assets/images/fuel_tanker.jpg'},
      {'name': 'Concrete Mixer', 'icon': Icons.construction, 'image': 'assets/images/concrete_mixer.jpg'},
      {'name': 'Lowbed', 'icon': Icons.local_shipping, 'image': 'assets/images/lowbed_truck.jpg'},
      {'name': 'Refrigerated Truck', 'icon': Icons.ac_unit, 'image': 'assets/images/refrigerated_truck.jpg'},
    ],
    'Light Vehicles': [
      {'name': 'Sedan', 'icon': Icons.directions_car, 'image': 'assets/images/sedan.jpg'},
      {'name': 'SUV', 'icon': Icons.directions_car_filled, 'image': 'assets/images/suv.jpg'},
      {'name': '4x4', 'icon': Icons.directions_car, 'image': 'assets/images/4×4.jpg'},
      {'name': 'Pickup', 'icon': Icons.local_shipping, 'image': 'assets/images/pickup.jpg'},
      {'name': 'Van', 'icon': Icons.airport_shuttle, 'image': 'assets/images/van.jpg'},
      {'name': 'Minibus', 'icon': Icons.directions_bus, 'image': 'assets/images/minibus.jpg'},
    ],
    'Cargo Transport': [
      {'name': 'Small Cargo', 'icon': Icons.local_shipping, 'image': 'assets/images/small_cargo.jpg'},
      {'name': 'Large Cargo', 'icon': Icons.fire_truck, 'image': 'assets/images/large_cargo.jpg'},
    ],
    'CITY GO': [
      {'name': 'City Ride', 'icon': Icons.directions_car, 'image': 'assets/images/sedan.jpg'},
      {'name': 'Advance Booking', 'icon': Icons.calendar_month, 'image': 'assets/images/advance_booking.jpg'},
    ],
    'Minibus': [
      {'name': 'Minibus Service', 'icon': Icons.directions_bus, 'image': 'assets/images/minibus.jpg'},
    ],
    'Shared Ride': [
      {'name': 'Shared Journey', 'icon': Icons.people_alt, 'image': 'assets/images/shared_ride.jpg'},
    ],
    'People Transport': [
      {'name': 'Group Transport', 'icon': Icons.groups, 'image': 'assets/images/group_transport.jpg'},
    ],
  };

  @override
  Widget build(BuildContext context) {
    final categories = serviceCategories[service] ?? [];

    return Scaffold(
      backgroundColor: bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: navy,
            foregroundColor: white,
            leading: IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back),
            ),
            title: Text(
              service,
              style: const TextStyle(
                color: white,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Choose Your Service',
                    style: TextStyle(
                      color: navy,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'የሚፈልጉትን አይነት ይምረጡ',
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: gold.withValues(alpha: 0.20),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.verified_user, color: navy),
                        SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            'Choose the vehicle or equipment you need.',
                            style: TextStyle(
                              color: navy,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final item = categories[index];
                  final String name = item['name'] as String;
                  final String image = item['image'] as String;
                  final IconData icon = item['icon'] as IconData;

                  return InkWell(
                    borderRadius: BorderRadius.circular(17),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ServiceItemDetailPage(
                            service: service,
                            item: name,
                            image: image,
                            icon: icon,
                          ),
                        ),
                      );
                    },
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(17),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: Image.asset(
                              image,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: const Color(0xFFE7EDF7),
                                  child: Icon(
                                    icon,
                                    size: 55,
                                    color: navy,
                                  ),
                                );
                              },
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(10),
                            child: Text(
                              name,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: navy,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                childCount: categories.length,
              ),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.95,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// SERVICE ITEM DETAIL PAGE
// ============================================================

class ServiceItemDetailPage extends StatelessWidget {
  final String service;
  final String item;
  final String image;
  final IconData icon;

  const ServiceItemDetailPage({
    super.key,
    required this.service,
    required this.item,
    required this.image,
    required this.icon,
  });

  bool get requiresVideo =>
      service == 'Machinery Rental' ||
      service == 'Heavy Truck Rental';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: white,
        title: Text(
          item,
          style: const TextStyle(
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 220,
              child: Image.asset(
                image,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: const Color(0xFFE7EDF7),
                    child: Icon(
                      icon,
                      size: 85,
                      color: navy,
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            item,
            style: const TextStyle(
              color: navy,
              fontSize: 25,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            service,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 20),

          if (requiresVideo)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: gold.withValues(alpha: 0.20),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: gold, width: 1.2),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.videocam, color: navy, size: 25),
                      SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          '1-Minute Video Required',
                          style: TextStyle(
                            color: navy,
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 9),
                  Text(
                    'Machinery and Heavy Truck listings must include a video of up to one minute before they can be booked.',
                    style: TextStyle(
                      color: navy,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Video upload and verification: Backend pending.',
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 22),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Service information',
                  style: TextStyle(
                    color: navy,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Provider details, availability, location, price and booking information will appear here when the service backend is connected.',
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      requiresVideo
                          ? 'Video upload and booking will be enabled after backend integration.'
                          : 'Booking will be enabled after provider and booking integration.',
                    ),
                  ),
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: navy,
                foregroundColor: white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.event_available),
              label: const Text(
                'Continue to Booking',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
// ============================================================
// PART 4 — ETHIOPIAN CALENDAR FOUNDATION
// ============================================================

class EthiopianCalendarPage extends StatefulWidget {
  const EthiopianCalendarPage({super.key});

  @override
  State<EthiopianCalendarPage> createState() =>
      _EthiopianCalendarPageState();
}

class _EthiopianCalendarPageState
    extends State<EthiopianCalendarPage> {
  DateTime selectedDate = DateTime.now();

  static const List<String> months = [
    'መስከረም',
    'ጥቅምት',
    'ኅዳር',
    'ታኅሣሥ',
    'ጥር',
    'የካቲት',
    'መጋቢት',
    'ሚያዝያ',
    'ግንቦት',
    'ሰኔ',
    'ሐምሌ',
    'ነሐሴ',
    'ጳጉሜ',
  ];

  static const List<String> weekdays = [
    'እሁድ',
    'ሰኞ',
    'ማክሰኞ',
    'ረቡዕ',
    'ሐሙስ',
    'ዓርብ',
    'ቅዳሜ',
  ];

  bool isLeapYear(int year) {
    return year % 400 == 0 ||
        (year % 4 == 0 && year % 100 != 0);
  }

  DateTime ethiopianNewYear(int year) {
    final int day =
        isLeapYear(year + 1) ? 12 : 11;
    return DateTime(year, 9, day);
  }

  Map<String, int> convertToEthiopian(DateTime date) {
    final DateTime current =
        DateTime(date.year, date.month, date.day);

    final DateTime newYearThis =
        ethiopianNewYear(date.year);

    late int year;
    late DateTime newYear;

    if (!current.isBefore(newYearThis)) {
      year = date.year - 7;
      newYear = newYearThis;
    } else {
      year = date.year - 8;
      newYear = ethiopianNewYear(date.year - 1);
    }

    final int elapsed = current.difference(newYear).inDays;
    final int month = (elapsed ~/ 30) + 1;
    final int day = (elapsed % 30) + 1;

    return {
      'year': year,
      'month': month.clamp(1, 13).toInt(),
      'day': day,
    };
  }

  String get ethiopianDate {
    final data = convertToEthiopian(selectedDate);
    final month = months[data['month']! - 1];

    return '$month ${data['day']} / ${data['year']}';
  }

  String get gregorianDate {
    return '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}';
  }

  String get weekday {
    return weekdays[selectedDate.weekday % 7];
  }

  void changeDay(int amount) {
    setState(() {
      selectedDate =
          selectedDate.add(Duration(days: amount));
    });
  }

  Future<void> chooseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Widget dateCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 25),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    color: navy,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget holidayCard(
    String name,
    String date,
    String description,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.celebration,
            color: gold,
            size: 27,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: navy,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  date,
                  style: const TextStyle(
                    color: brightBlue,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: navy,
            foregroundColor: white,
            title: const Text(
              'Calendar • ቀን መቁጠሪያ',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 17,
              ),
            ),
            actions: [
              IconButton(
                onPressed: chooseDate,
                icon: const Icon(Icons.date_range),
                tooltip: 'Choose date',
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          navy,
                          blue,
                          Color(0xFF07152D),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(21),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'የተመረጠው ቀን',
                          style: TextStyle(
                            color: gold,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          ethiopianDate,
                          style: const TextStyle(
                            color: white,
                            fontSize: 25,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          weekday,
                          style: const TextStyle(
                            color: white,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Gregorian: $gregorianDate',
                          style: const TextStyle(
                            color: white,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => changeDay(-1),
                          child: const Text('Previous'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            setState(() {
                              selectedDate = DateTime.now();
                            });
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: navy,
                          ),
                          child: const Text('Today'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => changeDay(1),
                          child: const Text('Next'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Calendar Systems',
                    style: TextStyle(
                      color: navy,
                      fontWeight: FontWeight.w900,
                      fontSize: 19,
                    ),
                  ),
                  const SizedBox(height: 12),
                  dateCard(
                    title: 'Ethiopian Calendar • ኢትዮጵያዊ',
                    value: ethiopianDate,
                    icon: Icons.calendar_month,
                    color: brightBlue,
                  ),
                  const SizedBox(height: 10),
                  dateCard(
                    title: 'Gregorian Calendar',
                    value: gregorianDate,
                    icon: Icons.calendar_today,
                    color: green,
                  ),
                  const SizedBox(height: 10),
                  dateCard(
                    title: 'Hijri Calendar • ሂጅሪ',
                    value: 'Calculation pending',
                    icon: Icons.nightlight_round,
                    color: coral,
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Ethiopian Holidays • የኢትዮጵያ በዓላት',
                    style: TextStyle(
                      color: navy,
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 12),
                  holidayCard(
                    'እንቁጣጣሽ',
                    'መስከረም 1',
                    'Ethiopian New Year',
                  ),
                  holidayCard(
                    'መስቀል',
                    'መስከረም 17',
                    'Finding of the True Cross',
                  ),
                  holidayCard(
                    'ገና',
                    'ታኅሣሥ 29',
                    'Ethiopian Christmas',
                  ),
                  holidayCard(
                    'ጥምቀት',
                    'ጥር 11',
                    'Ethiopian Epiphany',
                  ),
                  holidayCard(
                    'የዓድዋ ድል በዓል',
                    'የካቲት 23',
                    'Adwa Victory Day',
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: gold.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      'Note: Official holiday dates, Orthodox movable feasts, Hijri dates and moon-sighting adjustments require verified calendar data and backend integration.',
                      style: TextStyle(
                        color: navy,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CityGoRidePage extends StatefulWidget {
  const CityGoRidePage({super.key});

  @override
  State<CityGoRidePage> createState() => _CityGoRidePageState();
}

class _CityGoRidePageState extends State<CityGoRidePage> {
  bool isDriver = false;
  bool isOnline = false;
  bool isAdvanceBooking = false;

  final pickupController = TextEditingController();
  final destinationController = TextEditingController();
  final fareController = TextEditingController(text: '200');

  DateTime? bookingDate;

  String tripStatus = 'No active trip';
  String tripPin = '';

  double get fare {
    return double.tryParse(fareController.text) ?? 0;
  }

  double get commission => fare * 0.05;

  double get driverReceives => fare - commission;

  void generateTripPin() {
    tripPin = (Random().nextInt(9000) + 1000).toString();
  }

  void requestRide() {
    if (pickupController.text.trim().isEmpty ||
        destinationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('የመነሻና መድረሻ ቦታ ያስገቡ'),
        ),
      );
      return;
    }

    if (fare <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ትክክለኛ ዋጋ ያስገቡ'),
        ),
      );
      return;
    }

    if (isAdvanceBooking && bookingDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('የቀድሞ ቀጠሮ ቀን ይምረጡ'),
        ),
      );
      return;
    }

    setState(() {
      generateTripPin();
      tripStatus = isAdvanceBooking
          ? 'Advance booking requested'
          : 'Ride requested';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('CITY GO PIN: $tripPin'),
      ),
    );
  }

  void updateTripStatus(String status) {
    setState(() {
      tripStatus = status;
    });
  }

  Future<void> chooseBookingDate() async {
    final now = DateTime.now();

    final selected = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 4)),
    );

    if (selected != null) {
      setState(() {
        bookingDate = selected;
      });
    }
  }

  @override
  void dispose() {
    pickupController.dispose();
    destinationController.dispose();
    fareController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF14213D);
    const teal = Color(0xFF16A6A1);
    const gold = Color(0xFFFF7657);

    return Scaffold(
      appBar: AppBar(
        title: const Text('CITY GO ADDIS'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Your city, your ride, your choice.',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
          const SizedBox(height: 18),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  const Text(
                    'Choose your role / ይምረጡ',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: false,
                        label: Text('Passenger'),
                        icon: Icon(Icons.person),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text('Driver'),
                        icon: Icon(Icons.drive_eta),
                      ),
                    ],
                    selected: {isDriver},
                    onSelectionChanged: (value) {
                      setState(() {
                        isDriver = value.first;
                      });
                    },
                  ),
                  if (isDriver) ...[
                    const SizedBox(height: 14),
                    SwitchListTile(
                      title: const Text('Driver availability'),
                      subtitle: Text(
                        isOnline ? 'Online' : 'Offline',
                      ),
                      value: isOnline,
                      activeColor: teal,
                      onChanged: (value) {
                        setState(() {
                          isOnline = value;
                        });
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          TextField(
            controller: pickupController,
            decoration: const InputDecoration(
              labelText: 'Pickup / የመነሻ ቦታ',
              prefixIcon: Icon(Icons.my_location),
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 12),

          TextField(
            controller: destinationController,
            decoration: const InputDecoration(
              labelText: 'Destination / መድረሻ',
              prefixIcon: Icon(Icons.location_on),
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 16),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Booking type / የቦታ ማስያዣ',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Advance booking'),
                    subtitle: const Text('Book up to 4 days ahead'),
                    value: isAdvanceBooking,
                    onChanged: (value) {
                      setState(() {
                        isAdvanceBooking = value;
                        bookingDate = null;
                      });
                    },
                  ),
                  if (isAdvanceBooking)
                    OutlinedButton.icon(
                      onPressed: chooseBookingDate,
                      icon: const Icon(Icons.calendar_month),
                      label: Text(
                        bookingDate == null
                            ? 'Choose date'
                            : '${bookingDate!.day}/${bookingDate!.month}/${bookingDate!.year}',
                      ),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: fareController,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Fare / የጉዞ ዋጋ (ETB)',
              prefixIcon: Icon(Icons.payments),
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 12),

          Card(
            color: const Color(0xFFF7F4ED),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  _fareRow('Total fare', fare),
                  _fareRow('CITY GO commission (5%)', commission),
                  const Divider(),
                  _fareRow(
                    'Driver receives',
                    driverReceives,
                    bold: true,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),

          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: teal,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.all(16),
            ),
            onPressed: isDriver
                ? null
                : requestRide,
            icon: const Icon(Icons.local_taxi),
            label: const Text('ሲቲጎ መጥራት • Request CITY GO'),
          ),

          const SizedBox(height: 18),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Trip status',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(tripStatus),
                  if (tripPin.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Trip PIN: $tripPin',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: gold,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton(
                        onPressed: () =>
                            updateTripStatus('Driver accepted'),
                        child: const Text('Accepted'),
                      ),
                      OutlinedButton(
                        onPressed: () =>
                            updateTripStatus('Trip started'),
                        child: const Text('Started'),
                      ),
                      OutlinedButton(
                        onPressed: () =>
                            updateTripStatus('Trip completed'),
                        child: const Text('Completed'),
                      ),
                      OutlinedButton(
                        onPressed: () =>
                            updateTripStatus('Cancelled'),
                        child: const Text('Cancel'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fareRow(
    String label,
    double amount, {
    bool bold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label)),
          Text(
            '${amount.toStringAsFixed(2)} ETB',
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

class CityGoSafetyPage extends StatefulWidget {
  const CityGoSafetyPage({super.key});

  @override
  State<CityGoSafetyPage> createState() =>
      _CityGoSafetyPageState();
}

class _CityGoSafetyPageState extends State<CityGoSafetyPage> {
  final TextEditingController reportController =
      TextEditingController();

  final List<String> reports = [];

  bool safetyTipsExpanded = false;

  void submitReport() {
    final message = reportController.text.trim();

    if (message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('እባክዎ የችግሩን መግለጫ ያስገቡ።'),
        ),
      );
      return;
    }

    setState(() {
      reports.insert(0, message);
      reportController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('ሪፖርቱ በዚህ መሣሪያ ላይ ተመዝግቧል።'),
      ),
    );
  }

  void showSOSConfirmation() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('SOS Emergency Report'),
          content: const Text(
            'አደጋ ወይም የደህንነት ችግር አጋጥሞዎታል?\n\n'
            'ይህ ተግባር የአደጋ ሪፖርት ብቻ ነው። '
            'ራሱ ለፖሊስ ወይም ለአምቡላንስ ጥሪ አያደርግም።',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop();

                setState(() {
                  reports.insert(
                    0,
                    'SOS report created locally',
                  );
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'የSOS ሪፖርት በመሣሪያዎ ላይ ተመዝግቧል።',
                    ),
                  ),
                );
              },
              child: const Text('Confirm SOS'),
            ),
          ],
        );
      },
    );
  }

  Widget buildSafetyTip(
    IconData icon,
    String title,
    String description,
  ) {
    return ListTile(
      leading: Icon(
        icon,
        color: const Color(0xFF16A6A1),
        size: 28,
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(description),
    );
  }

  @override
  void dispose() {
    reportController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF14213D);
    const teal = Color(0xFF16A6A1);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Safety & Security'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: const Color(0xFFFFF0F0),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  const Icon(
                    Icons.emergency,
                    color: Colors.red,
                    size: 52,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Emergency SOS',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'በጉዞ ላይ የደህንነት ችግር ካጋጠሞት '
                    'የSOS ሪፖርት ማስመዝገብ ይችላሉ።',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(15),
                      ),
                      onPressed: showSOSConfirmation,
                      icon: const Icon(Icons.warning_rounded),
                      label: const Text('SOS REPORT'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'ማስታወሻ፦ SOS በዚህ የUI ስሪት ሪፖርት ብቻ ነው።',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),

          const Text(
            'Travel Safety / የጉዞ ደህንነት',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),

          const SizedBox(height: 8),

          Card(
            child: Column(
              children: [
                buildSafetyTip(
                  Icons.pin,
                  'Check your Trip PIN',
                  'ጉዞውን ከመጀመርዎ በፊት የTrip PIN ያረጋግጡ።',
                ),
                const Divider(height: 1),
                buildSafetyTip(
                  Icons.directions_car,
                  'Check the vehicle',
                  'የመኪናውን መረጃ ከተቀበሉት ትዕዛዝ ጋር ያነጻጽሩ።',
                ),
                const Divider(height: 1),
                buildSafetyTip(
                  Icons.share_location,
                  'Share your trip',
                  'የጉዞዎን መረጃ ከሚያምኑት ሰው ጋር ያጋሩ።',
                ),
                const Divider(height: 1),
                buildSafetyTip(
                  Icons.phone_in_talk,
                  'Protect your phone number',
                  'የግል ስልክ ቁጥርዎን ለማያውቁት ሰው አያጋሩ።',
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          const Text(
            'Report a Problem / ችግር ሪፖርት ያድርጉ',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),

          const SizedBox(height: 10),

          TextField(
            controller: reportController,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'ያጋጠሞትን ችግር እዚህ ይጻፉ...',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.report_problem),
            ),
          ),

          const SizedBox(height: 10),

          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: teal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(14),
              ),
              onPressed: submitReport,
              icon: const Icon(Icons.send),
              label: const Text('Submit Report'),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'My Reports / የእኔ ሪፖርቶች',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),

          const SizedBox(height: 8),

          if (reports.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'እስካሁን ሪፖርት አልተመዘገበም።',
                ),
              ),
            )
          else
            ...reports.map(
              (report) => Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.description,
                    color: teal,
                  ),
                  title: Text(report),
                  subtitle: const Text('Local demo record'),
                ),
              ),
            ),

          const SizedBox(height: 20),

          Card(
            child: ExpansionTile(
              leading: const Icon(
                Icons.health_and_safety,
                color: teal,
              ),
              title: const Text(
                'Important Safety Information',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              children: const [
                Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Text(
                    'በእውነተኛ አደጋ ጊዜ በአካባቢዎ ያለውን '
                    'የአደጋ ጊዜ አገልግሎት በቀጥታ ያነጋግሩ። '
                    'የCITY GO የSOS ሪፖርት ብቻውን '
                    'የአደጋ ጊዜ እርዳታ አያረጋግጥም።',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CityGoProfilePage extends StatefulWidget {
  const CityGoProfilePage({super.key});

  @override
  State<CityGoProfilePage> createState() =>
      _CityGoProfilePageState();
}

class _CityGoProfilePageState extends State<CityGoProfilePage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final faydaController = TextEditingController();
  final licenseController = TextEditingController();
  final otpController = TextEditingController();

  bool isDriver = false;
  bool emailVerified = false;
  bool phoneVerified = false;
  bool faydaVerified = false;
  bool profileSaved = false;

  String profileMessage = 'Complete your profile';

  static const navy = Color(0xFF14213D);
  static const teal = Color(0xFF16A6A1);
  static const gold = Color(0xFFFF7657);

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void verifyFayda() {
    if (nameController.text.trim().isEmpty ||
        faydaController.text.trim().isEmpty) {
      showMessage('ስምና የFayda መረጃ ያስገቡ።');
      return;
    }

    showMessage(
      'Fayda verification ከBackend ጋር ሲገናኝ ይረጋገጣል።',
    );
  }

  void verifyEmail() {
    final email = emailController.text.trim();

    if (!email.contains('@') || !email.contains('.')) {
      showMessage('ትክክለኛ Email ያስገቡ።');
      return;
    }

    showMessage(
      'የEmail ማረጋገጫ ኮድ በBackend ይላካል።',
    );
  }

  void sendPhoneOtp() {
    if (phoneController.text.trim().isEmpty) {
      showMessage('ስልክ ቁጥር ያስገቡ።');
      return;
    }

    showMessage(
      'Phone OTP ለመላክ የSMS Backend ያስፈልጋል።',
    );
  }

  void confirmOtp() {
    if (otpController.text.trim().length != 6) {
      showMessage('ባለ 6 አሃዝ OTP ያስገቡ።');
      return;
    }

    showMessage(
      'OTP እውነተኛ ማረጋገጫ በSMS Backend ይፈጸማል።',
    );
  }

  void saveProfile() {
    if (nameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        faydaController.text.trim().isEmpty) {
      showMessage('አስፈላጊ የመገለጫ መረጃዎችን ይሙሉ።');
      return;
    }

    if (isDriver && licenseController.text.trim().isEmpty) {
      showMessage('Driver ለመሆን Driver License ያስፈልጋል።');
      return;
    }

    setState(() {
      profileSaved = true;
      profileMessage = 'Profile information entered';
    });

    showMessage(
      'መረጃው በዚህ Demo ገጽ ላይ ተቀብሏል። '
      'እውነተኛ ምዝገባ ገና አልተገናኘም።',
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: navy,
        ),
      ),
    );
  }

  Widget verificationStatus(String title, bool verified) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        verified ? Icons.verified : Icons.pending_outlined,
        color: verified ? teal : gold,
      ),
      title: Text(title),
      trailing: Text(
        verified ? 'Verified' : 'Pending',
        style: TextStyle(
          color: verified ? teal : gold,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    faydaController.dispose();
    licenseController.dispose();
    otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 42,
                  backgroundColor: Color(0xFFE9EEF5),
                  child: Icon(
                    Icons.person,
                    size: 48,
                    color: navy,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'CITY GO ADDIS',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),
                const Text('Profile & Account'),
              ],
            ),
          ),

          sectionTitle('Account Type / የመለያ አይነት'),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: false,
                        label: Text('Passenger'),
                        icon: Icon(Icons.person),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text('Driver'),
                        icon: Icon(Icons.drive_eta),
                      ),
                    ],
                    selected: {isDriver},
                    onSelectionChanged: (value) {
                      setState(() {
                        isDriver = value.first;
                      });
                    },
                  ),
                  if (isDriver)
                    const Padding(
                      padding: EdgeInsets.only(top: 10),
                      child: Text(
                        'Driver ለመሆን የመንጃ ፈቃድ ማረጋገጥ ያስፈልጋል።',
                      ),
                    ),
                ],
              ),
            ),
          ),

          sectionTitle('Personal Information / የግል መረጃ'),

          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Full name / ሙሉ ስም',
              prefixIcon: Icon(Icons.person_outline),
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 12),

          TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email address',
              prefixIcon: Icon(Icons.email_outlined),
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 8),

          OutlinedButton.icon(
            onPressed: verifyEmail,
            icon: const Icon(Icons.mark_email_read),
            label: const Text('Verify Email'),
          ),

          const SizedBox(height: 12),

          TextField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone number / ስልክ ቁጥር',
              prefixIcon: Icon(Icons.phone),
              border: OutlineInputBorder(),
              helperText: 'Your real phone number stays private.',
            ),
          ),

          const SizedBox(height: 8),

          OutlinedButton.icon(
            onPressed: sendPhoneOtp,
            icon: const Icon(Icons.sms_outlined),
            label: const Text('Send Phone OTP'),
          ),

          const SizedBox(height: 10),

          TextField(
            controller: otpController,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: const InputDecoration(
              labelText: 'Enter 6-digit OTP',
              prefixIcon: Icon(Icons.lock_outline),
              border: OutlineInputBorder(),
            ),
          ),

          OutlinedButton(
            onPressed: confirmOtp,
            child: const Text('Confirm OTP'),
          ),

          sectionTitle('Fayda Identity / የFayda ማረጋገጫ'),

          const Text(
            'የሚያስገቡት ስም ከFayda ማንነት መረጃዎ ጋር '
            'መዛመድ አለበት።',
          ),

          const SizedBox(height: 10),

          TextField(
            controller: faydaController,
            decoration: const InputDecoration(
              labelText: 'Fayda identity reference',
              prefixIcon: Icon(Icons.badge_outlined),
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 8),

          OutlinedButton.icon(
            onPressed: verifyFayda,
            icon: const Icon(Icons.verified_user_outlined),
            label: const Text('Verify Fayda Identity'),
          ),

          if (isDriver) ...[
            sectionTitle('Driver Information / የአሽከርካሪ መረጃ'),

            TextField(
              controller: licenseController,
              decoration: const InputDecoration(
                labelText: 'Driver License Number',
                prefixIcon: Icon(Icons.credit_card),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'የመኪና ባለቤትነት መረጃ እዚህ ላይ ግዴታ አይደለም፤ '
              'በFleet ወይም በሌላ ባለቤት መኪና ሊሰሩ ይችላሉ።',
            ),
          ],

          sectionTitle('Verification Status / የማረጋገጫ ሁኔታ'),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  verificationStatus('Fayda Identity', faydaVerified),
                  verificationStatus('Email', emailVerified),
                  verificationStatus('Phone OTP', phoneVerified),
                ],
              ),
            ),
          ),

          sectionTitle('Profile Photo / የመገለጫ ፎቶ'),

          const Card(
            child: ListTile(
              leading: Icon(Icons.add_a_photo_outlined),
              title: Text('Add profile photo'),
              subtitle: Text('Optional — photo upload is not connected yet.'),
            ),
          ),

          const SizedBox(height: 18),

          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: teal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
              onPressed: saveProfile,
              icon: const Icon(Icons.save),
              label: const Text('Save Profile'),
            ),
          ),

          const SizedBox(height: 12),

          Card(
            color: const Color(0xFFF7F4ED),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                profileSaved
                    ? profileMessage
                    : 'Complete your profile to continue.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Privacy: Your phone number must not be shown publicly. '
            'Passenger and driver contact should use a masked relay '
            'after an order is accepted.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class CityGoNotificationsPage extends StatefulWidget {
  const CityGoNotificationsPage({super.key});

  @override
  State<CityGoNotificationsPage> createState() =>
      _CityGoNotificationsPageState();
}

class _CityGoNotificationsPageState
    extends State<CityGoNotificationsPage> {
  static const navy = Color(0xFF14213D);
  static const teal = Color(0xFF16A6A1);
  static const gold = Color(0xFFFF7657);

  bool soundEnabled = true;
  bool amharicVoiceEnabled = true;

  final List<Map<String, dynamic>> notifications = [];

  void addNotification({
    required String title,
    required String message,
    required IconData icon,
    String? amharicMessage,
  }) {
    setState(() {
      notifications.insert(0, {
        'title': title,
        'message': message,
        'amharic': amharicMessage ?? message,
        'icon': icon,
        'time': DateTime.now(),
        'read': false,
      });
    });

    if (soundEnabled) {
      SystemSound.play(SystemSoundType.alert);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(title),
        duration: const Duration(seconds: 3),
      ),
    );

    // እውነተኛ Amharic TTS ከVoice Backend/Plugin
    // ጋር ሲገናኝ እዚህ ይተገበራል።
  }

  void markAllAsRead() {
    setState(() {
      for (final item in notifications) {
        item['read'] = true;
      }
    });
  }

  void clearNotifications() {
    setState(() {
      notifications.clear();
    });
  }

  void showDemoAlerts() {
    addNotification(
      title: 'Ride accepted',
      message: 'Your driver has accepted your ride.',
      icon: Icons.check_circle,
      amharicMessage: 'አሽከርካሪዎ የጉዞ ጥያቄዎን ተቀብሏል።',
    );
  }

  Widget notificationCard(Map<String, dynamic> item) {
    final DateTime time = item['time'] as DateTime;

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE7F5F3),
          child: Icon(
            item['icon'] as IconData,
            color: teal,
          ),
        ),
        title: Text(
          item['title'] as String,
          style: TextStyle(
            fontWeight: item['read'] == true
                ? FontWeight.normal
                : FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(item['message'] as String),
            const SizedBox(height: 4),
            Text(
              item['amharic'] as String,
              style: const TextStyle(
                color: navy,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              '${time.day}/${time.month}/${time.year} '
              '${time.hour.toString().padLeft(2, '0')}:'
              '${time.minute.toString().padLeft(2, '0')}',
              style: const TextStyle(fontSize: 11),
            ),
          ],
        ),
        trailing: IconButton(
          tooltip: 'Mark as read',
          icon: Icon(
            item['read'] == true
                ? Icons.drafts_outlined
                : Icons.mark_email_unread_outlined,
          ),
          onPressed: () {
            setState(() {
              item['read'] = true;
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = notifications
        .where((item) => item['read'] != true)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Mark all as read',
            onPressed: markAllAsRead,
            icon: const Icon(Icons.done_all),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'clear') {
                clearNotifications();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'clear',
                child: Text('Clear all notifications'),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: const Color(0xFFF7F4ED),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(
                    Icons.notifications_active,
                    color: teal,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'CITY GO Alerts',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: navy,
                          ),
                        ),
                        Text('$unreadCount unread notifications'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          const Text(
            'Notification Settings / የማሳወቂያ ቅንብሮች',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),

          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(
                    Icons.volume_up,
                    color: teal,
                  ),
                  title: const Text('Sound alerts'),
                  subtitle: const Text('Play an alert sound'),
                  value: soundEnabled,
                  onChanged: (value) {
                    setState(() {
                      soundEnabled = value;
                    });
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(
                    Icons.record_voice_over,
                    color: teal,
                  ),
                  title: const Text('Amharic voice alerts'),
                  subtitle: const Text('Amharic speech option'),
                  value: amharicVoiceEnabled,
                  onChanged: (value) {
                    setState(() {
                      amharicVoiceEnabled = value;
                    });
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          const Text(
            'Trip Alert Types / የጉዞ ማሳወቂያዎች',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),

          const SizedBox(height: 8),

          _alertButton(
            'Ride requested',
            'A new ride request has been created.',
            'አዲስ የጉዞ ጥያቄ ተፈጥሯል።',
            Icons.local_taxi,
          ),

          _alertButton(
            'Ride accepted',
            'Your driver accepted the ride.',
            'አሽከርካሪው ጉዞውን ተቀብሏል።',
            Icons.check_circle,
          ),

          _alertButton(
            'Driver arrived',
            'Your driver has arrived at pickup.',
            'አሽከርካሪው የመነሻ ቦታ ደርሷል።',
            Icons.location_on,
          ),

          _alertButton(
            'Fare accepted',
            'The ride fare has been accepted.',
            'የጉዞ ዋጋው ተረጋግጧል።',
            Icons.payments,
          ),

          _alertButton(
            'Trip started',
            'Your trip has started.',
            'ጉዞው ተጀምሯል።',
            Icons.play_circle,
          ),

          _alertButton(
            'Destination reached',
            'You have reached your destination.',
            'መድረሻዎ ላይ ደርሰዋል።',
            Icons.flag,
          ),

          _alertButton(
            'Trip completed',
            'Your trip has been completed.',
            'ጉዞው ተጠናቋል።',
            Icons.task_alt,
          ),

          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Notification History',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),
              TextButton(
                onPressed: markAllAsRead,
                child: const Text('Mark all read'),
              ),
            ],
          ),

          if (notifications.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(22),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.notifications_none,
                        size: 42,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 8),
                      Text('No notifications yet'),
                      Text('ምንም ማሳወቂያ እስካሁን የለም።'),
                    ],
                  ),
                ),
              ),
            )
          else
            ...notifications.map(notificationCard),

          const SizedBox(height: 18),

          const Text(
            'Note: These are local demo alerts. '
            'Real push notifications and Amharic speech '
            'require platform notification and TTS integration.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _alertButton(
    String title,
    String message,
    String amharicMessage,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.all(14),
        ),
        onPressed: () {
          addNotification(
            title: title,
            message: message,
            amharicMessage: amharicMessage,
            icon: icon,
          );
        },
        icon: Icon(icon, color: teal),
        label: Expanded(
          child: Text(title),
        ),
      ),
    );
  }
}

class CityGoReviewsPage extends StatefulWidget {
  const CityGoReviewsPage({super.key});

  @override
  State<CityGoReviewsPage> createState() =>
      _CityGoReviewsPageState();
}

class _CityGoReviewsPageState extends State<CityGoReviewsPage> {
  static const navy = Color(0xFF14213D);
  static const teal = Color(0xFF16A6A1);
  static const gold = Color(0xFFFF7657);

  final TextEditingController commentController =
      TextEditingController();

  int selectedRating = 5;

  final List<Map<String, dynamic>> reviews = [];

  double get averageRating {
    if (reviews.isEmpty) return 0;

    final total = reviews.fold<int>(
      0,
      (sum, review) => sum + (review['rating'] as int),
    );

    return total / reviews.length;
  }

  void submitReview() {
    final comment = commentController.text.trim();

    if (comment.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('እባክዎ አስተያየት ይጻፉ።'),
        ),
      );
      return;
    }

    setState(() {
      reviews.insert(0, {
        'rating': selectedRating,
        'comment': comment,
        'date': DateTime.now(),
      });

      commentController.clear();
      selectedRating = 5;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('ግምገማዎ በዚህ Demo ላይ ተመዝግቧል።'),
      ),
    );
  }

  Widget buildStars(int rating, {double size = 28}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          index < rating ? Icons.star : Icons.star_border,
          color: gold,
          size: size,
        );
      }),
    );
  }

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reviews & Ratings'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: const Color(0xFFF7F4ED),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  const Icon(
                    Icons.rate_review,
                    color: teal,
                    size: 42,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'CITY GO Reviews',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: navy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    averageRating == 0
                        ? 'No reviews yet'
                        : averageRating.toStringAsFixed(1),
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      color: navy,
                    ),
                  ),
                  buildStars(averageRating.round()),
                  const SizedBox(height: 5),
                  Text('${reviews.length} reviews'),
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),

          const Text(
            'Rate your trip / ጉዞዎን ይገምግሙ',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),

          const SizedBox(height: 12),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    'How was your driver?',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final star = index + 1;

                      return IconButton(
                        onPressed: () {
                          setState(() {
                            selectedRating = star;
                          });
                        },
                        iconSize: 36,
                        color: gold,
                        icon: Icon(
                          star <= selectedRating
                              ? Icons.star
                              : Icons.star_border,
                        ),
                      );
                    }),
                  ),
                  Text(
                    '$selectedRating / 5 stars',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: navy,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: commentController,
                    maxLines: 4,
                    maxLength: 500,
                    decoration: const InputDecoration(
                      labelText: 'Write your comment',
                      hintText:
                          'ስለ ጉዞዎና ስለ አሽከርካሪው አስተያየት ይጻፉ...',
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: teal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(15),
                      ),
                      onPressed: submitReview,
                      icon: const Icon(Icons.send),
                      label: const Text('Submit Review'),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Previous Reviews / የቀድሞ ግምገማዎች',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),

          const SizedBox(height: 10),

          if (reviews.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Text(
                  'እስካሁን ግምገማ አልተመዘገበም።',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else
            ...reviews.map((review) {
              final date = review['date'] as DateTime;
              final rating = review['rating'] as int;

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildStars(rating, size: 22),
                      const SizedBox(height: 8),
                      Text(review['comment'] as String),
                      const SizedBox(height: 8),
                      Text(
                        '${date.day}/${date.month}/${date.year}',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),

          const SizedBox(height: 16),

          const Text(
            'Reviews are currently stored only in this page session. '
            'Verified trip reviews and permanent storage require backend integration.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
