
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// ------------------------------------------------------------
// CITY GO ADDIS — APP COLORS
// ------------------------------------------------------------

const Color navy = Color(0xFF082B70);
const Color blue = Color(0xFF063B91);
const Color brightBlue = Color(0xFF0864E8);
const Color teal = brightBlue;
const Color gold = Color(0xFFFFC928);
const Color coral = Color(0xFFE92732);
const Color bg = Color(0xFFF2F4F8);
const Color green = Color(0xFF159447);

// ------------------------------------------------------------
// CITY GO ADDIS FIREBASE SERVICES
// ------------------------------------------------------------

class CityGoFirebase {
  static final FirebaseAuth auth = FirebaseAuth.instance;
  static final FirebaseFirestore db = FirebaseFirestore.instance;

  static User? get currentUser => auth.currentUser;

  // Anonymous sign-in for initial testing.
  static Future<UserCredential> signInAnonymously() async {
    return await auth.signInAnonymously();
  }

  // Create a ride request.
  static Future<String> createRide({
    required String pickup,
    required String destination,
    required double fare,
  }) async {
    final user = auth.currentUser;

    if (user == null) {
      throw Exception('User is not signed in');
    }

    final ride = await db.collection('rides').add({
      'passengerUid': user.uid,
      'pickup': pickup,
      'destination': destination,
      'fare': fare,
      'commission': fare * 0.05,
      'driverReceives': fare * 0.95,
      'status': 'requested',
      'createdAt': FieldValue.serverTimestamp(),
    });

    return ride.id;
  }

  // Listen to ride status updates.
  static Stream<DocumentSnapshot<Map<String, dynamic>>> watchRide(
    String rideId,
  ) {
    return db.collection('rides').doc(rideId).snapshots();
  }

  // Driver accepts a ride.
  static Future<void> acceptRide(String rideId) async {
    final user = auth.currentUser;

    if (user == null) {
      throw Exception('Driver is not signed in');
    }

    await db.collection('rides').doc(rideId).update({
      'driverUid': user.uid,
      'status': 'accepted',
      'acceptedAt': FieldValue.serverTimestamp(),
    });
  }
}

// ------------------------------------------------------------
// MAIN
// ------------------------------------------------------------

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyA6mqTtfJdkywh6dDtaCwEFYaV6wvQdeY4',
      appId: '1:712963456401:web:3c92da973cd5fac4ddae30',
      messagingSenderId: '712963456401',
      projectId: 'city-go-addis-new',
      authDomain: 'city-go-addis-new.firebaseapp.com',
      storageBucket: 'city-go-addis-new.firebasestorage.app',
    ),
  );

  try {
    if (FirebaseAuth.instance.currentUser == null) {
      await FirebaseAuth.instance.signInAnonymously();
    }
  } catch (e) {
    debugPrint('Firebase sign-in error: $e');
  }

  runApp(const CityGoAddisApp());
}

// ------------------------------------------------------------
// APP ROOT
// ------------------------------------------------------------

class CityGoAddisApp extends StatelessWidget {
  const CityGoAddisApp({super.key});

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
          secondary: brightBlue,
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),
      ),

      // Direct Home launch — no separate Welcome page.
      home: const CityGoHomeEntry(),
    );
  }
}

// ------------------------------------------------------------
// CITY GO ADDIS — MAIN HOME PAGE
// ------------------------------------------------------------

class CityGoHomeEntry extends StatefulWidget {
  const CityGoHomeEntry({super.key});

  @override
  State<CityGoHomeEntry> createState() => _CityGoHomeEntryState();
}

class _CityGoHomeEntryState extends State<CityGoHomeEntry> {
  int selectedTab = 0;

  String pickupLocation = '';
  String destinationLocation = '';

  void openPage(Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  void openRideBooking() {
    openPage(const CityGoRidePage());
  }

  void openService(String service) {
    openPage(CityGoServiceCategoryPage(service: service));
  }

  Future<void> chooseLocation({required bool isPickup}) async {
    final controller = TextEditingController(
      text: isPickup ? pickupLocation : destinationLocation,
    );

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            isPickup
                ? 'የመነሻ ቦታ ይምረጡ'
                : 'የመድረሻ ቦታ ይምረጡ',
          ),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: 'የቦታውን ስም ያስገቡ',
              prefixIcon: Icon(Icons.location_on),
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  controller.text.trim(),
                );
              },
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (!mounted || result == null || result.isEmpty) return;

    setState(() {
      if (isPickup) {
        pickupLocation = result;
      } else {
        destinationLocation = result;
      }
    });
  }

  Widget locationSelector({
    required String title,
    required String value,
    required VoidCallback onTap,
    required IconData icon,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 16,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: navy.withValues(alpha: 0.15),
            ),
            boxShadow: [
              BoxShadow(
                color: navy.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(icon, color: brightBlue, size: 25),
              const SizedBox(width: 13),
              Expanded(
                child: Text(
                  value.isEmpty ? title : value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: value.isEmpty ? Colors.black54 : navy,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: navy,
                size: 25,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // HOME HEADER - NO BACKGROUND PHOTO
  Widget homeHero() {
    return Container(
      width: double.infinity,
      height: 300,
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: navy,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: gold,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.20),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Addis Ababa city, yellow taxi and blue-striped minibus.
          Image.asset(
            'assets/images/addis_modern.png',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: navy,
                alignment: Alignment.center,
                child: const Icon(
                  Icons.directions_car,
                  color: gold,
                  size: 65,
                ),
              );
            },
          ),

          // Subtle overlay for better text visibility.
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  navy.withValues(alpha: 0.12),
                  Colors.transparent,
                  navy.withValues(alpha: 0.20),
                ],
              ),
            ),
          ),

          // Premium CITY GO ADDIS header.
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Row(
              children: [
                Container(
                  height: 43,
                  width: 43,
                  decoration: BoxDecoration(
                    color: gold,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.directions_car,
                    color: navy,
                    size: 27,
                  ),
                ),
                const SizedBox(width: 9),
                const Expanded(
                  child: Text(
                    'CITY GO ADDIS',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                      shadows: [
                        Shadow(
                          color: navy,
                          blurRadius: 5,
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: navy.withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: gold),
                  ),
                  child: const Text(
                    'አማርኛ | EN',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Location badge.
          Positioned(
            left: 14,
            bottom: 62,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: gold,
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Text(
                'ADDIS ABABA • ETHIOPIA',
                style: TextStyle(
                  color: navy,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.7,
                ),
              ),
            ),
          ),

          // Welcome message.
          Positioned(
            left: 15,
            bottom: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ሰላም! ወደ CITY GO ADDIS',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    shadows: [
                      Shadow(
                        color: navy,
                        blurRadius: 5,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Your city. Your journey.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    fontStyle: FontStyle.italic,
                    shadows: [
                      Shadow(
                        color: navy,
                        blurRadius: 5,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget homeServiceCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    String imagePath = '';
    final serviceName = title.toLowerCase();

    if (serviceName.contains('machinery')) {
      imagePath = 'assets/images/excavator.jpg';
    } else if (serviceName.contains('heavy')) {
      imagePath = 'assets/images/tipper_truck.jpg';
    } else if (serviceName.contains('cargo')) {
      imagePath = 'assets/images/small_cargo.jpg';
    } else if (serviceName.contains('minibus')) {
      imagePath = 'assets/images/minibus.jpg';
    } else if (serviceName.contains('shared')) {
      imagePath = 'assets/images/suv.jpg';
    } else if (serviceName.contains('light')) {
      imagePath = 'assets/images/4x4.jpg';
    } else if (serviceName.contains('ride') ||
        serviceName.contains('taxi')) {
      imagePath = 'assets/images/sedan.jpg';
    }

    return Card(
      elevation: 3,
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: BorderSide(
          color: navy.withValues(alpha: 0.10),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: imagePath.isNotEmpty
                  ? Image.asset(
                      imagePath,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: color.withValues(alpha: 0.12),
                          child: Icon(icon, color: color, size: 48),
                        );
                      },
                    )
                  : Container(
                      color: color.withValues(alpha: 0.12),
                      child: Icon(icon, color: color, size: 48),
                    ),
            ),
            Container(
              color: gold,
              padding: const EdgeInsets.symmetric(
                horizontal: 9,
                vertical: 8,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: navy,
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: navy.withValues(alpha: 0.80),
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 29,
                    width: 29,
                    decoration: const BoxDecoration(
                      color: navy,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.chevron_right,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget moreServicesSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'More Services',
            style: TextStyle(
              color: navy,
              fontSize: 19,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),

          // MORE SERVICES LIST
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(17),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.directions_bus,
                    color: brightBlue,
                  ),
                  title: const Text(
                    'Minibus',
                    style: TextStyle(
                      color: navy,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: const Text('የሚኒባስ አገልግሎት'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => openService('Minibus'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.people,
                    color: brightBlue,
                  ),
                  title: const Text(
                    'Shared Ride',
                    style: TextStyle(
                      color: navy,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: const Text('የጋራ ጉዞ'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => openService('Shared Ride'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.groups,
                    color: brightBlue,
                  ),
                  title: const Text(
                    'People Transport',
                    style: TextStyle(
                      color: navy,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: const Text('የሰዎች ማጓጓዣ'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => openService('People Transport'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.route,
                    color: brightBlue,
                  ),
                  title: const Text(
                    'Intercity',
                    style: TextStyle(
                      color: navy,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: const Text('ከከተማ ወደ ከተማ ጉዞ'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => openPage(const CityGoIntercityPage()),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // MODERN VEHICLES PHOTO SHOWCASE
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CITY GO • Modern Vehicles',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Your city. Your journey.',
                  style: TextStyle(
                    color: gold,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 125,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      vehiclePhotoCard(
                        'assets/images/sedan.jpg',
                        'Modern Sedan',
                      ),
                      vehiclePhotoCard(
                        'assets/images/suv.jpg',
                        'Premium SUV',
                      ),
                      vehiclePhotoCard(
                        'assets/images/pickup.jpg',
                        'Pickup',
                      ),
                      vehiclePhotoCard(
                        'assets/images/van.jpg',
                        'Modern Van',
                      ),
                      vehiclePhotoCard(
                        'assets/images/minibus.jpg',
                        'Minibus',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // PREMIUM FOOTER
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              vertical: 18,
              horizontal: 12,
            ),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: gold,
                width: 1.2,
              ),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.directions_car,
                  color: gold,
                  size: 30,
                ),
                SizedBox(height: 6),
                Text(
                  'CITY GO ADDIS',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Ride smart. Travel safe.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: gold,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'ADDIS ABABA • ETHIOPIA',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // VEHICLE PHOTO CARD
  Widget vehiclePhotoCard(String imagePath, String title) {
    return Container(
      width: 145,
      margin: const EdgeInsets.only(right: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Expanded(
            child: Image.asset(
              imagePath,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.blueGrey.shade100,
                  child: const Center(
                    child: Icon(
                      Icons.directions_car,
                      color: navy,
                      size: 45,
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              vertical: 7,
              horizontal: 4,
            ),
            color: Colors.white,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: navy,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget currentPage() {
    switch (selectedTab) {
      case 0:
        return homePage();
      case 1:
        return const CityGoCalendarPage();
      case 2:
        return const CityGoHistoryPage();
      case 3:
        return const CityGoSafetyPage();
      case 4:
        return const CityGoProfilePage();
      default:
        return homePage();
    }
  }

  Widget bottomNavItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final isSelected = selectedTab == index;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            selectedTab = index;
          });
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 23,
                color: isSelected ? gold : Colors.white,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  color: isSelected ? gold : Colors.white,
                  fontSize: 10,
                  fontWeight: isSelected
                      ? FontWeight.w900
                      : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text(
          'CITY GO ADDIS',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        backgroundColor: navy,
        foregroundColor: Colors.white,
        centerTitle: false,
      ),
      body: currentPage(),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: navy,
        ),
        child: SafeArea(
          child: Row(
            children: [
              bottomNavItem(
                icon: Icons.home,
                label: 'Home',
                index: 0,
              ),
              bottomNavItem(
                icon: Icons.calendar_month,
                label: 'Calendar',
                index: 1,
              ),
              bottomNavItem(
                icon: Icons.history,
                label: 'History',
                index: 2,
              ),
              bottomNavItem(
                icon: Icons.shield,
                label: 'Safety',
                index: 3,
              ),
              bottomNavItem(
                icon: Icons.person,
                label: 'Profile',
                index: 4,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget homePage() {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        homeHero(),
        const SizedBox(height: 16),
        rideBookingCard(),

        const Padding(
          padding: EdgeInsets.fromLTRB(14, 22, 14, 10),
          child: Text(
            'Choose Your Service',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: navy,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.05,
            children: [
              homeServiceCard(
                title: 'Ride',
                subtitle: 'City Ride Service',
                icon: Icons.directions_car,
                color: navy,
                onTap: () => openService('Ride'),
              ),
              homeServiceCard(
                title: 'Minibus',
                subtitle: 'Minibus Transport',
                icon: Icons.airport_shuttle,
                color: Colors.blue,
                onTap: () => openService('Minibus'),
              ),
              homeServiceCard(
                title: 'Shared Ride',
                subtitle: 'Share Your Trip',
                icon: Icons.groups,
                color: Colors.green,
                onTap: () => openService('Shared Ride'),
              ),
              homeServiceCard(
                title: 'Light Vehicles',
                subtitle: 'Vehicle Services',
                icon: Icons.directions_car_filled,
                color: Colors.blueGrey,
                onTap: () => openService('Light Vehicles'),
              ),
              homeServiceCard(
                title: 'Cargo',
                subtitle: 'Cargo Transport',
                icon: Icons.inventory_2,
                color: Colors.deepOrange,
                onTap: () => openService('Cargo'),
              ),
              homeServiceCard(
                title: 'Machinery',
                subtitle: 'Machinery Rental',
                icon: Icons.agriculture,
                color: Colors.blue,
                onTap: () => openService('Machinery'),
              ),
            ],
          ),
        ),

        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: homeServiceCard(
            title: 'Heavy Trucks',
            subtitle: 'Heavy Truck Rental',
            icon: Icons.local_shipping,
            color: navy,
            onTap: () => openService('Heavy Trucks'),
          ),
        ),

        moreServicesSection(),

        const SizedBox(height: 20),
      ],
    );
  }
}

// ------------------------------------------------------------
// CITY GO ADDIS — SERVICE CATEGORY PAGE
// ------------------------------------------------------------

class CityGoServiceCategoryPage extends StatelessWidget {
  final String service;

  const CityGoServiceCategoryPage({
    super.key,
    required this.service,
  });

  List<String> get serviceItems {
    switch (service) {
      case 'Machinery':
        return [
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

      case 'Heavy Trucks':
        return [
          'Tipper / Dump Truck',
          'Flatbed',
          'Trailer',
          'Container Truck',
          'Fuel Tanker',
          'Concrete Mixer',
          'Lowbed',
          'Refrigerated Truck',
        ];

      case 'Light Vehicles':
        return ['Sedan', 'SUV', '4x4', 'Pickup', 'Van', 'Minibus'];

      case 'Cargo':
        return ['Small Cargo', 'Large Cargo'];

      case 'Minibus':
        return [
          'Minibus Transport',
          'Private Minibus',
          'Group Minibus',
        ];

      case 'Shared Ride':
        return [
          'Shared City Ride',
          'Shared Long Distance Ride',
        ];

      case 'People Transport':
        return [
          'Group Transport',
          'Staff Transport',
          'Event Transport',
        ];

      default:
        return ['City Ride', 'Advance Booking'];
    }
  }

  IconData get serviceIcon {
    switch (service) {
      case 'Machinery':
        return Icons.construction;
      case 'Heavy Trucks':
        return Icons.local_shipping;
      case 'Light Vehicles':
        return Icons.directions_car;
      case 'Cargo':
        return Icons.inventory_2;
      case 'Minibus':
        return Icons.directions_bus;
      case 'Shared Ride':
        return Icons.people;
      case 'People Transport':
        return Icons.groups;
      default:
        return Icons.directions_car;
    }
  }

  String get serviceEnglishSubtitle {
    switch (service) {
      case 'Machinery':
        return 'CITY GO ADDIS Machinery Rental Service';
      case 'Heavy Trucks':
        return 'CITY GO ADDIS Heavy Truck Rental Service';
      default:
        return 'CITY GO ADDIS $service Service';
    }
  }

  String get serviceAmharicSubtitle {
    switch (service) {
      case 'Machinery':
        return 'ማሽነሪ ኪራይ';
      case 'Heavy Trucks':
        return 'የከባድ መኪና ኪራይ';
      case 'Light Vehicles':
        return 'ቀላል ተሽከርካሪዎች';
      case 'Cargo':
        return 'የጭነት አገልግሎት';
      case 'Minibus':
        return 'የሚኒባስ አገልግሎት';
      case 'Shared Ride':
        return 'የጋራ ጉዞ';
      case 'People Transport':
        return 'የሰዎች መጓጓዣ';
      default:
        return 'የCITY GO ADDIS አገልግሎት';
    }
  }

  String get selectionPrompt {
    switch (service) {
      case 'Machinery':
        return 'የሚፈልጉትን የማሽን አይነት ይምረጡ፡';
      case 'Heavy Trucks':
        return 'የሚፈልጉትን የትራክ አይነት ይምረጡ፡';
      default:
        return 'የሚፈልጉትን አገልግሎት ይምረጡ፡';
    }
  }

  String get serviceHeroImage {
    switch (service) {
      case 'Machinery':
        return 'assets/images/excavator.jpg';
      case 'Heavy Trucks':
        return 'assets/images/tipper_truck.jpg';
      case 'Light Vehicles':
        return 'assets/images/sedan.jpg';
      case 'Cargo':
        return 'assets/images/large_cargo.jpg';
      case 'Minibus':
        return 'assets/images/minibus.jpg';
      default:
        return 'assets/images/addis_modern.png';
    }
  }

  String serviceImagePath(String item) {
    const images = <String, String>{
      'Excavator': 'assets/images/excavator.jpg',
      'Bulldozer': 'assets/images/bulldozer.jpg',
      'Wheel Loader': 'assets/images/Wheel Loader.jpg',
      'Grader': 'assets/images/grader.jpg',
      'Backhoe Loader': 'assets/images/backhoe_loader.jpg',
      'Road Roller': 'assets/images/road_roller.jpg',
      'Crane': 'assets/images/crane.jpg',
      'Forklift': 'assets/images/forklift.jpg',
      'Tractor': 'assets/images/tractor.jpg',
      'Combine Harvester': 'assets/images/combine_harvester.jpg',
      'Generator': 'assets/images/generator.jpg',
      'Air Compressor': 'assets/images/air_compressor.jpg',
      'Concrete Pump': 'assets/images/concrete_pump.jpg',
      'Water Tanker': 'assets/images/water_tanker.jpg',
      'Drilling Machine': 'assets/images/drilling_machine.jpg',
      'Tipper / Dump Truck': 'assets/images/tipper_truck.jpg',
      'Flatbed': 'assets/images/flatbed_truck.jpg',
      'Trailer': 'assets/images/trailer_truck.jpg',
      'Container Truck': 'assets/images/container_truck.jpg',
      'Fuel Tanker': 'assets/images/fuel_tanker.jpg',
      'Concrete Mixer': 'assets/images/concrete_mixer.jpg',
      'Lowbed': 'assets/images/lowbed_truck.jpg',
      'Refrigerated Truck': 'assets/images/refrigerated_truck.jpg',
      'Sedan': 'assets/images/sedan.jpg',
      'SUV': 'assets/images/suv.jpg',
      '4x4': 'assets/images/4x4.jpg',
      'Pickup': 'assets/images/pickup.jpg',
      'Van': 'assets/images/van.jpg',
      'Minibus': 'assets/images/minibus.jpg',
      'Small Cargo': 'assets/images/small_cargo.jpg',
      'Large Cargo': 'assets/images/large_cargo.jpg',
    };

    return images[item] ?? 'assets/images/addis_modern.png';
  }

  void openItem(BuildContext context, String item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CityGoServiceItemPage(
          service: service,
          item: item,
        ),
      ),
    );
  }

  Widget serviceHero() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 245,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              serviceHeroImage,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: navy,
                  child: Icon(
                    serviceIcon,
                    color: gold,
                    size: 85,
                  ),
                );
              },
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    navy.withValues(alpha: 0.96),
                  ],
                  stops: const [0.20, 1.0],
                ),
              ),
            ),
            Positioned(
              left: 18,
              right: 18,
              bottom: 13,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    service,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 29,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    serviceEnglishSubtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: gold,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Text(
                      serviceAmharicSubtitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: navy,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget serviceItemCard(BuildContext context, String item) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(
          color: Color(0xFFDCE5F2),
          width: 1.2,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () => openItem(context, item),
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: SizedBox(
                  width: 105,
                  height: 70,
                  child: Image.asset(
                    serviceImagePath(item),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: const Color(0xFFEAF0FA),
                        child: Icon(
                          serviceIcon,
                          color: navy,
                          size: 34,
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item,
                  style: const TextStyle(
                    color: navy,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: gold,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Book Now',
                      style: TextStyle(
                        color: navy,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward,
                      color: navy,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: Text(
          service,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      body: ListView(
        padding: const EdgeInsets.fromLTRB(15, 15, 15, 20),
        children: [
          serviceHero(),

          const SizedBox(height: 17),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 14,
            ),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(25),
            ),
            child: Text(
              selectionPrompt,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 14),

          ...serviceItems.map(
            (item) => serviceItemCard(context, item),
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 14,
            ),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(25),
            ),
            child: const Center(
              child: Text(
                'CITY GO ADDIS  |  Ride smart. Travel safe.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}



// ------------------------------------------------------------
// CITY GO ADDIS — SERVICE ITEM DETAIL PAGE
// ------------------------------------------------------------


// ------------------------------------------------------------
// CITY GO ADDIS — SERVICE ITEM DETAIL PAGE
// ------------------------------------------------------------




class CityGoServiceItemPage extends StatefulWidget {
  final String service;
  final String item;

  const CityGoServiceItemPage({
    super.key,
    required this.service,
    required this.item,
  });

  @override
  State<CityGoServiceItemPage> createState() =>
      _CityGoServiceItemPageState();
}

class _CityGoServiceItemPageState
    extends State<CityGoServiceItemPage> {
  final TextEditingController locationController =
      TextEditingController();

  final TextEditingController priceController =
      TextEditingController();

  final TextEditingController periodController =
      TextEditingController();

  final ImagePicker imagePicker = ImagePicker();

  final List<XFile> selectedPhotos = [];

  XFile? selectedVideo;

  bool isVideoLoading = false;
  bool isPhotoLoading = false;
  bool listingSubmitted = false;

  // Backend የክፍያ ማረጋገጫ እስኪመጣ ድረስ false ይቆያል።
  bool paymentVerified = false;

  DateTime selectedDate = DateTime.now();

  bool withOperator = true;

  static const int listingFee = 1000;

  bool get requiresVideo =>
      widget.service == 'Machinery' ||
      widget.service == 'Heavy Trucks';

  bool get requiresListingFee => requiresVideo;

  @override
  void dispose() {
    locationController.dispose();
    priceController.dispose();
    periodController.dispose();
    super.dispose();
  }

  Future<void> chooseDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(
        const Duration(days: 120),
      ),
    );

    if (date != null && mounted) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  Future<void> choosePhotos() async {
    if (listingSubmitted || isPhotoLoading) return;

    setState(() {
      isPhotoLoading = true;
    });

    try {
      final photos = await imagePicker.pickMultiImage();

      if (!mounted) return;

      if (photos.isNotEmpty) {
        setState(() {
          selectedPhotos.addAll(photos);
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ፎቶዎች ተመርጠዋል።'),
          ),
        );
      }

      setState(() {
        isPhotoLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isPhotoLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ፎቶዎችን መምረጥ አልተቻለም።'),
        ),
      );
    }
  }

  Future<void> chooseVideo(ImageSource source) async {
    if (isVideoLoading || listingSubmitted) return;

    setState(() {
      isVideoLoading = true;
    });

    try {
      final XFile? video = await imagePicker.pickVideo(
        source: source,
        maxDuration: const Duration(seconds: 60),
      );

      if (!mounted) return;

      setState(() {
        selectedVideo = video;
        isVideoLoading = false;
      });

      if (video != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('እስከ 1 ደቂቃ ቪዲዮ ተመርጧል።'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isVideoLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ቪዲዮውን መምረጥ አልተቻለም።'),
        ),
      );
    }
  }

  void removeSelectedMedia() {
    if (listingSubmitted) return;

    setState(() {
      selectedPhotos.clear();
      selectedVideo = null;
    });
  }

  Widget detailField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: brightBlue),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
      ),
    );
  }

  Widget videoSection() {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Listing Photos & Video',
              style: TextStyle(
                color: navy,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'ፎቶዎች፡ ${selectedPhotos.length}',
              style: const TextStyle(color: navy),
            ),
            const SizedBox(height: 8),
            Text(
              selectedVideo == null
                  ? 'ቪዲዮ አልተመረጠም'
                  : '1 ደቂቃ ወይም ከዚያ በታች ቪዲዮ ተመርጧል',
              style: const TextStyle(color: navy),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed:
                      isPhotoLoading ? null : choosePhotos,
                  icon: const Icon(Icons.photo_library),
                  label: Text(
                    isPhotoLoading
                        ? 'Loading...'
                        : 'Choose Photos',
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: isVideoLoading
                      ? null
                      : () => chooseVideo(ImageSource.gallery),
                  icon: const Icon(Icons.video_library),
                  label: const Text('Choose Video'),
                ),
                ElevatedButton.icon(
                  onPressed: isVideoLoading
                      ? null
                      : () => chooseVideo(ImageSource.camera),
                  icon: const Icon(Icons.videocam),
                  label: const Text('Record Video'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: removeSelectedMedia,
              icon: const Icon(Icons.delete_outline),
              label: const Text('Remove Selected Media'),
            ),
            const Divider(),
            const Text(
              'ክፍያ እስኪረጋገጥ ድረስ ሚዲያው '
              'በPublic Listing ላይ አይታይም።',
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void submitListingForPayment() {
    if (listingSubmitted) return;

    if (selectedPhotos.isEmpty || selectedVideo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'ፎቶዎችንና እስከ 1 ደቂቃ ቪዲዮ ይምረጡ።',
          ),
        ),
      );
      return;
    }

    if (locationController.text.trim().isEmpty ||
        priceController.text.trim().isEmpty ||
        periodController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ቦታ፣ ዋጋና የኪራይ ጊዜ ያስገቡ።'),
        ),
      );
      return;
    }

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text(
          'የማስታወቂያ ክፍያ',
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          'ማስታወቂያውን ለማተም 1,000 ETB ይክፈሉ።\n\n'
          'ይህ ክፍያ ከ5% ኮሚሽን የተለየ ነው።\n\n'
          'ክፍያው እስኪረጋገጥ ድረስ '
          'ፎቶዎችና ቪዲዮው በPublic Listing ላይ '
          'አይታዩም።',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text('ተመለስ'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Backend የክፍያ ማረጋገጫ አልተገናኘም። '
                    'ክፍያ አልተፈጸመም፤ '
                    'ማስታወቂያውም አልታተመም።',
                  ),
                  duration: Duration(seconds: 5),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: gold,
              foregroundColor: navy,
            ),
            child: const Text(
              '1,000 ETB ክፍያ',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void submitBooking() {
    if (locationController.text.trim().isEmpty ||
        priceController.text.trim().isEmpty ||
        periodController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ቦታ፣ ዋጋና የኪራይ ጊዜ ያስገቡ።'),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'የBooking Backend አልተገናኘም። '
          'ጥያቄው እንደ እውነተኛ ትዕዛዝ አልተላከም።',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateText =
        '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}';

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: Text(widget.item),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 175,
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Center(
              child: Icon(
                widget.service == 'Machinery'
                    ? Icons.construction
                    : widget.service == 'Heavy Trucks'
                        ? Icons.local_shipping
                        : Icons.directions_car,
                color: gold,
                size: 75,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            widget.item,
            style: const TextStyle(
              color: navy,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Service category: ${widget.service}',
            style: const TextStyle(
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 18),

          if (requiresVideo) videoSection(),

          const SizedBox(height: 20),
          const Text(
            'Booking Information',
            style: TextStyle(
              color: navy,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 13),

          detailField(
            label: 'Work / Pickup Location',
            controller: locationController,
            icon: Icons.location_on,
          ),
          detailField(
            label: 'Price in ETB',
            controller: priceController,
            icon: Icons.payments,
            keyboardType: TextInputType.number,
          ),
          detailField(
            label: 'Rental Period',
            controller: periodController,
            icon: Icons.schedule,
          ),

          InkWell(
            onTap: chooseDate,
            child: Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: Colors.black12,
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_month,
                    color: brightBlue,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Booking Date: $dateText',
                      style: const TextStyle(
                        color: navy,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Icon(Icons.edit_calendar),
                ],
              ),
            ),
          ),

          if (widget.service == 'Machinery')
            Card(
              color: Colors.white,
              child: SwitchListTile(
                title: const Text('Operator Included'),
                subtitle: Text(
                  withOperator
                      ? 'With operator'
                      : 'Without operator',
                ),
                value: withOperator,
                activeThumbColor: brightBlue,
                onChanged: (value) {
                  setState(() {
                    withOperator = value;
                  });
                },
              ),
            ),

          // Machinery እና Heavy Trucks የ1,000 ETB Listing Fee
          if (requiresListingFee) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: submitListingForPayment,
                icon: const Icon(Icons.publish),
                label: const Text(
                  'Post Listing — 1,000 ETB',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: gold,
                  foregroundColor: navy,
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                  ),
                ),
              ),
            ),
          ],

          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: submitBooking,
              icon: const Icon(Icons.calendar_month),
              label: const Text('Request Booking'),
              style: ElevatedButton.styleFrom(
                backgroundColor: brightBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),
          const Text(
            'Demo UI only. Secure media storage, verified payment, '
            'and public media unlocking require backend integration.',
            style: TextStyle(
              color: Colors.deepOrange,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}


// ------------------------------------------------------------
// CITY GO ADDIS — RIDE BOOKING PAGE
// ------------------------------------------------------------
class CityGoRidePage extends StatefulWidget {
  const CityGoRidePage({super.key});

  @override
  State<CityGoRidePage> createState() => _CityGoRidePageState();
}

class _CityGoRidePageState extends State<CityGoRidePage> {
  static const String _pendingKey = 'citygo_pending_reviews';
  static const String _savedReviewsKey = 'citygo_saved_reviews';

  bool isDriver = false;
  bool isOnline = false;
  bool hasRideRequest = false;
  bool _reviewDialogOpen = false;
  bool _searchedRequests = false;

  String pickup = '';
  String destination = '';
  String rideStatus = 'No active trip';
  String tripPin = '';
  String tripId = '';
  String _requestSearchMessage = '';

  final TextEditingController fareController =
      TextEditingController(text: '200');

  // Driver search fields
  final TextEditingController driverPickupSearchController =
      TextEditingController();

  final TextEditingController driverDestinationSearchController =
      TextEditingController();

  List<Map<String, dynamic>> _pendingReviews = [];

  double get fare =>
      double.tryParse(fareController.text) ?? 200;

  double get commission => fare * 0.05;

  double get driverReceives => fare - commission;

  @override
  void initState() {
    super.initState();
    _loadPendingReviews();
  }

  @override
  void dispose() {
    fareController.dispose();
    driverPickupSearchController.dispose();
    driverDestinationSearchController.dispose();
    super.dispose();
  }

  // ---------------- RIDE HISTORY ----------------

  Future<void> _saveCurrentRide() async {
    if (tripId.isEmpty) return;

    final ride = <String, dynamic>{
      'tripId': tripId,
      'pickup': pickup,
      'destination': destination,
      'fare': fare,
      'commission': commission,
      'driverReceives': driverReceives,
      'tripPin': tripPin,
      'rideStatus': rideStatus,
      'role': isDriver ? 'Driver' : 'Passenger',
      'createdAt': DateTime.now().toIso8601String(),
    };

    await CityGoRideHistoryStore.saveRide(ride);
  }

  // ---------------- REVIEW STORAGE ----------------

  Future<void> _loadPendingReviews() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_pendingKey);

    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List;
        _pendingReviews = decoded
            .map((item) => Map<String, dynamic>.from(item as Map))
            .toList();
      } catch (_) {
        _pendingReviews = [];
      }
    }

    if (!mounted || _pendingReviews.isEmpty) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showNextPendingReview();
    });
  }

  Future<void> _savePendingReviews() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _pendingKey,
      jsonEncode(_pendingReviews),
    );
  }

  Future<void> _saveSubmittedReview(
    Map<String, dynamic> review,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final raw = prefs.getString(_savedReviewsKey);
    List<Map<String, dynamic>> saved = [];

    if (raw != null && raw.isNotEmpty) {
      try {
        saved = (jsonDecode(raw) as List)
            .map((item) => Map<String, dynamic>.from(item as Map))
            .toList();
      } catch (_) {
        saved = [];
      }
    }

    final uniqueKey =
        '${review['tripId']}_${review['reviewerRole']}';

    final alreadySubmitted = saved.any(
      (item) =>
          '${item['tripId']}_${item['reviewerRole']}' == uniqueKey,
    );

    if (alreadySubmitted) {
      throw Exception('Review already submitted.');
    }

    saved.add(review);

    await prefs.setString(
      _savedReviewsKey,
      jsonEncode(saved),
    );
  }

  // ---------------- LOCATION SELECTION ----------------

  Future<void> chooseRideLocation({
    required bool isPickup,
  }) async {
    final controller = TextEditingController(
      text: isPickup ? pickup : destination,
    );

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          isPickup
              ? 'Choose Pickup Location'
              : 'Choose Destination',
        ),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Enter location',
            prefixIcon: Icon(Icons.location_on),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(
              dialogContext,
              controller.text.trim(),
            ),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (!mounted || result == null || result.isEmpty) return;

    setState(() {
      if (isPickup) {
        pickup = result;
      } else {
        destination = result;
      }
    });
  }

  // ---------------- ADVANCE BOOKING ----------------

  Future<void> bookAdvanceRide() async {
    final now = DateTime.now();

    final selected = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 4)),
    );

    if (!mounted || selected == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Advance booking selected: '
          '${selected.day}/${selected.month}/${selected.year}. '
          'Online booking backend is pending.',
        ),
      ),
    );
  }

  // ---------------- PASSENGER REQUEST ----------------

  Future<void> requestRide() async {
  if (isDriver) return;

  if (pickup.isEmpty || destination.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please select pickup and destination.'),
      ),
    );
    return;
  }

  if (fare <= 0) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Enter a valid fare.')),
    );
    return;
  }

  try {
    if (CityGoFirebase.auth.currentUser == null) {
      await CityGoFirebase.signInAnonymously();
    }

    final newRideId = await CityGoFirebase.createRide(
      pickup: pickup,
      destination: destination,
      fare: fare,
    );

    if (!mounted) return;

    setState(() {
      hasRideRequest = true;
      rideStatus = 'Ride requested';
      tripPin = (1000 + Random().nextInt(9000)).toString();
      tripId = newRideId;
    });

    await _saveCurrentRide();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Ride sent to Firebase. ID: $tripId')),
    );
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Ride request failed: $e')),
    );
  }
}

  // ---------------- DRIVER SEARCH ----------------

  void searchPassengerRequests() {
    if (!isDriver) return;

    if (!isOnline) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please turn Driver Online on before searching.',
          ),
        ),
      );
      return;
    }

    final searchPickup =
        driverPickupSearchController.text.trim();

    final searchDestination =
        driverDestinationSearchController.text.trim();

    if (searchPickup.isEmpty && searchDestination.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Enter a pickup or destination to search.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _searchedRequests = true;
      _requestSearchMessage =
          'Search criteria saved. Passenger requests from other '
          'phones will appear after Firebase/Backend integration.';
    });
  }

  void searchNearbyRequests() {
    if (!isDriver) return;

    if (!isOnline) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please turn Driver Online on before searching.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _searchedRequests = true;
      _requestSearchMessage =
          'Nearby request search requires GPS and shared '
          'Firebase/Backend integration. No live requests are '
          'being received yet.';
    });
  }

  void clearDriverSearch() {
    driverPickupSearchController.clear();
    driverDestinationSearchController.clear();

    setState(() {
      _searchedRequests = false;
      _requestSearchMessage = '';
    });
  }

  // ---------------- RIDE STATUS ACTIONS ----------------

  void acceptRide() {
    if (!isDriver || !isOnline || !hasRideRequest) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'You must be online and have an available local demo request.',
          ),
        ),
      );
      return;
    }

    setState(() {
      rideStatus = 'Accepted';
    });

    _saveCurrentRide();
  }

  void markArrived() {
    if (rideStatus != 'Accepted') return;

    setState(() {
      rideStatus = 'Driver arrived';
    });

    _saveCurrentRide();
  }

  void startTrip() {
    if (rideStatus != 'Driver arrived') return;

    setState(() {
      rideStatus = 'Trip started';
    });

    _saveCurrentRide();
  }

  void cancelRide() {
    setState(() {
      rideStatus = 'Cancelled';
      hasRideRequest = false;
    });

    _saveCurrentRide();
  }

  // ---------------- COMPLETE TRIP ----------------

  Future<void> completeTrip() async {
    if (rideStatus != 'Trip started') return;

    final currentTripId = tripId.isNotEmpty
        ? tripId
        : '${DateTime.now().microsecondsSinceEpoch}_$tripPin';

    final pendingReview = <String, dynamic>{
      'tripId': currentTripId,
      'reviewerRole': isDriver ? 'driver' : 'passenger',
      'reviewerLabel': isDriver ? 'Driver' : 'Passenger',
      'targetLabel': isDriver ? 'Passenger' : 'Driver',
      'createdAt': DateTime.now().toIso8601String(),
    };

    setState(() {
      rideStatus = 'Trip completed';
      hasRideRequest = false;
    });

    await _saveCurrentRide();

    _pendingReviews.removeWhere(
      (item) =>
          item['tripId'] == currentTripId &&
          item['reviewerRole'] == pendingReview['reviewerRole'],
    );

    _pendingReviews.add(pendingReview);
    await _savePendingReviews();

    if (!mounted) return;
    await _showNextPendingReview();
  }

  // ---------------- MANDATORY REVIEW DIALOG ----------------

  Future<void> _showNextPendingReview() async {
    if (!mounted ||
        _reviewDialogOpen ||
        _pendingReviews.isEmpty) {
      return;
    }

    _reviewDialogOpen = true;

    final pending = _pendingReviews.first;
    int rating = 0;
    bool saving = false;

    final feedbackController = TextEditingController();

    try {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return PopScope(
            canPop: false,
            child: StatefulBuilder(
              builder: (dialogContext, updateDialog) {
                return AlertDialog(
                  title: const Text('Trip Completed ⭐'),
                  content: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Rate your ${pending['targetLabel']}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(height: 15),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(5, (index) {
                            return IconButton(
                              onPressed: saving
                                  ? null
                                  : () {
                                      updateDialog(() {
                                        rating = index + 1;
                                      });
                                    },
                              icon: Icon(
                                index < rating
                                    ? Icons.star
                                    : Icons.star_border,
                                color: Colors.amber,
                                size: 32,
                              ),
                            );
                          }),
                        ),
                        Text('$rating / 5 Stars'),
                        const SizedBox(height: 15),
                        TextField(
                          controller: feedbackController,
                          maxLines: 4,
                          enabled: !saving,
                          decoration: const InputDecoration(
                            labelText: 'Written Feedback *',
                            hintText: 'Write your review here...',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Both the star rating and written comment '
                          'are required. Submitted reviews cannot be changed.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  actions: [
                    ElevatedButton(
                      onPressed: saving
                          ? null
                          : () async {
                              final comment =
                                  feedbackController.text.trim();

                              if (rating == 0 || comment.isEmpty) {
                                ScaffoldMessenger.of(dialogContext)
                                    .showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Please select stars and write feedback.',
                                    ),
                                  ),
                                );
                                return;
                              }

                              updateDialog(() {
                                saving = true;
                              });

                              final review = <String, dynamic>{
                                ...pending,
                                'rating': rating,
                                'comment': comment,
                                'submittedAt':
                                    DateTime.now().toIso8601String(),
                              };

                              try {
                                await _saveSubmittedReview(review);

                                _pendingReviews.removeWhere(
                                  (item) =>
                                      item['tripId'] ==
                                          pending['tripId'] &&
                                      item['reviewerRole'] ==
                                          pending['reviewerRole'],
                                );

                                await _savePendingReviews();

                                if (!mounted) return;

                                Navigator.pop(dialogContext);

                                ScaffoldMessenger.of(this.context)
                                    .showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Thank you! Your review has been saved.',
                                    ),
                                  ),
                                );
                              } catch (_) {
                                updateDialog(() {
                                  saving = false;
                                });

                                ScaffoldMessenger.of(dialogContext)
                                    .showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'This review may already have been submitted. '
                                      'Please check your saved reviews.',
                                    ),
                                  ),
                                );
                              }
                            },
                      child: saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Text('Submit Review'),
                    ),
                  ],
                );
              },
            ),
          );
        },
      );
    } finally {
      feedbackController.dispose();
      _reviewDialogOpen = false;
    }

    if (mounted && _pendingReviews.isNotEmpty) {
      await _showNextPendingReview();
    }
  }

  // ---------------- LOCATION FIELD ----------------

  Widget locationField({
    required String title,
    required String value,
    required VoidCallback onTap,
    required IconData icon,
  }) {
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: Icon(icon, color: brightBlue),
        title: Text(
          value.isEmpty ? title : value,
          style: const TextStyle(
            color: navy,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  // ---------------- FARE INFORMATION ----------------

  Widget fareInformation() {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Fare Information',
              style: TextStyle(
                color: navy,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: fareController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Fare (ETB)',
                prefixIcon: Icon(Icons.payments),
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            _rideFareRow('Total Fare', fare),
            _rideFareRow('5% Service Commission', commission),
            const Divider(),
            _rideFareRow(
              'Driver Receives',
              driverReceives,
              bold: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _rideFareRow(
    String label,
    double amount, {
    bool bold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: navy,
                fontWeight:
                    bold ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Text(
            '${amount.toStringAsFixed(2)} ETB',
            style: TextStyle(
              color: navy,
              fontWeight:
                  bold ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- TRIP STATUS CARD ----------------

  Widget rideStatusCard() {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Trip Status',
              style: TextStyle(
                color: navy,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              rideStatus,
              style: const TextStyle(
                color: brightBlue,
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
            if (tripPin.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Trip PIN: $tripPin',
                style: const TextStyle(
                  color: navy,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
            const SizedBox(height: 12),
            if (rideStatus == 'Accepted')
              ElevatedButton(
                onPressed: markArrived,
                child: const Text('Mark Arrived'),
              ),
            if (rideStatus == 'Driver arrived')
              ElevatedButton(
                onPressed: startTrip,
                child: const Text('Start Trip'),
              ),
            if (rideStatus == 'Trip started')
              ElevatedButton(
                onPressed: completeTrip,
                child: const Text('Complete Trip'),
              ),
            if (hasRideRequest &&
                rideStatus != 'Trip completed' &&
                rideStatus != 'Cancelled')
              TextButton(
                onPressed: cancelRide,
                child: const Text('Cancel Ride'),
              ),
          ],
        ),
      ),
    );
  }

  // ---------------- DRIVER SEARCH PAGE ----------------

  Widget driverRequestsPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Driver online/offline
        Card(
          color: Colors.white,
          child: SwitchListTile(
            title: const Text(
              'Driver Online',
              style: TextStyle(
                color: navy,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              isOnline ? 'You are online' : 'You are offline',
            ),
            value: isOnline,
            activeThumbColor: green,
            onChanged: (value) {
              setState(() {
                isOnline = value;
                _searchedRequests = false;
                _requestSearchMessage = '';
              });
            },
          ),
        ),

        const SizedBox(height: 12),

        // Search passenger requests
        Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Find Passenger Requests',
                  style: TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                    fontSize: 19,
                  ),
                ),
                const SizedBox(height: 14),

                TextField(
                  controller: driverPickupSearchController,
                  decoration: const InputDecoration(
                    labelText: 'Search by Pickup Location',
                    hintText: 'Example: Shiromeda',
                    prefixIcon: Icon(Icons.my_location),
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 12),

                TextField(
                  controller: driverDestinationSearchController,
                  decoration: const InputDecoration(
                    labelText: 'Search by Destination',
                    hintText: 'Example: Akaki',
                    prefixIcon: Icon(Icons.location_on),
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 14),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: searchPassengerRequests,
                    icon: const Icon(Icons.search),
                    label: const Text('Search Requests'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: brightBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: 15,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                OutlinedButton.icon(
                  onPressed: searchNearbyRequests,
                  icon: const Icon(Icons.radar),
                  label: const Text('Nearby Requests'),
                ),

                TextButton.icon(
                  onPressed: clearDriverSearch,
                  icon: const Icon(Icons.clear),
                  label: const Text('Clear Search'),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Search result / backend status
        if (_searchedRequests)
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: Colors.deepOrange,
                    size: 36,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Shared Requests Not Connected Yet',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: navy,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _requestSearchMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.black54,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),

        const SizedBox(height: 12),

        // Nearby / incoming request status
        Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Icon(
                  isOnline
                      ? Icons.radar
                      : Icons.pause_circle_outline,
                  size: 46,
                  color: isOnline ? green : Colors.grey,
                ),
                const SizedBox(height: 10),
                Text(
                  isOnline
                      ? 'You are ready to receive ride requests'
                      : 'You are currently offline',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Incoming passenger requests from other phones '
                  'will appear here after Firebase/Backend integration.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black54,
                    height: 1.5,
                  ),
                ),
                const Divider(height: 24),
                const Text(
                  'No shared ride requests are available yet.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: navy,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Same-phone local demo only
        if (hasRideRequest && rideStatus == 'Ride requested')
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Local Demo Request',
                    style: TextStyle(
                      color: navy,
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text('Pickup: $pickup'),
                  Text('Destination: $destination'),
                  Text('Fare: ${fare.toStringAsFixed(2)} ETB'),
                  const SizedBox(height: 8),
                  const Text(
                    'This is a same-device demo request, not a request '
                    'received from another phone.',
                    style: TextStyle(
                      color: Colors.deepOrange,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: isOnline ? acceptRide : null,
                    child: const Text('Accept Local Demo Request'),
                  ),
                ],
              ),
            ),
          ),

        if (rideStatus == 'Accepted' ||
            rideStatus == 'Driver arrived' ||
            rideStatus == 'Trip started')
          rideStatusCard(),
      ],
    );
  }

  // ---------------- PASSENGER BOOKING PAGE ----------------

  Widget passengerBookingPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        locationField(
          title: 'የመነሻ ቦታ ይምረጡ',
          value: pickup,
          icon: Icons.my_location,
          onTap: () => chooseRideLocation(isPickup: true),
        ),

        locationField(
          title: 'የመድረሻ ቦታ ይምረጡ',
          value: destination,
          icon: Icons.location_on,
          onTap: () => chooseRideLocation(isPickup: false),
        ),

                const SizedBox(height: 12),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              if (pickup.isEmpty || destination.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Please select pickup and destination',
                    ),
                  ),
                );
                return;
              }

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Driver search requires GPS and backend connection.',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.search),
            label: const Text('Search Drivers / ሾፌር ፈልግ'),
            style: ElevatedButton.styleFrom(
              backgroundColor: navy,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),

        const SizedBox(height: 12),

        fareInformation(),

        const SizedBox(height: 12),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: requestRide,
            icon: const Icon(Icons.local_taxi),
            label: const Text('ሲቲጎ መጥራት'),
            style: ElevatedButton.styleFrom(
              backgroundColor: brightBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),

        OutlinedButton.icon(
          onPressed: bookAdvanceRide,
          icon: const Icon(Icons.calendar_month),
          label: const Text('Advance Booking — 4 Days'),
        ),

        const SizedBox(height: 12),

        rideStatusCard(),
      ],
    );
  }

  // ---------------- MAIN SCREEN ----------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text('CITY GO Ride Booking'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.directions_car,
                  color: gold,
                  size: 38,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'CITY GO\nRide smart. Travel safe.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Card(
            color: Colors.white,
            child: SwitchListTile(
              title: Text(
                isDriver ? 'Driver Mode' : 'Passenger Mode',
                style: const TextStyle(
                  color: navy,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: const Text(
                'Switch between passenger and driver mode',
              ),
              value: isDriver,
              activeThumbColor: brightBlue,
              onChanged: (value) {
                setState(() {
                  isDriver = value;
                  isOnline = false;
                  _searchedRequests = false;
                  _requestSearchMessage = '';
                });
              },
            ),
          ),

          const SizedBox(height: 10),

          if (isDriver)
            driverRequestsPage()
          else
            passengerBookingPage(),

          const SizedBox(height: 20),

          const Text(
            'Safety and Privacy',
            style: TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Passenger and driver contact details must remain private. '
            'Masked calling and messaging become available only after '
            'ride acceptance and stop when the trip is completed. '
            'This relay connection requires backend integration.',
            style: TextStyle(
              color: Colors.black54,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------
// CITY GO ADDIS — ETHIOPIAN CALENDAR
// ------------------------------------------------------------

class CityGoCalendarPage extends StatefulWidget {
  const CityGoCalendarPage({super.key});

  @override
  State<CityGoCalendarPage> createState() =>
      _CityGoCalendarPageState();
}

class _CityGoCalendarPageState
    extends State<CityGoCalendarPage> {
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

  static const List<String> gregorianMonths = [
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

  bool isGregorianLeapYear(int year) {
    return year % 400 == 0 ||
        (year % 4 == 0 && year % 100 != 0);
  }

  DateTime ethiopianNewYear(int year) {
    final day = isGregorianLeapYear(year + 1) ? 12 : 11;
    return DateTime(year, 9, day);
  }

  Map<String, int> convertToEthiopian(DateTime date) {
    final currentDate = DateTime(
      date.year,
      date.month,
      date.day,
    );

    int year;
    DateTime newYear;

    final thisYearNewYear = ethiopianNewYear(date.year);

    if (!currentDate.isBefore(thisYearNewYear)) {
      year = date.year - 7;
      newYear = thisYearNewYear;
    } else {
      year = date.year - 8;
      newYear = ethiopianNewYear(date.year - 1);
    }

    final difference = currentDate.difference(newYear).inDays;

    final month = difference ~/ 30 + 1;
    final day = difference % 30 + 1;

    return {
      'year': year,
      'month': month,
      'day': day,
    };
  }

  String get ethiopianDateText {
    final result = convertToEthiopian(selectedDate);

    final monthNumber = result['month']!;
    final monthName =
        ethiopianMonths[monthNumber.clamp(1, 13) - 1];

    return '$monthName ${result['day']}, ${result['year']}';
  }

  String get gregorianDateText {
    return '${selectedDate.day} '
        '${gregorianMonths[selectedDate.month - 1]} '
        '${selectedDate.year}';
  }

  Future<void> selectDate() async {
    final result = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (result != null) {
      setState(() {
        selectedDate = result;
      });
    }
  }

  Widget calendarDateCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: Icon(
          icon,
          color: brightBlue,
          size: 29,
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.black54,
          ),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
    );
  }

  Widget holidayTile(
    String name,
    String description,
    IconData icon,
  ) {
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: Icon(icon, color: gold),
        title: Text(
          name,
          style: const TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(description),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentEthiopianDate =
        convertToEthiopian(DateTime.now());

    final isNewYearPeriod =
        currentEthiopianDate['month'] == 13 &&
        currentEthiopianDate['day']! >= 4 &&
        currentEthiopianDate['day']! <= 6;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text('Calendar'),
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
                Text(
                  'CITY GO ADDIS',
                  style: TextStyle(
                    color: gold,
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Ethiopian Calendar',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'የኢትዮጵያ የቀን መቁጠሪያ',
                  style: TextStyle(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          if (isNewYearPeriod)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: gold.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Text(
                'እንኳን አደረሳችሁ! 🎉\n'
                'መልካም አዲስ ዓመት!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: navy,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

          const SizedBox(height: 12),

          calendarDateCard(
            title: 'የኢትዮጵያ ቀን',
            value: ethiopianDateText,
            icon: Icons.calendar_month,
          ),

          calendarDateCard(
            title: 'Gregorian Date',
            value: gregorianDateText,
            icon: Icons.date_range,
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: selectDate,
              icon: const Icon(Icons.edit_calendar),
              label: const Text('Choose Date / ቀን ይምረጡ'),
              style: ElevatedButton.styleFrom(
                backgroundColor: brightBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(15),
              ),
            ),
          ),

          const SizedBox(height: 22),

          const Text(
            'Ethiopian Months',
            style: TextStyle(
              color: navy,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          ...ethiopianMonths.asMap().entries.map((entry) {
            return Card(
              color: Colors.white,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor:
                      brightBlue.withValues(alpha: 0.12),
                  child: Text(
                    '${entry.key + 1}',
                    style: const TextStyle(
                      color: navy,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(
                  entry.value,
                  style: const TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  entry.key == 12
                      ? '5 or 6 days'
                      : '30 days',
                ),
              ),
            );
          }),

          const SizedBox(height: 22),

          const Text(
            'Important Holidays',
            style: TextStyle(
              color: navy,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          holidayTile(
            'እንቁጣጣሽ',
            'Ethiopian New Year',
            Icons.celebration,
          ),

          holidayTile(
            'መስቀል',
            'Meskel Celebration',
            Icons.emoji_events,
          ),

          holidayTile(
            'ገና',
            'Ethiopian Christmas',
            Icons.church,
          ),

          holidayTile(
            'ጥምቀት',
            'Timkat Celebration',
            Icons.water_drop,
          ),

          holidayTile(
            'ፋሲካ',
            'Ethiopian Easter — movable date',
            Icons.celebration,
          ),

          const SizedBox(height: 18),

          const Text(
            'Other Calendar Systems',
            style: TextStyle(
              color: navy,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          Card(
            color: Colors.white,
            child: const ListTile(
              leading: Icon(
                Icons.nightlight_round,
                color: brightBlue,
              ),
              title: Text('Hijri / Islamic Calendar'),
              subtitle: Text(
                'Lunar calendar support and moon-sighting '
                'adjustment are pending.',
              ),
            ),
          ),

          const Card(
            color: Colors.white,
            child: ListTile(
              leading: Icon(
                Icons.notifications_active,
                color: gold,
              ),
              title: Text('Holiday Notifications'),
              subtitle: Text(
                'Holiday reminders one day before and during '
                'the holiday require notification integration.',
              ),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Calendar accuracy note: Ethiopian date conversion '
            'in this UI is an initial calculation. Official '
            'holiday datasets, Orthodox movable holidays and '
            'Hijri moon-sighting adjustments still require '
            'verification and integration.',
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

// ------------------------------------------------------------
// CITY GO ADDIS — RIDE HISTORY PAGE
// ------------------------------------------------------------


class CityGoHistoryPage extends StatefulWidget {
  const CityGoHistoryPage({super.key});

  @override
  State<CityGoHistoryPage> createState() =>
      _CityGoHistoryPageState();
}
class CityGoRideHistoryStore {
  static const String _key = 'citygo_ride_history';

  static Future<void> saveRide(
    Map<String, dynamic> ride,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);

    List<Map<String, dynamic>> rides = [];

    if (raw != null && raw.isNotEmpty) {
      try {
        rides = (jsonDecode(raw) as List)
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      } catch (_) {
        rides = [];
      }
    }

    rides.insert(0, Map<String, dynamic>.from(ride));
    await prefs.setString(_key, jsonEncode(rides));
  }

  static Future<List<Map<String, dynamic>>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);

    if (raw == null || raw.isEmpty) return [];

    try {
      return (jsonDecode(raw) as List)
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } catch (_) {
      return [];
    }
  }
}
class _CityGoHistoryPageState extends State<CityGoHistoryPage> {
  late Future<List<Map<String, dynamic>>> ridesFuture;

  @override
  void initState() {
    super.initState();
    ridesFuture = CityGoRideHistoryStore.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text('Ride History'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CITY GO ADDIS',
                  style: TextStyle(
                    color: gold,
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Your Trips',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'የጉዞ ታሪክዎ',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          FutureBuilder<List<Map<String, dynamic>>>(
            future: ridesFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (snapshot.hasError) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'Unable to load ride history.',
                    ),
                  ),
                );
              }

              final rides = snapshot.data ?? [];

              if (rides.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.history,
                        size: 65,
                        color: brightBlue,
                      ),
                      SizedBox(height: 14),
                      Text(
                        'No Trips Yet',
                        style: TextStyle(
                          color: navy,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Your completed and cancelled trips '
                        'will appear here.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'የተጠናቀቁና የተሰረዙ ጉዞዎችዎ '
                        'እዚህ ይታያሉ።',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54),
                      ),
                    ],
                  ),
                );
              }

              return Column(
                children: rides.map((ride) {
                  final status =
                      ride['rideStatus']?.toString() ?? 'Unknown';
                  final pickup =
                      ride['pickup']?.toString() ?? 'Not specified';
                  final destination =
                      ride['destination']?.toString() ??
                          'Not specified';
                  final role =
                      ride['role']?.toString() ?? '';
                  final tripId =
                      ride['tripId']?.toString() ?? '';
                  final createdAt =
                      ride['createdAt']?.toString() ?? '';

                  final fare =
                      ride['fare']?.toString() ?? '0';
                  final commission =
                      ride['commission']?.toString() ?? '0';
                  final driverReceives =
                      ride['driverReceives']?.toString() ?? '0';

                  DateTime? tripDate =
                      DateTime.tryParse(createdAt);

                  return Card(
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.directions_car,
                                color: brightBlue,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  status,
                                  style: const TextStyle(
                                    color: navy,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Text(
                                role,
                                style: const TextStyle(
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 22),
                          Text('Pickup: $pickup'),
                          const SizedBox(height: 8),
                          Text('Destination: $destination'),
                          const SizedBox(height: 12),
                          Text('Fare: $fare ETB'),
                          Text('5% Commission: $commission ETB'),
                          Text('Driver Receives: $driverReceives ETB'),
                          if (tripDate != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Date: ${tripDate.toLocal()}',
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 12,
                              ),
                            ),
                          ],
                          if (tripId.isNotEmpty) ...[
                            const SizedBox(height: 5),
                            Text(
                              'Trip ID: $tripId',
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),

          const SizedBox(height: 10),

          const Card(
            color: Colors.white,
            child: ListTile(
              leading: Icon(
                Icons.info_outline,
                color: brightBlue,
              ),
              title: Text('History Storage'),
              subtitle: Text(
                'Ride history is currently stored locally '
                'on this device. Shared cloud history requires '
                'backend integration.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}


 // ------------------------------------------------------------
 // CITY GO ADDIS — PASSENGER AND DRIVER REVIEWS
 // ------------------------------------------------------------

class CityGoReviewStore {
  static final List<Map<String, dynamic>> reviews = [];
}

class CityGoReviewsPage extends StatefulWidget {
  final bool isDriver;

  const CityGoReviewsPage({
    super.key,
    required this.isDriver,
  });

  @override
  State<CityGoReviewsPage> createState() =>
      _CityGoReviewsPageState();
}

class _CityGoReviewsPageState
    extends State<CityGoReviewsPage> {
  int rating = 5;

  final TextEditingController commentController =
      TextEditingController();

  bool submitted = false;

  String get reviewer =>
      widget.isDriver ? 'Driver' : 'Passenger';

  String get reviewedPerson =>
      widget.isDriver ? 'Passenger' : 'Driver';

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  void submitReview() {
    final comment = commentController.text.trim();

    if (comment.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please write your feedback before submitting.',
          ),
        ),
      );
      return;
    }

    setState(() {
      CityGoReviewStore.reviews.add({
        'reviewer': reviewer,
        'reviewedPerson': reviewedPerson,
        'rating': rating,
        'comment': comment,
        'date': DateTime.now().toIso8601String(),
      });

      submitted = true;
    });
  }

  Widget starSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        final star = index + 1;

        return IconButton(
          onPressed: () {
            setState(() {
              rating = star;
            });
          },
          icon: Icon(
            star <= rating ? Icons.star : Icons.star_border,
            color: gold,
            size: 38,
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text('Trip Review'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(
            Icons.rate_review,
            color: brightBlue,
            size: 65,
          ),

          const SizedBox(height: 15),

          Text(
            submitted
                ? 'Thank You!'
                : 'Rate Your ${reviewedPerson}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: navy,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            submitted
                ? 'Your feedback has been saved in this demo.'
                : '$reviewer: Please review the $reviewedPerson after the trip.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 15,
            ),
          ),

          const SizedBox(height: 25),

          if (!submitted) ...[
            const Text(
              'Your Star Rating',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: navy,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            starSelector(),

            Text(
              '$rating / 5 Stars',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: navy,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Written Feedback',
              style: TextStyle(
                color: navy,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: commentController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Write your experience here...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: submitReview,
                icon: const Icon(Icons.send),
                label: const Text('Submit Review'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: brightBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ),
          ],

          if (submitted) ...[
            const Icon(
              Icons.check_circle,
              color: green,
              size: 55,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Finish'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ------------------------------------------------------------
// CITY GO ADDIS — SAFETY PAGE
// ------------------------------------------------------------

class CityGoSafetyPage extends StatefulWidget {
  const CityGoSafetyPage({super.key});

  @override
  State<CityGoSafetyPage> createState() =>
      _CityGoSafetyPageState();
}

class _CityGoSafetyPageState extends State<CityGoSafetyPage> {
  final TextEditingController reportController =
      TextEditingController();

  final List<String> reports = [];

  @override
  void dispose() {
    reportController.dispose();
    super.dispose();
  }

  void submitReport() {
    final message = reportController.text.trim();

    if (message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('እባክዎ የችግሩን መግለጫ ያስገቡ።'),
        ),
      );
      return;
    }

    setState(() {
      reports.insert(0, message);
      reportController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('ሪፖርትዎ በዚህ ሙከራ ላይ ተመዝግቧል።'),
      ),
    );
  }

  Widget safetyTile({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: brightBlue, size: 30),
        title: Text(
          title,
          style: const TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(description),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text('Safety & Support'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Icon(
            Icons.shield_outlined,
            color: brightBlue,
            size: 65,
          ),
          const SizedBox(height: 10),
          const Text(
            'Your Safety Matters',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: navy,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),

          safetyTile(
            icon: Icons.lock,
            title: 'Phone Number Privacy',
            description:
                'Your real phone number must remain private. '
                'Masked calling and messaging are planned '
                'for accepted orders only.',
          ),

          safetyTile(
            icon: Icons.location_on,
            title: 'Location Privacy',
            description:
                'Pickup and trip location details should be '
                'shared only according to the accepted trip rules.',
          ),

          safetyTile(
            icon: Icons.notifications_active,
            title: 'Trip Alerts',
            description:
                'Notifications for accepted, arrived, started '
                'and completed trips are planned.',
          ),

          safetyTile(
            icon: Icons.report_problem,
            title: 'Report a Safety Problem',
            description:
                'Send a report about a safety concern or '
                'inappropriate behaviour.',
          ),

          const SizedBox(height: 12),

          const Text(
            'Safety Report',
            style: TextStyle(
              color: navy,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          TextField(
            controller: reportController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Describe the problem...',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: submitReport,
              icon: const Icon(Icons.send),
              label: const Text('Submit Safety Report'),
              style: ElevatedButton.styleFrom(
                backgroundColor: brightBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(15),
              ),
            ),
          ),

          const SizedBox(height: 22),

          const Text(
            'SOS Emergency',
            style: TextStyle(
              color: coral,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'The SOS section is currently a UI foundation. '
            'It does not contact police, ambulance or emergency '
            'services. Real emergency integration is pending.',
            style: TextStyle(color: Colors.black87),
          ),

          const SizedBox(height: 20),

          const Text(
            'My Local Reports',
            style: TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),

          const SizedBox(height: 8),

          if (reports.isEmpty)
            const Text('No reports submitted yet.')
          else
            ...reports.map(
              (report) => Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.description,
                    color: brightBlue,
                  ),
                  title: Text(report),
                ),
              ),
            ),
        ],
      ),
    );
  }
}


// ------------------------------------------------------------
// CITY GO ADDIS — PROFILE PAGE
// ------------------------------------------------------------

class CityGoProfilePage extends StatefulWidget {
  const CityGoProfilePage({super.key});

  @override
  State<CityGoProfilePage> createState() =>
      _CityGoProfilePageState();
}

class _CityGoProfilePageState
    extends State<CityGoProfilePage> {
  final TextEditingController nameController =
      TextEditingController();

  final TextEditingController phoneController =
      TextEditingController();

  final TextEditingController emailController =
      TextEditingController();

  final TextEditingController faydaController =
      TextEditingController();

  final TextEditingController licenseController =
      TextEditingController();

  final TextEditingController vehicleController =
      TextEditingController();

  String selectedRole = 'Passenger';
  String selectedLanguage = 'English';

  bool profileSaved = false;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    faydaController.dispose();
    licenseController.dispose();
    vehicleController.dispose();
    super.dispose();
  }

  void saveProfile() {
    if (nameController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter your name, phone number and email.',
          ),
        ),
      );
      return;
    }

    if (selectedRole == 'Driver' &&
        licenseController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Driver licence information is required.',
          ),
        ),
      );
      return;
    }

    setState(() {
      profileSaved = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Profile saved locally in this demo.',
        ),
      ),
    );
  }

  Widget profileField({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              hintText: hint,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const CircleAvatar(
            radius: 43,
            backgroundColor: navy,
            child: Icon(
              Icons.person,
              size: 48,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            'CITY GO ADDIS Account',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: navy,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 22),

          // MY REVIEWS
          Card(
            color: Colors.white,
            child: ListTile(
              leading: const Icon(
                Icons.star,
                color: gold,
                size: 30,
              ),
              title: const Text(
                'My Reviews',
                style: TextStyle(
                  color: navy,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: const Text(
                'View your ratings and comments',
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios,
                color: navy,
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const CityGoMyReviewsPage(),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 22),

          const Text(
            'Account Type',
            style: TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          DropdownButtonFormField<String>(
            value: selectedRole,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: const [
              DropdownMenuItem(
                value: 'Passenger',
                child: Text('Passenger / ተሳፋሪ'),
              ),
              DropdownMenuItem(
                value: 'Driver',
                child: Text('Driver / ሹፌር'),
              ),
            ],
            onChanged: (value) {
              if (value == null) return;

              setState(() {
                selectedRole = value;
                profileSaved = false;
              });
            },
          ),

          const SizedBox(height: 20),

          profileField(
            label: 'Full Name',
            hint: 'Enter your full name',
            controller: nameController,
          ),

          profileField(
            label: 'Phone Number',
            hint: 'Enter your phone number',
            controller: phoneController,
            keyboardType: TextInputType.phone,
          ),

          profileField(
            label: 'Email Address',
            hint: 'Enter your email',
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
          ),

          profileField(
            label: 'Fayda ID',
            hint: 'Fayda verification information',
            controller: faydaController,
          ),

          if (selectedRole == 'Driver') ...[
            const Divider(height: 25),

            const Text(
              'Driver Information',
              style: TextStyle(
                color: navy,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            profileField(
              label: 'Driver Licence Number',
              hint: 'Enter your driving licence number',
              controller: licenseController,
            ),

            profileField(
              label: 'Vehicle Details (Optional)',
              hint: 'Enter vehicle details if applicable',
              controller: vehicleController,
            ),

            const Text(
              'Driver licence information is required. '
              'Vehicle details are optional unless required '
              'for your vehicle or service.',
              style: TextStyle(color: Colors.black54),
            ),
          ],

          const Divider(height: 30),

          const Text(
            'App Language',
            style: TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          DropdownButtonFormField<String>(
            value: selectedLanguage,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: const [
              DropdownMenuItem(
                value: 'English',
                child: Text('English'),
              ),
              DropdownMenuItem(
                value: 'Amharic',
                child: Text('አማርኛ'),
              ),
            ],
            onChanged: (value) {
              if (value == null) return;

              setState(() {
                selectedLanguage = value;
              });
            },
          ),

          const SizedBox(height: 22),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: saveProfile,
              icon: const Icon(Icons.save),
              label: const Text('Save Profile'),
              style: ElevatedButton.styleFrom(
                backgroundColor: brightBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
            ),
          ),

          if (profileSaved)
            const Padding(
              padding: EdgeInsets.only(top: 14),
              child: Text(
                'Profile information saved in this demo.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

          const SizedBox(height: 20),

          const Text(
            'Privacy: Your phone number must not be shown '
            'to the other party. Masked calling and messaging '
            'after ride acceptance require backend integration.',
            style: TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }
}

  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const CircleAvatar(
            radius: 43,
            backgroundColor: navy,
            child: Icon(
              Icons.person,
              size: 48,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            'CITY GO ADDIS Account',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: navy,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 22),

          const Text(
            'Account Type',
            style: TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          DropdownButtonFormField<String>(
            value: selectedRole,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: const [
              DropdownMenuItem(
                value: 'Passenger',
                child: Text('Passenger / ተሳፋሪ'),
              ),
              DropdownMenuItem(
                value: 'Driver',
                child: Text('Driver / ሹፌር'),
              ),
            ],
            onChanged: (value) {
              if (value == null) return;

              setState(() {
                selectedRole = value;
                profileSaved = false;
              });
            },
          ),

          const SizedBox(height: 18),

          Card(
            color: Colors.white,
            child: ListTile(
              leading: const Icon(
                Icons.star,
                color: gold,
                size: 30,
              ),
              title: const Text(
                'My Reviews',
                style: TextStyle(
                  color: navy,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: const Text(
                'View your ratings and comments',
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios,
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const CityGoMyReviewsPage(),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 20),

          profileField(
            label: 'Full Name',
            hint: 'Enter your full name',
            controller: nameController,
          ),

          profileField(
            label: 'Phone Number',
            hint: 'Enter your phone number',
            controller: phoneController,
            keyboardType: TextInputType.phone,
          ),

          profileField(
            label: 'Email Address',
            hint: 'Enter your email',
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
          ),

          profileField(
            label: 'Fayda ID',
            hint: 'Fayda verification information',
            controller: faydaController,
          ),

          if (selectedRole == 'Driver') ...[
            const Divider(height: 25),

            const Text(
              'Driver Information',
              style: TextStyle(
                color: navy,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            profileField(
              label: 'Driver Licence Number',
              hint: 'Enter your driving licence number',
              controller: licenseController,
            ),

            profileField(
              label: 'Vehicle Details (Optional)',
              hint: 'Enter vehicle details if applicable',
              controller: vehicleController,
            ),

            const Text(
              'Driver licence information is required. '
              'Vehicle details are optional unless required '
              'for your vehicle or service.',
              style: TextStyle(color: Colors.black54),
            ),
          ],

          const Divider(height: 30),

          const Text(
            'App Language',
            style: TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          DropdownButtonFormField<String>(
            value: selectedLanguage,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: const [
              DropdownMenuItem(
                value: 'English',
                child: Text('English'),
              ),
              DropdownMenuItem(
                value: 'Amharic',
                child: Text('አማርኛ'),
              ),
            ],
            onChanged: (value) {
              if (value == null) return;

              setState(() {
                selectedLanguage = value;
              });
            },
          ),

          const SizedBox(height: 22),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: saveProfile,
              icon: const Icon(Icons.save),
              label: const Text('Save Profile'),
              style: ElevatedButton.styleFrom(
                backgroundColor: brightBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
            ),
          ),

          if (profileSaved)
            const Padding(
              padding: EdgeInsets.only(top: 14),
              child: Text(
                'Profile information saved in this demo.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

          const SizedBox(height: 20),

          const Text(
            'Privacy: Your phone number must not be shown '
            'to the other party. Masked calling and messaging '
            'after ride acceptance require backend integration.',
            style: TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------
// CITY GO ADDIS — MY REVIEWS PAGE
// ------------------------------------------------------------

class CityGoMyReviewsPage extends StatelessWidget {
  const CityGoMyReviewsPage({super.key});

  Widget reviewSection({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: gold,
                  size: 25,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: navy,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Text(
              description,
              style: const TextStyle(
                color: Colors.black54,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'No submitted reviews are available yet.',
              style: TextStyle(
                color: navy,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,

      appBar: AppBar(
        title: const Text('My Reviews'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Your Ratings & Reviews',
            style: TextStyle(
              color: navy,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Your review history will appear here '
            'after completed trips. Driver and vehicle '
            'feedback are displayed separately.',
            style: TextStyle(
              color: Colors.black54,
            ),
          ),

          const SizedBox(height: 18),

          // DRIVER REVIEW
          reviewSection(
            icon: Icons.person,
            title: 'Driver Rating & Review',
            description:
                'Your 1–5 star rating and written '
                'comment about the driver.',
          ),

          // VEHICLE REVIEW
          reviewSection(
            icon: Icons.directions_car,
            title: 'Vehicle Rating & Review',
            description:
                'Your 1–5 star rating and written '
                'comment about the vehicle, '
                'when a vehicle review applies.',
          ),

          const SizedBox(height: 8),

          const Text(
            'Review rules:\n'
            '• A review is required after each completed trip.\n'
            '• Both a 1–5 star rating and written comment are required.\n'
            '• Each participant can review once per trip.\n'
            '• Submitted reviews cannot be edited.\n'
            '• Pending reviews must remain visible until submitted.',
            style: TextStyle(
              color: Colors.black54,
              fontSize: 13,
              height: 1.6,
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Note: Persistent review history and pending-review '
            'reminders still require local storage or backend '
            'integration. This page is currently the UI foundation.',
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
// ------------------------------------------------------------
// CITY GO ADDIS — INTERCITY TRANSPORT
// ------------------------------------------------------------

class CityGoIntercityPage extends StatefulWidget {
  const CityGoIntercityPage({super.key});

  @override
  State<CityGoIntercityPage> createState() =>
      _CityGoIntercityPageState();
}

class _CityGoIntercityPageState
    extends State<CityGoIntercityPage> {
  final List<String> destinations = [
    'Adama',
    'Hawassa',
    'Bahir Dar',
    'Gondar',
    'Dessie',
    'Jimma',
    'Dire Dawa',
    'Harar',
    'Mekelle',
    'Jijiga',
    'Other Destination',
  ];

  String? selectedDestination;
  String selectedVehicle = 'Sedan';
  DateTime? travelDate;

  int passengers = 1;

  final TextEditingController pickupController =
      TextEditingController(text: 'Addis Ababa');

  final TextEditingController otherDestinationController =
      TextEditingController();

  final TextEditingController noteController =
      TextEditingController();

  @override
  void dispose() {
    pickupController.dispose();
    otherDestinationController.dispose();
    noteController.dispose();
    super.dispose();
  }

  Future<void> chooseTravelDate() async {
    final today = DateTime.now();

    final selected = await showDatePicker(
      context: context,
      initialDate: travelDate ?? today,
      firstDate: today,
      lastDate: today.add(
        const Duration(days: 365),
      ),
    );

    if (!mounted) return;

    if (selected != null) {
      setState(() {
        travelDate = selected;
      });
    }
  }

  void submitIntercityRequest() {
    if (pickupController.text.trim().isEmpty) {
      showMessage('እባክዎ የመነሻ ቦታ ያስገቡ።');
      return;
    }

    if (selectedDestination == null) {
      showMessage('እባክዎ መድረሻ ይምረጡ።');
      return;
    }

    if (travelDate == null) {
      showMessage('እባክዎ የጉዞ ቀን ይምረጡ።');
      return;
    }

    if (selectedDestination == 'Other Destination' &&
        otherDestinationController.text.trim().isEmpty) {
      showMessage('እባክዎ ሌላውን መድረሻ ይጻፉ።');
      return;
    }

    final destination =
        selectedDestination == 'Other Destination'
            ? otherDestinationController.text.trim()
            : selectedDestination!;

    final notes = noteController.text.trim().isEmpty
        ? 'None'
        : noteController.text.trim();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Intercity Request'),
        content: Text(
          'Pickup: ${pickupController.text.trim()}\n'
          'Destination: $destination\n'
          'Vehicle: $selectedVehicle\n'
          'Passengers: $passengers\n'
          'Travel date: ${travelDate!.day}/'
          '${travelDate!.month}/${travelDate!.year}\n'
          'Additional Information: $notes\n\n'
          'This is a local demo request. '
          'Driver matching and booking confirmation '
          'require backend integration.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 8,
        top: 16,
      ),
      child: Text(
        title,
        style: const TextStyle(
          color: navy,
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  InputDecoration fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text('Intercity Travel'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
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
                Icon(
                  Icons.directions_bus,
                  color: gold,
                  size: 42,
                ),
                SizedBox(height: 12),
                Text(
                  'Travel Beyond Addis Ababa',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Book a separate intercity journey '
                  'with CITY GO ADDIS.',
                  style: TextStyle(
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          sectionTitle('Pickup Location'),

          TextField(
            controller: pickupController,
            decoration: fieldDecoration('Starting location'),
          ),

          sectionTitle('Destination'),

          DropdownButtonFormField<String>(
            value: selectedDestination,
            isExpanded: true,
            decoration: fieldDecoration('Choose destination'),
            items: destinations.map((destination) {
              return DropdownMenuItem<String>(
                value: destination,
                child: Text(destination),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedDestination = value;
              });
            },
          ),

          if (selectedDestination == 'Other Destination') ...[
            const SizedBox(height: 12),
            TextField(
              controller: otherDestinationController,
              decoration: fieldDecoration(
                'Enter your destination',
              ),
            ),
          ],

          sectionTitle('Vehicle Type'),

          DropdownButtonFormField<String>(
            value: selectedVehicle,
            decoration: fieldDecoration('Choose vehicle'),
            items: const [
              DropdownMenuItem(
                value: 'Sedan',
                child: Text('Sedan'),
              ),
              DropdownMenuItem(
                value: 'SUV',
                child: Text('SUV'),
              ),
              DropdownMenuItem(
                value: '4x4',
                child: Text('4x4'),
              ),
              DropdownMenuItem(
                value: 'Van',
                child: Text('Van'),
              ),
              DropdownMenuItem(
                value: 'Minibus',
                child: Text('Minibus'),
              ),
              DropdownMenuItem(
                value: 'Bus',
                child: Text('Bus'),
              ),
            ],
            onChanged: (value) {
              if (value == null) return;

              setState(() {
                selectedVehicle = value;
              });
            },
          ),

          sectionTitle('Number of Passengers'),

          Row(
            children: [
              IconButton(
                onPressed: passengers > 1
                    ? () {
                        setState(() {
                          passengers--;
                        });
                      }
                    : null,
                icon: const Icon(
                  Icons.remove_circle_outline,
                ),
              ),
              Text(
                '$passengers',
                style: const TextStyle(
                  color: navy,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: passengers < 50
                    ? () {
                        setState(() {
                          passengers++;
                        });
                      }
                    : null,
                icon: const Icon(
                  Icons.add_circle_outline,
                ),
              ),
            ],
          ),

          sectionTitle('Travel Date'),

          OutlinedButton.icon(
            onPressed: chooseTravelDate,
            icon: const Icon(Icons.calendar_month),
            label: Text(
              travelDate == null
                  ? 'Select Travel Date'
                  : '${travelDate!.day}/'
                      '${travelDate!.month}/'
                      '${travelDate!.year}',
            ),
          ),

          sectionTitle('Additional Information'),

          TextField(
            controller: noteController,
            maxLines: 3,
            decoration: fieldDecoration(
              'Optional travel notes',
            ),
          ),

          const SizedBox(height: 22),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: submitIntercityRequest,
              icon: const Icon(Icons.send),
              label: const Text('Request Intercity Trip'),
              style: ElevatedButton.styleFrom(
                backgroundColor: brightBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
            ),
          ),

          const SizedBox(height: 16),

          const Text(
            'Note: This intercity form is separate from '
            'the Addis Ababa local service area. '
            'Real driver availability, prices, payment '
            'and booking confirmation are not connected yet.',
            style: TextStyle(
              color: Colors.black54,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}



// ------------------------------------------------------------
// CITY GO ADDIS — LOCAL NOTIFICATION CENTER FOUNDATION
// ------------------------------------------------------------

class CityGoNotificationCenter extends StatefulWidget {
  const CityGoNotificationCenter({super.key});

  @override
  State<CityGoNotificationCenter> createState() =>
      _CityGoNotificationCenterState();
}

class _CityGoNotificationCenterState
    extends State<CityGoNotificationCenter> {
  final List<Map<String, String>> notifications = [
    {
      'title': 'Welcome to CITY GO ADDIS',
      'message': 'Your city, your ride, your choice.',
      'type': 'welcome',
    },
  ];

  void addDemoNotification(String title, String message) {
    setState(() {
      notifications.insert(0, {
        'title': title,
        'message': message,
        'type': 'trip',
      });
    });
  }

  void clearNotifications() {
    setState(() {
      notifications.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: clearNotifications,
            tooltip: 'Clear notifications',
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: notifications.isEmpty
          ? const Center(
              child: Text('No notifications yet.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final item = notifications[index];

                return Card(
                  color: Colors.white,
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: bg,
                      child: Icon(
                        Icons.notifications_active,
                        color: brightBlue,
                      ),
                    ),
                    title: Text(
                      item['title'] ?? '',
                      style: const TextStyle(
                        color: navy,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(item['message'] ?? ''),
                  ),
                );
              },
            ),
    );
  }
}

// ------------------------------------------------------------
// CITY GO ADDIS — APP LANGUAGE FOUNDATION
// ------------------------------------------------------------

class CityGoLanguage {
  static String currentLanguage = 'English';

  static const Map<String, Map<String, String>> translations = {
    'English': {
      'home': 'Home',
      'calendar': 'Calendar',
      'history': 'History',
      'safety': 'Safety',
      'profile': 'Profile',
      'choose_service': 'Choose Your Service',
      'machinery': 'Machinery',
      'heavy_trucks': 'Heavy Trucks',
      'light_vehicles': 'Light Vehicles',
      'cargo': 'Cargo',
      'pickup': 'Choose Pickup Location',
      'destination': 'Choose Destination',
      'call_city_go': 'Call CITY GO',
      'passenger': 'Passenger',
      'driver': 'Driver',
      'notifications': 'Notifications',
      'review': 'Trip Review',
      'ethiopian_new_year': 'Happy Ethiopian New Year!',
    },
    'Amharic': {
      'home': 'መነሻ',
      'calendar': 'ቀን መቁጠሪያ',
      'history': 'ታሪክ',
      'safety': 'ደህንነት',
      'profile': 'መገለጫ',
      'choose_service': 'አገልግሎት ይምረጡ',
      'machinery': 'ማሽነሪ',
      'heavy_trucks': 'ከባድ ትራኮች',
      'light_vehicles': 'ቀላል ተሽከርካሪዎች',
      'cargo': 'ካርጎ',
      'pickup': 'የመነሻ ቦታ ይምረጡ',
      'destination': 'የመድረሻ ቦታ ይምረጡ',
      'call_city_go': 'ሲቲጎ መጥራት',
      'passenger': 'ተሳፋሪ',
      'driver': 'ሹፌር',
      'notifications': 'ማሳወቂያዎች',
      'review': 'የጉዞ ግምገማ',
      'ethiopian_new_year': 'እንኳን አደረሳችሁ!',
    },
  };

  static String text(String key) {
    return translations[currentLanguage]?[key] ??
        translations['English']?[key] ??
        key;
  }

  static void changeLanguage(String language) {
    if (translations.containsKey(language)) {
      currentLanguage = language;
    }
  }
}


// ------------------------------------------------------------
// CITY GO ADDIS — LANGUAGE SETTINGS PAGE
// ------------------------------------------------------------

class CityGoLanguagePage extends StatefulWidget {
  const CityGoLanguagePage({super.key});

  @override
  State<CityGoLanguagePage> createState() =>
      _CityGoLanguagePageState();
}

class _CityGoLanguagePageState extends State<CityGoLanguagePage> {
  String language = CityGoLanguage.currentLanguage;

  void selectLanguage(String value) {
    setState(() {
      language = value;
      CityGoLanguage.changeLanguage(value);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          value == 'Amharic'
              ? 'ቋንቋው ወደ አማርኛ ተቀይሯል።'
              : 'Language changed to English.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text('Language / ቋንቋ'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.language,
              color: brightBlue,
              size: 65,
            ),
            const SizedBox(height: 20),
            const Text(
              'Choose Your Language',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: navy,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 25),
            RadioListTile<String>(
              value: 'English',
              groupValue: language,
              title: const Text('English'),
              onChanged: (value) {
                if (value != null) selectLanguage(value);
              },
            ),
            RadioListTile<String>(
              value: 'Amharic',
              groupValue: language,
              title: const Text('አማርኛ'),
              onChanged: (value) {
                if (value != null) selectLanguage(value);
              },
            ),
            const SizedBox(height: 20),
            const Text(
              'The language selection foundation is ready. '
              'Connecting every screen and saving the preference '
              'between app launches requires further integration.',
              style: TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}


// ------------------------------------------------------------
// CITY GO ADDIS — TRIP MESSAGE FOUNDATION
// ------------------------------------------------------------

class CityGoTripMessages {
  static String accepted(bool amharic) {
    return amharic
        ? 'ጉዞዎ ተቀባይነት አግኝቷል።'
        : 'Your trip has been accepted.';
  }

  static String driverArrived(bool amharic) {
    return amharic
        ? 'ሹፌሩ ደርሷል።'
        : 'Your driver has arrived.';
  }

  static String tripStarted(bool amharic) {
    return amharic
        ? 'ጉዞዎ ተጀምሯል።'
        : 'Your trip has started.';
  }

  static String tripCompleted(bool amharic) {
    return amharic
        ? 'ጉዞዎ ተጠናቋል።'
        : 'Your trip has been completed.';
  }

  static String destinationReached(bool amharic) {
    return amharic
        ? 'መድረሻዎ ደርሰዋል።'
        : 'You have reached your destination.';
  }

  static String newYearGreeting() {
    return 'እንኳን አደረሳችሁ!';
  }
}
