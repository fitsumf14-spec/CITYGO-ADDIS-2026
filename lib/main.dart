import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const CityGoAddis());

const navy = Color(0xFF14213D);
const blue = Color(0xFF1677E8);
const teal = Color(0xFF16A6A1);
const coral = Color(0xFFFF7657);
const gold = Color(0xFFFFD21F);
const bg = Color(0xFFF7F4ED);
const green = Color(0xFF168653);
const white = Colors.white;

class CityGoAddis extends StatelessWidget {
  const CityGoAddis({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CITY GO ADDIS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: navy,
          primary: navy,
          secondary: teal,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: white,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: white,
          elevation: 2,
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
            borderSide: const BorderSide(color: Color(0xFFE0E5EC)),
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
  final Random random = Random();

  bool isDriver = false;
  bool isOnline = false;
  bool tripRequested = false;
  bool tripAccepted = false;
  bool tripStarted = false;
  bool tripCompleted = false;
  bool reviewSubmitted = false;

  int tab = 0;
  int selectedRating = 0;

  int calendarMonth = DateTime.now().month;
  int calendarYear = DateTime.now().year;

  String? activeService;
  String? selectedItem;
  String? videoUrl;

  String tripPin = '';
  String tripStatus = 'No active trip';
  String tripDetails = '';
  String submittedReview = '';

  final TextEditingController pickupController =
      TextEditingController();

  final TextEditingController destinationController =
      TextEditingController();

  final TextEditingController fareController =
      TextEditingController(text: '200');

  final TextEditingController pinController =
      TextEditingController();

  final TextEditingController reviewController =
      TextEditingController();

  final TextEditingController chatController =
      TextEditingController();

  final TextEditingController videoController =
      TextEditingController();

  final Map<String, String> profileDrafts = {};

  final List<String> chatMessages = [];

  final Map<String, List<String>> serviceCategories = {
    'Ride': [
      'Taxi Ride',
      'Minibus',
      'Shared Ride',
      'People Transport',
    ],
    'Cargo': [
      'Small Parcel',
      'Medium Cargo',
      'Large Cargo',
      'Furniture Transport',
      'House Moving',
      'Commercial Goods',
    ],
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
      'Flatbed',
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
  };

  final Map<String, IconData> serviceIcons = {
    'Ride': Icons.local_taxi,
    'Cargo': Icons.local_shipping,
    'Machinery': Icons.construction,
    'Heavy Trucks': Icons.fire_truck,
    'Light Vehicles': Icons.directions_car,
  };

  final Map<String, IconData> itemIcons = {
    'Taxi Ride': Icons.local_taxi,
    'Minibus': Icons.directions_bus,
    'Shared Ride': Icons.people,
    'People Transport': Icons.groups,
    'Small Parcel': Icons.inventory_2,
    'Medium Cargo': Icons.local_shipping,
    'Large Cargo': Icons.warehouse,
    'Furniture Transport': Icons.chair,
    'House Moving': Icons.home_work,
    'Commercial Goods': Icons.store,
    'Excavator': Icons.construction,
    'Bulldozer': Icons.agriculture,
    'Wheel Loader': Icons.front_loader,
    'Grader': Icons.engineering,
    'Backhoe Loader': Icons.construction,
    'Road Roller': Icons.roller_skating,
    'Crane': Icons.precision_manufacturing,
    'Forklift': Icons.forklift,
    'Tractor': Icons.agriculture,
    'Combine Harvester': Icons.agriculture,
    'Generator': Icons.electrical_services,
    'Air Compressor': Icons.air,
    'Concrete Pump': Icons.water,
    'Water Tanker': Icons.water_drop,
    'Drilling Machine': Icons.handyman,
    'Tipper / Dump Truck': Icons.local_shipping,
    'Flatbed': Icons.fire_truck,
    'Trailer': Icons.local_shipping,
    'Container Truck': Icons.inventory,
    'Fuel Tanker': Icons.local_gas_station,
    'Concrete Mixer': Icons.construction,
    'Lowbed': Icons.local_shipping,
    'Refrigerated Truck': Icons.ac_unit,
    'Sedan': Icons.directions_car,
    'SUV': Icons.directions_car_filled,
    '4x4': Icons.terrain,
    'Pickup': Icons.local_shipping,
    'Van': Icons.airport_shuttle,
  };

  double get fare {
    return double.tryParse(fareController.text.trim()) ?? 0;
  }

  double get commission => fare * 0.05;

  double get driverReceives => fare - commission;

  @override
  void dispose() {
    pickupController.dispose();
    destinationController.dispose();
    fareController.dispose();
    pinController.dispose();
    reviewController.dispose();
    chatController.dispose();
    videoController.dispose();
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
      videoUrl = null;
    });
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

  void openTab(int index) {
    setState(() {
      tab = index;
      activeService = null;
      selectedItem = null;
    });
  }

  void requestRide() {
    final pickup = pickupController.text.trim();
    final destination = destinationController.text.trim();

    if (pickup.isEmpty || destination.isEmpty) {
      message('የመነሻና የመድረሻ ቦታ ያስገቡ።');
      return;
    }

    if (fare <= 0) {
      message('ትክክለኛ ዋጋ ያስገቡ።');
      return;
    }

    setState(() {
      tripPin = (1000 + random.nextInt(9000)).toString();
      tripRequested = true;
      tripAccepted = false;
      tripStarted = false;
      tripCompleted = false;
      reviewSubmitted = false;
      selectedRating = 0;
      submittedReview = '';

      tripStatus = 'Ride requested';

      tripDetails =
          'Pickup: $pickup\n'
          'Destination: $destination\n'
          'Fare: ${fare.toStringAsFixed(2)} ETB\n'
          'PIN: $tripPin';
    });

    message('የጉዞ ጥያቄዎ በDemo ሁኔታ ተመዝግቧል።');
  }

  void acceptTrip() {
    if (!tripRequested || tripCompleted) {
      message('የሚቀበሉት ጉዞ የለም።');
      return;
    }

    setState(() {
      tripAccepted = true;
      tripStatus = 'Ride accepted';
    });

    message('ጉዞው ተቀብሏል።');
  }

  void verifyPin() {
    if (!tripAccepted || tripCompleted) {
      message('PIN ለማረጋገጥ ጉዞው መቀበል አለበት።');
      return;
    }

    if (pinController.text.trim() != tripPin) {
      message('የጉዞ PIN ትክክል አይደለም።');
      return;
    }

    setState(() {
      tripStarted = true;
      tripStatus = 'Trip started';
    });

    message('PIN ተረጋግጧል። ጉዞው ተጀምሯል።');
  }

  void completeTrip() {
    if (!tripStarted || tripCompleted) {
      message('ጉዞው ከመጀመሩ በፊት ማጠናቀቅ አይቻልም።');
      return;
    }

    setState(() {
      tripCompleted = true;
      tripStatus = 'Trip completed';
    });

    message('ጉዞው ተጠናቋል።');
  }

  void cancelTrip() {
    if (!tripRequested || tripCompleted) {
      message('ሊሰረዝ የሚችል ጉዞ የለም።');
      return;
    }

    setState(() {
      tripRequested = false;
      tripAccepted = false;
      tripStarted = false;
      tripStatus = 'Trip cancelled';
    });

    message('የጉዞ ጥያቄው ተሰርዟል።');
  }

  Future<void> shareTrip() async {
    if (!tripRequested) {
      message('የሚያጋሩት ንቁ ጉዞ የለም።');
      return;
    }

    await Clipboard.setData(
      ClipboardData(text: tripDetails),
    );

    message('የጉዞ መረጃው ተቀድቷል።');
  }

  void showReport(String title) {
    final controller = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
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
              },
              child: const Text('ተወው'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                message(
                  'ሪፖርቱ በDemo ሁኔታ ተመዝግቧል።',
                );
              },
              child: const Text('ላክ'),
            ),
          ],
        );
      },
    );
  }

  void openInAppChat() {
    if (!tripAccepted || tripCompleted) {
      message('ውይይት የሚከፈተው ጉዞው ከተቀበለ በኋላ ነው።');
      return;
    }

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, dialogSetState) {
            return AlertDialog(
              title: const Text('CITY GO ADDIS Chat'),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 180,
                      child: ListView(
                        children: chatMessages
                            .map(
                              (text) => ListTile(
                                dense: true,
                                leading: const Icon(Icons.message),
                                title: Text(text),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                    TextField(
                      controller: chatController,
                      decoration: const InputDecoration(
                        hintText: 'መልዕክት ያስገቡ...',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('ዝጋ'),
                ),
                FilledButton(
                  onPressed: () {
                    final text = chatController.text.trim();

                    if (text.isEmpty) return;

                    setState(() {
                      chatMessages.add(text);
                      chatController.clear();
                    });

                    dialogSetState(() {});
                  },
                  child: const Text('ላክ'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> callPhone(String phone) async {
    message(
      'የስልክ ግንኙነት በደህንነቱ የተጠበቀ Relay Backend ሲገናኝ ይሰራል።',
    );
  }

  Future<void> sendSMS(String phone) async {
    message(
      'የSMS ግንኙነት በደህንነቱ የተጠበቀ Relay Backend ሲገናኝ ይሰራል።',
    );
  }
    @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'CITY GO ADDIS 🏆',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () => openTab(3),
            icon: const Icon(Icons.shield_outlined),
            tooltip: 'Safety',
          ),
        ],
      ),
      drawer: buildDrawer(),
      body: tab == 0
          ? (selectedItem != null
              ? itemRequestPage(selectedItem!)
              : activeService != null
                  ? serviceMarketplacePage(activeService!)
                  : isDriver
                      ? driverPage()
                      : passengerPage())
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
            icon: Icon(Icons.shield),
            label: 'Safety',
          ),
          NavigationDestination(
            icon: Icon(Icons.person),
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
              color: navy,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(
                  Icons.local_taxi,
                  color: gold,
                  size: 44,
                ),
                SizedBox(height: 12),
                Text(
                  'CITY GO ADDIS',
                  style: TextStyle(
                    color: white,
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                  ),
                ),
                Text(
                  'Modern Premium 🏆',
                  style: TextStyle(color: white),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Home'),
            onTap: () {
              Navigator.pop(context);
              goHome();
            },
          ),
          ...serviceCategories.keys.map(
            (service) => ListTile(
              leading: Icon(serviceIcons[service]),
              title: Text(service),
              onTap: () {
                Navigator.pop(context);
                openService(service);
              },
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.calendar_month),
            title: const Text('Calendar'),
            onTap: () {
              Navigator.pop(context);
              openTab(1);
            },
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('History'),
            onTap: () {
              Navigator.pop(context);
              openTab(2);
            },
          ),
          ListTile(
            leading: const Icon(Icons.shield),
            title: const Text('Safety'),
            onTap: () {
              Navigator.pop(context);
              openTab(3);
            },
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Profile'),
            onTap: () {
              Navigator.pop(context);
              openTab(4);
            },
          ),
        ],
      ),
    );
  }

  Widget heroBanner() {
    return Container(
      height: 190,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        image: const DecorationImage(
          image: AssetImage('assets/images/addis_modern.png'),
          fit: BoxFit.cover,
          onError: null,
        ),
        gradient: const LinearGradient(
          colors: [navy, blue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            colors: [
              navy.withValues(alpha: 0.88),
              navy.withValues(alpha: 0.15),
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              'ADDIS ABABA • ETHIOPIA',
              style: TextStyle(
                color: gold,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Ride smart. Travel safe.',
              style: TextStyle(
                color: white,
                fontWeight: FontWeight.bold,
                fontSize: 25,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Your city, your ride, your choice.',
              style: TextStyle(color: white),
            ),
          ],
        ),
      ),
    );
  }

  Widget passengerPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        roleSelector(),
        const SizedBox(height: 16),
        heroBanner(),
        const SizedBox(height: 20),
        serviceMarketplaceSection(),
        const SizedBox(height: 20),
        const Text(
          'የጉዞ መረጃ',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: pickupController,
          decoration: const InputDecoration(
            labelText: 'የመነሻ ቦታ',
            prefixIcon: Icon(Icons.my_location),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: destinationController,
          decoration: const InputDecoration(
            labelText: 'የመድረሻ ቦታ',
            prefixIcon: Icon(Icons.location_on),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: fareController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'የጉዞ ዋጋ (ETB)',
            prefixIcon: Icon(Icons.payments),
          ),
        ),
        const SizedBox(height: 12),
        fareBreakdown(),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: requestRide,
          icon: const Icon(Icons.local_taxi),
          label: const Text('ሲቲጎ መጥራት'),
          style: FilledButton.styleFrom(
            backgroundColor: teal,
            foregroundColor: white,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
        const SizedBox(height: 16),
        tripSecurityCard(),
      ],
    );
  }

  Widget roleSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const Icon(Icons.swap_horiz, color: teal),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Passenger / Driver',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Switch(
              value: isDriver,
              activeColor: teal,
              onChanged: (value) {
                setState(() {
                  isDriver = value;
                  if (!isDriver) isOnline = false;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget serviceMarketplaceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'የCITY GO ADDIS አገልግሎቶች',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: serviceCategories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.2,
          ),
          itemBuilder: (context, index) {
            final service = serviceCategories.keys.elementAt(index);
            return serviceCard(service);
          },
        ),
      ],
    );
  }

  Widget serviceCard(String service) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => openService(service),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                serviceIcons[service] ?? Icons.category,
                color: teal,
                size: 38,
              ),
              const SizedBox(height: 12),
              Text(
                service,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${serviceCategories[service]?.length ?? 0} options',
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget serviceMarketplacePage(String service) {
    final items = serviceCategories[service] ?? [];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            IconButton(
              onPressed: goHome,
              icon: const Icon(Icons.arrow_back),
            ),
            Expanded(
              child: Text(
                service,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const Text(
          'የሚፈልጉትን አይነት ይምረጡ',
          style: TextStyle(fontSize: 16),
        ),
        const SizedBox(height: 16),
        ...items.map(
          (item) => Card(
            child: ListTile(
              leading: Icon(
                itemIcons[item] ?? Icons.category,
                color: teal,
              ),
              title: Text(item),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => openItem(item),
            ),
          ),
        ),
      ],
    );
  }

  Widget itemRequestPage(String item) {
    final service = activeService ?? '';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () {
                setState(() {
                  selectedItem = null;
                });
              },
              icon: const Icon(Icons.arrow_back),
            ),
            Expanded(
              child: Text(
                item,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
            ),
          ],
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'የአገልግሎት ጥያቄ',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 12),
                Text('Service: $service'),
                Text('Selected item: $item'),
                const SizedBox(height: 12),
                TextField(
                  controller: pickupController,
                  decoration: const InputDecoration(
                    labelText: 'የመነሻ ቦታ',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: destinationController,
                  decoration: const InputDecoration(
                    labelText: 'የመድረሻ / የሥራ ቦታ',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: fareController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'የተጠቆመ ዋጋ (ETB)',
                  ),
                ),
                if (service == 'Machinery' ||
                    service == 'Heavy Trucks') ...[
                  const SizedBox(height: 16),
                  videoAdvertisementSlot(),
                ],
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: requestRide,
                  icon: const Icon(Icons.send),
                  label: const Text('ጥያቄ ላክ'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget videoAdvertisementSlot() {
    return Card(
      color: bg,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.video_library, color: coral, size: 32),
            const SizedBox(height: 8),
            const Text(
              '1-minute vehicle / machinery video',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Video upload and playback require backend integration.',
            ),
            const SizedBox(height: 8),
            TextField(
              controller: videoController,
              decoration: const InputDecoration(
                labelText: 'Video URL (Demo only)',
              ),
              onChanged: (value) {
                videoUrl = value;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget fareBreakdown() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'የዋጋ ዝርዝር',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Total fare: ${fare.toStringAsFixed(2)} ETB'),
            Text('5% CITY GO ADDIS commission: '
                '${commission.toStringAsFixed(2)} ETB'),
            Text('Driver receives: '
                '${driverReceives.toStringAsFixed(2)} ETB'),
          ],
        ),
      ),
    );
  }

  Widget tripSecurityCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Trip Security',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            Text('Status: $tripStatus'),
            if (tripRequested) ...[
              Text('Trip PIN: $tripPin'),
              const SizedBox(height: 8),
              if (!tripAccepted)
                FilledButton(
                  onPressed: acceptTrip,
                  child: const Text('Demo: Accept trip'),
                ),
              if (tripAccepted && !tripStarted) ...[
                TextField(
                  controller: pinController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Enter 4-digit Trip PIN',
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: verifyPin,
                  child: const Text('Verify PIN & Start'),
                ),
              ],
              if (tripStarted && !tripCompleted)
                FilledButton(
                  onPressed: completeTrip,
                  child: const Text('Complete Trip'),
                ),
              if (tripAccepted && !tripCompleted)
                OutlinedButton.icon(
                  onPressed: openInAppChat,
                  icon: const Icon(Icons.chat),
                  label: const Text('In-app Chat (Demo)'),
                ),
              OutlinedButton.icon(
                onPressed: shareTrip,
                icon: const Icon(Icons.copy),
                label: const Text('Copy Trip Details'),
              ),
              OutlinedButton(
                onPressed: cancelTrip,
                child: const Text('Cancel Trip'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget driverPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        roleSelector(),
        const SizedBox(height: 16),
        heroBanner(),
        const SizedBox(height: 16),
        Card(
          child: SwitchListTile(
            title: const Text('Driver Online'),
            subtitle: Text(
              isOnline
                  ? 'You are online (Demo)'
                  : 'You are offline',
            ),
            value: isOnline,
            activeColor: teal,
            onChanged: (value) {
              setState(() {
                isOnline = value;
              });
            },
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Driver Marketplace',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        const SizedBox(height: 8),
        if (tripRequested && !tripAccepted)
          Card(
            child: ListTile(
              leading: const Icon(Icons.local_taxi, color: teal),
              title: const Text('Pending Demo Ride'),
              subtitle: Text(tripDetails),
              trailing: FilledButton(
                onPressed: acceptTrip,
                child: const Text('Accept'),
              ),
            ),
          ),
        ...serviceCategories.keys.map(
          (service) => Card(
            child: ListTile(
              leading: Icon(serviceIcons[service], color: teal),
              title: Text(service),
              subtitle: Text(
                '${serviceCategories[service]?.length ?? 0} service types',
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => openService(service),
            ),
          ),
        ),
      ],
    );
  }
    Widget calendarPage() {
    final firstDay = DateTime(calendarYear, calendarMonth, 1);
    final daysInMonth =
        DateTime(calendarYear, calendarMonth + 1, 0).day;
    final startingWeekday = firstDay.weekday % 7;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'CITY GO ADDIS Calendar',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            color: navy,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Gregorian calendar • Ethiopian & religious holiday support planned',
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () {
                        setState(() {
                          calendarMonth--;
                          if (calendarMonth < 1) {
                            calendarMonth = 12;
                            calendarYear--;
                          }
                        });
                      },
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Text(
                      '${_monthName(calendarMonth)} $calendarYear',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          calendarMonth++;
                          if (calendarMonth > 12) {
                            calendarMonth = 1;
                            calendarYear++;
                          }
                        });
                      },
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Row(
                  children: [
                    Expanded(child: Center(child: Text('Sun'))),
                    Expanded(child: Center(child: Text('Mon'))),
                    Expanded(child: Center(child: Text('Tue'))),
                    Expanded(child: Center(child: Text('Wed'))),
                    Expanded(child: Center(child: Text('Thu'))),
                    Expanded(child: Center(child: Text('Fri'))),
                    Expanded(child: Center(child: Text('Sat'))),
                  ],
                ),
                const SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: startingWeekday + daysInMonth,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                  ),
                  itemBuilder: (context, index) {
                    if (index < startingWeekday) {
                      return const SizedBox.shrink();
                    }

                    final day = index - startingWeekday + 1;
                    final isToday =
                        DateTime.now().day == day &&
                        DateTime.now().month == calendarMonth &&
                        DateTime.now().year == calendarYear;

                    return Container(
                      margin: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: isToday ? teal : bg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          '$day',
                          style: TextStyle(
                            color: isToday ? white : navy,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Holiday Calendar',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        const SizedBox(height: 8),
        _holidayTile(
          'Ethiopian New Year',
          'Meskerem 1 • እንኳን አደረሳችሁ',
        ),
        _holidayTile(
          'Meskel',
          'Ethiopian Orthodox holiday',
        ),
        _holidayTile(
          'Christmas / Genna',
          'Ethiopian Orthodox holiday',
        ),
        _holidayTile(
          'Timket',
          'Ethiopian Orthodox movable holiday',
        ),
        _holidayTile(
          'Eid al-Fitr',
          'Hijri lunar calendar • Moon sighting may shift by one day',
        ),
        _holidayTile(
          'Eid al-Adha',
          'Hijri lunar calendar • Moon sighting may shift by one day',
        ),
        const SizedBox(height: 12),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(14),
            child: Text(
              'Calendar status: UI foundation. Accurate Ethiopian date '
              'conversion, Orthodox movable holiday calculations, Hijri '
              'moon-sighting adjustment, and holiday reminder banners '
              'require calendar dataset integration and testing.',
            ),
          ),
        ),
      ],
    );
  }

  String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return months[month - 1];
  }

  Widget _holidayTile(String title, String subtitle) {
    return Card(
      child: ListTile(
        leading: const Icon(
          Icons.event,
          color: coral,
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
      ),
    );
  }

  Widget historyPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Ride History',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            color: navy,
          ),
        ),
        const SizedBox(height: 16),
        if (!tripRequested && !tripCompleted)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'No ride history yet.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        if (tripRequested || tripCompleted)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.local_taxi,
                    color: teal,
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tripStatus,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(tripDetails),
                  const Divider(height: 24),
                  if (tripCompleted && !reviewSubmitted)
                    _ratingSection(),
                  if (reviewSubmitted)
                    Text(
                      'Your review: $submittedReview',
                      style: const TextStyle(
                        color: green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(14),
            child: Text(
              'History and reviews are stored locally in this demo. '
              'Persistent ride history, driver/passenger ratings, and '
              'written review storage require backend integration.',
            ),
          ),
        ),
      ],
    );
  }

  Widget _ratingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Rate your trip',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: List.generate(
            5,
            (index) => IconButton(
              onPressed: () {
                setState(() {
                  selectedRating = index + 1;
                });
              },
              icon: Icon(
                index < selectedRating
                    ? Icons.star
                    : Icons.star_border,
                color: gold,
              ),
            ),
          ),
        ),
        TextField(
          controller: reviewController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Write your passenger review',
            hintText: 'Share your experience...',
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () {
            if (selectedRating == 0 ||
                reviewController.text.trim().isEmpty) {
              message('ኮከብ ደረጃና አስተያየት ያስገቡ።');
              return;
            }

            setState(() {
              submittedReview =
                  '$selectedRating stars: ${reviewController.text.trim()}';
              reviewSubmitted = true;
            });

            message('አስተያየትዎ በDemo ሁኔታ ተመዝግቧል።');
          },
          child: const Text('Submit Rating & Review'),
        ),
      ],
    );
  }

  Widget safetyPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Safety Center',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            color: navy,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: const Icon(
              Icons.share_location,
              color: teal,
            ),
            title: const Text('Share Trip Details'),
            subtitle: const Text(
              'Copy your current trip information',
            ),
            onTap: shareTrip,
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(
              Icons.report_problem,
              color: coral,
            ),
            title: const Text('Report a Safety Issue'),
            subtitle: const Text(
              'Send a safety report in demo mode',
            ),
            onTap: () => showReport('Safety Report'),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(
              Icons.emergency,
              color: Colors.red,
            ),
            title: const Text('SOS / Emergency'),
            subtitle: const Text(
              'Demo safety report only. Emergency service connection pending.',
            ),
            onTap: () => showReport('SOS Emergency Report'),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(
              Icons.phone_in_talk,
              color: teal,
            ),
            title: const Text('Masked Call / Message'),
            subtitle: const Text(
              'Secure relay contact should be available after acceptance '
              'until trip completion. Backend integration pending.',
            ),
            onTap: () {
              if (tripAccepted && !tripCompleted) {
                openInAppChat();
              } else {
                message(
                  'የደህንነት ግንኙነት የሚከፈተው ጉዞው ከተቀበለ በኋላ ነው።',
                );
              }
            },
          ),
        ),
        const SizedBox(height: 16),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(14),
            child: Text(
              'Production safety checklist: masked phone relay, secure '
              'messaging, location sharing only after acceptance, '
              'automatic contact disable after completion, driver/passenger '
              'verification, alerts, and emergency integration remain '
              'backend and service integration tasks.',
            ),
          ),
        ),
      ],
    );
  }

  Widget profilePage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Profile & Verification',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            color: navy,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: navy,
              child: Icon(
                Icons.person,
                color: white,
              ),
            ),
            title: const Text('CITY GO ADDIS User'),
            subtitle: Text(
              isDriver ? 'Driver Mode' : 'Passenger Mode',
            ),
          ),
        ),
        _profileOption(
          'Phone OTP Verification',
          'Phone number verification',
          Icons.phone_android,
        ),
        _profileOption(
          'Fayda Identity Verification',
          'Identity and name verification',
          Icons.verified_user,
        ),
        _profileOption(
          'Email Verification',
          'Verify your email address',
          Icons.email,
        ),
        _profileOption(
          'Driver License',
          'Required before activating driver service',
          Icons.drive_eta,
        ),
        _profileOption(
          'Vehicle Information',
          'Optional where vehicle ownership or legal requirements apply',
          Icons.directions_car,
        ),
        _profileOption(
          'Profile Photo',
          'Optional profile image',
          Icons.photo_camera,
        ),
        const SizedBox(height: 16),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(14),
            child: Text(
              'Profile forms are demo-only and save locally. OTP, Fayda '
              'verification, email verification, driver license checks, '
              'and secure account storage require backend integration. '
              'Phone numbers must remain private and must not be exposed '
              'directly to the other party.',
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => openTab(0),
          icon: const Icon(Icons.home),
          label: const Text('Back to Home'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: projectStatusPage,
          icon: const Icon(Icons.checklist),
          label: const Text('Project Status & Checklist'),
        ),
      ],
    );
  }

  Widget _profileOption(
    String title,
    String subtitle,
    IconData icon,
  ) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: teal),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => _openProfileForm(title),
      ),
    );
  }

  void _openProfileForm(String title) {
    final controller = TextEditingController(
      text: profileDrafts[title] ?? '',
    );

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              labelText: title,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                setState(() {
                  profileDrafts[title] = controller.text.trim();
                });

                Navigator.pop(dialogContext);
                message('በDemo ሁኔታ ተቀምጧል።');
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Widget reportButtons() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _reportChip('Safety Report'),
        _reportChip('Driver Report'),
        _reportChip('Passenger Report'),
        _reportChip('Service Complaint'),
      ],
    );
  }

  Widget _reportChip(String title) {
    return ActionChip(
      avatar: const Icon(
        Icons.report,
        color: coral,
      ),
      label: Text(title),
      onPressed: () => showReport(title),
    );
  }

  void projectStatusPage() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            shrinkWrap: true,
            children: [
              const Text(
                'CITY GO ADDIS Project Checklist',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
              const SizedBox(height: 16),
              _statusGroup(
                'UI Foundation',
                [
                  'Passenger / Driver mode',
                  'Driver online toggle',
                  'Ride request and local demo status',
                  'Taxi, Minibus and Shared Ride',
                  'Cargo transport choices',
                  'Machinery Rental choices',
                  'Heavy Truck Rental choices',
                  'Light Vehicle choices',
                  'Fare display and 5% commission',
                  'Trip PIN demo',
                  'Calendar, History, Safety and Profile pages',
                  'Passenger star rating and written review UI',
                ],
              ),
              _statusGroup(
                'Backend Pending',
                [
                  'Firebase Auth / Firestore / Storage',
                  'Phone OTP and Fayda identity verification',
                  'Email verification',
                  'Real ride request, offer and acceptance',
                  'Driver matching within 5 km',
                  'GPS and map integration',
                  'Verified Addis Ababa 109 location data',
                  'Advance booking limited to 4 days',
                  'Masked calling and secure messaging relay',
                  'Notifications and Amharic voice alerts',
                  'Payments and commission settlement',
                  'Persistent history and rating storage',
                  '1-minute machinery and heavy truck video upload',
                  'Video playback and duration validation',
                  'Ethiopian calendar conversion and holiday reminders',
                  'SOS and emergency service integration',
                  'Owner analytics and administration',
                ],
              ),
              _statusGroup(
                'Planned / Not Yet Tested',
                [
                  'Full Amharic / English localization',
                  'Language selector',
                  'Premium logo and splash screen',
                  'Final Addis background and visual assets',
                  'Complete integration testing',
                  'Production security and deployment verification',
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Status: UI foundation and local demo only. '
                'Backend pending. Not production-complete. '
                'Features must be integrated and tested before being '
                'marked Tested.',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: coral,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _statusGroup(
    String title,
    List<String> items,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.circle,
                      size: 7,
                      color: teal,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(item)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
