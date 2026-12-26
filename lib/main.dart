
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
      {'name': 'Bulldozer', 'icon': Icons.construction, 'image': 'assets/images/bulldozer.jpg'},
      {'name': 'Wheel Loader', 'icon': Icons.agriculture, 'image': 'assets/images/wheel_loader.jpg'},
      {'name': 'Grader', 'icon': Icons.construction, 'image': 'assets/images/grader.jpg'},
      {'name': 'Backhoe Loader', 'icon': Icons.agriculture, 'image': 'assets/images/backhoe_loader.jpg'},
      {'name': 'Road Roller', 'icon': Icons.precision_manufacturing, 'image': 'assets/images/road_roller.jpg'},
      {'name': 'Crane', 'icon': Icons.construction, 'image': 'assets/images/crane.jpg'},
      {'name': 'Forklift', 'icon': Icons.local_shipping, 'image': 'assets/images/forklift.jpg'},
      {'name': 'Tractor', 'icon': Icons.agriculture, 'image': 'assets/images/tractor.jpg'},
      {'name': 'Combine Harvester', 'icon': Icons.agriculture, 'image': 'assets/images/combine_harvester.jpg'},
      {'name': 'Generator', 'icon': Icons.electrical_services, 'image': 'assets/images/generator.jpg'},
      {'name': 'Air Compressor', 'icon': Icons.air, 'image': 'assets/images/air_compressor.jpg'},
      {'name': 'Concrete Pump', 'icon': Icons.water, 'image': 'assets/images/concrete_pump.jpg'},
      {'name': 'Water Tanker', 'icon': Icons.water_drop, 'image': 'assets/images/water_tanker.jpg'},
      {'name': 'Drilling Machine', 'icon': Icons.precision_manufacturing, 'image': 'assets/images/drilling_machine.jpg'},
    ],
    'Heavy Truck Rental': [
      {'name': 'Tipper / Dump Truck', 'icon': Icons.local_shipping, 'image': 'assets/images/tipper_truck.jpg'},
      {'name': 'Flatbed', 'icon': Icons.local_shipping, 'image': 'assets/images/flatbed.jpg'},
      {'name': 'Trailer', 'icon': Icons.fire_truck, 'image': 'assets/images/trailer.jpg'},
      {'name': 'Container Truck', 'icon': Icons.local_shipping, 'image': 'assets/images/container_truck.jpg'},
      {'name': 'Fuel Tanker', 'icon': Icons.local_shipping, 'image': 'assets/images/fuel_tanker.jpg'},
      {'name': 'Concrete Mixer', 'icon': Icons.local_shipping, 'image': 'assets/images/concrete_mixer.jpg'},
      {'name': 'Lowbed', 'icon': Icons.local_shipping, 'image': 'assets/images/lowbed.jpg'},
      {'name': 'Refrigerated Truck', 'icon': Icons.ac_unit, 'image': 'assets/images/refrigerated_truck.jpg'},
    ],
    'Light Vehicles': [
      {'name': 'Sedan', 'icon': Icons.directions_car, 'image': 'assets/images/sedan.jpg'},
      {'name': 'SUV', 'icon': Icons.directions_car_filled, 'image': 'assets/images/suv.jpg'},
      {'name': '4x4', 'icon': Icons.terrain, 'image': 'assets/images/4x4.jpg'},
      {'name': 'Pickup', 'icon': Icons.local_shipping, 'image': 'assets/images/pickup.jpg'},
      {'name': 'Van', 'icon': Icons.airport_shuttle, 'image': 'assets/images/van.jpg'},
      {'name': 'Minibus', 'icon': Icons.directions_bus, 'image': 'assets/images/minibus.jpg'},
    ],
    'Cargo Transport': [
      {'name': 'Small Cargo', 'icon': Icons.local_shipping, 'image': 'assets/images/small_cargo.jpg'},
      {'name': 'Large Cargo', 'icon': Icons.local_shipping, 'image': 'assets/images/large_cargo.jpg'},
    ],
    'CITY GO': [
      {'name': 'City Ride', 'icon': Icons.directions_car, 'image': 'assets/images/sedan.jpg'},
      {'name': 'Advance Booking', 'icon': Icons.calendar_month, 'image': 'assets/images/sedan.jpg'},
    ],
    'Minibus': [
      {'name': 'Minibus Service', 'icon': Icons.airport_shuttle, 'image': 'assets/images/minibus.jpg'},
    ],
    'Shared Ride': [
      {'name': 'Shared Journey', 'icon': Icons.people, 'image': 'assets/images/minibus.jpg'},
    ],
    'People Transport': [
      {'name': 'Group Transport', 'icon': Icons.groups, 'image': 'assets/images/minibus.jpg'},
    ],
  };

  @override
  Widget build(BuildContext context) {
    final items = serviceCategories[service] ??
        serviceCategories['CITY GO']!;

    return Scaffold(
      backgroundColor: bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: navy,
            foregroundColor: Colors.white,
            title: Text(service),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: onBack,
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 22, 18, 8),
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
                    'የሚፈልጉትን አይነት ይምረጡ',
                    style: TextStyle(fontSize: 15),
                  ),
                  const SizedBox(height: 14),
                  if (service == 'Machinery Rental' ||
                      service == 'Heavy Truck Rental')
                    Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: gold.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.videocam, color: navy),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'ለእያንዳንዱ ማሽነሪ/መኪና እስከ 1 ደቂቃ ቪዲዮ ማሳየት ያስፈልጋል።',
                              style: TextStyle(
                                color: navy,
                                fontWeight: FontWeight.w600,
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
            padding: const EdgeInsets.all(16),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final item = items[index];
                  final name = item['name'] as String;
                  final image = item['image'] as String;
                  final icon = item['icon'] as IconData;

                  return InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      Navigator.push(
                        context,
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
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: Colors.black12),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          Expanded(
                            child: Image.asset(
                              image,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: double.infinity,
                                  color: navy.withValues(alpha: 0.08),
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
                childCount: items.length,
              ),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.88,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ServiceItemDetailPage extends StatefulWidget {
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

  @override
  State<ServiceItemDetailPage> createState() =>
      _ServiceItemDetailPageState();
}

class _ServiceItemDetailPageState
    extends State<ServiceItemDetailPage> {
  final TextEditingController locationController =
      TextEditingController();
  final TextEditingController priceController =
      TextEditingController();
  final TextEditingController periodController =
      TextEditingController();

  DateTime? bookingDate;
  bool withOperator = true;

  bool get requiresVideo =>
      widget.service == 'Machinery Rental' ||
      widget.service == 'Heavy Truck Rental';

  double get price {
    final parsed = double.tryParse(priceController.text.trim());
    return parsed ?? 0;
  }

  double get commission => price * 0.05;

  @override
  void dispose() {
    locationController.dispose();
    priceController.dispose();
    periodController.dispose();
    super.dispose();
  }

  Future<void> selectBookingDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: bookingDate ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year, now.month, now.day + 120),
    );

    if (selected != null && mounted) {
      setState(() => bookingDate = selected);
    }
  }

  void requestBooking() {
    if (locationController.text.trim().isEmpty ||
        price <= 0 ||
        periodController.text.trim().isEmpty ||
        bookingDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'እባክዎ ቀን፣ የሥራ ቦታ፣ ዋጋና የኪራይ ጊዜ ይሙሉ።',
          ),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Booking Request'),
        content: Text(
          'የ${widget.item} የኪራይ ጥያቄዎ በDemo ደረጃ ተዘጋጅቷል።\n\n'
          'የተጠየቀው ዋጋ: ${price.toStringAsFixed(2)}\n'
          '5% አገልግሎት ክፍያ: ${commission.toStringAsFixed(2)}\n'
          'ጠቅላላ: ${(price + commission).toStringAsFixed(2)}\n\n'
          'የባለቤት ማረጋገጫና የእውነተኛ ትዕዛዝ መላክ Backend ይፈልጋል።',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget inputField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.item),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset(
              widget.image,
              height: 220,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 220,
                  color: navy.withValues(alpha: 0.08),
                  child: Icon(
                    widget.icon,
                    size: 90,
                    color: navy,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),
          Text(
            widget.item,
            style: const TextStyle(
              color: navy,
              fontSize: 25,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            widget.service,
            style: const TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 18),
          if (requiresVideo)
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: gold.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.videocam, color: navy),
                      SizedBox(width: 8),
                      Text(
                        '1-MINUTE VIDEO REQUIREMENT',
                        style: TextStyle(
                          color: navy,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'የማሽነሪውን ወይም የከባድ መኪናውን ሁኔታ '
                    'የሚያሳይ እስከ 1 ደቂቃ ቪዲዮ በእውነተኛው '
                    'የማስታወቂያ ስርዓት ውስጥ መጫን ይጠበቃል። '
                    'የቪዲዮ መጫኛና ማጫወቻ Backend/Storage '
                    'ሲገናኝ ይሠራል።',
                  ),
                ],
              ),
            ),
          const SizedBox(height: 18),
          const Text(
            'RENTAL DETAILS',
            style: TextStyle(
              color: navy,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          if (requiresVideo)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('ከኦፕሬተር ጋር'),
              subtitle: const Text(
                'ከኦፕሬተር ጋር ወይም ያለ ኦፕሬተር ይምረጡ',
              ),
              value: withOperator,
              onChanged: (value) {
                setState(() => withOperator = value);
              },
            ),
          OutlinedButton.icon(
            onPressed: selectBookingDate,
            icon: const Icon(Icons.calendar_month),
            label: Text(
              bookingDate == null
                  ? 'የኪራይ ቀን ይምረጡ'
                  : 'ቀን: ${bookingDate!.day}/${bookingDate!.month}/${bookingDate!.year}',
            ),
          ),
          const SizedBox(height: 14),
          inputField(
            label: 'የሥራ ቦታ / Location',
            controller: locationController,
          ),
          inputField(
            label: 'የኪራይ ዋጋ / Price',
            controller: priceController,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
          ),
          inputField(
            label: 'የኪራይ ጊዜ / Rental period',
            controller: periodController,
          ),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              children: [
                _rentalPriceRow(
                  'የባለቤት ዋጋ',
                  price,
                ),
                _rentalPriceRow(
                  '5% የአገልግሎት ክፍያ',
                  commission,
                ),
                const Divider(),
                _rentalPriceRow(
                  'ጠቅላላ',
                  price + commission,
                  bold: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 54,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: navy,
                foregroundColor: Colors.white,
              ),
              onPressed: requestBooking,
              icon: const Icon(Icons.send),
              label: const Text('ኪራይ ጠይቅ / REQUEST RENTAL'),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'ማስታወሻ፦ ይህ የUI Demo ነው። እውነተኛ ትዕዛዝ፣ '
            'የባለቤት ማረጋገጫ፣ ክፍያና ቪዲዮ ማስቀመጫ '
            'ከBackend ጋር መገናኘት ይፈልጋሉ።',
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

Widget _rentalPriceRow(
  String label,
  double amount, {
  bool bold = false,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: bold ? FontWeight.w900 : FontWeight.normal,
            color: bold ? navy : Colors.black87,
          ),
        ),
        Text(
          amount.toStringAsFixed(2),
          style: TextStyle(
            fontWeight: bold ? FontWeight.w900 : FontWeight.normal,
            color: bold ? navy : Colors.black87,
          ),
        ),
      ],
    ),
  );
}

class EthiopianCalendarPage extends StatefulWidget {
  const EthiopianCalendarPage({super.key});

  @override
  State<EthiopianCalendarPage> createState() =>
      _EthiopianCalendarPageState();
}

class _EthiopianCalendarPageState
    extends State<EthiopianCalendarPage> {
  DateTime selectedDate = DateTime.now();

  static const List<String> ethiopianMonths = [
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
    'እሑድ',
    'ሰኞ',
    'ማክሰኞ',
    'ረቡዕ',
    'ሐሙስ',
    'ዓርብ',
    'ቅዳሜ',
  ];

  bool isEthiopianLeapYear(int year) {
    return year % 4 == 3;
  }

  DateTime ethiopianNewYear(int year) {
    final int gregorianYear = year + 7;
    final bool nextGregorianLeap =
        DateTime(gregorianYear + 1, 1, 1)
                .difference(DateTime(gregorianYear, 1, 1))
                .inDays ==
            366;

    return DateTime(
      gregorianYear,
      9,
      nextGregorianLeap ? 12 : 11,
    );
  }

  Map<String, int> convertToEthiopian(DateTime date) {
    int year = date.year - 8;

    if (date.isBefore(ethiopianNewYear(year))) {
      year--;
    }

    final start = ethiopianNewYear(year);
    final days = date.difference(start).inDays;

    final month = (days ~/ 30) + 1;
    final day = (days % 30) + 1;

    return {
      'year': year,
      'month': month,
      'day': day,
    };
  }

  String get ethiopianDateText {
    final data = convertToEthiopian(selectedDate);
    final month = data['month']!;
    final monthName = ethiopianMonths[
        (month - 1).clamp(0, ethiopianMonths.length - 1)];

    return '$monthName ${data['day']}, ${data['year']}';
  }

  String get gregorianDateText {
    return '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}';
  }

  String get weekdayText {
    return weekdays[selectedDate.weekday % 7];
  }

  void changeDate(int days) {
    setState(() {
      selectedDate = selectedDate.add(Duration(days: days));
    });
  }

  Future<void> chooseDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (selected != null && mounted) {
      setState(() => selectedDate = selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ethiopian = convertToEthiopian(selectedDate);
    final isNewYear =
        ethiopian['month'] == 1 && ethiopian['day'] == 1;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [navy, brightBlue],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'የኢትዮጵያ ቀን መቁጠሪያ',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                ethiopianDateText,
                style: const TextStyle(
                  color: gold,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Gregorian: $gregorianDateText',
                style: const TextStyle(color: Colors.white70),
              ),
              Text(
                weekdayText,
                style: const TextStyle(color: Colors.white),
              ),
              if (isNewYear) ...[
                const SizedBox(height: 14),
                const Text(
                  'እንኳን አደረሳችሁ! 🎉',
                  style: TextStyle(
                    color: gold,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => changeDate(-1),
                icon: const Icon(Icons.chevron_left),
                label: const Text('ቀዳሚ'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: chooseDate,
                icon: const Icon(Icons.calendar_month),
                label: const Text('ቀን ምረጥ'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => changeDate(1),
                icon: const Icon(Icons.chevron_right),
                label: const Text('ቀጣይ'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _calendarInfoCard(
          title: 'የኢትዮጵያ ዓመት',
          value: '${ethiopian['year']}',
          icon: Icons.calendar_month,
        ),
        _calendarInfoCard(
          title: 'የግሪጎሪያን ዓመት',
          value: '${selectedDate.year}',
          icon: Icons.event,
        ),
        _calendarInfoCard(
          title: 'የሂጅሪ ቀን',
          value: 'የጨረቃ ማየት ማረጋገጫ ይጠበቃል',
          icon: Icons.nightlight_round,
        ),
        const SizedBox(height: 18),
        const Text(
          'የታወቁ በዓላት',
          style: TextStyle(
            color: navy,
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 10),
        _holidayTile('መስቀል', 'መስከረም 17'),
        _holidayTile('ገና', 'ታኅሣሥ 29'),
        _holidayTile('ጥምቀት', 'ጥር 11'),
        _holidayTile('የዓድዋ ድል', 'የካቲት 23'),
        _holidayTile(
          'እንቁጣጣሽ',
          'መስከረም 1',
        ),
        const SizedBox(height: 12),
        const Text(
          'ማስታወሻ፦ የኦርቶዶክስ ተንቀሳቃሽ በዓላትና '
          'የሂጅሪ ቀናት ከተረጋገጠ የቀን መቁጠሪያ ዳታ '
          'ጋር ሲገናኙ ይሟላሉ።',
          style: TextStyle(
            color: Colors.black54,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

Widget _calendarInfoCard({
  required String title,
  required String value,
  required IconData icon,
}) {
  return Card(
    color: Colors.white,
    margin: const EdgeInsets.only(bottom: 9),
    child: ListTile(
      leading: Icon(icon, color: navy),
      title: Text(title),
      subtitle: Text(value),
    ),
  );
}

Widget _holidayTile(String title, String date) {
  return Card(
    color: Colors.white,
    margin: const EdgeInsets.only(bottom: 8),
    child: ListTile(
      leading: const Icon(
        Icons.celebration,
        color: gold,
      ),
      title: Text(title),
      trailing: Text(
        date,
        style: const TextStyle(
          color: navy,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
  );
}
