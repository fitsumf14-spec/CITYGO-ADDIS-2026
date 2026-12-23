
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const CityGoAddis());

const navy = Color(0xFF14213D);
const blue = Color(0xFF16A6A1);
const gold = Color(0xFFFF7657);
const bg = Color(0xFFF7F4ED);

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
        colorScheme: ColorScheme.fromSeed(seedColor: blue),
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
  bool isDriver = false;
  bool isOnline = false;
  int tab = 0;
  String? activeService;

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

  @override
  void dispose() {
    pickup.dispose();
    destination.dispose();
    fareController.dispose();
    pinController.dispose();
    super.dispose();
  }

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  void requestRide() {
    if (pickup.text.trim().isEmpty ||
        destination.text.trim().isEmpty) {
      message('የመነሻና መድረሻ ቦታ ያስገቡ።');
      return;
    }

    setState(() {
      fare = double.tryParse(fareController.text) ?? 200;
      tripPin = (1000 + Random().nextInt(9000)).toString();
      tripStatus = 'Ride requested';
      tripActive = true;
      tripStarted = false;

      tripDetails =
          'CITY GO ADDIS Trip\n'
          'Pickup: ${pickup.text}\n'
          'Destination: ${destination.text}\n'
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

    message('የጉዞ መረጃ ተቀድቷል። ለቤተሰብዎ ይላኩ።');
  }

  void showReport(String type) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(type),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'ዝርዝር መረጃ ያስገቡ...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              controller.dispose();
              Navigator.pop(context);
            },
            child: const Text('ተወው'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isEmpty) return;

              Navigator.pop(context);
              message('$type ሪፖርት ተመዝግቧል።');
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
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CITY GO ADDIS 🚕',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
            Text(
              'ADDIS ABABA • ETHIOPIA',
              style: TextStyle(fontSize: 10, color: gold),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => message('ማሳወቂያዎች'),
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
      body: tab == 0
          ? (activeService != null
              ? serviceMarketplacePage(activeService!)
              : (isDriver ? driverPage() : passengerPage()))
          : tab == 1
              ? calendarPage()
              : tab == 2
                  ? historyPage()
                  : tab == 3
                      ? const Center(
                          child: Text('Safety — በቅርቡ'),
                        )
                      : profilePage(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (value) {
          setState(() {
            tab = value;
            activeService = null;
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
              colors: [navy, blue],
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
        const SizedBox(height: 20),
        const Text(
          'ሲቲጎ መጥራት',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            children: [
              TextField(
                controller: pickup,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.my_location, color: blue),
                  labelText: 'የመነሻ ቦታ',
                  hintText: 'ለምሳሌ: Bole',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: destination,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.location_on, color: Colors.red),
                  labelText: 'መድረሻ',
                  hintText: 'ለምሳሌ: Piazza',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: fareController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.payments, color: gold),
                  labelText: 'የሚያቀርቡት ዋጋ (ETB)',
                  border: OutlineInputBorder(),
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
                  style: ElevatedButton.styleFrom(
                    backgroundColor: blue,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: requestRide,
                  icon: const Icon(Icons.local_taxi),
                  label: const Text(
                    'ሹፌር ፈልግ',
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
        const SizedBox(height: 18),
        if (tripPin.isNotEmpty) tripSecurityCard(),
        const SizedBox(height: 18),
        const Text(
          'የአገልግሎት አይነቶች',
          style: TextStyle(
            color: navy,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            serviceCard(Icons.local_taxi, 'Taxi'),
            serviceCard(Icons.airport_shuttle, 'Minibus'),
            serviceCard(Icons.inventory_2, 'Cargo'),
            serviceCard(Icons.construction, 'Machinery'),
            serviceCard(Icons.local_shipping, 'Heavy Trucks'),
            serviceCard(Icons.directions_car, 'Light Vehicles'),
          ],
        ),
        const SizedBox(height: 20),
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
          Text(label),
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
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: gold, width: 1.5),
      ),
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
          const Text(
            'ጉዞው ከመጀመሩ በፊት PIN ለሹፌሩ ያሳዩ።',
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: shareTrip,
            icon: const Icon(Icons.share),
            label: const Text('የጉዞ መረጃ አጋራ'),
          ),
        ],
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
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: navy,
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
                const SizedBox(height: 12),
                TextField(
                  controller: pinController,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  decoration: const InputDecoration(
                    labelText: 'የተሳፋሪውን PIN ያስገቡ',
                    border: OutlineInputBorder(),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: verifyPin,
                  icon: const Icon(Icons.verified),
                  label: const Text('PIN አረጋግጥ እና ጉዞ ጀምር'),
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: completeTrip,
                  icon: const Icon(Icons.flag),
                  label: const Text('ጉዞ ጨርስ'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        driverOption(Icons.map, 'GPS እና ካርታ'),
        driverOption(Icons.account_balance_wallet, 'ገቢዎች'),
        driverOption(Icons.star, 'የደንበኛ ደረጃ'),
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

  Widget roleButton(String title, bool active, VoidCallback action) {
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

  Widget serviceCard(IconData icon, String title) {
    return SizedBox(
      width: (MediaQuery.of(context).size.width - 44) / 2,
      child: InkWell(
        onTap: () {
          setState(() {
            activeService = title;
          });
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: activeService == title ? blue : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: blue, size: 30),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  color: navy,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget serviceMarketplacePage(String service) {
    final categories = service == 'Machinery'
        ? [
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
          ]
        : service == 'Heavy Trucks'
            ? [
                'Tipper / Dump Truck',
                'Flatbed',
                'Trailer',
                'Container Truck',
                'Fuel Tanker',
                'Concrete Mixer',
                'Lowbed',
                'Refrigerated Truck',
              ]
            : [
                'Sedan',
                'SUV',
                '4x4',
                'Pickup',
                'Van',
                'Minibus',
              ];

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () {
                setState(() => activeService = null);
              },
              icon: const Icon(Icons.arrow_back),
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
        ...categories.map(
          (name) => Card(
            color: Colors.white,
            child: ListTile(
              leading: const Icon(Icons.directions_car, color: blue),
              title: Text(name),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => message('$name - በቅርቡ'),
            ),
          ),
        ),
      ],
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
        onTap: action ?? () => message('$title - በቅርቡ'),
      ),
    );
  }

  Widget profilePage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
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
        driverOption(Icons.phone, 'ስልክ ቁጥር'),
        driverOption(Icons.verified_user, 'Fayda ማረጋገጫ'),
        driverOption(Icons.directions_car, 'የመኪና መረጃ'),
        driverOption(Icons.settings, 'Settings'),
      ],
    );
  }

  Widget historyPage() {
    return Center(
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
          Text(tripStatus),
          if (tripDetails.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(tripDetails),
            ),
        ],
      ),
    );
  }

  Widget calendarPage() {
    final today = DateTime.now();
    final ethToday = _toEthiopian(today);

    final months = [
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

    return StatefulBuilder(
      builder: (context, setCalendarState) {
        int selectedMonth =
            calendarSelectedMonth ?? ethToday[1];
        int selectedYear =
            calendarSelectedYear ?? ethToday[0];

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Icon(
                Icons.calendar_month,
                size: 55,
                color: blue,
              ),
              const SizedBox(height: 8),
              const Text(
                'የኢትዮጵያ ቀን መቁጠሪያ',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'ዛሬ፦ ${months[ethToday[1] - 1]} ${ethToday[2]}, ${ethToday[0]}',
                style: const TextStyle(
                  fontSize: 19,
                  color: blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Gregorian: ${today.year}-${today.month}-${today.day}',
                style: const TextStyle(color: navy),
              ),
              const SizedBox(height: 20),
              DropdownButton<int>(
                value: selectedMonth,
                isExpanded: true,
                items: List.generate(
                  13,
                  (i) => DropdownMenuItem(
                    value: i + 1,
                    child: Text(months[i]),
                  ),
                ),
                onChanged: (value) {
                  if (value != null) {
                    setCalendarState(() {
                      calendarSelectedMonth = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 12),
              Text(
                'የ${months[selectedMonth - 1]} ወር',
                style: const TextStyle(
                  fontSize: 20,
                  color: navy,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(
                  selectedMonth == 13
                      ? (_isEthiopianLeap(selectedYear) ? 6 : 5)
                      : 30,
                  (i) => Container(
                    width: 42,
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selectedMonth == ethToday[1] &&
                              selectedYear == ethToday[0] &&
                              i + 1 == ethToday[2]
                          ? blue
                          : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: blue),
                    ),
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        color: selectedMonth == ethToday[1] &&
                                selectedYear == ethToday[0] &&
                                i + 1 == ethToday[2]
                            ? Colors.white
                            : navy,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'በዓላትና ቀጠሮዎች በቀጣይ ይጨመራሉ።',
                style: TextStyle(color: navy),
              ),
            ],
          ),
        );
      },
    );
  }

  int _gregorianToJdn(DateTime date) {
    final a = (14 - date.month) ~/ 12;
    final y = date.year + 4800 - a;
    final m = date.month + 12 * a - 3;

    return date.day +
        (153 * m + 2) ~/ 5 +
        365 * y +
        y ~/ 4 -
        y ~/ 100 +
        y ~/ 400 -
        32045;
  }

  bool _isEthiopianLeap(int year) {
    return year % 4 == 3;
  }

  List<int> _toEthiopian(DateTime date) {
    final day = DateTime.utc(
      date.year,
      date.month,
      date.day,
    );

    int year = date.year - 8;

    DateTime newYear = DateTime.utc(
      year + 8,
      9,
      _isGregorianLeap(year + 8) ? 12 : 11,
    );

    if (day.isBefore(newYear)) {
      year--;
      newYear = DateTime.utc(
        year + 8,
        9,
        _isGregorianLeap(year + 8) ? 12 : 11,
      );
    }

    final difference = day.difference(newYear).inDays;
    final month = difference ~/ 30 + 1;
    final dayOfMonth = difference % 30 + 1;

    return [year, month, dayOfMonth];
  }

  bool _isGregorianLeap(int year) {
    return year % 400 == 0 ||
        (year % 4 == 0 && year % 100 != 0);
  }
}
