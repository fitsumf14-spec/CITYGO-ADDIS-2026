import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const CityGoAddis());

const navy = Color(0xFF14213D);
const blue = Color(0xFF16A6A1);
const skyBlue = Color(0xFF0B69E8);
const gold = Color(0xFFFF7657);
const bg = Color(0xFFF7F4ED);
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
  bool tripActive = false;
  bool tripStarted = false;

  int tab = 0;
  int? calendarSelectedMonth;
  int? calendarSelectedYear;

  String? activeService;
  String? selectedItem;
  String? videoUrl;

  final pickup = TextEditingController();
  final destination = TextEditingController();
  final fareController = TextEditingController(text: '200');
  final pinController = TextEditingController();

  String tripPin = '';
  String tripStatus = 'No active trip';
  String tripDetails = '';

  double fare = 200;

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
    scaffoldKey.currentState?.closeDrawer();
  }

  void openTab(int value) {
    setState(() {
      tab = value;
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
      pinController.clear();

      tripDetails =
          'CITY GO ADDIS Trip\n'
          'Service: ${selectedItem ?? 'City Ride'}\n'
          'Pickup: ${pickup.text.trim()}\n'
          'Destination: ${destination.text.trim()}\n'
          'Fare: ${fare.toStringAsFixed(2)} ETB\n'
          'Status: $tripStatus';
    });

    message('የጉዞ ጥያቄ በDemo ተዘጋጅቷል። PIN: $tripPin');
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
            onPressed: () {
              message('ምንም አዲስ ማሳወቂያ የለም።');
            },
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
        onDestinationSelected: openTab,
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
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [navy, blue],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(
                  Icons.local_taxi,
                  color: gold,
                  size: 38,
                ),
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
              leading: Icon(
                serviceIcons[service],
                color: blue,
              ),
              title: Text(service),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => openService(service),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.calendar_month_outlined),
            title: const Text('Calendar'),
            onTap: () => openTab(1),
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('History'),
            onTap: () => openTab(2),
          ),
          ListTile(
            leading: const Icon(Icons.health_and_safety_outlined),
            title: const Text('Safety'),
            onTap: () => openTab(3),
          ),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Profile'),
            onTap: () => openTab(4),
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
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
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
                    prefixIcon: Icon(
                      Icons.my_location,
                      color: blue,
                    ),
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
                    prefixIcon: Icon(
                      Icons.payments,
                      color: gold,
                    ),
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
            final service =
                serviceCategories.keys.elementAt(index);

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
    final fare = double.tryParse(fareController.text) ?? 200;
    final commission = fare * 0.05;
    final driverReceives = fare - commission;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: navy.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'FARE BREAKDOWN',
            style: TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          fareRow('Total fare', '${fare.toStringAsFixed(2)} ETB'),
          fareRow('Platform commission (5%)',
              '${commission.toStringAsFixed(2)} ETB'),
          const Divider(height: 20),
          fareRow(
            'Driver receives',
            '${driverReceives.toStringAsFixed(2)} ETB',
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
                color: navy.withOpacity(0.75),
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: navy,
              fontWeight: bold ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget tripSecurityCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: blue.withOpacity(0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: blue.withOpacity(0.2)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.shield_outlined, color: blue, size: 28),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TRIP SAFETY',
                  style: TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Keep your trip PIN private. Share trip details '
                  'only with trusted people. Location and contact '
                  'sharing will be connected after backend integration.',
                  style: TextStyle(
                    color: navy,
                    height: 1.4,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget driverPage() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
      children: [
        roleSelector(),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [navy, blue],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'DRIVER DASHBOARD',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.bold,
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
              const SizedBox(height: 6),
              const Text(
                'Control your availability for service requests.',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: isOnline,
                activeColor: gold,
                title: const Text(
                  'Go online',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  isOnline ? 'Availability is ON' : 'Availability is OFF',
                  style: const TextStyle(color: Colors.white70),
                ),
                onChanged: (value) {
                  setState(() => isOnline = value);
                  message(
                    value
                        ? 'Driver availability enabled (demo)'
                        : 'Driver availability disabled (demo)',
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        serviceMarketplaceSection(),
        const SizedBox(height: 18),
        fareBreakdown(),
        const SizedBox(height: 18),
        tripSecurityCard(),
        const SizedBox(height: 18),
        reportButtons(),
      ],
    );
  }

  Widget roleSelector() {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: navy.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          Expanded(
            child: roleButton(
              'Passenger',
              !isDriver,
              () => setState(() => isDriver = false),
            ),
          ),
          Expanded(
            child: roleButton(
              'Driver',
              isDriver,
              () {
                setState(() => isDriver = true);
                message(
                  'Driver registration and licence verification '
                  'are required before real service activation.',
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget roleButton(String title, bool selected, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: selected ? navy : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              color: selected ? Colors.white : navy,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget serviceMarketplacePage(String service) {
    final items = serviceCategories[service] ?? [];

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => setState(() => activeService = null),
              icon: const Icon(Icons.arrow_back, color: navy),
            ),
            Expanded(
              child: Text(
                service,
                style: const TextStyle(
                  color: navy,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        const Text(
          'የሚፈልጉትን አይነት ይምረጡ',
          style: TextStyle(color: navy, fontSize: 15),
        ),
        const SizedBox(height: 16),
        if (items.isEmpty)
          const Text('No service categories available.')
        else
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => setState(() {
                  selectedItem = item;
                  activeService = service;
                }),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: navy.withOpacity(0.08)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        itemIcons[item] ?? Icons.local_shipping_outlined,
                        color: blue,
                        size: 27,
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Text(
                          item,
                          style: const TextStyle(
                            color: navy,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios,
                        color: navy,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget itemRequestPage(String item) {
    final needsVideo =
        activeService == 'Machinery' || activeService == 'Heavy Trucks';

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => setState(() => selectedItem = null),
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
        const SizedBox(height: 10),
        if (needsVideo) ...[
          videoAdvertisementSlot(),
          const SizedBox(height: 18),
        ],
        const Text(
          'REQUEST DETAILS',
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: fareController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Your proposed fare (ETB)',
            prefixIcon: const Icon(Icons.payments_outlined),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),
        fareBreakdown(),
        const SizedBox(height: 16),
        tripSecurityCard(),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              if (needsVideo && videoUrl.trim().isEmpty) {
                message(
                  'A listing video is required. Video upload is '
                  'not connected in this demo.',
                );
                return;
              }
              requestRide();
            },
            icon: const Icon(Icons.send),
            label: const Text('REQUEST SERVICE'),
            style: ElevatedButton.styleFrom(
              backgroundColor: navy,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        reportButtons(),
      ],
    );
  }

  Widget videoAdvertisementSlot() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: gold.withOpacity(0.55)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.videocam_outlined, color: navy, size: 27),
              SizedBox(width: 9),
              Expanded(
                child: Text(
                  '1-MINUTE LISTING VIDEO',
                  style: TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          const Text(
            'Machinery and heavy-truck listings must include a '
            'video of up to one minute before booking. Actual file '
            'upload, playback and duration validation require backend '
            'integration and are not active in this demo.',
            style: TextStyle(color: navy, height: 1.4, fontSize: 12),
          ),
          const SizedBox(height: 12),
          TextField(
            onChanged: (value) => setState(() => videoUrl = value),
            decoration: InputDecoration(
              labelText: 'Demo video URL',
              hintText: 'Paste a video link',
              prefixIcon: const Icon(Icons.link),
              filled: true,
              fillColor: bg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget reportButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: shareTrip,
            icon: const Icon(Icons.share_outlined),
            label: const Text('SHARE TRIP DETAILS'),
            style: OutlinedButton.styleFrom(
              foregroundColor: navy,
              padding: const EdgeInsets.symmetric(vertical: 13),
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => showReport('SOS / Emergency report'),
            icon: const Icon(Icons.sos, color: Colors.red),
            label: const Text('SOS — CREATE SAFETY REPORT'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              padding: const EdgeInsets.symmetric(vertical: 13),
            ),
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'SOS currently creates a local report only. It does not '
          'contact emergency services.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey, fontSize: 11),
        ),
      ],
    );
  }
  Widget calendarPage() {
    const gregorianMonths = [
      'January', 'February', 'March', 'April',
      'May', 'June', 'July', 'August',
      'September', 'October', 'November', 'December',
    ];

    const ethiopianMonths = [
      'መስከረም', 'ጥቅምት', 'ኅዳር', 'ታኅሣሥ',
      'ጥር', 'የካቲት', 'መጋቢት', 'ሚያዝያ',
      'ግንቦት', 'ሰኔ', 'ሐምሌ', 'ነሐሴ', 'ጳጉሜን',
    ];

    final today = DateTime.now();
    final ethiopianDate = _toEthiopian(today);
    final firstDay =
        DateTime(calendarSelectedYear, calendarSelectedMonth, 1);
    final daysInMonth =
        DateTime(calendarSelectedYear, calendarSelectedMonth + 1, 0).day;
    final startOffset = firstDay.weekday % 7;

    final cells = <Widget>[];

    for (int i = 0; i < startOffset; i++) {
      cells.add(const SizedBox());
    }

    for (int day = 1; day <= daysInMonth; day++) {
      final isToday = today.year == calendarSelectedYear &&
          today.month == calendarSelectedMonth &&
          today.day == day;

      cells.add(
        Container(
          margin: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: isToday ? navy : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isToday ? navy : navy.withOpacity(0.07),
            ),
          ),
          child: Center(
            child: Text(
              '$day',
              style: TextStyle(
                color: isToday ? Colors.white : navy,
                fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 15, 18, 110),
      children: [
        const Text(
          'ETHIOPIAN CALENDAR',
          style: TextStyle(
            color: navy,
            fontSize: 12,
            letterSpacing: 1.5,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [navy, blue],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'ዛሬ የኢትዮጵያ ቀን',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 8),
              Text(
                '${ethiopianDate[2]} ${ethiopianMonths[ethiopianDate[1] - 1]} '
                '${ethiopianDate[0]}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                '${today.day} ${gregorianMonths[today.month - 1]} ${today.year}',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 12),
              const Text(
                'የኢትዮጵያ በዓላትና የቀን ማስታወሻዎች',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            IconButton(
              onPressed: () {
                setState(() {
                  calendarSelectedMonth--;
                  if (calendarSelectedMonth < 1) {
                    calendarSelectedMonth = 12;
                    calendarSelectedYear--;
                  }
                });
              },
              icon: const Icon(Icons.chevron_left, color: navy),
            ),
            Expanded(
              child: Center(
                child: Text(
                  '${gregorianMonths[calendarSelectedMonth - 1]} '
                  '$calendarSelectedYear',
                  style: const TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
            IconButton(
              onPressed: () {
                setState(() {
                  calendarSelectedMonth++;
                  if (calendarSelectedMonth > 12) {
                    calendarSelectedMonth = 1;
                    calendarSelectedYear++;
                  }
                });
              },
              icon: const Icon(Icons.chevron_right, color: navy),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
              .map(
                (day) => Expanded(
                  child: Center(
                    child: Text(
                      day,
                      style: const TextStyle(
                        color: blue,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: cells,
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: gold.withOpacity(0.12),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'HOLIDAY REMINDERS',
                style: TextStyle(
                  color: navy,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 7),
              Text(
                'Orthodox fixed and movable holidays, Hijri lunar '
                'dates and reminders from one day before each holiday '
                'through the holiday itself will be connected when '
                'the verified calendar data is integrated.',
                style: TextStyle(color: navy, height: 1.4, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }

  bool _isGregorianLeap(int year) {
    return (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
  }

  DateTime _ethiopianNewYear(int gregorianYear) {
    final nextYearIsLeap = _isGregorianLeap(gregorianYear + 1);
    return DateTime.utc(
      gregorianYear,
      9,
      nextYearIsLeap ? 12 : 11,
    );
  }

  List<int> _toEthiopian(DateTime date) {
    final currentDay = DateTime.utc(date.year, date.month, date.day);
    var ethiopianYear = date.year - 7;
    var newYear = _ethiopianNewYear(date.year);

    if (currentDay.isBefore(newYear)) {
      ethiopianYear = date.year - 8;
      newYear = _ethiopianNewYear(date.year - 1);
    }

    final difference = currentDay.difference(newYear).inDays;
    final month = difference ~/ 30 + 1;
    final day = difference % 30 + 1;

    return [ethiopianYear, month, day];
  }

  Widget safetyPage() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 15, 18, 110),
      children: [
        const Text(
          'SAFETY CENTER',
          style: TextStyle(
            color: navy,
            fontSize: 12,
            letterSpacing: 1.5,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: blue.withOpacity(0.08),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.shield_outlined, color: blue, size: 38),
              SizedBox(height: 10),
              Text(
                'Your safety matters',
                style: TextStyle(
                  color: navy,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 7),
              Text(
                'Keep your trip PIN private. Confirm the trip details '
                'before starting your journey.',
                style: TextStyle(color: navy, height: 1.4),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        tripSecurityCard(),
        const SizedBox(height: 18),
        const Text(
          'SAFETY ACTIONS',
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        ListTile(
          tileColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          leading: const Icon(Icons.share_outlined, color: blue),
          title: const Text('Share trip details'),
          subtitle: const Text('Share your trip information'),
          onTap: shareTrip,
        ),
        const SizedBox(height: 9),
        ListTile(
          tileColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          leading: const Icon(Icons.report_problem_outlined, color: gold),
          title: const Text('Report a safety concern'),
          subtitle: const Text('Create a report in the demo app'),
          onTap: () => showReport('Safety concern'),
        ),
        const SizedBox(height: 9),
        ListTile(
          tileColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          leading: const Icon(Icons.sos, color: Colors.red),
          title: const Text(
            'SOS emergency report',
            style: TextStyle(color: Colors.red),
          ),
          subtitle: const Text('Creates a local report only'),
          onTap: () => showReport('SOS / Emergency report'),
        ),
        const SizedBox(height: 14),
        const Text(
          'Important: SOS, live location sharing, emergency calling, '
          'and automatic safety notifications are not connected yet. '
          'This screen does not contact emergency services.',
          style: TextStyle(
            color: Colors.grey,
            fontSize: 12,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget profilePage() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 15, 18, 110),
      children: [
        const Text(
          'MY PROFILE',
          style: TextStyle(
            color: navy,
            fontSize: 12,
            letterSpacing: 1.5,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: navy.withOpacity(0.08)),
          ),
          child: Column(
            children: [
              const CircleAvatar(
                radius: 39,
                backgroundColor: bg,
                child: Icon(
                  Icons.person_outline,
                  color: navy,
                  size: 42,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'CITY GO ADDIS USER',
                style: TextStyle(
                  color: navy,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                isDriver ? 'Driver mode' : 'Passenger mode',
                style: const TextStyle(color: blue),
              ),
              const SizedBox(height: 12),
              const Text(
                'Profile photo and personal details can be added '
                'after account registration is connected.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        roleSelector(),
        const SizedBox(height: 16),
        const Text(
          'ACCOUNT VERIFICATION',
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 10),
        _profileStatusTile(
          Icons.phone_android,
          'Phone number and OTP',
          'Pending backend connection',
        ),
        _profileStatusTile(
          Icons.verified_user_outlined,
          'Fayda identity verification',
          'Not connected',
        ),
        _profileStatusTile(
          Icons.email_outlined,
          'Email verification',
          'Not connected',
        ),
        if (isDriver)
          _profileStatusTile(
            Icons.badge_outlined,
            'Driver licence',
            'Required before driver service activation',
          ),
        const SizedBox(height: 14),
        const Text(
          'Vehicle details are not mandatory for every driver. '
          'They can be requested when the vehicle is personally owned '
          'or required for the selected service.',
          style: TextStyle(
            color: Colors.grey,
            fontSize: 12,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _profileStatusTile(
    IconData icon,
    String title,
    String status,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: blue, size: 25),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: navy,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  status,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.pending_outlined, color: gold),
        ],
      ),
    );
  }

  Widget historyPage() {
    final hasTrip = tripStatus != 'No active trip';

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 15, 18, 110),
      children: [
        const Text(
          'TRIP HISTORY',
          style: TextStyle(
            color: navy,
            fontSize: 12,
            letterSpacing: 1.5,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        if (hasTrip)
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: navy.withOpacity(0.08)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.route_outlined, color: blue, size: 26),
                    SizedBox(width: 10),
                    Text(
                      'Latest demo trip',
                      style: TextStyle(
                        color: navy,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 13),
                Text(
                  'Status: $tripStatus',
                  style: const TextStyle(
                    color: navy,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'This is local demo information. Completed trip '
                  'history will be stored after backend integration.',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.history,
                  size: 48,
                  color: blue,
                ),
                SizedBox(height: 12),
                Text(
                  'No trip history yet',
                  style: TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Your completed trips will appear here after '
                  'the trip history backend is connected.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}