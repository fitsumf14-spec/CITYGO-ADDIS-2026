import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const CityGoAddis());

const navy = Color(0xFF14213D);
const blue = Color(0xFF0755BD);
const skyBlue = Color(0xFF0B69E8);
const gold = Color(0xFFFFC928);
const bg = Color(0xFFF4F8FF);
const green = Color(0xFF168653);

class CityGoAddis extends StatelessWidget {
  const CityGoAddis({super.key});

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
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: blue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GlobalKey<ScaffoldState> scaffoldKey =
      GlobalKey<ScaffoldState>();

  bool isDriver = false;
  bool isOnline = false;
  int tab = 0;

  String? activeService;
  String? selectedItem;
  String? videoUrl;

  int? calendarSelectedMonth;
  int? calendarSelectedYear;

  final pickup = TextEditingController();
  final destination = TextEditingController();
  final fareController = TextEditingController(text: '200');
  final pinController = TextEditingController();

  String tripPin = '';
  String tripStatus = 'No active trip';
  String tripDetails = '';

  double fare = 200;
  bool tripActive = false;
  bool tripStarted = false;

  double get commission => fare * 0.05;
  double get driverReceives => fare - commission;

  final Map<String, List<String>> serviceCategories = {
    'Machinery': [
      'Excavator', 'Bulldozer', 'Wheel Loader', 'Grader',
      'Backhoe Loader', 'Road Roller', 'Crane', 'Forklift',
      'Tractor', 'Combine Harvester', 'Generator',
      'Air Compressor', 'Concrete Pump', 'Water Tanker',
      'Drilling Machine',
    ],
    'Heavy Trucks': [
      'Tipper / Dump Truck', 'Flatbed Truck', 'Trailer',
      'Container Truck', 'Fuel Tanker', 'Concrete Mixer',
      'Lowbed', 'Refrigerated Truck',
    ],
    'Light Vehicles': [
      'Sedan', 'SUV', '4x4', 'Pickup', 'Van', 'Minibus',
    ],
    'Cargo': [
      'Small Parcel', 'Medium Cargo', 'Large Cargo',
      'Furniture', 'House Moving', 'Commercial Goods',
    ],
  };

  final Map<String, IconData> serviceIcons = {
    'Machinery': Icons.construction,
    'Heavy Trucks': Icons.local_shipping,
    'Light Vehicles': Icons.directions_car,
    'Cargo': Icons.inventory_2,
  };

  final Map<String, IconData> itemIcons = {
    'Excavator': Icons.construction,
    'Bulldozer': Icons.agriculture,
    'Wheel Loader': Icons.agriculture,
    'Grader': Icons.precision_manufacturing,
    'Backhoe Loader': Icons.construction,
    'Road Roller': Icons.settings,
    'Crane': Icons.precision_manufacturing,
    'Forklift': Icons.inventory,
    'Tractor': Icons.agriculture,
    'Combine Harvester': Icons.agriculture,
    'Generator': Icons.electrical_services,
    'Air Compressor': Icons.settings,
    'Concrete Pump': Icons.construction,
    'Water Tanker': Icons.local_shipping,
    'Drilling Machine': Icons.settings,
    'Tipper / Dump Truck': Icons.local_shipping,
    'Flatbed Truck': Icons.local_shipping,
    'Trailer': Icons.local_shipping,
    'Container Truck': Icons.local_shipping,
    'Fuel Tanker': Icons.local_gas_station,
    'Concrete Mixer': Icons.local_shipping,
    'Lowbed': Icons.local_shipping,
    'Refrigerated Truck': Icons.ac_unit,
    'Sedan': Icons.directions_car,
    'SUV': Icons.directions_car,
    '4x4': Icons.directions_car,
    'Pickup': Icons.local_shipping,
    'Van': Icons.airport_shuttle,
    'Minibus': Icons.airport_shuttle,
    'Small Parcel': Icons.inventory_2,
    'Medium Cargo': Icons.inventory_2,
    'Large Cargo': Icons.inventory_2,
    'Furniture': Icons.chair,
    'House Moving': Icons.local_shipping,
    'Commercial Goods': Icons.store,
  };

  @override
  void dispose() {
    pickup.dispose();
    destination.dispose();
    fareController.dispose();
    pinController.dispose();
    super.dispose();
  }

  void message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  void openService(String service) {
    setState(() {
      activeService = service;
      selectedItem = null;
      tab = 0;
    });
    scaffoldKey.currentState?.closeDrawer();
  }

  void openItem(String item) {
    setState(() => selectedItem = item);
  }

  void goHome() {
    setState(() {
      tab = 0;
      activeService = null;
      selectedItem = null;
    });
    scaffoldKey.currentState?.closeDrawer();
  }

  void requestRide() {
    if (pickup.text.trim().isEmpty ||
        destination.text.trim().isEmpty) {
      message('የመነሻና መድረሻ ቦታ ያስገቡ።');
      return;
    }

    final enteredFare = double.tryParse(fareController.text.trim());
    if (enteredFare == null || enteredFare <= 0) {
      message('ትክክለኛ የጉዞ ዋጋ ያስገቡ።');
      return;
    }

    setState(() {
      fare = enteredFare;
      tripPin = (1000 + Random().nextInt(9000)).toString();
      tripStatus = 'Ride requested';
      tripActive = true;
      tripStarted = false;
      pinController.clear();

      tripDetails =
          'CITY GO ADDIS Trip\n'
          'Service: ${selectedItem ?? 'City Ride'}\n'
          'Pickup: ${pickup.text.trim()}\n'
          'Destination: ${destination.text.trim()}\n'
          'Fare: ${fare.toStringAsFixed(2)} ETB\n'
          'Status: $tripStatus';
    });

    message('የጉዞ ጥያቄ ተዘጋጅቷል። PIN: $tripPin');
  }

  void verifyPin() {
    if (!tripActive) {
      message('ንቁ የጉዞ ጥያቄ የለም።');
      return;
    }
    if (pinController.text.trim() != tripPin) {
      message('የጉዞ PIN ትክክል አይደለም።');
      return;
    }

    setState(() {
      tripStarted = true;
      tripStatus = 'Trip started';
      tripDetails += '\nStatus: $tripStatus';
    });
    message('PIN ተረጋግጧል። ጉዞው ተጀምሯል!');
  }

  void completeTrip() {
    if (!tripStarted) {
      message('መጀመሪያ PIN ማረጋገጥ አለበት።');
      return;
    }

    setState(() {
      tripStatus = 'Trip completed';
      tripActive = false;
      tripStarted = false;
      tripDetails += '\nStatus: Completed';
      pinController.clear();
    });
    message('ጉዞው ተጠናቋል።');
  }

  Future<void> shareTrip() async {
    if (!tripActive && tripDetails.isEmpty) {
      message('የሚጋራ የጉዞ መረጃ የለም።');
      return;
    }
    await Clipboard.setData(
      ClipboardData(text: '$tripDetails\nCITY GO ADDIS'),
    );
    message('የጉዞ መረጃ ተቀድቷል።');
  }

  void showReport(String type) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(type),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'ዝርዝር መረጃ ያስገቡ...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              controller.dispose();
            },
            child: const Text('ተወው'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isEmpty) return;
              Navigator.pop(dialogContext);
              message('$type ሪፖርት በDemo ተመዝግቧል።');
              controller.dispose();
            },
            child: const Text('ላክ'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      drawer: buildDrawer(),
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CITY GO ADDIS 🚕',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 18,
              ),
            ),
            Text(
              'ADDIS ABABA • ETHIOPIA',
              style: TextStyle(fontSize: 10, color: gold),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => message('ምንም አዲስ ማሳወቂያ የለም።'),
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
      body: tab == 0
          ? selectedItem != null
              ? itemRequestPage(selectedItem!)
              : activeService != null
                  ? serviceMarketplacePage(activeService!)
                  : isDriver
                      ? driverPage()
                      : passengerPage()
          : tab == 1
              ? calendarPage()
              : tab == 2
                  ? historyPage()
                  : tab == 3
                      ? safetyPage()
                      : profilePage(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (value) {
          setState(() {
            tab = value;
            activeService = null;
            selectedItem = null;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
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
      ),
    );
  }

  Widget buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: navy),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(Icons.local_taxi, color: gold, size: 38),
                SizedBox(height: 10),
                Text(
                  'CITY GO ADDIS',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  'Your city, your ride, your choice.',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home, color: blue),
            title: const Text('Home'),
            onTap: goHome,
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              'SERVICE MARKETPLACE',
              style: TextStyle(
                color: navy,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ...serviceCategories.keys.map(
            (service) => ListTile(
              leading: Icon(serviceIcons[service], color: blue),
              title: Text(service),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => openService(service),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Profile'),
            onTap: () {
              setState(() {
                tab = 4;
                activeService = null;
                selectedItem = null;
              });
              scaffoldKey.currentState?.closeDrawer();
            },
          ),
        ],
      ),
    );
  }

  Widget passengerPage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        roleSelector(),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [navy, blue, skyBlue],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ሰላም! ወደ CITY GO ADDIS',
                style: TextStyle(
                  color: gold,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Ride smart. Travel safe.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Your city, your ride, your choice.',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        serviceMarketplaceSection(),
        const SizedBox(height: 22),
        const Text(
          'ሲቲጎ መጥራት',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: pickup,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.my_location, color: blue),
                    labelText: 'የመነሻ ቦታ',
                    hintText: 'ለምሳሌ: Bole',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: destination,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.location_on, color: Colors.red),
                    labelText: 'መድረሻ',
                    hintText: 'ለምሳሌ: Piazza',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: fareController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.payments, color: gold),
                    labelText: 'የሚያቀርቡት ዋጋ (ETB)',
                  ),
                  onChanged: (value) {
                    setState(() => fare = double.tryParse(value) ?? 0);
                  },
                ),
                const SizedBox(height: 14),
                fareBreakdown(),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: requestRide,
                    icon: const Icon(Icons.local_taxi),
                    label: const Text(
                      'ሲቲጎ መጥራት',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (tripPin.isNotEmpty) ...[
          const SizedBox(height: 18),
          tripSecurityCard(),
        ],
      ],
    );
  }

  Widget serviceMarketplaceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'OUR SERVICES',
          style: TextStyle(
            color: navy,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'የሚፈልጉትን አገልግሎት ይምረጡ',
          style: TextStyle(
            color: navy,
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: serviceCategories.length,
          gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.15,
          ),
          itemBuilder: (context, index) {
            final service = serviceCategories.keys.elementAt(index);
            return InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => openService(service),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: blue.withValues(alpha: 0.15),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: navy.withValues(alpha: 0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CircleAvatar(
                      backgroundColor: bg,
                      radius: 25,
                      child: Icon(
                        serviceIcons[service],
                        color: blue,
                        size: 28,
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            service,
                            style: const TextStyle(
                              color: navy,
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios,
                          size: 14,
                          color: blue,
                        ),
                      ],
                    ),
                    Text(
                      '${serviceCategories[service]!.length} options',
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
  Widget fareBreakdown() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: navy.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'FARE BREAKDOWN',
            style: TextStyle(
              color: navy,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.3,
            ),
          ),
          const SizedBox(height: 12),
          fareRow('Total fare', '${fare.toStringAsFixed(0)} ETB'),
          fareRow('Platform commission (5%)',
              '${commission.toStringAsFixed(0)} ETB'),
          const Divider(height: 20),
          fareRow(
            'Driver receives',
            '${driverReceives.toStringAsFixed(0)} ETB',
            bold: true,
          ),
        ],
      ),
    );
  }

  Widget fareRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: navy.withValues(alpha: 0.7),
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget tripSecurityCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: blue.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: blue.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.shield_outlined, color: blue),
              SizedBox(width: 8),
              Text(
                'TRIP SECURITY',
                style: TextStyle(
                  color: navy,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            tripStatus,
            style: const TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (tripPin.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Trip PIN: $tripPin',
              style: const TextStyle(
                color: blue,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: 3,
              ),
            ),
          ],
          if (tripDetails.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(tripDetails),
          ],
          const SizedBox(height: 12),
          if (tripActive && !tripStarted)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: verifyPin,
                child: const Text('Verify trip PIN'),
              ),
            ),
          if (tripActive && tripStarted)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: completeTrip,
                child: const Text('Complete trip'),
              ),
            ),
        ],
      ),
    );
  }

  Widget driverPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          roleSelector(),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CITY GO ADDIS DRIVER',
                  style: TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  isOnline ? 'You are online' : 'You are offline',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Go online',
                    style: TextStyle(color: Colors.white),
                  ),
                  value: isOnline,
                  activeThumbColor: gold,
                  onChanged: (value) {
                    setState(() => isOnline = value);
                    message(
                      value ? 'You are now online' : 'You are now offline',
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Available services',
            style: TextStyle(
              color: navy,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          serviceMarketplaceSection(),
          const SizedBox(height: 20),
          tripSecurityCard(),
          const SizedBox(height: 16),
          fareBreakdown(),
        ],
      ),
    );
  }

  Widget reportButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: showReport,
            icon: const Icon(Icons.flag_outlined),
            label: const Text('Report'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: shareTrip,
            icon: const Icon(Icons.share_outlined),
            label: const Text('Share trip'),
          ),
        ),
      ],
    );
  }

  Widget roleSelector() {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: navy.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: roleButton(
              title: 'ተሳፋሪ',
              selected: !isDriver,
              onTap: () {
                setState(() {
                  isDriver = false;
                  isOnline = false;
                });
              },
            ),
          ),
          Expanded(
            child: roleButton(
              title: 'ሹፌር',
              selected: isDriver,
              onTap: () {
                setState(() => isDriver = true);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget roleButton({
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: selected ? navy : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          style: TextStyle(
            color: selected ? Colors.white : navy,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget serviceMarketplacePage(String service) {
    final List<String> items;

    if (service == 'Machinery') {
      items = [
        'Excavator',
        'Bulldozer',
        'Wheel Loader',
        'Grader',
        'Backhoe Loader',
        'Road Roller',
        'Crane',
        'Forklift',
        'Tractor',
        'Combine Harvester',
        'Generator',
        'Air Compressor',
        'Concrete Pump',
        'Water Tanker',
        'Drilling Machine',
      ];
    } else if (service == 'Heavy Trucks') {
      items = [
        'Tipper / Dump Truck',
        'Flatbed Truck',
        'Trailer',
        'Container Truck',
        'Fuel Tanker',
        'Concrete Mixer',
        'Lowbed',
        'Refrigerated Truck',
      ];
    } else if (service == 'Cargo') {
      items = [
        'Small Parcel',
        'Medium Cargo',
        'Large Cargo',
        'Furniture',
        'House Moving',
        'Commercial Goods',
      ];
    } else {
      items = [
        'Sedan',
        'SUV',
        '4x4',
        'Pickup',
        'Van',
        'Minibus',
      ];
    }

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      setState(() {
                        activeService = null;
                        selectedItem = null;
                      });
                    },
                    icon: const Icon(Icons.arrow_back, color: navy),
                  ),
                  Expanded(
                    child: Text(
                      service,
                      style: const TextStyle(
                        color: navy,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'የሚፈልጉትን አይነት ይምረጡ',
                  style: TextStyle(
                    color: navy,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.45,
                ),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final selected = selectedItem == item;

                  return InkWell(
                    onTap: () => openItem(item),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: selected ? blue.withValues(alpha: 0.1) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: selected ? blue : navy.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.local_shipping_outlined,
                            color: selected ? blue : navy,
                            size: 28,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item,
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
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget itemRequestPage(String item) {
    final bool needsVideo =
        activeService == 'Machinery' || activeService == 'Heavy Trucks';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () {
                  setState(() => selectedItem = null);
                },
                icon: const Icon(Icons.arrow_back, color: navy),
              ),
              Expanded(
                child: Text(
                  item,
                  style: const TextStyle(
                    color: navy,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (needsVideo) videoAdvertisementSlot(),
          const SizedBox(height: 16),
          const Text(
            'Request details',
            style: TextStyle(
              color: navy,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: pickup,
            decoration: InputDecoration(
              labelText: 'Pickup location',
              prefixIcon: const Icon(Icons.my_location),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: destination,
            decoration: InputDecoration(
              labelText: 'Destination / work location',
              prefixIcon: const Icon(Icons.location_on_outlined),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: fareController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Your offered price (ETB)',
              prefixIcon: const Icon(Icons.payments_outlined),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onChanged: (value) {
              final parsed = double.tryParse(value);
              if (parsed != null && parsed >= 0) {
                setState(() => fare = parsed);
              }
            },
          ),
          const SizedBox(height: 16),
          fareBreakdown(),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: requestRide,
              icon: const Icon(Icons.send),
              label: const Text('Send request'),
              style: ElevatedButton.styleFrom(
                backgroundColor: navy,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
          const SizedBox(height: 16),
          tripSecurityCard(),
          const SizedBox(height: 12),
          reportButtons(),
        ],
      ),
    );
  }

  bool _isEthiopianLeap(int year) {
    return year % 4 == 3;
  }

  bool _isGregorianLeap(int year) {
    return (year % 4 == 0 && year % 100 != 0) ||
        year % 400 == 0;
  }

  List<int> _toEthiopian(DateTime date) {
    final day = DateTime.utc(date.year, date.month, date.day);

    int ethiopianYear = date.year - 7;

    DateTime newYear = DateTime.utc(
      date.year,
      9,
      _isGregorianLeap(date.year) ? 12 : 11,
    );

    if (day.isBefore(newYear)) {
      ethiopianYear = date.year - 8;

      newYear = DateTime.utc(
        date.year - 1,
        9,
        _isGregorianLeap(date.year - 1) ? 12 : 11,
      );
    }

    final difference = day.difference(newYear).inDays;
    final month = difference ~/ 30 + 1;
    final dayOfMonth = difference % 30 + 1;

    return [ethiopianYear, month, dayOfMonth];
  }
}
