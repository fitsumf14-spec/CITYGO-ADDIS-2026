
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
// CITY GO — YELLOW CAR INTRODUCTION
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
      'subtitle': 'City rides and transportation',
      'icon': Icons.local_taxi,
      'color': Color(0xFFFFC928),
    },
    {
      'title': 'Minibus',
      'subtitle': 'Minibus transportation',
      'icon': Icons.airport_shuttle,
      'color': Color(0xFF0864E8),
    },
    {
      'title': 'Shared Ride',
      'subtitle': 'Share your journey',
      'icon': Icons.people_alt,
      'color': Color(0xFF063B91),
    },
    {
      'title': 'People Transport',
      'subtitle': 'Group transportation',
      'icon': Icons.groups,
      'color': Color(0xFF159447),
    },
    {
      'title': 'Light Vehicles',
      'subtitle': 'Sedan, SUV, 4x4, pickup and van',
      'icon': Icons.directions_car,
      'color': Color(0xFF0864E8),
    },
    {
      'title': 'Cargo Transport',
      'subtitle': 'Small and large cargo',
      'icon': Icons.local_shipping,
      'color': Color(0xFF063B91),
    },
    {
      'title': 'Machinery Rental',
      'subtitle': 'Construction and agricultural machines',
      'icon': Icons.precision_manufacturing,
      'color': Color(0xFFE92732),
    },
    {
      'title': 'Heavy Truck Rental',
      'subtitle': 'Heavy trucks and trailers',
      'icon': Icons.fire_truck,
      'color': Color(0xFFFFC928),
    },
  ];

  void openService(String service) {
    setState(() {
      activeService = service;
      selectedTab = 0;
    });
  }

  void goBackHome() {
    setState(() {
      activeService = null;
      selectedTab = 0;
    });
  }

  Widget serviceCard(Map<String, dynamic> service) {
    final Color serviceColor = service['color'] as Color;

    return Material(
      color: white,
      borderRadius: BorderRadius.circular(20),
      elevation: 2,
      shadowColor: navy.withValues(alpha: 0.10),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => openService(service['title'] as String),
        child: Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: serviceColor.withValues(alpha: 0.30),
              width: 1.2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 49,
                width: 49,
                decoration: BoxDecoration(
                  color: serviceColor.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  service['icon'] as IconData,
                  color: navy,
                  size: 27,
                ),
              ),
              const Spacer(),
              Text(
                service['title'] as String,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: navy,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                service['subtitle'] as String,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: navy.withValues(alpha: 0.65),
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    height: 29,
                    width: 29,
                    decoration: BoxDecoration(
                      color: serviceColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      color: navy,
                      size: 19,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget homePage() {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 25),
              decoration: const BoxDecoration(
                color: navy,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'CITY GO ADDIS',
                              style: TextStyle(
                                color: gold,
                                fontSize: 23,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'ADDIS ABABA • ETHIOPIA',
                              style: TextStyle(
                                color: white,
                                fontSize: 10,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Icon(
                          Icons.notifications_none,
                          color: white,
                          size: 25,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    'Your city, your journey.',
                    style: TextStyle(
                      color: white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Choose the service you need today.',
                    style: TextStyle(
                      color: white.withValues(alpha: 0.8),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: gold,
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          color: navy,
                          size: 25,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'ሲቲጎ መጥራት',
                            style: TextStyle(
                              color: navy,
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward,
                          color: navy,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 24, 18, 15),
            sliver: SliverToBoxAdapter(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Our Services',
                    style: TextStyle(
                      color: navy,
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    '8 SERVICES',
                    style: TextStyle(
                      color: teal,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) => serviceCard(services[index]),
                childCount: services.length,
              ),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                mainAxisExtent: 185,
              ),
            ),
          ),
          const SliverToBoxAdapter(
            child: SizedBox(height: 25),
          ),
        ],
      ),
    );
  }

  Widget secondaryPage(String title, IconData icon, String description) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 65, color: teal),
              const SizedBox(height: 20),
              Text(
                title,
                style: const TextStyle(
                  color: navy,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  
Widget currentPage() {
  if (activeService != null) {
    return ServiceMarketplacePage(
      service: activeService!,
      onBack: goBackHome,
    );
  }

  switch (selectedTab) {
    
case 1:
      return const EthiopianCalendarPage();

    case 2:
      case 2:
  return const CityGoHistoryPage();

    case 3:
      return const CityGoSafetyPage();

    case 4:
      
case 4:
  return const CityGoProfilePage();
    default:
      return homePage();
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: currentPage(),
      bottomNavigationBar: activeService == null
          ? NavigationBar(
              selectedIndex: selectedTab,
              backgroundColor: white,
              indicatorColor: teal.withValues(alpha: 0.16),
              onDestinationSelected: (index) {
                setState(() {
                  selectedTab = index;
                });
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.calendar_month_outlined),
                  label: 'Calendar',
                ),
                NavigationDestination(
                  icon: Icon(Icons.history),
                  label: 'History',
                ),
                NavigationDestination(
                  icon: Icon(Icons.health_and_safety_outlined),
                  label: 'Safety',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  label: 'Profile',
                ),
              ],
            )
          : null,
    );
  }
}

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

  static const Color navy = Color(0xFF082B70);
  static const Color royalBlue = Color(0xFF063B91);
  static const Color brightBlue = Color(0xFF0864E8);
  static const Color gold = Color(0xFFFFC928);
  static const Color bg = Color(0xFFF2F4F8);
  static const Color white = Colors.white;

  static const Map<String, List<Map<String, String>>> categories = {
    'Machinery Rental': [
      {'name': 'Excavator', 'icon': '🚜', 'description': 'Digging and earthmoving', 'imageUrl': 'assets/images/excavator.jpg'},
      {'name': 'Bulldozer', 'icon': '🚜', 'description': 'Land clearing and pushing', 'imageUrl': 'assets/images/bulldozer.jpg'},
      {'name': 'Wheel Loader', 'icon': '🏗️', 'description': 'Loading materials', 'imageUrl': 'assets/images/wheel_loader.jpg'},
      {'name': 'Grader', 'icon': '🚧', 'description': 'Road grading', 'imageUrl': 'assets/images/grader.jpg'},
      {'name': 'Backhoe Loader', 'icon': '🚜', 'description': 'Digging and loading', 'imageUrl': 'assets/images/backhoe_loader.jpg'},
      {'name': 'Road Roller', 'icon': '🚧', 'description': 'Road compaction', 'imageUrl': 'assets/images/road_roller.jpg'},
      {'name': 'Crane', 'icon': '🏗️', 'description': 'Heavy lifting', 'imageUrl': 'assets/images/crane.jpg'},
      {'name': 'Forklift', 'icon': '🏭', 'description': 'Warehouse lifting', 'imageUrl': 'assets/images/forklift.jpg'},
      {'name': 'Tractor', 'icon': '🚜', 'description': 'Agricultural work', 'imageUrl': 'assets/images/tractor.jpg'},
      {'name': 'Combine Harvester', 'icon': '🌾', 'description': 'Harvesting', 'imageUrl': 'assets/images/combine_harvester.jpg'},
      {'name': 'Generator', 'icon': '⚡', 'description': 'Power supply', 'imageUrl': 'assets/images/generator.jpg'},
      {'name': 'Air Compressor', 'icon': '🔧', 'description': 'Compressed air', 'imageUrl': 'assets/images/air_compressor.jpg'},
      {'name': 'Concrete Pump', 'icon': '🏗️', 'description': 'Concrete pumping', 'imageUrl': 'assets/images/concrete_pump.jpg'},
      {'name': 'Water Tanker', 'icon': '🚛', 'description': 'Water transportation', 'imageUrl': 'assets/images/water_tanker.jpg'},
      {'name': 'Drilling Machine', 'icon': '⚙️', 'description': 'Drilling services', 'imageUrl': 'assets/images/drilling_machine.jpg'},
    ],
    'Heavy Truck Rental': [
      {'name': 'Tipper / Dump Truck', 'icon': '🚚', 'description': 'Construction materials', 'imageUrl': 'assets/images/tipper_truck.jpg'},
      {'name': 'Flatbed', 'icon': '🚛', 'description': 'Large equipment transport', 'imageUrl': 'assets/images/flatbed.jpg'},
      {'name': 'Trailer', 'icon': '🚛', 'description': 'Heavy cargo transport', 'imageUrl': 'assets/images/trailer.jpg'},
      {'name': 'Container Truck', 'icon': '🚚', 'description': 'Container transportation', 'imageUrl': 'assets/images/container_truck.jpg'},
      {'name': 'Fuel Tanker', 'icon': '🚛', 'description': 'Liquid fuel transportation', 'imageUrl': 'assets/images/fuel_tanker.jpg'},
      {'name': 'Concrete Mixer', 'icon': '🚚', 'description': 'Ready-mix concrete', 'imageUrl': 'assets/images/concrete_mixer.jpg'},
      {'name': 'Lowbed', 'icon': '🚛', 'description': 'Heavy machinery transport', 'imageUrl': 'assets/images/lowbed.jpg'},
      {'name': 'Refrigerated Truck', 'icon': '🚚', 'description': 'Temperature-controlled cargo', 'imageUrl': 'assets/images/refrigerated_truck.jpg'},
    ],
    'Light Vehicles': [
      {'name': 'Sedan', 'icon': '🚘', 'description': 'Comfortable city travel', 'imageUrl': 'assets/images/sedan.jpg'},
      {'name': 'SUV', 'icon': '🚙', 'description': 'Family and city travel', 'imageUrl': 'assets/images/suv.jpg'},
      {'name': '4x4', 'icon': '🚙', 'description': 'Rough-road travel', 'imageUrl': 'assets/images/4x4.jpg'},
      {'name': 'Pickup', 'icon': '🛻', 'description': 'Passengers and light cargo', 'imageUrl': 'assets/images/pickup.jpg'},
      {'name': 'Van', 'icon': '🚐', 'description': 'Flexible transportation', 'imageUrl': 'assets/images/van.jpg'},
      {'name': 'Minibus', 'icon': '🚐', 'description': 'Group transportation', 'imageUrl': 'assets/images/minibus.jpg'},
    ],
    'Cargo Transport': [
      {'name': 'Small Cargo', 'icon': '📦', 'description': 'Small goods and deliveries', 'imageUrl': 'assets/images/small_cargo.jpg'},
      {'name': 'Large Cargo', 'icon': '🚛', 'description': 'Large goods and freight', 'imageUrl': 'assets/images/large_cargo.jpg'},
    ],
    'CITY GO': [
      {'name': 'City Ride', 'icon': '🚕', 'description': 'Book a city ride', 'imageUrl': 'assets/images/city_ride.jpg'},
      {'name': 'Advance Booking', 'icon': '📅', 'description': 'Book up to four days ahead', 'imageUrl': 'assets/images/advance_booking.jpg'},
    ],
    'Minibus': [
      {'name': 'Minibus Service', 'icon': '🚐', 'description': 'Book a minibus', 'imageUrl': 'assets/images/minibus.jpg'},
    ],
    'Shared Ride': [
      {'name': 'Shared Journey', 'icon': '👥', 'description': 'Share a ride', 'imageUrl': 'assets/images/shared_ride.jpg'},
    ],
    'People Transport': [
      {'name': 'Group Transport', 'icon': '🚌', 'description': 'Transport a group', 'imageUrl': 'assets/images/group_transport.jpg'},
    ],
  };

  List<Map<String, String>> get serviceCategories {
    return categories[service] ?? const [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        leading: IconButton(
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back, color: white),
        ),
        title: Text(
          service,
          style: const TextStyle(
            color: white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: navy,
        elevation: 0,
      ),
      body: serviceCategories.isEmpty
          ? const Center(child: Text('No categories available.'))
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [navy, royalBlue, brightBlue],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Choose what you need',
                          style: TextStyle(
                            color: gold,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Select a category in $service',
                          style: const TextStyle(
                            color: white,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'የሚፈልጉትን አይነት ይምረጡ',
                          style: TextStyle(
                            color: white,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final item = serviceCategories[index];

                        return InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ServiceItemDetailPage(
                                  service: service,
                                  item: item['name']!,
                                  description: item['description']!,
                                  icon: item['icon']!,
                                ),
                              ),
                            );
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: brightBlue.withValues(alpha: 0.18),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: navy.withValues(alpha: 0.08),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 6,
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.asset(
                                        item['imageUrl']!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Container(
                                            color: const Color(0xFFEAF2FF),
                                            child: Center(
                                              child: Text(
                                                item['icon']!,
                                                style: const TextStyle(
                                                  fontSize: 42,
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                      Positioned(
                                        right: 8,
                                        top: 8,
                                        child: Container(
                                          padding: const EdgeInsets.all(7),
                                          decoration: BoxDecoration(
                                            color: navy.withValues(alpha: 0.8),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            item['icon']!,
                                            style: const TextStyle(fontSize: 18),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  flex: 5,
                                  child: Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item['name']!,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: navy,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Expanded(
                                          child: Text(
                                            item['description']!,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Colors.black54,
                                              fontSize: 10,
                                            ),
                                          ),
                                        ),
                                        const Align(
                                          alignment: Alignment.centerRight,
                                          child: Icon(
                                            Icons.arrow_forward,
                                            color: brightBlue,
                                            size: 18,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      childCount: serviceCategories.length,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      mainAxisExtent: 220,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}


// ============================================================
// SERVICE ITEM DETAILS AND BOOKING FOUNDATION
// ============================================================

class ServiceItemDetailPage extends StatefulWidget {
  final String service;
  final String item;
  final String description;
  final String icon;

  const ServiceItemDetailPage({
    super.key,
    required this.service,
    required this.item,
    required this.description,
    required this.icon,
  });

  @override
  State<ServiceItemDetailPage> createState() =>
      _ServiceItemDetailPageState();
}

class _ServiceItemDetailPageState extends State<ServiceItemDetailPage> {
  final TextEditingController locationController = TextEditingController();
  final TextEditingController noteController = TextEditingController();

  bool withDriver = true;
  bool videoProvided = false;

  bool get requiresVideo =>
      widget.service == 'Machinery Rental' ||
      widget.service == 'Heavy Truck Rental';

  @override
  void dispose() {
    locationController.dispose();
    noteController.dispose();
    super.dispose();
  }

  void submitBooking() {
    if (locationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your service location.'),
        ),
      );
      return;
    }

    if (requiresVideo && !videoProvided) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('A one-minute equipment video is required.'),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Booking request UI submitted. Backend connection is pending.',
        ),
      ),
    );
  }

  Widget detailField({
    required String label,
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: Text(widget.item),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            height: 190,
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                colors: [navy, blue],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: Text(
                widget.icon,
                style: const TextStyle(fontSize: 85),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            widget.item,
            style: const TextStyle(
              color: navy,
              fontSize: 25,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.description,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 18),
          if (requiresVideo) ...[
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: gold.withValues(alpha: 0.20),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: gold),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.videocam, color: navy),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'One-minute video required',
                          style: TextStyle(
                            color: navy,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'The provider must show a current one-minute video of the machine or truck.',
                    style: TextStyle(color: navy, fontSize: 12),
                  ),
                  const SizedBox(height: 10),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: videoProvided,
                    onChanged: (value) {
                      setState(() {
                        videoProvided = value ?? false;
                      });
                    },
                    title: const Text(
                      'Video requirement confirmed',
                      style: TextStyle(fontSize: 13),
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
          ],
          if (widget.service == 'Machinery Rental' ||
              widget.service == 'Heavy Truck Rental') ...[
            const Text(
              'Rental options',
              style: TextStyle(
                color: navy,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Include driver/operator'),
              value: withDriver,
              activeThumbColor: teal,
              onChanged: (value) {
                setState(() {
                  withDriver = value;
                });
              },
            ),
            const SizedBox(height: 10),
          ],
          detailField(
            label: 'Service location',
            controller: locationController,
            hint: 'Enter your Addis Ababa location',
          ),
          const SizedBox(height: 16),
          detailField(
            label: 'Additional details',
            controller: noteController,
            hint: 'Describe your requirements',
            maxLines: 3,
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 54,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: navy,
                foregroundColor: white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onPressed: submitBooking,
              icon: const Icon(Icons.calendar_month),
              label: const Text(
                'REQUEST BOOKING',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 25),
          const Text(
            'Note: Real provider listings, prices, availability, video uploads and booking confirmation require backend integration.',
            style: TextStyle(
              color: Colors.black54,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// PART 4 — CITY GO PASSENGER AND DRIVER RIDE SYSTEM
// ============================================================

enum RideStatus {
  noTrip,
  requested,
  accepted,
  arrived,
  started,
  completed,
  cancelled,
}

class CityGoRidePage extends StatefulWidget {
  const CityGoRidePage({super.key});

  @override
  State<CityGoRidePage> createState() => _CityGoRidePageState();
}

class _CityGoRidePageState extends State<CityGoRidePage> {
  bool isDriver = false;
  bool isOnline = false;
  bool advanceBooking = false;

  final TextEditingController pickupController = TextEditingController();
  final TextEditingController destinationController =
      TextEditingController();
  final TextEditingController fareController =
      TextEditingController(text: '200');
  final TextEditingController feedbackController =
      TextEditingController();

  RideStatus rideStatus = RideStatus.noTrip;

  int tripPin = 0;
  int selectedRating = 0;

  DateTime? bookingDate;

  double get fare {
    return double.tryParse(fareController.text.trim()) ?? 200;
  }

  double get commission => fare * 0.05;

  double get driverReceives => fare - commission;

  String get statusLabel {
    switch (rideStatus) {
      case RideStatus.noTrip:
        return 'No active trip';
      case RideStatus.requested:
        return 'Ride requested';
      case RideStatus.accepted:
        return 'Ride accepted';
      case RideStatus.arrived:
        return 'Driver arrived';
      case RideStatus.started:
        return 'Trip started';
      case RideStatus.completed:
        return 'Trip completed';
      case RideStatus.cancelled:
        return 'Ride cancelled';
    }
  }

  @override
  void dispose() {
    pickupController.dispose();
    destinationController.dispose();
    fareController.dispose();
    feedbackController.dispose();
    super.dispose();
  }

  void requestRide() {
    if (pickupController.text.trim().isEmpty ||
        destinationController.text.trim().isEmpty) {
      showMessage('Enter pickup and destination locations.');
      return;
    }

    if (fare <= 0) {
      showMessage('Enter a valid fare.');
      return;
    }

    if (advanceBooking &&
        (bookingDate == null ||
            !bookingDate!.isAfter(DateTime.now()) ||
            bookingDate!.isAfter(
              DateTime.now().add(const Duration(days: 4)),
            ))) {
      showMessage('Choose a booking date within the next four days.');
      return;
    }

    setState(() {
      tripPin = 1000 + Random().nextInt(9000);
      rideStatus = RideStatus.requested;
    });

    showMessage('Ride request created. Waiting for a driver.');
  }

  void acceptRide() {
    if (!isDriver || !isOnline ||
        rideStatus != RideStatus.requested) {
      return;
    }

    setState(() {
      rideStatus = RideStatus.accepted;
    });

    showMessage('Ride accepted. Contact becomes available.');
  }

  void markArrived() {
    if (rideStatus != RideStatus.accepted) return;

    setState(() {
      rideStatus = RideStatus.arrived;
    });

    showMessage('Driver arrival recorded.');
  }

  void startTrip() {
    if (rideStatus != RideStatus.arrived) return;

    setState(() {
      rideStatus = RideStatus.started;
    });

    showMessage('Trip started.');
  }

  void completeTrip() {
    if (rideStatus != RideStatus.started) return;

    setState(() {
      rideStatus = RideStatus.completed;
    });

    showMessage('Trip completed. Please leave feedback.');
  }

  void cancelRide() {
    if (rideStatus == RideStatus.noTrip ||
        rideStatus == RideStatus.completed) {
      return;
    }

    setState(() {
      rideStatus = RideStatus.cancelled;
    });

    showMessage('Ride cancelled.');
  }

  void submitFeedback() {
    if (selectedRating == 0) {
      showMessage('Please select a star rating.');
      return;
    }

    if (feedbackController.text.trim().isEmpty) {
      showMessage('Please write your feedback.');
      return;
    }

    showMessage(
      'Feedback UI submitted. Saving feedback requires backend integration.',
    );
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          color: navy,
          fontWeight: FontWeight.w900,
          fontSize: 18,
        ),
      ),
    );
  }

  Widget locationField(
    String title,
    TextEditingController controller,
    String hint,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: teal),
          labelText: title,
          hintText: hint,
          filled: true,
          fillColor: white,
        ),
      ),
    );
  }

  Widget roleSelector() {
    return Row(
      children: [
        Expanded(
          child: ChoiceChip(
            label: const Text('Passenger'),
            selected: !isDriver,
            onSelected: (_) {
              setState(() {
                isDriver = false;
              });
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ChoiceChip(
            label: const Text('Driver'),
            selected: isDriver,
            onSelected: (_) {
              setState(() {
                isDriver = true;
              });
            },
          ),
        ),
      ],
    );
  }

  Widget driverStatusCard() {
    return Card(
      child: SwitchListTile(
        title: const Text(
          'Driver availability',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(isOnline ? 'You are online' : 'You are offline'),
        value: isOnline,
        activeThumbColor: teal,
        onChanged: (value) {
          setState(() {
            isOnline = value;
          });
        },
      ),
    );
  }

  Widget bookingDateSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Advance booking'),
          value: advanceBooking,
          onChanged: (value) {
            setState(() {
              advanceBooking = value;
              bookingDate = null;
            });
          },
        ),
        if (advanceBooking)
          OutlinedButton.icon(
            onPressed: () async {
              final now = DateTime.now();
              final selected = await showDatePicker(
                context: context,
                firstDate: DateTime(now.year, now.month, now.day)
                    .add(const Duration(days: 1)),
                lastDate: DateTime(now.year, now.month, now.day)
                    .add(const Duration(days: 4)),
                initialDate: DateTime(now.year, now.month, now.day)
                    .add(const Duration(days: 1)),
              );

              if (selected != null) {
                setState(() {
                  bookingDate = selected;
                });
              }
            },
            icon: const Icon(Icons.calendar_month),
            label: Text(
              bookingDate == null
                  ? 'Choose booking date'
                  : '${bookingDate!.day}/${bookingDate!.month}/${bookingDate!.year}',
            ),
          ),
      ],
    );
  }

  Widget fareCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            sectionTitle('Ride fare'),
            TextField(
              controller: fareController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                prefixText: 'ETB ',
                labelText: 'Agreed fare',
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Platform commission (5%)'),
                Text('ETB ${commission.toStringAsFixed(2)}'),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Driver receives',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  'ETB ${driverReceives.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: teal,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget rideStatusCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            sectionTitle('Trip status'),
            Text(
              statusLabel,
              style: const TextStyle(
                color: teal,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (rideStatus != RideStatus.noTrip &&
                rideStatus != RideStatus.cancelled) ...[
              const SizedBox(height: 12),
              const Text('Your 4-digit trip PIN'),
              const SizedBox(height: 5),
              Text(
                tripPin.toString(),
                style: const TextStyle(
                  color: navy,
                  fontSize: 27,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 5,
                ),
              ),
            ],
            const SizedBox(height: 12),
            if (isDriver &&
                isOnline &&
                rideStatus == RideStatus.requested)
              FilledButton(
                onPressed: acceptRide,
                child: const Text('ACCEPT RIDE'),
              ),
            if (rideStatus == RideStatus.accepted)
              FilledButton(
                onPressed: markArrived,
                child: const Text('MARK ARRIVED'),
              ),
            if (rideStatus == RideStatus.arrived)
              FilledButton(
                onPressed: startTrip,
                child: const Text('START TRIP'),
              ),
            if (rideStatus == RideStatus.started)
              FilledButton(
                onPressed: completeTrip,
                child: const Text('COMPLETE TRIP'),
              ),
            if (rideStatus != RideStatus.noTrip &&
                rideStatus != RideStatus.completed &&
                rideStatus != RideStatus.cancelled)
              TextButton(
                onPressed: cancelRide,
                child: const Text('CANCEL RIDE'),
              ),
          ],
        ),
      ),
    );
  }

  Widget feedbackCard() {
    if (rideStatus != RideStatus.completed) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            sectionTitle('Rate your journey'),
            Wrap(
              spacing: 5,
              children: List.generate(5, (index) {
                final rating = index + 1;
                return IconButton(
                  onPressed: () {
                    setState(() {
                      selectedRating = rating;
                    });
                  },
                  icon: Icon(
                    rating <= selectedRating
                        ? Icons.star
                        : Icons.star_border,
                    color: gold,
                    size: 31,
                  ),
                );
              }),
            ),
            TextField(
              controller: feedbackController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Write your comment about the journey...',
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: submitFeedback,
              child: const Text('SUBMIT FEEDBACK'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text('CITY GO'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          roleSelector(),
          const SizedBox(height: 14),
          if (isDriver) driverStatusCard(),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  sectionTitle(
                    isDriver ? 'Driver trip controls' : 'Book your ride',
                  ),
                  if (!isDriver) ...[
                    locationField(
                      'Pickup location',
                      pickupController,
                      'Where should the driver pick you up?',
                      Icons.my_location,
                    ),
                    locationField(
                      'Destination',
                      destinationController,
                      'Where are you going?',
                      Icons.location_on,
                    ),
                    bookingDateSelector(),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: rideStatus == RideStatus.noTrip ||
                                rideStatus == RideStatus.cancelled
                            ? requestRide
                            : null,
                        icon: const Icon(Icons.local_taxi),
                        label: const Text('REQUEST CITY GO'),
                      ),
                    ),
                  ] else ...[
                    const Text(
                      'Go online to receive ride requests. Driver matching and live GPS require backend integration.',
                      style: TextStyle(color: Colors.black54),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          fareCard(),
          const SizedBox(height: 14),
          rideStatusCard(),
          const SizedBox(height: 14),
          feedbackCard(),
          const SizedBox(height: 20),
          const Text(
            'Demo UI only: ride requests, driver matching, payments, contact relay, alerts and feedback storage are not yet connected to a production backend.',
            style: TextStyle(
              color: Colors.black54,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}


// ============================================================
// PART 5 — ETHIOPIAN CALENDAR, SAFETY AND PRIVACY
// ============================================================

class EthiopianCalendarPage extends StatefulWidget {
  const EthiopianCalendarPage({super.key});

  @override
  State<EthiopianCalendarPage> createState() =>
      _EthiopianCalendarPageState();
}

class _EthiopianCalendarPageState extends State<EthiopianCalendarPage> {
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
    'ጳጉሜን',
  ];

  static const List<String> weekdays = [
    'ሰኞ',
    'ማክሰኞ',
    'ረቡዕ',
    'ሐሙስ',
    'ዓርብ',
    'ቅዳሜ',
    'እሁድ',
  ];

  late DateTime selectedDate;

  @override
  void initState() {
    super.initState();
    selectedDate = DateTime.now();
  }

  Map<String, int> toEthiopian(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    final yearStart = _ethiopianNewYear(date.year);

    final int year = normalized.isBefore(yearStart)
        ? date.year - 8
        : date.year - 7;

    final DateTime start = _ethiopianNewYear(
      year + 7,
    );

    final int dayOfYear = normalized.difference(start).inDays;

    final int month = (dayOfYear ~/ 30) + 1;
    final int day = (dayOfYear % 30) + 1;

    return {
      'year': year,
      'month': month,
      'day': day,
    };
  }

  DateTime _ethiopianNewYear(int gregorianYear) {
    // Ethiopian New Year is September 11 or September 12
    // depending on the Gregorian leap-year cycle.
    final bool leap = DateTime(gregorianYear).isLeapYear;
    return DateTime(
      gregorianYear,
      9,
      leap ? 12 : 11,
    );
  }

  String get formattedEthiopianDate {
    final ethiopian = toEthiopian(selectedDate);

    final month = ethiopian['month']!;
    final monthName = month >= 1 && month <= 13
        ? months[month - 1]
        : months[0];

    return '$monthName ${ethiopian['day']}, ${ethiopian['year']}';
  }

  void changeDay(int amount) {
    setState(() {
      selectedDate = selectedDate.add(
        Duration(days: amount),
      );
    });
  }

  Widget calendarHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: navy,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'የኢትዮጵያ ቀን መቁጠሪያ',
            style: TextStyle(
              color: gold,
              fontSize: 21,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 15),
          Text(
            formattedEthiopianDate,
            style: const TextStyle(
              color: white,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Gregorian: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
            style: const TextStyle(
              color: white,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => changeDay(-1),
                icon: const Icon(
                  Icons.arrow_back_ios,
                  color: white,
                ),
              ),
              const Text(
                'Select a day',
                style: TextStyle(color: white),
              ),
              IconButton(
                onPressed: () => changeDay(1),
                icon: const Icon(
                  Icons.arrow_forward_ios,
                  color: white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget holidayCard(String name, String date, String description) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFFFE7B0),
          child: Icon(
            Icons.celebration,
            color: navy,
          ),
        ),
        title: Text(
          name,
          style: const TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text('$date\n$description'),
        isThreeLine: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text('Ethiopian Calendar'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          calendarHeader(),
          const SizedBox(height: 22),
          const Text(
            'Important Ethiopian Holidays',
            style: TextStyle(
              color: navy,
              fontSize: 19,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          holidayCard(
            'Enkutatash',
            'Meskerem 1',
            'Ethiopian New Year',
          ),
          holidayCard(
            'Meskel',
            'Meskerem 17',
            'Finding of the True Cross',
          ),
          holidayCard(
            'Genna',
            'Tahsas 29',
            'Ethiopian Christmas',
          ),
          holidayCard(
            'Timket',
            'Tir 11',
            'Ethiopian Epiphany',
          ),
          holidayCard(
            'Adwa Victory Day',
            'Yekatit 23',
            'Victory of Adwa',
          ),
          holidayCard(
            'Fasika',
            'Variable date',
            'Ethiopian Orthodox Easter',
          ),
          holidayCard(
            'Eid al-Fitr',
            'Hijri calendar',
            'End of Ramadan — date depends on moon sighting',
          ),
          holidayCard(
            'Eid al-Adha',
            'Hijri calendar',
            'Festival of Sacrifice — date depends on moon sighting',
          ),
          const SizedBox(height: 12),
          const Text(
            'Calendar note: This is a basic date display. Official Orthodox movable feast calculations, Hijri moon-sighting adjustments and automatic holiday notifications still need verified calendar data and backend integration.',
            style: TextStyle(
              color: Colors.black54,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// DATE HELPER
// ============================================================

extension GregorianLeapYear on DateTime {
  bool get isLeapYear {
    return year % 4 == 0 &&
        (year % 100 != 0 || year % 400 == 0);
  }
}

// ============================================================
// SAFETY PAGE
// ============================================================

class CityGoSafetyPage extends StatefulWidget {
  const CityGoSafetyPage({super.key});

  @override
  State<CityGoSafetyPage> createState() => _CityGoSafetyPageState();
}

class _CityGoSafetyPageState extends State<CityGoSafetyPage> {
  final TextEditingController reportController =
      TextEditingController();

  bool sosReported = false;

  @override
  void dispose() {
    reportController.dispose();
    super.dispose();
  }

  void submitSafetyReport() {
    if (reportController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please describe the safety concern.'),
        ),
      );
      return;
    }

    setState(() {
      sosReported = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Safety report recorded in this demo. It has not been sent to emergency services.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text('Safety Center'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.health_and_safety,
                  color: gold,
                  size: 60,
                ),
                SizedBox(height: 14),
                Text(
                  'Your safety matters',
                  style: TextStyle(
                    color: white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'CITY GO ADDIS safety and reporting center.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Report a safety concern',
            style: TextStyle(
              color: navy,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: reportController,
            maxLines: 5,
            decoration: const InputDecoration(
              hintText: 'Describe what happened...',
            ),
          ),
          const SizedBox(height: 15),
          SizedBox(
            height: 54,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: coral,
                foregroundColor: white,
              ),
              onPressed: submitSafetyReport,
              icon: const Icon(Icons.warning_amber),
              label: const Text('SUBMIT SAFETY REPORT'),
            ),
          ),
          if (sosReported)
            const Padding(
              padding: EdgeInsets.only(top: 15),
              child: Text(
                'Your report has been recorded locally.',
                style: TextStyle(
                  color: green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          const SizedBox(height: 20),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Emergency notice: This demo does not contact police, ambulance or emergency services. If you are in immediate danger, contact local emergency services directly.',
                style: TextStyle(
                  color: navy,
                  fontSize: 13,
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
// CONTACT PRIVACY FOUNDATION
// ============================================================

class CityGoContactPrivacy {
  const CityGoContactPrivacy();

  // Contact is allowed only after acceptance and before completion.
  bool canContact({
    required bool accepted,
    required bool completed,
  }) {
    return accepted && !completed;
  }

  // Real production implementation must use a masked relay service.
  // Never expose either user's real phone number.
  String get contactPrivacyMessage =>
      'Calls and messages must use a masked relay. '
      'Real phone numbers must remain private.';
}

// ============================================================
// TRIP NOTIFICATION FOUNDATION
// ============================================================

class CityGoNotificationMessage {
  static const Map<String, String> amharicMessages = {
    'accepted': 'ጉዞዎ ተቀባይነት አግኝቷል።',
    'arrived': 'ሹፌሩ ደርሷል።',
    'started': 'ጉዞዎ ተጀምሯል።',
    'completed': 'ጉዞዎ ተጠናቋል።',
    'cancelled': 'ጉዞዎ ተሰርዟል።',
  };

  static const Map<String, String> englishMessages = {
    'accepted': 'Your ride has been accepted.',
    'arrived': 'Your driver has arrived.',
    'started': 'Your trip has started.',
    'completed': 'Your trip is completed.',
    'cancelled': 'Your ride has been cancelled.',
  };
}

// ============================================================
// PART 6 — HISTORY AND PROFILE
// ============================================================

// -------------------- HISTORY PAGE --------------------------

class CityGoHistoryPage extends StatelessWidget {
  const CityGoHistoryPage({super.key});

  static const Color navy = Color(0xFF14213D);
  static const Color teal = Color(0xFF16A6A1);
  static const Color bg = Color(0xFFF7F4ED);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text(
          'Booking History',
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: bg,
        elevation: 0,
        iconTheme: const IconThemeData(color: navy),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.history,
                  color: Colors.white,
                  size: 34,
                ),
                SizedBox(height: 12),
                Text(
                  'Your CITY GO ADDIS History',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Your previous rides, bookings and services '
                  'will appear here.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          const Center(
            child: Icon(
              Icons.receipt_long_outlined,
              size: 65,
              color: teal,
            ),
          ),
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'No bookings yet',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Center(
            child: Text(
              'When you complete a ride or booking, '
              'it will be displayed here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black54,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(height: 25),
          _historyFeature(
            Icons.directions_car_outlined,
            'CITY GO rides',
            'Your previous city journeys.',
          ),
          _historyFeature(
            Icons.construction_outlined,
            'Machinery bookings',
            'Your machinery rental records.',
          ),
          _historyFeature(
            Icons.local_shipping_outlined,
            'Heavy truck bookings',
            'Your truck rental and transport records.',
          ),
          _historyFeature(
            Icons.inventory_2_outlined,
            'Cargo services',
            'Your small and large cargo bookings.',
          ),
        ],
      ),
    );
  }

  Widget _historyFeature(
    IconData icon,
    String title,
    String subtitle,
  ) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        leading: Icon(icon, color: teal, size: 28),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
        subtitle: Text(subtitle),
      ),
    );
  }
}

// -------------------- PROFILE PAGE --------------------------


class CityGoProfilePage extends StatefulWidget {
  const CityGoProfilePage({super.key});

  @override
  State<CityGoProfilePage> createState() =>
      _CityGoProfilePageState();
}

class _CityGoProfilePageState
    extends State<CityGoProfilePage> {
  static const Color navy = Color(0xFF082B70);
  static const Color royalBlue = Color(0xFF063B91);
  static const Color brightBlue = Color(0xFF0864E8);
  static const Color gold = Color(0xFFFFC928);
  static const Color bg = Color(0xFFF2F4F8);
  static const Color green = Color(0xFF159447);

  final TextEditingController nameController =
      TextEditingController();

  final TextEditingController phoneController =
      TextEditingController();

  final TextEditingController emailController =
      TextEditingController();

  final TextEditingController faydaController =
      TextEditingController();

  final TextEditingController licenseController =
      TextEditingController();

  String selectedRole = 'Passenger';

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    faydaController.dispose();
    licenseController.dispose();
    super.dispose();
  }

  void showInformation(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: navy,
      ),
    );
  }

  Widget sectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14, top: 8),
      child: Row(
        children: [
          Icon(icon, color: brightBlue, size: 21),
          const SizedBox(width: 9),
          Text(
            title,
            style: const TextStyle(
              color: navy,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget profileField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: navy,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                color: Colors.black38,
                fontSize: 13,
              ),
              prefixIcon: Icon(
                icon,
                color: brightBlue,
                size: 21,
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 16,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: Color(0xFFE1E7F0),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: brightBlue,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void saveProfile() {
    final name = nameController.text.trim();
    final phone = phoneController.text.trim();
    final email = emailController.text.trim();
    final fayda = faydaController.text.trim();

    if (name.isEmpty ||
        phone.isEmpty ||
        email.isEmpty ||
        fayda.isEmpty) {
      showInformation(
        'Please complete your name, phone, email and Fayda ID.',
      );
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      showInformation('Please enter a valid email address.');
      return;
    }

    if (selectedRole == 'Driver' &&
        licenseController.text.trim().isEmpty) {
      showInformation(
        'Driver license information is required.',
      );
      return;
    }

    showInformation(
      'Your information is entered. Fayda verification, '
      'email verification and profile saving require backend integration.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text(
          'My Profile',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              vertical: 24,
              horizontal: 18,
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [navy, royalBlue, brightBlue],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                Container(
                  width: 86,
                  height: 86,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: gold,
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.person_outline,
                    color: Colors.white,
                    size: 49,
                  ),
                ),
                const SizedBox(height: 13),
                const Text(
                  'CITY GO ADDIS',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Your account. Your city. Your journey.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: gold,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Text(
                    'MODERN PREMIUM',
                    style: TextStyle(
                      color: navy,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          sectionTitle(
            'Personal Information',
            Icons.person_outline,
          ),

          profileField(
            label: 'Full name',
            hint: 'Enter your full name',
            icon: Icons.badge_outlined,
            controller: nameController,
          ),

          profileField(
            label: 'Phone number',
            hint: 'Enter your phone number',
            icon: Icons.phone_outlined,
            controller: phoneController,
            keyboardType: TextInputType.phone,
          ),

          profileField(
            label: 'Email address',
            hint: 'Enter your email address',
            icon: Icons.email_outlined,
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
          ),

          sectionTitle(
            'Identity Verification',
            Icons.verified_user_outlined,
          ),

          profileField(
            label: 'Fayda identity information',
            hint: 'Enter your Fayda ID',
            icon: Icons.fingerprint,
            controller: faydaController,
            keyboardType: TextInputType.text,
          ),

          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8E1),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: gold.withValues(alpha: 0.7),
              ),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  color: navy,
                  size: 21,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Your entered full name must match your '
                    'Fayda identity information. Actual identity '
                    'verification requires secure backend integration.',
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

          const SizedBox(height: 22),

          sectionTitle(
            'Account Type',
            Icons.manage_accounts_outlined,
          ),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFFE1E7F0),
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedRole,
                isExpanded: true,
                icon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: brightBlue,
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Passenger',
                    child: Row(
                      children: [
                        Icon(
                          Icons.person_outline,
                          color: brightBlue,
                        ),
                        SizedBox(width: 10),
                        Text('Passenger'),
                      ],
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'Driver',
                    child: Row(
                      children: [
                        Icon(
                          Icons.drive_eta_outlined,
                          color: brightBlue,
                        ),
                        SizedBox(width: 10),
                        Text('Driver'),
                      ],
                    ),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedRole = value;
                    });
                  }
                },
              ),
            ),
          ),

          if (selectedRole == 'Driver') ...[
            const SizedBox(height: 20),
            sectionTitle(
              'Driver Information',
              Icons.drive_eta_outlined,
            ),
            profileField(
              label: 'Driver license number',
              hint: 'Enter your driver license number',
              icon: Icons.credit_card_outlined,
              controller: licenseController,
            ),
            const Text(
              'A valid driver license is required before driver '
              'account verification.',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 12,
              ),
            ),
          ],

          const SizedBox(height: 22),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF2FF),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: brightBlue.withValues(alpha: 0.2),
              ),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.lock_outline,
                  color: navy,
                  size: 24,
                ),
                SizedBox(width: 11),
                Expanded(
                  child: Text(
                    'Your phone number must remain private. '
                    'Passenger and driver contact details must '
                    'only be shared through a protected relay '
                    'after an order is accepted. Real phone '
                    'numbers must never be exposed.',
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

          const SizedBox(height: 23),

          SizedBox(
            height: 54,
            child: ElevatedButton.icon(
              onPressed: saveProfile,
              icon: const Icon(
                Icons.save_outlined,
                color: navy,
              ),
              label: const Text(
                'Save Profile',
                style: TextStyle(
                  color: navy,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: gold,
                foregroundColor: navy,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),

          const SizedBox(height: 18),

          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.verified_user_outlined,
                color: green,
                size: 16,
              ),
              SizedBox(width: 6),
              Text(
                'CITY GO ADDIS — Modern Premium 🏆',
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
