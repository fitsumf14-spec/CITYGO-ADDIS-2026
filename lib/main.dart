
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const CityGoAddis());

const navy = Color(0xFF073B8C);
const blue = Color(0xFF1677E8);
const skyBlue = Color(0xFF0B69E8);
const gold = Color(0xFFFFD21F);
const bg = Color(0xFFF5F8FF);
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
  seedColor: navy,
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
bool tripAccepted = false;
bool tripStarted = false;

  int tab = 0;
  int calendarSelectedMonth = DateTime.now().month;
  int calendarSelectedYear = DateTime.now().year;

 
int passengerRating = 0;
int driverRating = 0;

bool reviewSubmitted = false;
String submittedReview = '';

  String? activeService;
  String? selectedItem;
  String? videoUrl;

  final pickup = TextEditingController();
  final destination = TextEditingController();
  final fareController = TextEditingController(text: '200');
  final pinController = TextEditingController();
  final reviewController = TextEditingController();
final Map<String, String> profileDrafts = {};
  String tripPin = '';
  String tripStatus = 'No active trip';
  String tripDetails = '';
  String reviewText = '';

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
    reviewController.dispose();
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
    tripAccepted = false;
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

  message('የDemo የትዕዛዝ ጥያቄ ተዘጋጅቷል።');
}
  final List<String> chatMessages = [];
final TextEditingController chatController =
    TextEditingController();

void acceptTrip() {
  if (!isDriver) {
    message('የሾፌር ሁኔታ ይምረጡ።');
    return;
  }

  if (!isOnline) {
    message('መጀመሪያ Online ይሁኑ።');
    return;
  }

  if (!tripActive) {
    message('የተጠባበቀ ትዕዛዝ የለም።');
    return;
  }

  if (tripAccepted) {
    message('ትዕዛዙ ቀድሞ ተቀብሏል።');
    return;
  }

  setState(() {
    tripAccepted = true;
    tripStatus = 'Ride accepted';
    tripDetails += '\nStatus: $tripStatus';
  });

  message('ትዕዛዙን ተቀብለዋል።');
}

void openInAppChat() {
  if (!tripAccepted || !tripActive) {
    message(
      'ትዕዛዙ ከተቀበለ በኋላ ብቻ Chat መክፈት ይቻላል።',
    );
    return;
  }

  showDialog(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, dialogSetState) {
          return AlertDialog(
            title: const Text('CITY GO ADDIS CHAT'),
            content: SizedBox(
              width: double.maxFinite,
              height: 300,
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      children: chatMessages.map((msg) {
                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: 8,
                          ),
                          child: Text(msg),
                        );
                      }).toList(),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: chatController,
                          decoration: const InputDecoration(
                            hintText: 'መልዕክት ይጻፉ...',
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.send),
                        onPressed: () {
                          final text =
                              chatController.text.trim();

                          if (text.isEmpty) return;

                          setState(() {
                            chatMessages.add(
                              '${isDriver ? 'Driver' : 'Passenger'}: $text',
                            );
                          });

                          chatController.clear();
                          dialogSetState(() {});
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text('Close'),
              ),
            ],
          );
        },
      );
    },
  );
}

void acceptTrip() {
  if (!isDriver) {
    message('የሾፌር ሁኔታ ይምረጡ።');
    return;
  }

  if (!isOnline) {
    message('መጀመሪያ Online ይሁኑ።');
    return;
  }

  if (!tripActive) {
    message('የተጠባበቀ ትዕዛዝ የለም።');
    return;
  }

void openInAppChat() {
  if (!tripAccepted || !tripActive) {
    message('ትዕዛዙ ከተቀበለ በኋላ ብቻ Chat መክፈት ይቻላል።');
    return;
  }

  showDialog(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, dialogSetState) {
          return AlertDialog(
            title: const Text('CITY GO ADDIS CHAT'),
            content: SizedBox(
              width: double.maxFinite,
              height: 300,
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      children: chatMessages.map((msg) {
                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: 8,
                          ),
                          child: Text(msg),
                        );
                      }).toList(),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: chatController,
                          decoration: const InputDecoration(
                            hintText: 'መልዕክት ይጻፉ...',
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.send),
                        onPressed: () {
                          final text =
                              chatController.text.trim();

                          if (text.isEmpty) return;

                          setState(() {
                            chatMessages.add(
                              '${isDriver ? 'Driver' : 'Passenger'}: $text',
                            );
                          });

                          chatController.clear();
                          dialogSetState(() {});
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text('Close'),
              ),
            ],
          );
        },
      );
    },
  );
}
  if (tripAccepted) {
    message('ትዕዛዙ ቀድሞ ተቀብሏል።');
    return;
  }

  setState(() {
    tripAccepted = true;
    tripStatus = 'Ride accepted';
    tripDetails += '\nStatus: $tripStatus';
  });

  message('ትዕዛዙን ተቀብለዋል።');
}
final List<String> chatMessages = [];
final TextEditingController chatController =
    TextEditingController();
Future<void> callPhone(String phone) async {
  if (!tripAccepted || !tripActive) {
    message('ትዕዛዙ ከተቀበለ በኋላ ብቻ መደወል ይቻላል።');
    return;
  }

  final uri = Uri(scheme: 'tel', path: phone);

  if (await canLaunchUrl(uri)) {
    await launchUrl(uri);
  } else {
    message('ስልክ መደወያውን መክፈት አልተቻለም።');
  }
}

Future<void> sendSMS(String phone) async {
  if (!tripAccepted || !tripActive) {
    message('ትዕዛዙ ከተቀበለ በኋላ ብቻ SMS መላክ ይቻላል።');
    return;
  }

  final uri = Uri(scheme: 'sms', path: phone);

  if (await canLaunchUrl(uri)) {
    await launchUrl(uri);
  } else {
    message('SMS መክፈቻውን መክፈት አልተቻለም።');
  }
}
  void verifyPin() {
  if (!tripActive) {
    message('ንቁ የጉዞ ጥያቄ የለም።');
    return;
  }

  if (!tripAccepted) {
    message('ሾፌሩ ትዕዛዙን እስኪቀበል ይጠብቁ።');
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
final List<String> chatMessages = [];
final TextEditingController chatController =
    TextEditingController();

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
              'CITY GO ADDIS',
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
              leading: Icon(serviceIcons[service], color: blue),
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

  Widget heroBanner() {
  return Container(
    height: 245,
    width: double.infinity,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: navy,
      borderRadius: BorderRadius.circular(26),
      boxShadow: [
        BoxShadow(
          color: navy.withOpacity(0.20),
          blurRadius: 18,
          offset: const Offset(0, 9),
        ),
      ],
    ),
    child: Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/addis_modern.png',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(color: navy);
          },
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                navy.withOpacity(0.88),
                navy.withOpacity(0.62),
                navy.withOpacity(0.18),
              ],
            ),
          ),
        ),
        Positioned(
          top: 0,
          left: 22,
          right: 22,
          child: Container(
            height: 5,
            decoration: const BoxDecoration(
              color: gold,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(5),
              ),
            ),
          ),
        ),
        Positioned(
          left: 22,
          right: 18,
          top: 25,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'ADDIS ABABA • ETHIOPIA',
                style: TextStyle(
                  color: gold,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 17),
              const Text(
                'ሰላም! ወደ CITY GO ADDIS',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Your city.\nYour journey.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  height: 1.12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Ride • Cargo • Machinery • Heavy Trucks',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.95),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget _cityBuilding(double width, double height) {
  return Container(
    width: width,
    height: height,
    margin: const EdgeInsets.only(right: 5),
    decoration: BoxDecoration(
      color: const Color(0xFF0B263D).withOpacity(0.65),
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(5),
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.all(6),
      child: Column(
        children: List.generate(
          5,
          (row) => Expanded(
            child: Row(
              children: List.generate(
                2,
                (col) => Expanded(
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD18A)
                          .withOpacity(0.65),
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

  Widget passengerPage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        roleSelector(),
        const SizedBox(height: 18),
        heroBanner(),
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
            final service = serviceCategories.keys.elementAt(index);
            return InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => openService(service),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: blue.withOpacity(0.15),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: navy.withOpacity(0.06),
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
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          fareRow('ጠቅላላ ዋጋ', '${fare.toStringAsFixed(2)} ETB'),
          fareRow('የCITY GO ADDIS 5%', '${commission.toStringAsFixed(2)} ETB'),
          const Divider(),
          fareRow(
            'ሹፌሩ የሚቀበለው',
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
                color: navy,
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: navy,
              fontWeight: bold ? FontWeight.w900 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget roleSelector() {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          roleButton('Passenger', !isDriver),
          roleButton('Driver', isDriver),
        ],
      ),
    );
  }

  Widget roleButton(String title, bool selected) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          if (title == 'Driver') {
            message('የሹፌር ፈቃድና ምዝገባ ማረጋገጥ ያስፈልጋል። Demo ሁኔታ ብቻ ነው።');
          }
          setState(() {
            isDriver = title == 'Driver';
            activeService = null;
            selectedItem = null;
          });
        },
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
      ),
    );
  }

  Widget serviceMarketplacePage(String service) {
    final items = serviceCategories[service] ?? [];

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Row(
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
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'የሚፈልጉትን $service አይነት ይምረጡ',
          style: const TextStyle(
            color: navy,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 18),
        ...items.map(
          (item) => Card(
            color: Colors.white,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => openItem(item),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      height: 66,
                      width: 76,
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        itemIcons[item] ?? Icons.directions_car,
                        size: 36,
                        color: blue,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item,
                            style: const TextStyle(
                              color: navy,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'ዝርዝር ይመልከቱና የአገልግሎት ጥያቄ ያቅርቡ',
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: blue,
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
    final service = activeService ?? '';
    final needsVideo =
        service == 'Machinery' || service == 'Heavy Trucks';

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () {
                setState(() {
                  selectedItem = null;
                });
              },
              icon: const Icon(Icons.arrow_back, color: navy),
            ),
            Expanded(
              child: Text(
                item,
                style: const TextStyle(
                  fontSize: 21,
                  color: navy,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          height: 175,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(
            child: Icon(
              itemIcons[item] ?? Icons.local_shipping,
              size: 75,
              color: blue,
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'የአገልግሎት ጥያቄ',
          style: TextStyle(
            color: navy,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: pickup,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.my_location),
            labelText: 'የመነሻ ቦታ',
            hintText: 'የመነሻ አድራሻ ያስገቡ',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: destination,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.location_on),
            labelText: 'የመድረሻ ቦታ',
            hintText: 'የመድረሻ አድራሻ ያስገቡ',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: fareController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.payments),
            labelText: 'የሚያቀርቡት ዋጋ (ETB)',
          ),
          onChanged: (value) {
            setState(() {
              fare = double.tryParse(value) ?? 0;
            });
          },
        ),
        if (needsVideo) ...[
          const SizedBox(height: 18),
          videoAdvertisementSlot(),
        ],
        const SizedBox(height: 18),
        fareBreakdown(),
        const SizedBox(height: 18),
        SizedBox(
          height: 52,
          child: ElevatedButton.icon(
            onPressed: () {
              if (needsVideo &&
                  (videoUrl ?? '').trim().isEmpty) {
                message('የ1 ደቂቃ ቪዲዮ ሊንክ ማስገባት ያስፈልጋል።');
                return;
              }
              requestRide();
            },
            icon: const Icon(Icons.send),
            label: const Text(
              'የአገልግሎት ጥያቄ ላክ',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'ማስታወሻ፦ ይህ የአሁኑ Demo UI ነው። '
          'እውነተኛ ማስታወቂያ ቪዲዮ መጫንና ማረጋገጥ '
          'የStorage እና Video Player ውህደት ይፈልጋል።',
          style: TextStyle(
            color: Colors.black54,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget videoAdvertisementSlot() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: navy,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.videocam, color: gold),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  '1-MINUTE VIDEO ADVERTISEMENT',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'የማሽነሪውን ወይም የከባድ መኪናውን '
            'እስከ 60 ሰከንድ ቪዲዮ ለማሳየት የተዘጋጀ ቦታ።',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            style: const TextStyle(color: Colors.white),
            onChanged: (value) {
              setState(() {
                videoUrl = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'የቪዲዮ ሊንክ (Demo)',
              hintStyle: const TextStyle(color: Colors.white54),
              prefixIcon: const Icon(
                Icons.link,
                color: gold,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Colors.white30,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: gold),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Row(
            children: [
              Icon(Icons.info_outline, color: gold, size: 17),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'የፋይል መጫንና የ60 ሰከንድ ማረጋገጫ Backend pending ነው።',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget tripSecurityCard() {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'TRIP SECURITY PIN',
              style: TextStyle(
                color: navy,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'PIN: $tripPin',
              style: const TextStyle(
                color: blue,
                fontSize: 25,
                fontWeight: FontWeight.w900,
                letterSpacing: 4,
              ),
            ),
            Text('Status: $tripStatus'),
if (tripAccepted && tripActive) ...[
  const SizedBox(height: 12),
  SizedBox(
    width: double.infinity,
    child: ElevatedButton.icon(
      onPressed: openInAppChat,
      icon: const Icon(Icons.chat),
      label: const Text('CHAT WITH DRIVER / PASSENGER'),
    ),
  ),
],
            const SizedBox(height: 12),
            TextField(
              controller: pinController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              decoration: const InputDecoration(
                labelText: '4-digit trip PIN',
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: verifyPin,
                    child: const Text('Start trip'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: completeTrip,
                    child: const Text('Complete'),
                  ),
                ),
              ],
            ),
            TextButton.icon(
              onPressed: shareTrip,
              icon: const Icon(Icons.copy),
              label: const Text('Copy trip details'),
            ),
          ],
        ),
      ),
    );
  }

  Widget driverPage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        roleSelector(),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: navy,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'DRIVER DASHBOARD',
                style: TextStyle(
                  color: gold,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'ወደ ሥራ ይግቡ',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 14),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Available for requests',
                  style: TextStyle(color: Colors.white),
                ),
                subtitle: Text(
                  isOnline ? 'Online' : 'Offline',
                  style: const TextStyle(color: Colors.white70),
                ),
                value: isOnline,
                activeColor: green,
                onChanged: (value) {
                  setState(() {
                    isOnline = value;
                  });
                  message(
                    value
                        ? 'የDemo ሁኔታ፦ Online'
                        : 'የDemo ሁኔታ፦ Offline',
                  );
                },
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 18),

if (tripActive && !tripAccepted) ...[
  Card(
    color: Colors.white,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'NEW ORDER',
            style: TextStyle(
              color: navy,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(tripDetails),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: acceptTrip,
              child: const Text('ACCEPT ORDER'),
            ),
          ),
        ],
      ),
    ),
  ),
  const SizedBox(height: 12),
],


const Text(
  'የሚያቀርቡትን አገልግሎት ይምረጡ',
  style: TextStyle(
    color: navy,
    fontSize: 19,
    fontWeight: FontWeight.bold,
  ),
),
const SizedBox(height: 10),
...serviceCategories.keys.map(
  (service) => Card(
    color: Colors.white,
    child: ListTile(
      leading: Icon(
        serviceIcons[service],
        color: blue,
        size: 30,
      ),
      title: Text(
        service,
        style: const TextStyle(
          color: navy,
          fontWeight: FontWeight.bold,
        ),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => openService(service),
    ),
  ),
),

        const SizedBox(height: 12),
        const Text(
          'ማስታወሻ፦ የOnline ሁኔታ በDemo ብቻ ይቀየራል። '
          'እውነተኛ የደንበኛ ጥያቄ ለመቀበል Backend ያስፈልጋል።',
          style: TextStyle(
            color: Colors.black54,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  // =========================================================
  // PART 3/3 — CALENDAR, HISTORY, SAFETY, PROFILE & REVIEWS
  // =========================================================

  Widget calendarPage() {
    final DateTime firstDay =
        DateTime(calendarSelectedYear, calendarSelectedMonth, 1);
    final int daysInMonth =
        DateTime(calendarSelectedYear, calendarSelectedMonth + 1, 0).day;
    final int startingWeekday = firstDay.weekday % 7;

    final List<String> weekDays = [
      'Sun',
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
    ];

    final DateTime today = DateTime.now();
    final bool isCurrentMonth =
        today.year == calendarSelectedYear &&
        today.month == calendarSelectedMonth;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ETHIOPIAN CALENDAR',
            style: TextStyle(
              color: blue,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'የበዓላት እና የቀጠሮ ቀን መቁጠሪያ',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
          const SizedBox(height: 16),

          // Holiday greeting preview
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [navy, blue],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.celebration,
                  color: gold,
                  size: 30,
                ),
                SizedBox(height: 10),
                Text(
                  'እንኳን አደረሳችሁ!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'CITY GO ADDIS ከእርስዎ ጋር በዓላትን ያከብራል።',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Gregorian month selector
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: navy.withOpacity(0.08)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Text(
                      '${_monthName(calendarSelectedMonth)} $calendarSelectedYear',
                      style: const TextStyle(
                        color: navy,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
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
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: weekDays.map((day) {
                    return Expanded(
                      child: Center(
                        child: Text(
                          day,
                          style: const TextStyle(
                            color: blue,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: startingWeekday + daysInMonth,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 7,
                    crossAxisSpacing: 5,
                  ),
                  itemBuilder: (context, index) {
                    if (index < startingWeekday) {
                      return const SizedBox();
                    }

                    final int day = index - startingWeekday + 1;
                    final bool selected =
                        isCurrentMonth && today.day == day;

                    return Container(
                      decoration: BoxDecoration(
                        color: selected ? blue : bg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          '$day',
                          style: TextStyle(
                            color: selected ? Colors.white : navy,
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

          const SizedBox(height: 18),

          const Text(
            'IMPORTANT HOLIDAYS',
            style: TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 10),

          _holidayTile(
            'እንቁጣጣሽ',
            'Ethiopian New Year',
            Icons.celebration,
          ),
          _holidayTile(
            'መስቀል',
            'Meskel',
            Icons.local_fire_department,
          ),
          _holidayTile(
            'ገና',
            'Ethiopian Christmas',
            Icons.star,
          ),
          _holidayTile(
            'ጥምቀት',
            'Timkat',
            Icons.water_drop,
          ),
          _holidayTile(
            'ፋሲካ',
            'Ethiopian Easter',
            Icons.church,
          ),

          const SizedBox(height: 12),
          const Text(
            'ማስታወሻ፦ ይህ የቀን መቁጠሪያ የUI መሠረት ነው። '
            'ትክክለኛ የኢትዮጵያ ቀን ልወጣ፣ የኦርቶዶክስ ተንቀሳቃሽ '
            'በዓላት፣ የሂጅራ ጨረቃ ማረጋገጫ እና የአንድ ቀን ቀድሞ '
            'ማስታወሻ አሁን ከተረጋገጠ የበዓላት ዳታ ጋር አልተገናኙም።',
            style: TextStyle(
              color: Colors.black54,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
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

  Widget _holidayTile(
    String amharic,
    String english,
    IconData icon,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: navy.withOpacity(0.07)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: blue.withOpacity(0.10),
            child: Icon(icon, color: blue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  amharic,
                  style: const TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  english,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.calendar_month,
            color: blue,
          ),
        ],
      ),
    );
  }

  // =========================================================
  // HISTORY
  // =========================================================

  Widget historyPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'YOUR ACTIVITY',
            style: TextStyle(
              color: blue,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'የጉዞ ታሪክ',
            style: TextStyle(
              color: navy,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.route,
                  color: blue,
                  size: 38,
                ),
                const SizedBox(height: 10),
                Text(
                  tripStatus.isEmpty ? 'No trip activity yet' : tripStatus,
                  style: const TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  tripDetails.isEmpty
                      ? 'የጉዞ መረጃዎ እዚህ ይታያል።'
                      : tripDetails,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (tripStatus == 'Trip completed') ...[
            const Text(
              'RATE YOUR EXPERIENCE',
              style: TextStyle(
                color: navy,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 10),
            _ratingSection(
              'Passenger rating',
              passengerRating,
              (value) {
                setState(() => passengerRating = value);
              },
            ),
            const SizedBox(height: 12),
            _ratingSection(
              'Driver rating',
              driverRating,
              (value) {
                setState(() => driverRating = value);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reviewController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Write your review...',
                filled: true,
                fillColor: Colors.white,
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
                onPressed: () {
                  message('Review saved in this demo.');
                },
                icon: const Icon(Icons.send),
                label: const Text('SUBMIT REVIEW'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(14),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }


  Widget _ratingSection(
    String title,
    int rating,
    ValueChanged<int> onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(5, (index) {
              return IconButton(
                onPressed: () => onChanged(index + 1),
                icon: Icon(
                  index < rating ? Icons.star : Icons.star_border,
                  color: gold,
                  size: 30,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // SAFETY
  // =========================================================

  Widget safetyPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'SAFETY CENTER',
            style: TextStyle(
              color: blue,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'ደህንነትዎ ቅድሚያችን ነው',
            style: TextStyle(
              color: navy,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.shield_outlined,
                  color: blue,
                  size: 46,
                ),
                SizedBox(height: 10),
                Text(
                  'CITY GO ADDIS SAFETY',
                  style: TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'የጉዞ መረጃዎን ይጠብቁ። የጉዞ ዝርዝሮችን '
                  'ከሚያምኑት ሰው ጋር ያጋሩ።',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black54,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: shareTrip,
              icon: const Icon(Icons.share),
              label: const Text('SHARE TRIP DETAILS'),
              style: ElevatedButton.styleFrom(
                backgroundColor: blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(15),
              ),
            ),
          ),
          const SizedBox(height: 10),
SizedBox(
  width: double.infinity,
  child: ElevatedButton.icon(
    onPressed: () => showReport('Safety issue'),
    icon: const Icon(Icons.report_problem),
    label: const Text('REPORT A SAFETY ISSUE'),
    style: ElevatedButton.styleFrom(
      backgroundColor: gold,
      foregroundColor: navy,
      padding: const EdgeInsets.all(15),
    ),
  ),
),

          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: gold.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Text(
              'አስፈላጊ፦ SOS እና ሪፖርት አሁን የማሳያ መሠረት '
              'ብቻ ናቸው። ከፖሊስ፣ ከአምቡላንስ ወይም ከአደጋ '
              'ጊዜ አገልግሎት ጋር አልተገናኙም።',
              style: TextStyle(
                color: navy,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // PROFILE
  // =========================================================

  

Widget profilePage() {
  return SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'MY ACCOUNT',
          style: TextStyle(
            color: blue,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'የእኔ መለያ',
          style: TextStyle(
            color: navy,
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              const CircleAvatar(
                radius: 38,
                backgroundColor: bg,
                child: Icon(
                  Icons.person,
                  color: navy,
                  size: 42,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'CITY GO ADDIS USER',
                style: TextStyle(
                  color: navy,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                isDriver ? 'Driver mode' : 'Passenger mode',
                style: const TextStyle(color: Colors.black54),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        _profileOption(
          Icons.phone_android,
          'Phone number verification',
          'ስልክ ቁጥርና Demo OTP ያስገቡ',
        ),
        _profileOption(
          Icons.verified_user,
          'Fayda identity verification',
          'ስምና የFayda መረጃ ያስገቡ',
        ),
        _profileOption(
          Icons.email_outlined,
          'Email verification',
          'ኢሜይልና Demo ኮድ ያስገቡ',
        ),
        _profileOption(
          Icons.drive_eta,
          'Driver licence',
          'የመንጃ ፈቃድ መረጃ ያስገቡ',
        ),
        _profileOption(
          Icons.directions_car,
          'Vehicle information',
          'የተሽከርካሪ መረጃ ያስገቡ',
        ),

        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: gold.withOpacity(0.13),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Text(
            'ማስታወሻ፦ ይህ የDemo መረጃ ማስገቢያ ነው። '
            'እውነተኛ OTP፣ Fayda እና ኢሜይል ማረጋገጫ '
            'ከBackend ጋር እስኪገናኝ ድረስ አይሰሩም። '
            'እውነተኛ የFayda ቁጥር ወይም OTP አታስገቡ።',
            style: TextStyle(
              color: navy,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _profileOption(
  IconData icon,
  String title,
  String subtitle,
) {
  final hasData = profileDrafts.keys.any(
    (key) => key.startsWith('$title|'),
  );

  return Container(
    margin: const EdgeInsets.only(bottom: 10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: hasData ? green : navy.withOpacity(0.08),
      ),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => _openProfileForm(title),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: blue.withOpacity(0.10),
              child: Icon(icon, color: blue),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: navy,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    hasData ? 'Demo information entered' : subtitle,
                    style: TextStyle(
                      color: hasData ? green : Colors.black54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: blue,
            ),
          ],
        ),
      ),
    ),
  );
}


Future<void> _openProfileForm(String title) async {
  List<String> fields = [];

  if (title == 'Phone number verification') {
    fields = ['Phone number', 'Demo OTP code'];
  } else if (title == 'Email verification') {
    fields = ['Email address', 'Demo email code'];
  } else if (title == 'Fayda identity verification') {
    fields = ['Full legal name', 'Fayda number (test only)'];
  } else if (title == 'Driver licence') {
    fields = ['Licence number (test only)', 'Licence expiry date'];
  } else if (title == 'Vehicle information') {
    fields = [
      'Vehicle type',
      'Plate number (test only)',
      'Vehicle ownership',
    ];
  }

  final controllers = fields.map((field) {
    return TextEditingController(
      text: profileDrafts['$title|$field'] ?? '',
    );
  }).toList();

  final saved = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(fields.length, (index) {
              final field = fields[index];

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextField(
                  controller: controllers[index],
                  keyboardType: field.contains('Email')
                      ? TextInputType.emailAddress
                      : field.contains('Phone')
                          ? TextInputType.phone
                          : TextInputType.text,
                  decoration: InputDecoration(
                    labelText: field,
                    prefixIcon: Icon(
                      field.contains('Email')
                          ? Icons.email
                          : field.contains('Phone')
                              ? Icons.phone
                              : Icons.edit,
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () {
              final empty = controllers.any(
                (controller) => controller.text.trim().isEmpty,
              );

              if (empty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('ሁሉንም መረጃ ያስገቡ።'),
                  ),
                );
                return;
              }

              Navigator.pop(dialogContext, true);
            },
            child: const Text('SAVE DEMO'),
          ),
        ],
      );
    },
  );

  if (saved == true && mounted) {
    setState(() {
      for (int i = 0; i < fields.length; i++) {
        profileDrafts['$title|${fields[i]}'] =
            controllers[i].text.trim();
      }
    });

    message('የDemo መረጃው በዚህ ክፍለ ጊዜ ተቀምጧል።');
  }

  for (final controller in controllers) {
    controller.dispose();
  }
}

  // =========================================================
  // REPORT BUTTONS
  // =========================================================

  Widget reportButtons() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _reportChip('Unsafe driving'),
        _reportChip('Late arrival'),
        _reportChip('Wrong fare'),
        _reportChip('Harassment'),
        _reportChip('Other issue'),
      ],
    );
  }

    Widget _reportChip(String title) {
    return ActionChip(
      label: Text(title),
      avatar: const Icon(
        Icons.flag_outlined,
        size: 17,
      ),
      onPressed: () {
        message('$title report selected.');
      },
    );
  }
}


  // =========================================================
  // PART 4/4 — PROJECT STATUS & FINAL REQUIREMENTS CHECKLIST
  // =========================================================

  Widget projectStatusPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CITY GO ADDIS',
            style: TextStyle(
              color: blue,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'የፕሮጀክት ሁኔታ',
            style: TextStyle(
              color: navy,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'የተስማማንባቸውን መስፈርቶች እንዳንረሳ የሚረዳ '
            'የሥራ ማረጋገጫ ዝርዝር።',
            style: TextStyle(
              color: Colors.black54,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),

          _statusGroup(
            'UI FOUNDATION',
            'የUI መሠረት',
            blue,
            [
              'Premium navy / teal / coral / ivory design',
              'Passenger and Driver mode',
              'Home, Calendar, History, Safety, Profile',
              'Taxi-like ride, Minibus and shared transport',
              'Cargo transport categories',
              'Machinery marketplace categories',
              'Heavy Truck marketplace categories',
              'Fare display and 5% commission calculation',
              'Trip PIN and local trip status demo',
              'Profile and Safety UI foundation',
            ],
          ),

          const SizedBox(height: 14),

          _statusGroup(
            'BACKEND PENDING',
            'ከBackend ጋር የሚቀሩ ሥራዎች',
            gold,
            [
              'Firebase Authentication and Firestore',
              'Firebase Storage and security rules',
              'Phone OTP verification',
              'Fayda identity verification',
              'Email verification',
              'Driver licence verification',
              'GPS and live location',
              'Driver matching within 5 km',
              'Real ride offers and acceptance',
              'Real payment and commission settlement',
              'Push notifications and Amharic voice alerts',
              'Private phone and location access rules',
              'Owner dashboard and analytics',
            ],
          ),

          const SizedBox(height: 14),

          _statusGroup(
            'NOT YET VERIFIED',
            'ገና ያልተረጋገጡ ሥራዎች',
            gold,
            [
              'Accurate Ethiopian calendar conversion',
              'Orthodox fixed and movable holiday dates',
              'Hijri calendar and moon-sighting adjustment',
              'One-day-before holiday reminders',
              'Official Addis 109 service locations',
              'Machinery listing video upload and playback',
              'One-minute video duration validation',
              'Selected Addis Ababa corridor background image',
              'Advance booking limited to four days',
              'Full Amharic and English language selector',
              'Full Flutter build and device testing',
            ],
          ),

          const SizedBox(height: 14),

          _statusGroup(
            'FINAL TESTING',
            'የመጨረሻ ሙከራ',
            blue,
            [
              'Check all five navigation destinations',
              'Check every service category and item',
              'Check passenger and driver switching',
              'Check trip request, PIN and completion',
              'Check fare and 5% commission calculation',
              'Check calendar and holiday display',
              'Check History, Safety and Profile',
              'Check Android screen layout',
              'Run Flutter build and fix all errors',
              'Verify backend integrations before release',
            ],
          ),

          const SizedBox(height: 16),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PRODUCTION STATUS',
                  style: TextStyle(
                    color: gold,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'NOT YET PRODUCTION READY',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'የBackend ግንኙነቶች፣ የደህንነት ማረጋገጫዎች፣ '
                  'የቀን መቁጠሪያ ዳታ እና ሙሉ የመሣሪያ ሙከራ '
                  'እስኪጠናቀቁ ድረስ ምርቱ ተጠናቋል ብለን አንጠራውም።',
                  style: TextStyle(
                    color: Colors.white70,
                    height: 1.5,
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

  Widget _statusGroup(
    String title,
    String subtitle,
    Color accent,
    List<String> tasks,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      margin: const EdgeInsets.only(bottom: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: navy.withOpacity(0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 34,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: accent,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: navy,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...tasks.map(
            (task) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.pending_outlined,
                    color: accent,
                    size: 18,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      task,
                      style: const TextStyle(
                        color: navy,
                        fontSize: 12,
                        height: 1.4,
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

