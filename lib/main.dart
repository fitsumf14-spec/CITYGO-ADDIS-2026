
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';

const Color navy = Color(0xFF082B70);
const Color blue = Color(0xFF063B91);
const Color brightBlue = Color(0xFF0864E8);
const Color teal = brightBlue;
const Color gold = Color(0xFFFFC928);
const Color coral = Color(0xFFE92732);
const Color bg = Color(0xFFF2F4F8);
const Color green = Color(0xFF159447);

void main() {
  runApp(const CityGoAddisApp());
}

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
          seedColor: navy,
          primary: navy,
          secondary: gold,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: const WelcomePage(),
    );
  }
}

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [navy, blue, brightBlue],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: gold, width: 4),
                  ),
                  child: const Icon(
                    Icons.directions_car_rounded,
                    color: navy,
                    size: 66,
                  ),
                ),
                const SizedBox(height: 30),
                const Text(
                  'WELCOME TO',
                  style: TextStyle(
                    color: Colors.white70,
                    letterSpacing: 4,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'CITY GO ADDIS',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'MODERN PREMIUM 🏆',
                  style: TextStyle(
                    color: gold,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Your city, your ride, your choice.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 55),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: gold,
                      foregroundColor: navy,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CityGoIntroPage(),
                        ),
                      );
                    },
                    child: const Text(
                      'GET STARTED',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 17,
                      ),
                    ),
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

class CityGoIntroPage extends StatelessWidget {
  const CityGoIntroPage({super.key});

  static const List<Map<String, dynamic>> services = [
    {'name': 'CITY GO', 'icon': Icons.local_taxi_rounded},
    {'name': 'Minibus', 'icon': Icons.airport_shuttle_rounded},
    {'name': 'Shared Ride', 'icon': Icons.people_alt_rounded},
    {'name': 'People Transport', 'icon': Icons.groups_rounded},
    {'name': 'Light Vehicles', 'icon': Icons.directions_car_rounded},
    {'name': 'Cargo Transport', 'icon': Icons.local_shipping_rounded},
    {
      'name': 'Machinery Rental',
      'icon': Icons.precision_manufacturing,
    },
    {
      'name': 'Heavy Truck Rental',
      'icon': Icons.local_shipping_rounded,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CITY GO ADDIS')),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'CHOOSE YOUR SERVICE',
              style: TextStyle(
                color: navy,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'የሚፈልጉትን አገልግሎት ይምረጡ',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 18),
            Expanded(
              child: GridView.builder(
                itemCount: services.length,
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.15,
                ),
                itemBuilder: (context, index) {
                  final item = services[index];
                  return InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CityGoHomeEntry(
                            initialService: item['name'] as String,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: navy.withValues(alpha: 0.12),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: navy.withValues(alpha: 0.07),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            item['icon'] as IconData,
                            color: brightBlue,
                            size: 42,
                          ),
                          const SizedBox(height: 12),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                            ),
                            child: Text(
                              item['name'] as String,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: navy,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CityGoHomeEntry(),
                    ),
                  );
                },
                child: const Text('Explore All Services'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CityGoHomeEntry extends StatefulWidget {
  final String? initialService;

  const CityGoHomeEntry({
    super.key,
    this.initialService,
  });

  @override
  State<CityGoHomeEntry> createState() =>
      _CityGoHomeEntryState();
}

class _CityGoHomeEntryState extends State<CityGoHomeEntry> {
  int selectedTab = 0;
  String? activeService;

  @override
  void initState() {
    super.initState();
    activeService = widget.initialService;
  }

  static const List<Map<String, dynamic>> services = [
    {
      'name': 'CITY GO',
      'icon': Icons.directions_car,
      'color': navy,
    },
    {
      'name': 'Minibus',
      'icon': Icons.airport_shuttle,
      'color': blue,
    },
    {
      'name': 'Shared Ride',
      'icon': Icons.people,
      'color': brightBlue,
    },
    {
      'name': 'People Transport',
      'icon': Icons.groups,
      'color': teal,
    },
    {
      'name': 'Light Vehicles',
      'icon': Icons.car_rental,
      'color': navy,
    },
    {
      'name': 'Cargo Transport',
      'icon': Icons.local_shipping,
      'color': coral,
    },
    {
      'name': 'Machinery Rental',
      'icon': Icons.precision_manufacturing,
      'color': blue,
    },
    {
      'name': 'Heavy Truck Rental',
      'icon': Icons.local_shipping,
      'color': navy,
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
    });
  }

  Widget serviceCard(Map<String, dynamic> item) {
    final String name = item['name'] as String;
    final Color color = item['color'] as Color;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => openService(name),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: activeService == name ? gold : Colors.black12,
            width: activeService == name ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              item['icon'] as IconData,
              size: 38,
              color: color,
            ),
            const SizedBox(height: 10),
            Text(
              name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: navy,
                fontWeight: FontWeight.bold,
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
          child: Container(
            margin: const EdgeInsets.all(16),
            height: 190,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                colors: [navy, brightBlue],
              ),
            ),
            child: const Padding(
              padding: EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'ADDIS ABABA • ETHIOPIA',
                    style: TextStyle(
                      color: gold,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'CITY GO ADDIS',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 27,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Ride smart. Travel safe.',
                    style: TextStyle(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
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
              childAspectRatio: 1.25,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: gold,
                  foregroundColor: navy,
                  padding: const EdgeInsets.all(16),
                ),
                onPressed: () => openService('CITY GO'),
                icon: const Icon(Icons.directions_car),
                label: const Text('ሲቲጎ መጥራት'),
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
        return const CityGoSimplePage(
          title: 'History',
          subtitle: 'የቀድሞ ጉዞዎችዎ እዚህ ይታያሉ',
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
        title: const Text(
          'CITY GO ADDIS',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const CityGoNotificationsPage(),
                ),
              );
            },
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
      body: selectedPage(),
      bottomNavigationBar: activeService != null
          ? null
          : NavigationBar(
              selectedIndex: selectedTab,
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
                  icon: Icon(Icons.calendar_month),
                  label: 'Calendar',
                ),
                NavigationDestination(
                  icon: Icon(Icons.history),
                  label: 'History',
                ),
                NavigationDestination(
                  icon: Icon(Icons.shield_outlined),
                  label: 'Safety',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  label: 'Profile',
                ),
              ],
            ),
    );
  }
}

class CityGoSimplePage extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const CityGoSimplePage({
    super.key,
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
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 65, color: navy),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 24,
                color: navy,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
