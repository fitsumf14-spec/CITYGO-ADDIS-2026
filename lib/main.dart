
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
    ],
    'Heavy Trucks': [
      'Tipper / Dump Truck',
      'Flatbed Truck',
      'Trailer',
      'Container Truck',
      'Fuel Tanker',
      'Concrete Mixer',
      'Lowbed',
      'Refrigerated Truck',
    ],
    'Light Vehicles': [
      'Sedan',
      'SUV',
      '4x4',
      'Pickup',
      'Van',
      'Minibus',
    ],
    'Cargo': [
      'Small Parcel',
      'Medium Cargo',
      'Large Cargo',
      'Furniture',
      'House Moving',
      'Commercial Goods',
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
    'Wheel Loader': Icons.front_loader,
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
    Navigator.pop(context);
  }

  void openItem(String item) {
    setState(() {
      selectedItem = item;
    });
  }

  void goHome() {
    setState(() {
      tab = 0;
      activeService = null;
      selectedItem = null;
    });
  }

  void requestRide() {
    if (pickup.text.trim().isEmpty ||
        destination.text.trim().isEmpty) {
      message('የመነሻና መድረሻ ቦታ ያስገቡ።');
      return;
    }

    final enteredFare =
        double.tryParse(fareController.text.trim());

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
              style: TextStyle(
                fontSize: 10,
                color: gold,
              ),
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
              setState(() => tab = 4);
              Navigator.pop(context);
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
                    prefixIcon: Icon(
                      Icons.location_on,
                      color: Colors.red,
                    ),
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
                    setState(() {
                      fare = double.tryParse(value) ?? 0;
                    });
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

  Widget fareBreakdown() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          fareRow('የጉዞ ዋጋ', '${fare.toStringAsFixed(2)} ETB'),
          fareRow(
            'የአፕ ኮሚሽን (5%)',
            '${commission.toStringAsFixed(2)} ETB',
          ),
          const Divider(),
          fareRow(
            'ለሹፌሩ የሚደርሰው',
            '${driverReceives.toStringAsFixed(2)} ETB',
            bold: true,
          ),
        ],
      ),
    );
  }

  Widget fareRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: Text(label)),
          Text(
            value,
            style: TextStyle(
              color: navy,
              fontWeight: bold ? FontWeight.w900 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget tripSecurityCard() {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: gold, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'የጉዞ ደህንነት',
              style: TextStyle(
                color: navy,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'የጉዞ PIN: $tripPin',
              style: const TextStyle(
                fontSize: 22,
                color: blue,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text('የጉዞ ሁኔታ: $tripStatus'),
            const SizedBox(height: 10),
            const Text('ጉዞው ከመጀመሩ በፊት PIN ለሹፌሩ ያሳዩ።'),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: shareTrip,
              icon: const Icon(Icons.share),
              label: const Text('የጉዞ መረጃ አጋራ'),
            ),
          ],
        ),
      ),
    );
  }
}
