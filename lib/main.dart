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

    if (pickup.trim().isEmpty || destination.trim().isEmpty) {
      throw Exception('Pickup and destination are required');
    }

    if (fare <= 0) {
      throw Exception('Fare must be greater than zero');
    }

    final ride = await db.collection('rides').add({
      'passengerUid': user.uid,
      'pickup': pickup.trim(),
      'destination': destination.trim(),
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

    if (rideId.trim().isEmpty) {
      throw Exception('Ride ID is required');
    }

    final rideRef = db.collection('rides').doc(rideId);

    await db.runTransaction((transaction) async {
      final snapshot = await transaction.get(rideRef);

      if (!snapshot.exists) {
        throw Exception('Ride not found');
      }

      final data = snapshot.data();

      if (data == null || data['status'] != 'requested') {
        throw Exception('This ride is no longer available');
      }

      transaction.update(rideRef, {
        'driverUid': user.uid,
        'status': 'accepted',
        'acceptedAt': FieldValue.serverTimestamp(),
      });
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
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  navy.withValues(alpha: 0.45),
                  Colors.transparent,
                  navy.withValues(alpha: 0.65),
                ],
              ),
            ),
          ),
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
                        Shadow(color: navy, blurRadius: 5),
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
                    color: navy.withValues(alpha: 0.90),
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
                      Shadow(color: navy, blurRadius: 5),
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
                      Shadow(color: navy, blurRadius: 4),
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
      'Wheel Loader': 'assets/images/wheel_loader.jpg',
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
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: brightBlue,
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
        title: Text(service),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          serviceHero(),
          const SizedBox(height: 18),
          Text(
            selectionPrompt,
            style: const TextStyle(
              color: navy,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          ...serviceItems.map(
            (item) => serviceItemCard(context, item),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------
// CITY GO ADDIS — SERVICE ITEM / LISTING PAGE
// ------------------------------------------------------------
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
        padding: const EdgeInsets.all(14),
        children: [
          serviceHero(),
          const SizedBox(height: 18),
          Text(
            selectionPrompt,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: navy,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 14),
          ...serviceItems.map(
            (item) => serviceItemCard(context, item),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              'CITY GO ADDIS • Your city. Your journey.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: gold,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------
// CITY GO ADDIS — SERVICE ITEM / LISTING PAGE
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

  final ImagePicker picker = ImagePicker();

  final List<XFile> selectedPhotos = [];

  XFile? selectedVideo;
  VideoPlayerController? videoController;

  bool operatorIncluded = false;
  DateTime? selectedBookingDate;

  bool get isMachineryOrHeavyTruck =>
      widget.service == 'Machinery' ||
      widget.service == 'Heavy Trucks';

  @override
  void dispose() {
    locationController.dispose();
    priceController.dispose();
    periodController.dispose();
    videoController?.dispose();
    super.dispose();
  }

  Future<void> pickPhotos() async {
    try {
      final photos = await picker.pickMultiImage(
        imageQuality: 85,
      );

      if (!mounted || photos.isEmpty) return;

      setState(() {
        selectedPhotos.addAll(photos);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Photo selection failed: $e')),
      );
    }
  }

  Future<void> pickVideo() async {
    try {
      final video = await picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(minutes: 1),
      );

      if (!mounted || video == null) return;

      // The selected video is retained for upload.
      // Video preview playback must use a web/mobile-compatible
      // implementation before enabling playback on every platform.
      setState(() {
        selectedVideo = video;
      });

      showMessage('Video selected successfully.');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Video selection failed: $e')),
      );
    }
  }

  Future<void> chooseRentalDate() async {
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 120)),
    );

    if (!mounted || date == null) return;

    setState(() {
      selectedBookingDate = date;
    });
  }

  void removePhoto(int index) {
    setState(() {
      selectedPhotos.removeAt(index);
    });
  }

  Future<void> submitListing() async {
    final price = double.tryParse(
      priceController.text.trim(),
    );

    if (selectedPhotos.isEmpty) {
      showMessage('Please upload at least one photo.');
      return;
    }

    if (isMachineryOrHeavyTruck && selectedVideo == null) {
      showMessage('Please upload a video up to 1 minute.');
      return;
    }

    if (locationController.text.trim().isEmpty ||
        price == null ||
        price <= 0 ||
        periodController.text.trim().isEmpty) {
      showMessage(
        'Please complete location, price and rental period.',
      );
      return;
    }

    if (isMachineryOrHeavyTruck) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Listing fee'),
          content: const Text(
            'A listing fee of 1,000 ETB is required '
            'for each machinery or heavy-truck advertisement. '
            'This is separate from the 5% service commission. '
            'Payment verification is not connected yet. '
            'Your advertisement will not be published.',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: const Text('Continue'),
            ),
          ],
        ),
      );

      if (!mounted || confirmed != true) return;

      showMessage(
        'Listing saved as a local draft only. '
        'Payment verification is pending; not published.',
      );
      return;
    }

    showMessage(
      'Listing is a local demo only. '
      'Publishing backend is not connected.',
    );
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget buildPhotoPreview() {
    if (selectedPhotos.isEmpty) {
      return const Text('No photos selected yet.');
    }

    return SizedBox(
      height: 105,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: selectedPhotos.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(right: 9),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: FutureBuilder<Uint8List>(
                    future: selectedPhotos[index].readAsBytes(),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        return Image.memory(
                          snapshot.data!,
                          width: 110,
                          height: 105,
                          fit: BoxFit.cover,
                        );
                      }

                      return Container(
                        width: 110,
                        height: 105,
                        color: const Color(0xFFEAF0FA),
                        child: const Center(
                          child: CircularProgressIndicator(),
                        ),
                      );
                    },
                  ),
                ),
                Positioned(
                  right: 3,
                  top: 3,
                  child: IconButton(
                    onPressed: () => removePhoto(index),
                    icon: const Icon(
                      Icons.cancel,
                      color: Colors.red,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget buildVideoPreview() {
    if (selectedVideo == null) {
      return const Text('No video selected yet.');
    }

    return Card(
      child: ListTile(
        leading: const Icon(
          Icons.video_file,
          color: navy,
          size: 32,
        ),
        title: const Text('Video selected'),
        subtitle: Text(selectedVideo!.name),
        trailing: IconButton(
          onPressed: () {
            setState(() {
              selectedVideo = null;
            });
          },
          icon: const Icon(Icons.delete_outline),
        ),
      ),
    );
  }

  Widget field({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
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
        title: Text(widget.item),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            widget.item,
            style: const TextStyle(
              color: navy,
              fontSize: 23,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            widget.service,
            style: const TextStyle(
              color: brightBlue,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),

          const Text(
            'Upload photos',
            style: TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: pickPhotos,
            icon: const Icon(Icons.photo_library),
            label: const Text('Choose photos'),
          ),
          buildPhotoPreview(),

          const SizedBox(height: 18),
          const Text(
            'Video (maximum 1 minute)',
            style: TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
            ),
          ),
          OutlinedButton.icon(
            onPressed: pickVideo,
            icon: const Icon(Icons.video_library),
            label: const Text('Choose video'),
          ),
          buildVideoPreview(),

          const SizedBox(height: 18),

          // Exact owner location is collected privately.
          // It must never be shown to renters.
          field(
            label: 'Private location for CITY GO ADDIS staff',
            controller: locationController,
          ),
          field(
            label: 'Price (ETB)',
            controller: priceController,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
          ),
          field(
            label: 'Rental period',
            controller: periodController,
          ),

          if (widget.service == 'Machinery')
            SwitchListTile(
              value: operatorIncluded,
              onChanged: (value) {
                setState(() {
                  operatorIncluded = value;
                });
              },
              title: const Text('Operator included'),
              activeColor: brightBlue,
            ),

          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: submitListing,

          style: ElevatedButton.styleFrom(
            backgroundColor: green,
            foregroundColor: Colors.white,
          ),
          child: const Text('Accept ride'),
        ),
        ElevatedButton(
          onPressed: () => updateRideStatus('Driver arrived'),
          child: const Text('I have arrived'),
        ),
        ElevatedButton(
          onPressed: () => updateRideStatus('Trip started'),
          child: const Text('Start trip'),
        ),
        ElevatedButton(
          onPressed: completeTrip,
          style: ElevatedButton.styleFrom(
            backgroundColor: gold,
            foregroundColor: navy,
          ),
          child: const Text('Complete trip & review'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text('CITY GO ADDIS Ride'),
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
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ride smart. Travel safe.',
                  style: TextStyle(
                    color: gold,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Your city. Your journey.',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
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
            onSelectionChanged: (selection) {
              setState(() {
                isDriver = selection.first;
              });
            },
          ),
          const SizedBox(height: 18),
          if (isDriver)
            driverRequestsPage()
          else
            passengerBookingPage(),
          const SizedBox(height: 20),
          const Text(
            'Backend pending: driver matching, GPS, masked contact, '
            'live trip PIN verification and payments.',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------
// CITY GO ADDIS — CALENDAR PAGE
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

  final Map<String, List<String>> localEvents = {
    '01-01': ['New Year'],
    '01-07': ['Ethiopian Christmas (Genna)'],
    '01-19': ['Timkat (Ethiopian Epiphany)'],
    '03-02': ['Adwa Victory Day'],
    '05-01': ['International Workers’ Day'],
    '05-05': ['Patriots’ Victory Day'],
    '09-11': ['Ethiopian New Year'],
    '09-27': ['Meskel'],
  };

  List<String> get eventsForSelectedDate {
    final key =
        '${selectedDate.month.toString().padLeft(2, '0')}-'
        '${selectedDate.day.toString().padLeft(2, '0')}';

    return localEvents[key] ?? [];
  }

  Future<void> selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (!mounted || date == null) return;

    setState(() {
      selectedDate = date;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text('Calendar & Holidays'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: navy,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  const Text(
                    'CITY GO ADDIS',
                    style: TextStyle(
                      color: gold,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${selectedDate.day}/'
                    '${selectedDate.month}/'
                    '${selectedDate.year}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: selectDate,
            icon: const Icon(Icons.calendar_month),
            label: const Text('Select date'),
          ),
          const SizedBox(height: 15),
          const Text(
            'Holiday / Event',
            style: TextStyle(
              color: navy,
              fontSize: 19,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          if (eventsForSelectedDate.isEmpty)
            const Card(
              child: ListTile(
                leading: Icon(Icons.event_available),
                title: Text('No local holiday recorded for this date.'),
              ),
            )
          else
            ...eventsForSelectedDate.map(
              (event) => Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.celebration,
                    color: gold,
                  ),
                  title: Text(event),
                ),
              ),
            ),
          const SizedBox(height: 20),
          const Text(
            'Calendar data is a local demo. Movable holidays, '
            'official Ethiopian calendar conversion and '
            'external calendar sync are pending.',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
            IconButton(
              onPressed: clearHistory,
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Clear history',
            ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : rides.isEmpty
              ? const Center(
                  child: Text(
                    'No ride history yet.\n'
                    'ገና የጉዞ ታሪክ የለም።',
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: rides.map(rideCard).toList(),
                ),
    );
  }
}

// ------------------------------------------------------------
// CITY GO ADDIS — REVIEW STORE
// ------------------------------------------------------------

class CityGoReviewStore {
  static const String savedReviewsKey =
      'citygo_saved_reviews';

  static const String pendingReviewsKey =
      'citygo_pending_reviews';

  static Future<List<Map<String, dynamic>>> getReviews() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(savedReviewsKey) ?? [];

    return raw.map((entry) {
      try {
        return Map<String, dynamic>.from(jsonDecode(entry));
      } catch (_) {
        return <String, dynamic>{};
      }
    }).where((review) => review.isNotEmpty).toList();
  }

  static Future<List<Map<String, dynamic>>> getPendingReviews() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(pendingReviewsKey) ?? [];

    return raw.map((entry) {
      try {
        return Map<String, dynamic>.from(jsonDecode(entry));
      } catch (_) {
        return <String, dynamic>{};
      }
    }).where((review) => review.isNotEmpty).toList();
  }

  static Future<void> addReview(
    Map<String, dynamic> review,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(savedReviewsKey) ?? [];

    saved.add(jsonEncode(review));
    await prefs.setStringList(savedReviewsKey, saved);
  }

  static Future<void> clearReviews() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(savedReviewsKey);
    await prefs.remove(pendingReviewsKey);
  }
}

// ------------------------------------------------------------
// CITY GO ADDIS — MY REVIEWS PAGE
// ------------------------------------------------------------

class CityGoMyReviewsPage extends StatefulWidget {
  const CityGoMyReviewsPage({super.key});

  @override
  State<CityGoMyReviewsPage> createState() =>
      _CityGoMyReviewsPageState();
}

class _CityGoMyReviewsPageState extends State<CityGoMyReviewsPage> {
  List<Map<String, dynamic>> reviews = [];
  List<Map<String, dynamic>> pendingReviews = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadReviews();
  }

  Future<void> loadReviews() async {
    final saved = await CityGoReviewStore.getReviews();
    final pending = await CityGoReviewStore.getPendingReviews();

    if (!mounted) return;

    setState(() {
      reviews = saved;
      pendingReviews = pending;
      loading = false;
    });
  }

  Widget reviewCard(Map<String, dynamic> review) {
    final stars = review['stars'] as int? ?? 0;
    final comment = review['comment']?.toString() ?? '';
    final role = review['role']?.toString() ?? 'passenger';
    final rideId = review['rideId']?.toString() ?? '';
    final createdAt = review['createdAt']?.toString() ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.star, color: gold),
                const SizedBox(width: 8),
                Text(
                  '$stars / 5',
                  style: const TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  role.toUpperCase(),
                  style: const TextStyle(
                    color: brightBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(comment),
            if (rideId.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Trip ID: $rideId',
                style: const TextStyle(fontSize: 11),
              ),
            ],
            if (createdAt.isNotEmpty) ...[
              const SizedBox(height: 5),
              Text(
                createdAt,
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Reviews / የእኔ ግምገማዎች'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (pendingReviews.isNotEmpty)
                  Card(
                    color: const Color(0xFFFFF4D6),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(
                        'Pending reviews: ${pendingReviews.length}',
                        style: const TextStyle(
                          color: navy,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                if (reviews.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(25),
                    child: Text(
                      'No reviews saved yet.\n'
                      'ገና ግምገማ አልተቀመጠም።',
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  ...reviews.map(reviewCard),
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
  final TextEditingController emergencyContactController =
      TextEditingController();

  final TextEditingController reportController =
      TextEditingController();

  final List<String> localSafetyReports = [];

  bool shareLocation = false;

  @override
  void dispose() {
    emergencyContactController.dispose();
    reportController.dispose();
    super.dispose();
  }

  void submitSafetyReport() {
    final report = reportController.text.trim();

    if (report.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please describe the safety concern.'),
        ),
      );
      return;
    }

    setState(() {
      localSafetyReports.insert(0, report);
      reportController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Safety report saved locally. '
          'It has not been sent to emergency services.',
        ),
      ),
    );
  }

  Widget safetyInfoCard({
    required IconData icon,
    required String title,
    required String description,
    Color color = navy,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(description),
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
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ride smart. Travel safe.',
                  style: TextStyle(
                    color: gold,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Your safety matters to CITY GO ADDIS.',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          safetyInfoCard(
            icon: Icons.verified_user,
            title: 'Verify driver identity',
            description:
                'Driver license and Fayda verification '
                'require backend integration.',
            color: brightBlue,
          ),
          safetyInfoCard(
            icon: Icons.pin,
            title: 'Trip PIN',
            description:
                'Use the trip PIN to help confirm the correct trip '
                'before starting. Live PIN verification is pending.',
            color: green,
          ),
          safetyInfoCard(
            icon: Icons.phone,
            title: 'Privacy',
            description:
                'Masked contact and protected location sharing '
                'require backend integration.',
            color: teal,
          ),
          SwitchListTile(
            title: const Text('Share live location'),
            subtitle: const Text(
              'UI option only. GPS sharing is not connected.',
            ),
            value: shareLocation,
            activeColor: brightBlue,
            onChanged: (value) {
              setState(() {
                shareLocation = value;
              });
            },
          ),
          const SizedBox(height: 10),
          TextField(
            controller: emergencyContactController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Emergency contact (optional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Report a safety concern',
            style: TextStyle(
              color: navy,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: reportController,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'Describe the issue...',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: submitSafetyReport,
            icon: const Icon(Icons.report),
            label: const Text('Submit safety report'),
            style: ElevatedButton.styleFrom(
              backgroundColor: coral,
              foregroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Important: SOS and safety reports are local demo features. '
            'They are not connected to police, ambulance, emergency '
            'services or a CITY GO ADDIS monitoring team. '
            'In an emergency, contact local emergency services directly.',
            style: TextStyle(
              color: Colors.red,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
              
// ------------------------------------------------------------
// CITY GO ADDIS — NOTIFICATIONS PAGE
// ------------------------------------------------------------

class CityGoNotificationsPage extends StatefulWidget {
  const CityGoNotificationsPage({super.key});

  @override
  State<CityGoNotificationsPage> createState() =>
      _CityGoNotificationsPageState();
}

class _CityGoNotificationsPageState
    extends State<CityGoNotificationsPage> {
  final List<Map<String, String>> notifications = [
    {
      'title': 'Welcome to CITY GO ADDIS',
      'message': 'Your city. Your journey.',
      'date': 'Today',
    },
    {
      'title': 'Safety reminder',
      'message': 'Verify trip details before starting your ride.',
      'date': 'Today',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      body: notifications.isEmpty
          ? const Center(
              child: Text('No notifications yet.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notification = notifications[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: navy,
                      child: Icon(
                        Icons.notifications,
                        color: gold,
                      ),
                    ),
                    title: Text(notification['title'] ?? ''),
                    subtitle: Text(notification['message'] ?? ''),
                    trailing: Text(notification['date'] ?? ''),
                  ),
                );
              },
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

class _CityGoProfilePageState extends State<CityGoProfilePage> {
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

  String language = 'English';
  String accountType = 'Passenger';

  bool driverVerified = false;
  bool identityVerified = false;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    faydaController.dispose();
    licenseController.dispose();
    super.dispose();
  }

  Widget profileField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget verificationCard({
    required String title,
    required String subtitle,
    required bool verified,
    required IconData icon,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(
          icon,
          color: verified ? green : brightBlue,
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Icon(
          verified ? Icons.verified : Icons.pending,
          color: verified ? green : Colors.orange,
        ),
      ),
    );
  }

  void saveProfile() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Profile fields are UI only. Secure profile storage '
          'and verification are not connected.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile / መገለጫ'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: gold,
                  child: Icon(
                    Icons.person,
                    color: navy,
                    size: 38,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'CITY GO ADDIS',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Your city. Your journey.',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          profileField(
            label: 'Full name',
            controller: nameController,
          ),
          profileField(
            label: 'Phone number',
            controller: phoneController,
            keyboardType: TextInputType.phone,
          ),
          profileField(
            label: 'Email',
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
          ),
          profileField(
            label: 'Fayda ID (private)',
            controller: faydaController,
          ),
          profileField(
            label: 'Driver license number (private)',
            controller: licenseController,
          ),
          DropdownButtonFormField<String>(
            value: accountType,
            decoration: const InputDecoration(
              labelText: 'Account type',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: 'Passenger',
                child: Text('Passenger'),
              ),
              DropdownMenuItem(
                value: 'Driver',
                child: Text('Driver'),
              ),
              DropdownMenuItem(
                value: 'Service Provider',
                child: Text('Service Provider'),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  accountType = value;
                });
              }
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: language,
            decoration: const InputDecoration(
              labelText: 'Language',
              border: OutlineInputBorder(),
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
              if (value != null) {
                setState(() {
                  language = value;
                });
              }
            },
          ),
          const SizedBox(height: 12),
          verificationCard(
            title: 'Fayda identity verification',
            subtitle: 'Backend verification pending',
            verified: identityVerified,
            icon: Icons.badge,
          ),
          verificationCard(
            title: 'Driver license verification',
            subtitle: 'Backend verification pending',
            verified: driverVerified,
            icon: Icons.drive_eta,
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: saveProfile,
            icon: const Icon(Icons.save),
            label: const Text('Save profile'),
            style: ElevatedButton.styleFrom(
              backgroundColor: navy,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Registration OTP, Fayda identity verification, '
            'driver-license validation and secure profile storage '
            'require backend integration.',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: submitReview,
                icon: const Icon(Icons.send),
                label: const Text('Submit review'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: navy,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(15),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class CityGoSafetyPage extends StatefulWidget {
  const CityGoSafetyPage({super.key});

  @override
  State<CityGoSafetyPage> createState() =>
      _CityGoSafetyPageState();
}

class _CityGoSafetyPageState extends State<CityGoSafetyPage> {
  static const String reportsStorageKey =
      'city_go_addis_safety_reports';

  final reportController = TextEditingController();

  String reportType = 'Safety concern';

  final List<Map<String, String>> reports = [];

  bool reportsLoading = true;
  bool reportSaving = false;

  @override
  void initState() {
    super.initState();
    loadReports();
  }

  @override
  void dispose() {
    reportController.dispose();
    super.dispose();
  }

  Future<void> loadReports() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final raw = prefs.getString(reportsStorageKey);

      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);

        if (decoded is List) {
          reports
            ..clear()
            ..addAll(
              decoded
                  .whereType<Map>()
                  .map(
                    (item) => item.map(
                      (key, value) => MapEntry(
                        key.toString(),
                        value.toString(),
                      ),
                    ),
                  ),
            );
        }
      }
    } catch (error) {
      debugPrint('Safety reports loading error: $error');
    }

    if (!mounted) return;

    setState(() {
      reportsLoading = false;
    });
  }

  Future<void> submitReport() async {
    if (reportSaving) return;

    if (reportController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please describe the issue first.'),
        ),
      );
      return;
    }

    setState(() {
      reportSaving = true;
    });

    final newReport = <String, String>{
      'type': reportType,
      'description': reportController.text.trim(),
      'date': DateTime.now().toIso8601String(),
      'status': 'Submitted locally',
    };

    try {
      final prefs = await SharedPreferences.getInstance();

      final updatedReports = [
        newReport,
        ...reports,
      ];

      final encoded = jsonEncode(updatedReports);

      final saved = await prefs.setString(
        reportsStorageKey,
        encoded,
      );

      if (!mounted) return;

      if (!saved) {
        throw Exception('The report could not be saved.');
      }

      setState(() {
        reports.insert(0, newReport);
        reportController.clear();
        reportSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Report saved on this device. Emergency services were not contacted.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        reportSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save report: $error'),
        ),
      );
    }
  }

  Widget safetyCard(
    IconData icon,
    String title,
    String description,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: brightBlue.withOpacity(0.10),
          child: Icon(
            icon,
            color: brightBlue,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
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
      appBar: AppBar(
        title: const Text('Safety & Support'),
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
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.shield_outlined,
                  color: Colors.white,
                  size: 38,
                ),
                SizedBox(height: 10),
                Text(
                  'Your safety matters',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Use the safety guidance and report concerns '
                  'related to your CITY GO ADDIS trip.',
                  style: TextStyle(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          safetyCard(
            Icons.phone_locked,
            'Contact privacy',
            'Your phone number should remain private until a ride is accepted.',
          ),

          safetyCard(
            Icons.location_on_outlined,
            'Location privacy',
            'Precise trip location should be shared only when the trip workflow allows it.',
          ),

          safetyCard(
            Icons.verified_user_outlined,
            'Identity and driver checks',
            'Identity and driving documents require proper verification before service access.',
          ),

          safetyCard(
            Icons.warning_amber_rounded,
            'SOS / Emergency report',
            'The SOS report below is a local report log only. It does not call emergency services.',
          ),

          const SizedBox(height: 12),

          const Text(
            'Submit a safety report',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),

          const SizedBox(height: 10),

          DropdownButtonFormField<String>(
            value: reportType,
            decoration: const InputDecoration(
              labelText: 'Report category',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: 'Safety concern',
                child: Text('Safety concern'),
              ),
              DropdownMenuItem(
                value: 'Driver conduct',
                child: Text('Driver conduct'),
              ),
              DropdownMenuItem(
                value: 'Vehicle condition',
                child: Text('Vehicle condition'),
              ),
              DropdownMenuItem(
                value: 'Payment issue',
                child: Text('Payment issue'),
              ),
              DropdownMenuItem(
                value: 'Other',
                child: Text('Other'),
              ),
            ],
            onChanged: reportSaving
                ? null
                : (value) {
                    if (value != null) {
                      setState(() {
                        reportType = value;
                      });
                    }
                  },
          ),

          const SizedBox(height: 10),

          TextField(
            controller: reportController,
            enabled: !reportSaving,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'Describe what happened...',
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: reportSaving ? null : submitReport,
              icon: reportSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.report_outlined),
              label: Text(
                reportSaving ? 'Saving report...' : 'Submit report',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: coral,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(14),
              ),
            ),
          ),

          if (reportsLoading)
            const Padding(
              padding: EdgeInsets.all(18),
              child: Center(
                child: CircularProgressIndicator(),
              ),
            )
          else if (reports.isNotEmpty) ...[
            const SizedBox(height: 20),

            const Text(
              'Reports saved on this device',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),

            const SizedBox(height: 8),

            ...reports.map(
              (report) => Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.save_outlined,
                    color: green,
                  ),
                  title: Text(report['type'] ?? ''),
                  subtitle: Text(
                    '${report['description'] ?? ''}\n'
                    '${report['date'] ?? ''}',
                  ),
                  isThreeLine: true,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class CityGoProfilePage extends StatefulWidget {
  const CityGoProfilePage({super.key});

  @override
  State<CityGoProfilePage> createState() =>
      _CityGoProfilePageState();
}

class _CityGoProfilePageState extends State<CityGoProfilePage> {
  static const String profileKey = 'city_go_addis_profile';

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final faydaController = TextEditingController();
  final licenseController = TextEditingController();

  String accountType = 'Passenger';
  String language = 'English';

  bool hasOwnVehicle = false;
  bool profileLoading = true;
  bool profileSaving = false;

  @override
  void initState() {
    super.initState();
    loadProfile();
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

  Future<void> loadProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (!mounted) return;

      nameController.text =
          prefs.getString('profile_name') ?? '';

      phoneController.text =
          prefs.getString('profile_phone') ?? '';

      emailController.text =
          prefs.getString('profile_email') ?? '';

      faydaController.text =
          prefs.getString('profile_fayda') ?? '';

      licenseController.text =
          prefs.getString('profile_license') ?? '';

      setState(() {
        accountType =
            prefs.getString('profile_account_type') ?? 'Passenger';

        language =
            prefs.getString('profile_language') ?? 'English';

        hasOwnVehicle =
            prefs.getBool('profile_own_vehicle') ?? false;

        profileLoading = false;
      });

      CityGoLanguage.currentLanguage = language;
    } catch (error) {
      if (!mounted) return;

      setState(() {
        profileLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not load profile: $error'),
        ),
      );
    }
  }

  Future<void> saveProfile() async {
    if (profileSaving) return;

    if (nameController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Name and phone number are required.'),
        ),
      );
      return;
    }

    if (accountType == 'Driver' &&
    setState(() {
      languageSaving = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        'profile_language',
        language,
      );

      if (!mounted) return;

      CityGoLanguage.currentLanguage = language;

      setState(() {
        selectedLanguage = language;
        languageSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            language == 'Amharic'
                ? 'የቋንቋ ምርጫዎ ተቀምጧል።'
                : 'Language preference saved.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        languageSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save language: $error'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (languageLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Language / ቋንቋ'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Choose your preferred language',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),

          const SizedBox(height: 14),

          RadioListTile<String>(
            value: 'English',
            groupValue: selectedLanguage,
            title: const Text('English'),
            subtitle: const Text('English interface'),
            onChanged: languageSaving
                ? null
                : (value) {
                    if (value != null) {
                      saveLanguage(value);
                    }
                  },
          ),

          RadioListTile<String>(
            value: 'Amharic',
            groupValue: selectedLanguage,
            title: const Text('አማርኛ'),
            subtitle: const Text('የአማርኛ ቋንቋ'),
            onChanged: languageSaving
                ? null
                : (value) {
                    if (value != null) {
                      saveLanguage(value);
                    }
                  },
          ),

          if (languageSaving)
            const Padding(
              padding: EdgeInsets.all(12),
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),

          const SizedBox(height: 14),

          const Text(
            'This is the language-selection foundation. '
            'All screens still need to be connected to the translation system '
            'before the entire app changes language.',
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

class CityGoTripMessages {
  static const Map<String, String> english = {
    'requested': 'Your ride request has been submitted.',
    'accepted': 'Your driver has accepted the ride.',
    'arrived': 'Your driver has arrived at the pickup location.',
    'started': 'Your trip has started. Travel safely.',
    'completed': 'Your trip is completed. Thank you.',
    'cancelled': 'Your trip has been cancelled.',
    'fare_accepted': 'The fare has been accepted.',
    'destination': 'You have arrived at your destination.',
  };

  static const Map<String, String> amharic = {
    'requested': 'የጉዞ ጥያቄዎ ተልኳል።',
    'accepted': 'አሽከርካሪዎ ጥያቄዎን ተቀብሏል።',
    'arrived': 'አሽከርካሪዎ መነሻ ቦታው ደርሷል።',
    'started': 'ጉዞዎ ተጀምሯል። መልካም ጉዞ።',
    'completed': 'ጉዞዎ ተጠናቋል። እናመሰግናለን።',
    'cancelled': 'ጉዞዎ ተሰርዟል።',
    'fare_accepted': 'የጉዞ ክፍያው ተስማምቷል።',
    'destination': 'ወደ መድረሻዎ ደርሰዋል።',
  };

  static String get(
    String key, {
    String language = 'English',
  }) {
    if (language == 'Amharic') {
      return amharic[key] ?? english[key] ?? key;
    }

    return english[key] ?? key;
  }

  static String newYearGreeting() {
    return 'እንኳን አደረሳችሁ';
  }
}