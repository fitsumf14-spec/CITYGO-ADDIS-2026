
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




    }

  Widget driverPage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        roleSelector(),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [navy, blue],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'የሹፌር መቆጣጠሪያ',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                isOnline ? 'ONLINE 🟢' : 'OFFLINE ⚪',
                style: const TextStyle(
                  color: gold,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: gold,
                    foregroundColor: navy,
                    padding: const EdgeInsets.all(15),
                  ),
                  onPressed: () {
                    setState(() => isOnline = !isOnline);
                    message(
                      isOnline
                          ? 'አሁን ONLINE ነዎት።'
                          : 'አሁን OFFLINE ነዎት።',
                    );
                  },
                  child: Text(isOnline ? 'OFFLINE ሁን' : 'ONLINE ሁን'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'የጉዞ ጥያቄና PIN ማረጋገጫ',
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
        const SizedBox(height: 10),
        Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ሁኔታ: $tripStatus'),
                const SizedBox(height: 8),
                Text('የመነሻ ቦታ: ${pickup.text}'),
                Text('መድረሻ: ${destination.text}'),
                Text('የጉዞ ዋጋ: ${fare.toStringAsFixed(2)} ETB'),
                const SizedBox(height: 12),
                TextField(
                  controller: pinController,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  decoration: const InputDecoration(
                    labelText: 'የተሳፋሪውን PIN ያስገቡ',
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: verifyPin,
                    icon: const Icon(Icons.verified),
                    label: const Text('PIN አረጋግጥ እና ጉዞ ጀምር'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: completeTrip,
                    icon: const Icon(Icons.flag),
                    label: const Text('ጉዞ ጨርስ'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        driverOption(
          Icons.map_outlined,
          'GPS እና ካርታ',
          action: () => message(
            'GPS ለመጠቀም የካርታ እና Location ግንኙነት ያስፈልጋል።',
          ),
        ),
        driverOption(
          Icons.account_balance_wallet,
          'ገቢዎች',
          action: () => showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('የሹፌር ገቢ'),
              content: Text(
                'የጉዞ ዋጋ: ${fare.toStringAsFixed(2)} ETB\n'
                'የአፕ ኮሚሽን (5%): '
                '${commission.toStringAsFixed(2)} ETB\n'
                'ለሹፌሩ: ${driverReceives.toStringAsFixed(2)} ETB',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('ዝጋ'),
                ),
              ],
            ),
          ),
        ),
        driverOption(
          Icons.star_outline,
          'የደንበኛ ደረጃ',
          action: () => showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('የደንበኛ ደረጃ'),
              content: const Text(
                'የደረጃ መረጃ ለማሳየት የደረጃ ስርዓት እና Database ግንኙነት ያስፈልጋል።',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('ዝጋ'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'የአፕ ኮሚሽን: 5%',
          style: TextStyle(
            color: blue,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        reportButtons(),
      ],
    );
  }

  Widget reportButtons() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        const Text(
          'እገዛና ደህንነት',
          style: TextStyle(
            color: navy,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        driverOption(
          Icons.inventory_2_outlined,
          'የጠፋ እቃ ሪፖርት',
          action: () => showReport('የጠፋ እቃ'),
        ),
        driverOption(
          Icons.report_problem_outlined,
          'ቅሬታ አቅርብ',
          action: () => showReport('ቅሬታ'),
        ),
      ],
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
          Expanded(
            child: roleButton('ተሳፋሪ', !isDriver, () {
              setState(() => isDriver = false);
            }),
          ),
          Expanded(
            child: roleButton('ሹፌር', isDriver, () {
              setState(() => isDriver = true);
            }),
          ),
        ],
      ),
    );
  }

  Widget roleButton(
    String title,
    bool active,
    VoidCallback action,
  ) {
    return ElevatedButton(
      onPressed: action,
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: active ? blue : Colors.white,
        foregroundColor: active ? Colors.white : navy,
      ),
      child: Text(title),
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
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const Text(
          'የሚፈልጉትን አይነት ይምረጡ',
          style: TextStyle(color: navy, fontSize: 16),
        ),
        const SizedBox(height: 12),
        ...items.map(
          (name) => Card(
            color: Colors.white,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: bg,
                child: Icon(
                  itemIcons[name] ?? Icons.category,
                  color: blue,
                ),
              ),
              title: Text(
                name,
                style: const TextStyle(
                  color: navy,
                  fontWeight: FontWeight.w600,
                ),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: blue,
              ),
              onTap: () => openItem(name),
            ),
          ),
        ),
      ],
    );
  }

  Widget itemRequestPage(String item) {
    return ListView(
      padding: const EdgeInsets.all(18),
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
        Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: bg,
                  child: Icon(
                    itemIcons[item] ?? Icons.category,
                    size: 46,
                    color: blue,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  item,
                  style: const TextStyle(
                    color: navy,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: pickup,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.my_location),
                    labelText: 'የመነሻ ቦታ',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: destination,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.location_on),
                    labelText: 'መድረሻ',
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
                const SizedBox(height: 14),
                fareBreakdown(),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: requestRide,
                    icon: const Icon(Icons.send),
                    label: const Text('የአገልግሎት ጥያቄ ላክ'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        videoAdvertisementSlot(),
      ],
    );
  }

  Widget videoAdvertisementSlot() {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'የአንድ ደቂቃ ማስታወቂያ',
              style: TextStyle(
                color: navy,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                color: navy,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.play_circle_outline,
                    color: gold,
                    size: 55,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'VIDEO ADVERTISEMENT SLOT',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '60 seconds',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: const InputDecoration(
                labelText: 'የቪዲዮ URL (Demo)',
                hintText: 'https://example.com/video.mp4',
                prefixIcon: Icon(Icons.link),
              ),
              onChanged: (value) {
                videoUrl = value.trim();
              },
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  if (videoUrl == null || videoUrl!.isEmpty) {
                    message('የቪዲዮ URL ያስገቡ።');
                    return;
                  }
                  message(
                    'የቪዲዮ አገናኙ በDemo ተይዟል። እውነተኛ ማጫወቻ ገና አልተገናኘም።',
                  );
                },
                icon: const Icon(Icons.save_outlined),
                label: const Text('አገናኙን አስቀምጥ'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget driverOption(
    IconData icon,
    String title, {
    VoidCallback? action,
  }) {
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: Icon(icon, color: blue),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: action ?? () => message('$title አልተገናኘም።'),
      ),
    );
  }

  Widget safetyPage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Icon(
          Icons.health_and_safety,
          color: blue,
          size: 60,
        ),
        const SizedBox(height: 12),
        const Text(
          'ደህንነትና እገዛ',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: navy,
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 18),
        driverOption(
          Icons.share_location,
          'የጉዞ መረጃ አጋራ',
          action: shareTrip,
        ),
        driverOption(
          Icons.report_problem_outlined,
          'የደህንነት ሪፖርት',
          action: () => showReport('የደህንነት ሪፖርት'),
        ),
        const SizedBox(height: 12),
        const Text(
          'SOS ሪፖርት በዚህ Demo ውስጥ ብቻ ይታያል፤ '
          'እውነተኛ የአደጋ ጥሪ አያደርግም።',
          style: TextStyle(color: navy),
        ),
      ],
    );
  }

  Widget profilePage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const SizedBox(height: 20),
        const CircleAvatar(
          radius: 48,
          backgroundColor: navy,
          child: Icon(Icons.person, color: gold, size: 55),
        ),
        const SizedBox(height: 14),
        const Center(
          child: Text(
            'CITY GO ADDIS Profile',
            style: TextStyle(
              color: navy,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 20),
        driverOption(
          Icons.phone,
          'ስልክ ቁጥር',
          action: () => showReport('ስልክ ቁጥር ማስገቢያ'),
        ),
        driverOption(
          Icons.verified_user,
          'Fayda ማረጋገጫ',
          action: () => message(
            'Fayda ማረጋገጫ ከBackend ጋር ገና አልተገናኘም።',
          ),
        ),
        driverOption(
          Icons.directions_car,
          'የመኪና መረጃ',
          action: () => showReport('የመኪና መረጃ'),
        ),
        driverOption(
          Icons.settings,
          'Settings',
          action: () => showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Settings'),
              content: const Text(
                'የቋንቋ፣ የማሳወቂያ እና የመለያ ቅንብሮች በቀጣይ ይጨመራሉ።',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('ዝጋ'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget historyPage() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.history, size: 65, color: blue),
            const SizedBox(height: 12),
            const Text(
              'የጉዞ ታሪክ',
              style: TextStyle(
                fontSize: 23,
                color: navy,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              tripStatus,
              style: const TextStyle(
                color: blue,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (tripDetails.isNotEmpty)
              Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: Text(tripDetails),
                  ),
                ),
              )
            else
              const Text('እስካሁን የተመዘገበ ጉዞ የለም።'),
          ],
        ),
      ),
    );
  }

  Widget calendarPage() {
    final today = DateTime.now();
    final ethToday = _toEthiopian(today);

    const months = [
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

    final selectedMonth = calendarSelectedMonth ?? ethToday[1];
    final selectedYear = calendarSelectedYear ?? ethToday[0];

    final daysInMonth = selectedMonth == 13
        ? (_isEthiopianLeap(selectedYear) ? 6 : 5)
        : 30;

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Icon(
          Icons.calendar_month,
          size: 55,
          color: blue,
        ),
        const SizedBox(height: 8),
        const Text(
          'የኢትዮጵያ ቀን መቁጠሪያ',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'ዛሬ፦ ${months[ethToday[1] - 1]} ${ethToday[2]}, ${ethToday[0]}',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 19,
            color: blue,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Gregorian: ${today.year}-${today.month}-${today.day}',
          textAlign: TextAlign.center,
          style: const TextStyle(color: navy),
        ),
        const SizedBox(height: 20),
        DropdownButtonFormField<int>(
          value: selectedMonth,
          decoration: const InputDecoration(
            labelText: 'ወር ይምረጡ',
          ),
          items: List.generate(
            13,
            (index) => DropdownMenuItem(
              value: index + 1,
              child: Text(months[index]),
            ),
          ),
          onChanged: (value) {
            if (value != null) {
              setState(() {
                calendarSelectedMonth = value;
              });
            }
          },
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            IconButton(
              onPressed: () {
                setState(() {
                  calendarSelectedYear = selectedYear - 1;
                });
              },
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                '$selectedYear ዓ.ም.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: navy,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            IconButton(
              onPressed: () {
                setState(() {
                  calendarSelectedYear = selectedYear + 1;
                });
              },
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'የ${months[selectedMonth - 1]} ወር',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 19,
            color: navy,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: List.generate(
            daysInMonth,
            (index) {
              final dayNumber = index + 1;
              final isToday =
                  selectedMonth == ethToday[1] &&
                  selectedYear == ethToday[0] &&
                  dayNumber == ethToday[2];

              return Container(
                width: 43,
                height: 43,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isToday ? blue : Colors.white,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: isToday ? gold : blue,
                    width: isToday ? 2 : 1,
                  ),
                ),
                child: Text(
                  '$dayNumber',
                  style: TextStyle(
                    color: isToday ? Colors.white : navy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
        const Card(
          color: Colors.white,
          child: Padding(
            padding: EdgeInsets.all(14),
            child: Text(
              'በዓላትና ቀጠሮዎች በቀጣይ ይጨመራሉ።',
              textAlign: TextAlign.center,
              style: TextStyle(color: navy),
            ),
          ),
        ),
      ],
    );
  }

  bool _isEthiopianLeap(int year) {
    return year % 4 == 3;
  }

  bool _isGregorianLeap(int year) {
    return year % 400 == 0 ||
        (year % 4 == 0 && year % 100 != 0);
  }

  List<int> _toEthiopian(DateTime date) {
    final day = DateTime.utc(
      date.year,
      date.month,
      date.day,
    );

    int year = date.year - 7;

    DateTime newYear = DateTime.utc(
      year + 7,
      9,
      _isGregorianLeap(year + 7) ? 12 : 11,
    );

    if (day.isBefore(newYear)) {
      year--;
      newYear = DateTime.utc(
        year + 7,
        9,
        _isGregorianLeap(year + 7) ? 12 : 11,
      );
    }

    final difference = day.difference(newYear).inDays;
    final month = difference ~/ 30 + 1;
    final dayOfMonth = difference % 30 + 1;

    return [year, month, dayOfMonth];
  }
}
፣