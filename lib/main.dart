import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'dart:convert';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
  // HOME HEADER - ADDIS ABABA MODERN CITY DESIGN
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
          // Addis Ababa skyline with yellow taxi and blue-striped minibus.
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

          // Premium dark overlay for text visibility.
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

          // CITY GO ADDIS BRAND HEADER.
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

          // ADDIS ABABA LOCATION BADGE.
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

          // WELCOME MESSAGE.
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
