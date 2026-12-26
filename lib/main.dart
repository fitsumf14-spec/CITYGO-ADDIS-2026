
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

class CityGoRidePage extends StatefulWidget {
  const CityGoRidePage({super.key});

  @override
  State<CityGoRidePage> createState() => _CityGoRidePageState();
}

class _CityGoRidePageState extends State<CityGoRidePage> {
  final pickupController = TextEditingController();
  final destinationController = TextEditingController();
  final fareController = TextEditingController(text: '200');

  bool isDriver = false;
  bool isOnline = false;
  bool advanceBooking = false;
  DateTime? bookingDate;

  String tripStatus = 'No active trip';
  String tripPin = '';
  bool tripAccepted = false;

  double get fare => double.tryParse(fareController.text) ?? 0;
  double get commission => fare * 0.05;
  double get driverReceives => fare - commission;

  Future<void> chooseBookingDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 4)),
    );

    if (selected != null) {
      setState(() => bookingDate = selected);
    }
  }

  void requestRide() {
    if (pickupController.text.trim().isEmpty ||
        destinationController.text.trim().isEmpty ||
        fare <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('እባክዎ መነሻ፣ መድረሻና ትክክለኛ ዋጋ ያስገቡ።'),
        ),
      );
      return;
    }

    if (advanceBooking && bookingDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('የቀጠሮ ቀን ይምረጡ።')),
      );
      return;
    }

    setState(() {
      tripStatus = 'Ride requested';
      tripAccepted = false;
      tripPin = '';
    });
  }

  void acceptRide() {
    setState(() {
      tripStatus = 'Ride accepted';
      tripAccepted = true;
      tripPin = (1000 + Random().nextInt(9000)).toString();
    });
  }

  void updateTrip(String status) {
    setState(() => tripStatus = status);
  }

  void completeTrip() {
    setState(() {
      tripStatus = 'Trip completed';
      tripAccepted = false;
    });

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const CityGoReviewsPage(),
      ),
    );
  }

  void cancelTrip() {
    setState(() {
      tripStatus = 'Trip cancelled';
      tripAccepted = false;
      tripPin = '';
    });
  }

  Widget rideInput(
    String label,
    TextEditingController controller,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: navy),
          filled: true,
          fillColor: bg,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget rideButton(
    String label,
    VoidCallback action, {
    Color color = navy,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: action,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
        child: Text(label),
      ),
    );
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('CITY GO • Ride'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [navy, brightBlue],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CITY GO ADDIS',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 23,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Ride smart. Travel safe.',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Choose your role / ሚናዎን ይምረጡ',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          ),
          const SizedBox(height: 8),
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
            onSelectionChanged: (values) {
              setState(() => isDriver = values.first);
            },
          ),
          if (isDriver) ...[
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Driver availability'),
              subtitle: Text(isOnline ? 'Online' : 'Offline'),
              value: isOnline,
              activeColor: green,
              onChanged: (value) {
                setState(() => isOnline = value);
              },
            ),
            if (!isOnline)
              const Text(
                'ጉዞ ለመቀበል Online ይሁኑ።',
                style: TextStyle(color: coral),
              ),
          ],
          const Divider(height: 28),
          const Text(
            'Trip information / የጉዞ መረጃ',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          ),
          const SizedBox(height: 12),
          rideInput('Pickup / መነሻ', pickupController, Icons.my_location),
          rideInput(
            'Destination / መድረሻ',
            destinationController,
            Icons.location_on,
          ),
          TextField(
            controller: fareController,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Fare (ETB) / የጉዞ ዋጋ',
              prefixIcon: const Icon(Icons.payments, color: navy),
              filled: true,
              fillColor: bg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Advance booking / ቅድሚያ ቀጠሮ'),
            value: advanceBooking,
            onChanged: (value) {
              setState(() {
                advanceBooking = value;
                if (!value) bookingDate = null;
              });
              if (value) chooseBookingDate();
            },
          ),
          if (advanceBooking)
            OutlinedButton.icon(
              onPressed: chooseBookingDate,
              icon: const Icon(Icons.calendar_month),
              label: Text(
                bookingDate == null
                    ? 'Choose date (within 4 days)'
                    : '${bookingDate!.day}/${bookingDate!.month}/${bookingDate!.year}',
              ),
            ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                _rideFareRow('Fare', fare),
                _rideFareRow('5% commission', commission),
                const Divider(),
                _rideFareRow(
                  'Driver receives',
                  driverReceives,
                  bold: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (!isDriver)
            rideButton(
              'ሲቲጎ መጥራት • Request CITY GO',
              requestRide,
            )
          else if (isOnline)
            rideButton(
              'Accept demo ride / ጉዞ ተቀበል',
              acceptRide,
              color: green,
            ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: navy.withValues(alpha: 0.2)),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Trip status / የጉዞ ሁኔታ',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  tripStatus,
                  style: const TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                if (tripPin.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Trip PIN: $tripPin',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: green,
                    ),
                  ),
                ],
                if (tripAccepted) ...[
                  const SizedBox(height: 12),
                  rideButton(
                    'Driver arrived / ደርሻለሁ',
                    () => updateTrip('Driver arrived'),
                    color: brightBlue,
                  ),
                  const SizedBox(height: 8),
                  rideButton(
                    'Start trip / ጉዞ ጀምር',
                    () => updateTrip('Trip started'),
                    color: green,
                  ),
                  const SizedBox(height: 8),
                  rideButton(
                    'Complete trip / ጉዞ ጨርስ',
                    completeTrip,
                  ),
                ],
                if (tripStatus != 'No active trip' &&
                    tripStatus != 'Trip completed' &&
                    tripStatus != 'Trip cancelled') ...[
                  const SizedBox(height: 8),
                  rideButton(
                    'Cancel trip / ጉዞ ሰርዝ',
                    cancelTrip,
                    color: coral,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'ማስታወሻ፦ ይህ የUI Demo ነው። እውነተኛ የGPS ፍለጋ፣ የ5 ኪ.ሜ የአሽከርካሪ ማጣመር፣ የቀጥታ ትዕዛዝና የክፍያ ስርዓት Backend ይፈልጋሉ።',
            style: TextStyle(color: Colors.black54, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

Widget _rideFareRow(
  String label,
  double amount, {
  bool bold = false,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        Text(
          '${amount.toStringAsFixed(2)} ETB',
          style: TextStyle(
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            color: bold ? navy : Colors.black87,
          ),
        ),
      ],
    ),
  );
}

// ------------------------------------------------------------
// SAFETY PAGE
// ------------------------------------------------------------

class CityGoSafetyPage extends StatefulWidget {
  const CityGoSafetyPage({super.key});

  @override
  State<CityGoSafetyPage> createState() => _CityGoSafetyPageState();
}

class _CityGoSafetyPageState extends State<CityGoSafetyPage> {
  final reportController = TextEditingController();
  final List<String> reports = [];

  void submitReport() {
    final report = reportController.text.trim();

    if (report.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('የሪፖርት መልዕክት ያስገቡ።')),
      );
      return;
    }

    setState(() {
      reports.insert(0, report);
      reportController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('ሪፖርቱ በዚህ Demo ውስጥ ተመዝግቧል።'),
      ),
    );
  }

  @override
  void dispose() {
    reportController.dispose();
    super.dispose();
  }

  Widget safetyTip(IconData icon, String title, String detail) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: navy, size: 29),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(detail),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Safety / ደህንነት'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(17),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.shield, color: gold, size: 38),
                SizedBox(height: 10),
                Text(
                  'Your safety matters',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 21,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'ደህንነትዎ ለእኛ ቅድሚያ ነው።',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          safetyTip(
            Icons.share_location,
            'Share your trip',
            'የጉዞ መረጃዎን ከሚያምኑት ሰው ጋር ያጋሩ።',
          ),
          safetyTip(
            Icons.verified_user,
            'Check your driver',
            'የአሽከርካሪውንና የመኪናውን መረጃ ያረጋግጡ።',
          ),
          safetyTip(
            Icons.lock,
            'Protect your phone number',
            'የግል ስልክ ቁጥርዎን ከማያውቁት ሰው ጋር አያጋሩ።',
          ),
          safetyTip(
            Icons.pin,
            'Protect your trip PIN',
            'የጉዞ PIN ኮድዎን ከትክክለኛው ጉዞ ጋር ብቻ ያገናኙ።',
          ),
          const SizedBox(height: 18),
          const Text(
            'SOS / Report a safety issue',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 8),
          const Text(
            'ይህ ክፍል የደህንነት ሪፖርት ለመመዝገብ ነው። በዚህ Demo ውስጥ የአደጋ ጊዜ ጥሪ አያደርግም።',
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: reportController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'የደህንነት ችግሩን ይግለጹ...',
              filled: true,
              fillColor: bg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: submitReport,
              icon: const Icon(Icons.report),
              label: const Text('Submit safety report'),
              style: ElevatedButton.styleFrom(
                backgroundColor: coral,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(14),
              ),
            ),
          ),
          if (reports.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Text(
              'My reports / የሪፖርት ታሪክ',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            ...reports.map(
              (report) => Card(
                child: ListTile(
                  leading: const Icon(Icons.description, color: navy),
                  title: Text(report),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ------------------------------------------------------------
// PROFILE PAGE
// ------------------------------------------------------------

class CityGoProfilePage extends StatefulWidget {
  const CityGoProfilePage({super.key});

  @override
  State<CityGoProfilePage> createState() => _CityGoProfilePageState();
}

class _CityGoProfilePageState extends State<CityGoProfilePage> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final faydaController = TextEditingController();
  final licenseController = TextEditingController();

  String role = 'Passenger';
  bool photoAdded = false;
  bool profileSaved = false;

  void saveProfile() {
    if (nameController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ስምና ስልክ ቁጥር ማስገባት ያስፈልጋል።'),
        ),
      );
      return;
    }

    if (role == 'Driver' && licenseController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('አሽከርካሪ ለመሆን የመንጃ ፈቃድ መረጃ ያስፈልጋል።'),
        ),
      );
      return;
    }

    setState(() => profileSaved = true);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile saved in this Demo.'),
      ),
    );
  }

  Widget profileInput(
    String label,
    TextEditingController controller, {
    IconData icon = Icons.edit,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: navy),
          filled: true,
          fillColor: bg,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    faydaController.dispose();
    licenseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile / ፕሮፋይል'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(17),
        children: [
          Center(
            child: CircleAvatar(
              radius: 42,
              backgroundColor: navy,
              child: Icon(
                photoAdded ? Icons.person : Icons.add_a_photo,
                color: Colors.white,
                size: 36,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: () {
                setState(() => photoAdded = !photoAdded);
              },
              child: Text(
                photoAdded ? 'Remove photo' : 'Add optional photo',
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Account type / የመለያ አይነት',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'Passenger',
                label: Text('Passenger'),
              ),
              ButtonSegment(
                value: 'Driver',
                label: Text('Driver'),
              ),
            ],
            selected: {role},
            onSelectionChanged: (values) {
              setState(() {
                role = values.first;
                profileSaved = false;
              });
            },
          ),
          const SizedBox(height: 16),
          profileInput('Full name / ሙሉ ስም', nameController,
              icon: Icons.person),
          profileInput(
            'Phone number / ስልክ',
            phoneController,
            icon: Icons.phone,
            keyboardType: TextInputType.phone,
          ),
          profileInput(
            'Email address / ኢሜይል',
            emailController,
            icon: Icons.email,
            keyboardType: TextInputType.emailAddress,
          ),
          profileInput(
            'Fayda ID / ፋይዳ',
            faydaController,
            icon: Icons.verified_user,
          ),
          if (role == 'Driver')
            profileInput(
              'Driver license / የመንጃ ፈቃድ',
              licenseController,
              icon: Icons.drive_eta,
            ),
          if (role == 'Driver')
            const Card(
              child: ListTile(
                leading: Icon(Icons.info, color: navy),
                title: Text('Vehicle information'),
                subtitle: Text(
                  'የመኪና መረጃ እንደ ሁኔታው በኋላ ሊጨመር ይችላል።',
                ),
              ),
            ),
          const SizedBox(height: 8),
          const Card(
            child: ListTile(
              leading: Icon(Icons.lock, color: green),
              title: Text('Privacy protection'),
              subtitle: Text(
                'የግል ስልክ ቁጥር ለሌላው ተጠቃሚ አይታይም። '
                'በProduction የተደበቀ የጥሪና የመልዕክት ስርዓት ያስፈልጋል።',
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: saveProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: navy,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(15),
              ),
              child: const Text('Save profile / አስቀምጥ'),
            ),
          ),
          if (profileSaved)
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text(
                'Saved locally in this Demo. Fayda, OTP and email verification are not connected yet.',
                style: TextStyle(color: green),
              ),
            ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------
// NOTIFICATIONS PAGE
// ------------------------------------------------------------

class CityGoNotificationsPage extends StatefulWidget {
  const CityGoNotificationsPage({super.key});

  @override
  State<CityGoNotificationsPage> createState() =>
      _CityGoNotificationsPageState();
}

class _CityGoNotificationsPageState
    extends State<CityGoNotificationsPage> {
  bool soundEnabled = true;
  bool amharicVoiceEnabled = true;

  final List<String> notifications = [
    'Welcome to CITY GO ADDIS!',
    'የጉዞ ማሳወቂያዎችዎን እዚህ ያገኛሉ።',
  ];

  void addNotification(String message) {
    setState(() => notifications.insert(0, message));

    if (soundEnabled) {
      SystemSound.play(SystemSoundType.alert);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications / ማሳወቂያ'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Notification sound'),
            subtitle: const Text('የማሳወቂያ ድምፅ'),
            value: soundEnabled,
            onChanged: (value) {
              setState(() => soundEnabled = value);
            },
          ),
          SwitchListTile(
            title: const Text('Amharic voice announcements'),
            subtitle: const Text(
              'የአማርኛ የድምፅ ማሳወቂያ (TTS integration pending)',
            ),
            value: amharicVoiceEnabled,
            onChanged: (value) {
              setState(() => amharicVoiceEnabled = value);
            },
          ),
          const Divider(),
          const Text(
            'Demo notification tests',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              'Ride accepted',
              'Fare accepted',
              'Driver arrived',
              'Trip started',
              'Trip completed',
              'Destination reached',
            ].map((message) {
              return OutlinedButton(
                onPressed: () => addNotification(message),
                child: Text(message),
              );
            }).toList(),
          ),
          const Divider(height: 28),
          const Text(
            'Recent notifications / የቅርብ ማሳወቂያዎች',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...notifications.map(
            (message) => Card(
              child: ListTile(
                leading: const Icon(
                  Icons.notifications_active,
                  color: navy,
                ),
                title: Text(message),
                subtitle: const Text('CITY GO ADDIS'),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Push notifications and Amharic speech synthesis require backend and device integration.',
            style: TextStyle(color: Colors.black54, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------
// PASSENGER REVIEW PAGE
// ------------------------------------------------------------

class CityGoReviewsPage extends StatefulWidget {
  const CityGoReviewsPage({super.key});

  @override
  State<CityGoReviewsPage> createState() => _CityGoReviewsPageState();
}

class _CityGoReviewsPageState extends State<CityGoReviewsPage> {
  final commentController = TextEditingController();

  int rating = 5;
  final List<Map<String, dynamic>> reviews = [];

  void submitReview() {
    final comment = commentController.text.trim();

    if (comment.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('እባክዎ የጽሑፍ አስተያየት ይጻፉ።'),
        ),
      );
      return;
    }

    setState(() {
      reviews.insert(0, {
        'rating': rating,
        'comment': comment,
      });
      commentController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('አስተያየትዎ በDemo ውስጥ ተመዝግቧል።'),
      ),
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
        title: const Text('Rate your trip / ጉዞዎን ይገምግሙ'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Icon(
            Icons.star_rounded,
            color: gold,
            size: 55,
          ),
          const Text(
            'How was your CITY GO trip?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'የጉዞዎን ልምድ በኮከብና በጽሑፍ ያጋሩን።',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              final starNumber = index + 1;
              return IconButton(
                onPressed: () {
                  setState(() => rating = starNumber);
                },
                icon: Icon(
                  starNumber <= rating
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  color: gold,
                  size: 39,
                ),
              );
            }),
          ),
          Center(
            child: Text(
              '$rating / 5 stars',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: commentController,
            maxLines: 5,
            decoration: InputDecoration(
              hintText: 'Write your comment / አስተያየትዎን ይጻፉ...',
              filled: true,
              fillColor: bg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: submitReview,
              style: ElevatedButton.styleFrom(
                backgroundColor: navy,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(15),
              ),
              child: const Text('Submit review / አስገባ'),
            ),
          ),
          if (reviews.isNotEmpty) ...[
            const Divider(height: 30),
            const Text(
              'Your reviews / የእርስዎ አስተያየቶች',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            ...reviews.map(
              (review) => Card(
                child: ListTile(
                  leading: const Icon(Icons.star, color: gold),
                  title: Text('${review['rating']} / 5 stars'),
                  subtitle: Text(review['comment'].toString()),
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          const Text(
            'Reviews are stored locally in this Demo. Connecting them to completed trips and the backend is still pending.',
            style: TextStyle(color: Colors.black54, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class CityGoContactPage extends StatefulWidget {
  final String otherPartyName;
  final bool rideAccepted;
  final bool rideCompleted;

  const CityGoContactPage({
    super.key,
    required this.otherPartyName,
    required this.rideAccepted,
    required this.rideCompleted,
  });

  @override
  State<CityGoContactPage> createState() =>
      _CityGoContactPageState();
}

class _CityGoContactPageState extends State<CityGoContactPage> {
  final TextEditingController messageController =
      TextEditingController();

  final List<String> messages = [];

  bool get contactEnabled =>
      widget.rideAccepted && !widget.rideCompleted;

  void sendMessage() {
    final message = messageController.text.trim();

    if (!contactEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'ጉዞው ካልተቀበለ ወይም ከተጠናቀቀ በኋላ መልዕክት መላክ አይቻልም።',
          ),
        ),
      );
      return;
    }

    if (message.isEmpty) return;

    setState(() {
      messages.add(message);
      messageController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'መልዕክቱ በDemo ውስጥ ተመዝግቧል። Backend ገና አልተገናኘም።',
        ),
      ),
    );
  }

  void showCallNotice() {
    if (!contactEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ጥሪ የሚፈቀደው ጉዞው ከተቀበለ በኋላ ብቻ ነው።'),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('CITY GO ደህንነቱ የተጠበቀ ጥሪ'),
        content: const Text(
          'የተሳፋሪውና የሹፌሩ እውነተኛ ስልክ ቁጥር አይታይም። '
          'የተጠበቀ ጥሪ ለማድረግ የስልክ Relay Backend መገናኘት ያስፈልጋል።',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ገባኝ'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        title: const Text('CITY GO • ግንኙነት'),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: brightBlue.withValues(alpha: 0.12),
                  child: Icon(
                    Icons.person,
                    size: 34,
                    color: brightBlue,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.otherPartyName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'የግል ስልክ ቁጥሮች አይታዩም',
                  style: TextStyle(color: green),
                ),
                const SizedBox(height: 12),
                if (!widget.rideAccepted)
                  const Text(
                    'ጉዞው እስኪቀበል ድረስ ግንኙነት ዝግ ነው።',
                    textAlign: TextAlign.center,
                  )
                else if (widget.rideCompleted)
                  const Text(
                    'ጉዞው ተጠናቋል፤ ግንኙነት ተዘግቷል።',
                    textAlign: TextAlign.center,
                  )
                else
                  const Text(
                    'ጉዞው ተቀብሏል፤ ግንኙነት ክፍት ነው።',
                    textAlign: TextAlign.center,
                  ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed:
                        contactEnabled ? showCallNotice : null,
                    icon: const Icon(Icons.call),
                    label: const Text('ደውል'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: contactEnabled
                        ? () {
                            FocusScope.of(context).requestFocus(
                              FocusNode(),
                            );
                          }
                        : null,
                    icon: const Icon(Icons.message),
                    label: const Text('መልዕክት'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: brightBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(14),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                return Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: brightBlue.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(messages[index]),
                  ),
                );
              },
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: messageController,
                      enabled: contactEnabled,
                      decoration: InputDecoration(
                        hintText: 'መልዕክት ይጻፉ...',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed:
                        contactEnabled ? sendMessage : null,
                    icon: const Icon(
                      Icons.send,
                      color: brightBlue,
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

class CityGoIntercityPage extends StatefulWidget {
  const CityGoIntercityPage({super.key});

  @override
  State<CityGoIntercityPage> createState() =>
      _CityGoIntercityPageState();
}

class _CityGoIntercityPageState
    extends State<CityGoIntercityPage> {
  final TextEditingController pickupController =
      TextEditingController(text: 'Addis Ababa');

  final TextEditingController destinationController =
      TextEditingController();

  final TextEditingController passengerController =
      TextEditingController(text: '1');

  final TextEditingController fareController =
      TextEditingController(text: '2000');

  DateTime selectedDate = DateTime.now();
  String selectedVehicle = 'Sedan';
  bool returnTrip = false;

  final List<String> vehicles = [
    'Sedan',
    'SUV',
    '4x4',
    'Minibus',
    'Van',
    'Large Vehicle',
  ];

  double get fare {
    return double.tryParse(fareController.text) ?? 0;
  }

  double get commission => fare * 0.05;

  double get driverReceives => fare - commission;

  Future<void> chooseDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(
        const Duration(days: 120),
      ),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  void submitRequest() {
    final pickup = pickupController.text.trim();
    final destination = destinationController.text.trim();
    final passengers =
        int.tryParse(passengerController.text.trim()) ?? 0;

    if (pickup.isEmpty ||
        destination.isEmpty ||
        passengers < 1 ||
        fare <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'እባክዎ የመነሻ፣ መድረሻ፣ ተሳፋሪ ብዛትና ታሪፍ ያስገቡ።',
          ),
        ),
      );
      return;
    }

    if (pickup.toLowerCase() == destination.toLowerCase()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('መነሻና መድረሻ ተመሳሳይ መሆን የለባቸውም።'),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('CITY GO INTERCITY'),
        content: Text(
          'የጉዞ ጥያቄዎ በDemo ውስጥ ተዘጋጅቷል።\n\n'
          'መነሻ፦ $pickup\n'
          'መድረሻ፦ $destination\n'
          'ተሽከርካሪ፦ $selectedVehicle\n'
          'ተሳፋሪዎች፦ $passengers\n'
          'ቀን፦ ${selectedDate.year}-${selectedDate.month}-${selectedDate.day}\n'
          'የመመለሻ ጉዞ፦ ${returnTrip ? "አዎ" : "አይ"}\n\n'
          'ታሪፍ፦ ${fare.toStringAsFixed(2)} ETB\n'
          '5% ኮሚሽን፦ ${commission.toStringAsFixed(2)} ETB\n'
          'ለሹፌር፦ ${driverReceives.toStringAsFixed(2)} ETB\n\n'
          'እውነተኛ ትዕዛዝ ለመላክ Backend መገናኘት ያስፈልጋል።',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ዝጋ'),
          ),
        ],
      ),
    );
  }

  Widget field(
    String label,
    TextEditingController controller, {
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
  void dispose() {
    pickupController.dispose();
    destinationController.dispose();
    passengerController.dispose();
    fareController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        title: const Text('CITY GO • INTERCITY'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [navy, brightBlue],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.route,
                  color: gold,
                  size: 38,
                ),
                SizedBox(height: 12),
                Text(
                  'ከከተማ ወደ ከተማ',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'የረጅም ርቀት ጉዞዎን በCITY GO ያቅዱ።',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          field('የመነሻ ከተማ', pickupController),
          field('የመድረሻ ከተማ', destinationController),

          DropdownButtonFormField<String>(
            value: selectedVehicle,
            decoration: InputDecoration(
              labelText: 'የተሽከርካሪ አይነት',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            items: vehicles.map((vehicle) {
              return DropdownMenuItem(
                value: vehicle,
                child: Text(vehicle),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  selectedVehicle = value;
                });
              }
            },
          ),

          const SizedBox(height: 14),

          field(
            'የተሳፋሪ ብዛት',
            passengerController,
            keyboardType: TextInputType.number,
          ),

          field(
            'የጉዞ ታሪፍ (ETB)',
            fareController,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
          ),

          Card(
            child: ListTile(
              leading: const Icon(
                Icons.calendar_month,
                color: brightBlue,
              ),
              title: const Text('የጉዞ ቀን'),
              subtitle: Text(
                '${selectedDate.year}-${selectedDate.month}-${selectedDate.day}',
              ),
              trailing: const Icon(Icons.edit_calendar),
              onTap: chooseDate,
            ),
          ),

          SwitchListTile(
            value: returnTrip,
            activeThumbColor: brightBlue,
            title: const Text('የመመለሻ ጉዞ እፈልጋለሁ'),
            onChanged: (value) {
              setState(() {
                returnTrip = value;
              });
            },
          ),

          const SizedBox(height: 12),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _rideFareRow('የጉዞ ታሪፍ', fare),
                  _rideFareRow('5% ኮሚሽን', commission),
                  const Divider(),
                  _rideFareRow(
                    'ለሹፌር የሚደርሰው',
                    driverReceives,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),

          SizedBox(
            height: 54,
            child: ElevatedButton.icon(
              onPressed: submitRequest,
              icon: const Icon(Icons.send),
              label: const Text(
                'የINTERCITY ጉዞ ጠይቅ',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: navy,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// ==========================================
// PART 6 — CITY GO ADDIS LANGUAGE SYSTEM
// Amharic / English
// ==========================================

class CityGoLanguage {
  static final ValueNotifier<bool> isEnglish =
      ValueNotifier<bool>(false);

  static String text(String amharic, String english) {
    return isEnglish.value ? english : amharic;
  }
}

// Bilingual text widget.
// Existing screens can use this widget for translated labels.
class CityGoBilingualText extends StatelessWidget {
  final String amharic;
  final String english;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;

  const CityGoBilingualText({
    super.key,
    required this.amharic,
    required this.english,
    this.style,
    this.textAlign,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: CityGoLanguage.isEnglish,
      builder: (context, isEnglish, child) {
        return Text(
          isEnglish ? english : amharic,
          style: style,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: maxLines == null
              ? TextOverflow.visible
              : TextOverflow.ellipsis,
        );
      },
    );
  }
}

// Language selection page.
class CityGoLanguagePage extends StatelessWidget {
  const CityGoLanguagePage({super.key});

  void selectLanguage(BuildContext context, bool english) {
    CityGoLanguage.isEnglish.value = english;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          english
              ? 'English selected. Some existing screens still need translation.'
              : 'አማርኛ ተመርጧል። አንዳንድ ገጾች ትርጉም ይፈልጋሉ።',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: CityGoLanguage.isEnglish,
      builder: (context, isEnglish, child) {
        return Scaffold(
          backgroundColor: bg,
          appBar: AppBar(
            backgroundColor: navy,
            foregroundColor: Colors.white,
            title: Text(
              isEnglish
                  ? 'Language Settings'
                  : 'የቋንቋ ምርጫ',
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [navy, brightBlue],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.language,
                      color: gold,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      isEnglish
                          ? 'Choose your language'
                          : 'ቋንቋዎን ይምረጡ',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isEnglish
                          ? 'CITY GO ADDIS'
                          : 'ሲቲ ጎ አዲስ',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              Card(
                color: Colors.white,
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFFFF1D0),
                    child: Text(
                      'አማ',
                      style: TextStyle(
                        color: navy,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: const Text(
                    'አማርኛ',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: const Text('Amharic'),
                  trailing: isEnglish
                      ? const Icon(Icons.circle_outlined)
                      : const Icon(
                          Icons.check_circle,
                          color: green,
                        ),
                  onTap: () => selectLanguage(context, false),
                ),
              ),

              const SizedBox(height: 10),

              Card(
                color: Colors.white,
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE5EEFF),
                    child: Text(
                      'EN',
                      style: TextStyle(
                        color: navy,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: const Text(
                    'English',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: const Text('English language'),
                  trailing: isEnglish
                      ? const Icon(
                          Icons.check_circle,
                          color: green,
                        )
                      : const Icon(Icons.circle_outlined),
                  onTap: () => selectLanguage(context, true),
                ),
              ),

              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: gold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  isEnglish
                      ? 'Language preference currently applies to screens using the bilingual text component. Full app translation and saved preferences are still pending.'
                      : 'የቋንቋ ምርጫው ይህንን የትርጉም ክፍል ለሚጠቀሙ ገጾች ይሠራል። የመተግበሪያው ሙሉ ትርጉምና ምርጫውን በስልክ ማስቀመጥ ገና ይቀራሉ።',
                  style: const TextStyle(
                    color: navy,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ==========================================
// PART 7 — CITY GO ADDIS MENU DESTINATIONS
// ==========================================

class CityGoExtraMenuPage extends StatelessWidget {
  const CityGoExtraMenuPage({super.key});

  void openPage(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        title: const Text('CITY GO ADDIS'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'More CITY GO Services',
            style: TextStyle(
              color: navy,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          _menuTile(
            context,
            icon: Icons.route,
            title: 'Intercity',
            subtitle: 'Travel between cities',
            onTap: () => openPage(
              context,
              const CityGoIntercityPage(),
            ),
          ),

          _menuTile(
            context,
            icon: Icons.language,
            title: 'Language / ቋንቋ',
            subtitle: 'Amharic and English',
            onTap: () => openPage(
              context,
              const CityGoLanguagePage(),
            ),
          ),

          _menuTile(
            context,
            icon: Icons.notifications,
            title: 'Notifications',
            subtitle: 'Alerts and trip updates',
            onTap: () => openPage(
              context,
              const CityGoNotificationsPage(),
            ),
          ),

          _menuTile(
            context,
            icon: Icons.security,
            title: 'Safety',
            subtitle: 'Safety tools and reports',
            onTap: () => openPage(
              context,
              const CityGoSafetyPage(),
            ),
          ),

          _menuTile(
            context,
            icon: Icons.person,
            title: 'Profile',
            subtitle: 'Your CITY GO account',
            onTap: () => openPage(
              context,
              const CityGoProfilePage(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: brightBlue.withValues(alpha: 0.12),
          child: Icon(icon, color: brightBlue),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
