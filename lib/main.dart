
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
            icon: const Icon(Icons.publish),
            label: const Text('Post / Publish listing'),
            style: ElevatedButton.styleFrom(
              backgroundColor: navy,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),

          const Divider(height: 32),

          const Text(
            'Booking request',
            style: TextStyle(
              color: navy,
              fontSize: 19,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: chooseRentalDate,
            icon: const Icon(Icons.calendar_month),
            label: Text(
              selectedBookingDate == null
                  ? 'Choose booking date'
                  : '${selectedBookingDate!.day}/'
                      '${selectedBookingDate!.month}/'
                      '${selectedBookingDate!.year}',
            ),
          ),
          ElevatedButton(
            onPressed: () {
              showMessage(
                'Booking is a local demo. '
                'Provider matching and payment are not connected. '
                'CITY GO ADDIS staff must arrange the inspection.',
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: gold,
              foregroundColor: navy,
            ),
            child: const Text('Request Booking'),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------
// CITY GO ADDIS — RIDE PAGE
// ------------------------------------------------------------

class CityGoRidePage extends StatefulWidget {
  const CityGoRidePage({super.key});

  @override
  State<CityGoRidePage> createState() => _CityGoRidePageState();
}

class _CityGoRidePageState extends State<CityGoRidePage> {
  static const String pendingReviewsKey =
      'citygo_pending_reviews';

  static const String savedReviewsKey =
      'citygo_saved_reviews';

  bool isDriver = false;
  bool isOnline = false;

  String rideStatus = 'No active trip';
  String tripPin = '';
  String? currentRideId;

  final TextEditingController fareController =
      TextEditingController(text: '200');

  final TextEditingController pickupController =
      TextEditingController();

  final TextEditingController destinationController =
      TextEditingController();

  final TextEditingController reviewController =
      TextEditingController();

  int reviewStars = 5;

  DateTime? advanceBookingDate;

  @override
  void dispose() {
    fareController.dispose();
    pickupController.dispose();
    destinationController.dispose();
    reviewController.dispose();
    super.dispose();
  }

  double get fare =>
      double.tryParse(fareController.text.trim()) ?? 200;

  double get commission => fare * 0.05;

  double get driverReceives => fare * 0.95;

  Future<void> requestRide() async {
    if (pickupController.text.trim().isEmpty ||
        destinationController.text.trim().isEmpty) {
      showMessage('Enter pickup and destination.');
      return;
    }

    if (fare <= 0) {
      showMessage('Enter a valid fare.');
      return;
    }

    try {
      if (FirebaseAuth.instance.currentUser == null) {
        await CityGoFirebase.signInAnonymously();
      }

      final id = await CityGoFirebase.createRide(
        pickup: pickupController.text.trim(),
        destination: destinationController.text.trim(),
        fare: fare,
      );

      if (!mounted) return;

      setState(() {
        currentRideId = id;
        tripPin = (1000 + Random().nextInt(9000)).toString();
        rideStatus = 'Ride requested';
      });

      showMessage('Ride request submitted.');
    } catch (e) {
      if (!mounted) return;
      showMessage('Ride request failed: $e');
    }
  }

  Future<void> chooseAdvanceBooking() async {
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 4)),
    );

    if (!mounted || date == null) return;

    setState(() {
      advanceBookingDate = date;
    });
  }

  Future<void> savePendingReview() async {
    final comment = reviewController.text.trim();

    if (comment.isEmpty || reviewStars < 1 || reviewStars > 5) {
      showMessage('A written comment and 1–5 stars are required.');
      return;
    }

    final prefs = await SharedPreferences.getInstance();

    final saved = prefs.getStringList(savedReviewsKey) ?? [];

    final review = jsonEncode({
      'rideId': currentRideId ?? 'local-demo',
      'role': isDriver ? 'driver' : 'passenger',
      'stars': reviewStars,
      'comment': comment,
      'createdAt': DateTime.now().toIso8601String(),
    });

    saved.add(review);
    await prefs.setStringList(savedReviewsKey, saved);

    final pending = prefs.getStringList(pendingReviewsKey) ?? [];

    pending.removeWhere((entry) {
      try {
        final data = jsonDecode(entry) as Map<String, dynamic>;
        return data['rideId'] == currentRideId &&
            data['role'] == (isDriver ? 'driver' : 'passenger');
      } catch (_) {
        return false;
      }
    });

    await prefs.setStringList(pendingReviewsKey, pending);

    if (!mounted) return;

    setState(() {
      reviewController.clear();
      reviewStars = 5;
    });

    showMessage('Review saved on this device.');
  }

  Future<void> showReviewDialog() async {
    reviewController.clear();
    reviewStars = 5;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Rate your trip'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Choose 1–5 stars'),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return IconButton(
                          onPressed: () {
                            setDialogState(() {
                              reviewStars = index + 1;
                            });
                          },
                          icon: Icon(
                            index < reviewStars
                                ? Icons.star
                                : Icons.star_border,
                            color: gold,
                          ),
                        );
                      }),
                    ),
                    TextField(
                      controller: reviewController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Write your review',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                ElevatedButton(
                  onPressed: () async {
                    await savePendingReview();

                    if (dialogContext.mounted) {
                      Navigator.pop(dialogContext);
                    }
                  },
                  child: const Text('Submit review'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> updateRideStatus(String status) async {
    if (currentRideId == null) {
      if (!mounted) return;
      setState(() {
        rideStatus = status;
      });
      return;
    }

    try {
      await CityGoFirebase.db
          .collection('rides')
          .doc(currentRideId)
          .update({
        'status': status.toLowerCase().replaceAll(' ', '_'),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      setState(() {
        rideStatus = status;
      });
    } catch (e) {
      if (!mounted) return;
      showMessage('Could not update ride status: $e');
    }
  }

  Future<void> completeTrip() async {
    await updateRideStatus('Trip completed');

    if (!mounted) return;

    await showReviewDialog();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget statusCard() {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Trip status',
              style: TextStyle(
                color: navy,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              rideStatus,
              style: const TextStyle(
                color: brightBlue,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (tripPin.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Trip PIN: $tripPin',
                style: const TextStyle(
                  color: navy,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
            if (currentRideId != null)
              Text(
                'Ride ID: $currentRideId',
                style: const TextStyle(fontSize: 11),
              ),
          ],
        ),
      ),
    );
  }

  Widget fareCard() {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Fare details',
              style: TextStyle(
                color: navy,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text('Fare: ${fare.toStringAsFixed(2)} ETB'),
            Text(
              '5% service commission: '
              '${commission.toStringAsFixed(2)} ETB',
            ),
            Text(
              'Driver receives: '
              '${driverReceives.toStringAsFixed(2)} ETB',
            ),
          ],
        ),
      ),
    );
  }

  Widget passengerBookingPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: pickupController,
          decoration: const InputDecoration(
            labelText: 'Pickup location',
            prefixIcon: Icon(Icons.my_location),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: destinationController,
          decoration: const InputDecoration(
            labelText: 'Destination',
            prefixIcon: Icon(Icons.location_on),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: fareController,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
          ),
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'Fare (ETB)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        fareCard(),
        OutlinedButton.icon(
          onPressed: chooseAdvanceBooking,
          icon: const Icon(Icons.calendar_month),
          label: Text(
            advanceBookingDate == null
                ? 'Advance booking (within 4 days)'
                : 'Booking: ${advanceBookingDate!.day}/'
                    '${advanceBookingDate!.month}/'
                    '${advanceBookingDate!.year}',
          ),
        ),
        const SizedBox(height: 10),
        ElevatedButton.icon(
          onPressed: requestRide,
          icon: const Icon(Icons.search),
          label: const Text('Search Drivers / ሾፌር ፈልግ'),
          style: ElevatedButton.styleFrom(
            backgroundColor: navy,
            foregroundColor: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        ElevatedButton.icon(
          onPressed: () {
            showMessage(
              'ሲቲጎ መጥራት: Calling is not connected yet.',
            );
          },
          icon: const Icon(Icons.call),
          label: const Text('ሲቲጎ መጥራት'),
          style: ElevatedButton.styleFrom(
            backgroundColor: gold,
            foregroundColor: navy,
          ),
        ),
        const SizedBox(height: 12),
        statusCard(),
      ],
    );
  }

  Widget driverRequestsPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          title: const Text('Driver online'),
          subtitle: Text(
            isOnline ? 'You are online' : 'You are offline',
          ),
          value: isOnline,
          activeColor: green,
          onChanged: (value) {
            setState(() {
              isOnline = value;
            });
          },
        ),
        const SizedBox(height: 10),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(15),
            child: Text(
              'Nearby ride matching within 5 km '
              'requires the live location and matching backend.',
            ),
          ),
        ),
        statusCard(),
        fareCard(),
        ElevatedButton(
          onPressed: () => updateRideStatus('Ride accepted'),
          child: const Text('Accept ride'),
        ),
        ElevatedButton(
          onPressed: () => updateRideStatus('Driver arrived'),
          child: const Text('Arrived'),
        ),
        ElevatedButton(
          onPressed: () => updateRideStatus('Trip started'),
          child: const Text('Start trip'),
        ),
        ElevatedButton(
          onPressed: () => updateRideStatus('Trip cancelled'),
          child: const Text('Cancel trip'),
        ),
        ElevatedButton(
          onPressed: completeTrip,
          child: const Text('Complete trip'),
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
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment<bool>(
                value: false,
                label: Text('Passenger'),
                icon: Icon(Icons.person),
              ),
              ButtonSegment<bool>(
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
          const SizedBox(height: 14),
          if (isDriver)
            driverRequestsPage()
          else
            passengerBookingPage(),
          const SizedBox(height: 16),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                'Safety and privacy: live location sharing, '
                'phone privacy and driver matching require '
                'backend integration. SOS is not connected '
                'to emergency services.',
              ),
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

class _CityGoCalendarPageState extends State<CityGoCalendarPage> {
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
    'ጳጉሜን',
  ];

  static const List<String> fixedHolidays = [
    'መስቀል — መስከረም 17',
    'የመውሊድ በዓል — የጨረቃ ቀን መሠረት',
    'ገና — ታኅሣሥ 29',
    'ጥምቀት — ጥር 11',
    'የዓድዋ ድል በዓል — የካቲት 23',
    'የሰራተኞች ቀን — ሚያዝያ 23',
    'የድል ቀን — ግንቦት 20',
  ];

  int get ethiopianYear {
    final date = selectedDate;
    final newYear = DateTime(date.year, 9, 11);
    return date.isBefore(newYear) ? date.year - 8 : date.year - 7;
  }

  int get ethiopianMonth {
    final date = selectedDate;
    final newYear = DateTime(date.year, 9, 11);
    final adjustedYear =
        date.isBefore(newYear) ? date.year - 1 : date.year;
    final start = DateTime(adjustedYear, 9, 11);
    final days = date.difference(start).inDays;
    return (days ~/ 30) + 1;
  }

  int get ethiopianDay {
    final date = selectedDate;
    final newYear = DateTime(date.year, 9, 11);
    final adjustedYear =
        date.isBefore(newYear) ? date.year - 1 : date.year;
    final start = DateTime(adjustedYear, 9, 11);
    return (date.difference(start).inDays % 30) + 1;
  }

  bool get isNearEthiopianNewYear {
    final now = DateTime.now();
    final thisYearNewYear = DateTime(now.year, 9, 11);
    final nextNewYear = now.isAfter(thisYearNewYear)
        ? DateTime(now.year + 1, 9, 11)
        : thisYearNewYear;

    return nextNewYear.difference(now).inDays <= 30;
  }

  Future<void> chooseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2045),
    );

    if (picked != null && mounted) {
      setState(() => selectedDate = picked);
    }
  }

  Widget calendarInfoCard({
    required IconData icon,
    required String title,
    required String subtitle,
    Color color = navy,
  }) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.10),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final monthIndex = (ethiopianMonth - 1).clamp(0, 12);
    final monthName = ethiopianMonths[monthIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ethiopian Calendar'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (isNearEthiopianNewYear)
            Container(
              padding: const EdgeInsets.all(18),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [navy, brightBlue],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                children: [
                  Text(
                    'እንኳን አደረሳችሁ!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'መልካም አዲስ ዓመት',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Text(
                  'የኢትዮጵያ ቀን መቁጠሪያ',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '$monthName $ethiopianDay / $ethiopianYear',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${selectedDate.day}/${selectedDate.month}/'
                  '${selectedDate.year}  •  Gregorian',
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: chooseDate,
                  icon: const Icon(Icons.calendar_month),
                  label: const Text('ቀን ይምረጡ / Choose date'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white70),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'የኢትዮጵያ ብሔራዊና ሃይማኖታዊ በዓላት',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
          const SizedBox(height: 10),
          ...fixedHolidays.map(
            (holiday) => calendarInfoCard(
              icon: Icons.celebration,
              title: holiday,
              subtitle: 'የበዓሉ ቀን በካሌንደሩ ላይ ይታያል',
              color: coral,
            ),
          ),
          calendarInfoCard(
            icon: Icons.event,
            title: 'ፋሲካ / ትንሣኤ',
            subtitle:
                'ተንቀሳቃሽ የኦርቶዶክስ በዓል፤ '
                'ትክክለኛው ቀን በዓመታዊ የበዓላት ስሌት ይወሰናል።',
            color: teal,
          ),
          calendarInfoCard(
            icon: Icons.nightlight_round,
            title: 'የረመዳን እና ዒድ በዓላት',
            subtitle:
                'በጨረቃ ምልከታ ምክንያት ቀኑ በአንድ ቀን ሊለያይ ይችላል።',
            color: green,
          ),
          const SizedBox(height: 12),
          const Text(
            'ማስታወሻ፦ ይህ የቀን መቁጠሪያ UI መሠረት ነው። '
            'ትክክለኛ የኢትዮጵያ ቀን ልወጣ፣ የተንቀሳቃሽ በዓላት ስሌት፣ '
            'የሂጅራ ቀን ማረጋገጫ እና የበዓል ማሳወቂያዎች ከተረጋገጠ የቀን መረጃ ጋር '
            'በቀጣይ መያያዝ አለባቸው።',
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
// CITY GO ADDIS — RIDE HISTORY STORE
// ------------------------------------------------------------

class CityGoRideHistoryStore {
  static const String storageKey = 'city_go_addis_ride_history';

  static Future<List<Map<String, dynamic>>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);

    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];

      return decoded
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> addRide(
    Map<String, dynamic> ride,
  ) async {
    final history = await getHistory();
    history.insert(0, ride);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, jsonEncode(history));
  }

  static Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(storageKey);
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

class _CityGoHistoryPageState extends State<CityGoHistoryPage> {
  List<Map<String, dynamic>> rides = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  Future<void> loadHistory() async {
    final savedRides = await CityGoRideHistoryStore.getHistory();

    if (!mounted) return;

    setState(() {
      rides = savedRides;
      loading = false;
    });
  }

  Future<void> clearHistory() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear ride history?'),
        content: const Text(
          'የጉዞ ታሪክዎን ማጥፋት ይፈልጋሉ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await CityGoRideHistoryStore.clearHistory();
    if (!mounted) return;

    setState(() => rides = []);
  }

  Widget rideCard(Map<String, dynamic> ride) {
    final pickup = ride['pickup']?.toString() ?? 'Not specified';
    final destination =
        ride['destination']?.toString() ?? 'Not specified';
    final status = ride['status']?.toString() ?? 'Unknown';
    final fare = ride['fare']?.toString() ?? '0';
    final date = ride['date']?.toString() ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.route, color: brightBlue),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    status.toUpperCase(),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: navy,
                    ),
                  ),
                ),
                Text(
                  '$fare ETB',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: green,
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            Text('ከ፦ $pickup'),
            const SizedBox(height: 6),
            Text('ወደ፦ $destination'),
            if (date.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                date,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 12,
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
        title: const Text('Ride History / የጉዞ ታሪክ'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
        actions: [
          if (rides.isNotEmpty)
            IconButton(
              onPressed: clearHistory,
              tooltip: 'Clear history',
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : rides.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.history,
                        size: 60,
                        color: Colors.black26,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'No ride history yet',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text('የጉዞ ታሪክዎ እዚህ ይታያል።'),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: loadHistory,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(14),
                    itemCount: rides.length,
                    itemBuilder: (context, index) =>
                        rideCard(rides[index]),
                  ),
                ),
    );
  }
}

// ------------------------------------------------------------
// CITY GO ADDIS — REVIEW STORE
// ------------------------------------------------------------

class CityGoReviewStore {
  static const String storageKey = 'city_go_addis_reviews';

  static Future<List<Map<String, dynamic>>> getReviews() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);

    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];

      return decoded
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveReview(
    Map<String, dynamic> review,
  ) async {
    final reviews = await getReviews();

    final tripId = review['tripId']?.toString() ?? '';
    final reviewerRole =
        review['reviewerRole']?.toString() ?? '';

    if (tripId.isEmpty || reviewerRole.isEmpty) {
      throw Exception('Trip ID and reviewer role are required.');
    }

    final alreadyReviewed = reviews.any(
      (item) =>
          item['tripId']?.toString() == tripId &&
          item['reviewerRole']?.toString() == reviewerRole,
    );

    if (alreadyReviewed) {
      throw Exception(
        'A review has already been submitted for this trip.',
      );
    }

    reviews.add(review);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, jsonEncode(reviews));
  }
}

// ------------------------------------------------------------
// CITY GO ADDIS — REVIEWS PAGE
// ------------------------------------------------------------

class CityGoReviewsPage extends StatefulWidget {
  const CityGoReviewsPage({super.key});

  @override
  State<CityGoReviewsPage> createState() =>
      _CityGoReviewsPageState();
}

class _CityGoReviewsPageState extends State<CityGoReviewsPage> {
  List<Map<String, dynamic>> reviews = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadReviews();
  }

  Future<void> loadReviews() async {
    final data = await CityGoReviewStore.getReviews();

    if (!mounted) return;

    setState(() {
      reviews = data;
      loading = false;
    });
  }

  Widget reviewCard(Map<String, dynamic> review) {
    final driverRating = review['driverRating'] ?? 0;
    final vehicleRating = review['vehicleRating'] ?? 0;
    final comment = review['comment']?.toString() ?? '';
    final driverComment =
        review['driverComment']?.toString() ?? comment;
    final vehicleComment =
        review['vehicleComment']?.toString() ?? comment;

    Widget ratingLine(
      String title,
      dynamic rating,
      String text,
    ) {
      final value = rating is num ? rating.toInt() : 0;

      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Row(
              children: List.generate(
                5,
                (index) => Icon(
                  index < value ? Icons.star : Icons.star_border,
                  color: gold,
                  size: 20,
                ),
              ),
            ),
            if (text.isNotEmpty) Text(text),
          ],
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Trip: ${review['tripId'] ?? 'Local demo'}',
              style: const TextStyle(
                color: navy,
                fontWeight: FontWeight.bold,
              ),
            ),
            ratingLine(
              'Driver rating',
              driverRating,
              driverComment,
            ),
            ratingLine(
              'Vehicle rating',
              vehicleRating,
              vehicleComment,
            ),
            const SizedBox(height: 8),
            const Text(
              'Submitted reviews cannot be edited in the app.',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 11,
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
      appBar: AppBar(
        title: const Text('Ratings & Reviews'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : reviews.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.star_border,
                          size: 58,
                          color: Colors.black26,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'No reviews yet',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          'የአሽከርካሪና የተሽከርካሪ ግምገማዎች እዚህ ይታያሉ።',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: loadReviews,
                  child: ListView(
                    padding: const EdgeInsets.all(14),
                    children: reviews.map(reviewCard).toList(),
                  ),
                ),
    );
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

class _CityGoMyReviewsPageState
    extends State<CityGoMyReviewsPage> {
  int driverStars = 0;
  int vehicleStars = 0;

  final driverCommentController = TextEditingController();
  final vehicleCommentController = TextEditingController();
  final tripIdController = TextEditingController();

  bool submitted = false;
  String reviewerRole = 'passenger';

  @override
  void dispose() {
    driverCommentController.dispose();
    vehicleCommentController.dispose();
    tripIdController.dispose();
    super.dispose();
  }

  Widget starSelector({
    required String title,
    required int value,
    required ValueChanged<int> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: List.generate(
            5,
            (index) => IconButton(
              onPressed: submitted
                  ? null
                  : () => onChanged(index + 1),
              icon: Icon(
                index < value ? Icons.star : Icons.star_border,
                color: gold,
                size: 30,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
  Future<void> submitReview() async {
    if (submitted) return;

    if (tripIdController.text.trim().isEmpty ||
        driverStars == 0 ||
        vehicleStars == 0 ||
        driverCommentController.text.trim().isEmpty ||
        vehicleCommentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please complete both ratings and written comments.',
          ),
        ),
      );
      return;
    }

    try {
      await CityGoReviewStore.saveReview({
        'tripId': tripIdController.text.trim(),
        'reviewerRole': reviewerRole,
        'driverRating': driverStars,
        'vehicleRating': vehicleStars,
        'driverComment': driverCommentController.text.trim(),
        'vehicleComment': vehicleCommentController.text.trim(),
        'createdAt': DateTime.now().toIso8601String(),
      });

      if (!mounted) return;

      setState(() {
        submitted = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Thank you. Your review has been saved.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save review: $error'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Ratings & Reviews'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'A review is required after a completed trip.',
            style: TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Rate the driver and vehicle separately. Each participant '
            'should submit one review per trip. A submitted review is '
            'treated as final in this interface.',
          ),
          const SizedBox(height: 18),

          TextField(
            controller: tripIdController,
            enabled: !submitted,
            decoration: const InputDecoration(
              labelText: 'Trip ID',
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            value: reviewerRole,
            decoration: const InputDecoration(
              labelText: 'Your role',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: 'passenger',
                child: Text('Passenger'),
              ),
              DropdownMenuItem(
                value: 'driver',
                child: Text('Driver'),
              ),
            ],
            onChanged: submitted
                ? null
                : (value) {
                    if (value != null) {
                      setState(() {
                        reviewerRole = value;
                      });
                    }
                  },
          ),

          const SizedBox(height: 18),

          starSelector(
            title: 'Driver rating',
            value: driverStars,
            onChanged: (value) {
              if (!submitted) {
                setState(() {
                  driverStars = value;
                });
              }
            },
          ),

          TextField(
            controller: driverCommentController,
            enabled: !submitted,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Write a comment about the driver',
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 18),

          starSelector(
            title: 'Vehicle rating',
            value: vehicleStars,
            onChanged: (value) {
              if (!submitted) {
                setState(() {
                  vehicleStars = value;
                });
              }
            },
          ),

          TextField(
            controller: vehicleCommentController,
            enabled: !submitted,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Write a comment about the vehicle',
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 20),

          if (submitted)
            const ListTile(
              leading: Icon(
                Icons.lock,
                color: green,
              ),
              title: Text('Review submitted'),
              subtitle: Text(
                'This local demo does not allow editing after submission.',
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
        licenseController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'A driver license is required for driver mode.',
          ),
        ),
      );
      return;
    }

    final email = emailController.text.trim();

    if (email.isNotEmpty &&
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid email address.'),
        ),
      );
      return;
    }

    setState(() {
      profileSaving = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        'profile_name',
        nameController.text.trim(),
      );

      await prefs.setString(
        'profile_phone',
        phoneController.text.trim(),
      );

      await prefs.setString(
        'profile_email',
        email,
      );

      await prefs.setString(
        'profile_fayda',
        faydaController.text.trim(),
      );

      await prefs.setString(
        'profile_license',
        licenseController.text.trim(),
      );

      await prefs.setString(
        'profile_account_type',
        accountType,
      );

      await prefs.setString(
        'profile_language',
        language,
      );

      await prefs.setBool(
        'profile_own_vehicle',
        hasOwnVehicle,
      );

      if (!mounted) return;

      CityGoLanguage.currentLanguage = language;

      setState(() {
        profileSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Profile saved on this device. Identity verification is not connected.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        profileSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save profile: $error'),
        ),
      );
    }
  }

  Widget profileField(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
    bool required = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: required ? '$label *' : label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  void openPage(Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => page,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (profileLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile / መገለጫዬ'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: navy.withOpacity(0.10),
                  child: const Icon(
                    Icons.person,
                    size: 48,
                    color: navy,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'CITY GO ADDIS',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: navy,
                  ),
                ),
                const Text(
                  'Your city. Your journey.',
                  style: TextStyle(
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          const Text(
            'Personal information',
            style: TextStyle(
              color: navy,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          profileField(
            'Full name',
            nameController,
            required: true,
          ),

          profileField(
            'Phone number',
            phoneController,
            keyboardType: TextInputType.phone,
            required: true,
          ),

          profileField(
            'Email address',
            emailController,
            keyboardType: TextInputType.emailAddress,
          ),

          profileField(
            'Fayda ID',
            faydaController,
            keyboardType: TextInputType.text,
          ),

          const SizedBox(height: 8),

          const Text(
            'Account type',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          DropdownButtonFormField<String>(
            value: accountType,
            decoration: const InputDecoration(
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
            ],
            onChanged: profileSaving
                ? null
                : (value) {
                    if (value != null) {
                      setState(() {
                        accountType = value;
                      });
                    }
                  },
          ),

          if (accountType == 'Driver') ...[
            const SizedBox(height: 14),

            profileField(
              'Driver license number',
              licenseController,
              required: true,
            ),

            const Text(
              'Driver license verification must be completed before driver services are activated.',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 12,
              ),
            ),
          ],

          const SizedBox(height: 16),

          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('I own the vehicle'),
            subtitle: const Text(
              'Vehicle information may be requested when applicable.',
            ),
            value: hasOwnVehicle,
            onChanged: profileSaving
                ? null
                : (value) {
                    setState(() {
                      hasOwnVehicle = value;
                    });
                  },
          ),

          const Divider(height: 28),

          const Text(
            'Language / ቋንቋ',
            style: TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),

          const SizedBox(height: 8),

          DropdownButtonFormField<String>(
            value: language,
            decoration: const InputDecoration(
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
            onChanged: profileSaving
                ? null
                : (value) {
                    if (value != null) {
                      setState(() {
                        language = value;
                      });
                    }
                  },
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: profileSaving ? null : saveProfile,
              icon: profileSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save),
              label: Text(
                profileSaving ? 'Saving...' : 'Save profile',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: navy,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(15),
              ),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'More services',
            style: TextStyle(
              fontSize: 17,
              color: navy,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          ListTile(
            leading: const Icon(
              Icons.star,
              color: gold,
            ),
            title: const Text('Ratings & Reviews'),
            subtitle: const Text(
              'View driver and vehicle reviews',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openPage(
              const CityGoReviewsPage(),
            ),
          ),

          ListTile(
            leading: const Icon(
              Icons.rate_review,
              color: brightBlue,
            ),
            title: const Text('Submit a review'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openPage(
              const CityGoMyReviewsPage(),
            ),
          ),

          ListTile(
            leading: const Icon(
              Icons.directions_car,
              color: navy,
            ),
            title: const Text('Intercity transport'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openPage(
              const CityGoIntercityPage(),
            ),
          ),

          ListTile(
            leading: const Icon(
              Icons.notifications,
              color: coral,
            ),
            title: const Text('Notifications'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openPage(
              const CityGoNotificationCenter(),
            ),
          ),

          ListTile(
            leading: const Icon(
              Icons.language,
              color: green,
            ),
            title: const Text('Language settings'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openPage(
              const CityGoLanguagePage(),
            ),
          ),

          const SizedBox(height: 14),

          const Text(
            'Security note: Fayda identity verification, email verification, '
            'phone OTP, and driver license checks are not yet connected. '
            'Do not treat this local profile as a verified account.',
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

class CityGoIntercityPage extends StatefulWidget {
  const CityGoIntercityPage({super.key});

  @override
  State<CityGoIntercityPage> createState() =>
      _CityGoIntercityPageState();
}

class _CityGoIntercityPageState
    extends State<CityGoIntercityPage> {
  final pickupController = TextEditingController();
  final destinationController = TextEditingController();
  final otherDestinationController = TextEditingController();
  final passengerController = TextEditingController(text: '1');
  final notesController = TextEditingController();

  DateTime travelDate =
      DateTime.now().add(const Duration(days: 1));

  String vehicleType = 'Sedan';

  static const List<String> destinations = [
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
    'Other',
  ];

  @override
  void dispose() {
    pickupController.dispose();
    destinationController.dispose();
    otherDestinationController.dispose();
    passengerController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Future<void> chooseTravelDate() async {
    final today = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: travelDate.isBefore(today)
          ? today
          : travelDate,
      firstDate: today,
      lastDate: today.add(
        const Duration(days: 180),
      ),
    );

    if (picked != null && mounted) {
      setState(() {
        travelDate = picked;
      });
    }
  }

  void submitRequest() {
    final pickup = pickupController.text.trim();

    final destination = destinationController.text == 'Other'
        ? otherDestinationController.text.trim()
        : destinationController.text.trim();

    final passengerCount =
        int.tryParse(passengerController.text.trim());

    if (pickup.isEmpty || destination.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter both departure and destination.',
          ),
        ),
      );
      return;
    }

    if (pickup.toLowerCase() == destination.toLowerCase()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Departure and destination cannot be the same.',
          ),
        ),
      );
      return;
    }

    if (passengerCount == null || passengerCount < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Enter a valid number of passengers.',
          ),
        ),
      );
      return;
    }

    final today = DateTime.now();

    final selectedDate = DateTime(
      travelDate.year,
      travelDate.month,
      travelDate.day,
    );

    final currentDate = DateTime(
      today.year,
      today.month,
      today.day,
    );

    if (selectedDate.isBefore(currentDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Travel date cannot be in the past.',
          ),
        ),
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Intercity request'),
        content: Text(
          'Departure: $pickup\n'
          'Destination: $destination\n'
          'Vehicle: $vehicleType\n'
          'Passengers: $passengerCount\n'
          'Travel date: ${travelDate.day}/${travelDate.month}/${travelDate.year}\n\n'
          'Your request is prepared in this local demo. '
          'Driver matching and booking confirmation are not connected yet.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Intercity Transport'),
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
                colors: [
                  navy,
                  brightBlue,
                ],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.route,
                  color: Colors.white,
                  size: 38,
                ),
                SizedBox(height: 10),
                Text(
                  'Travel beyond Addis Ababa',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Book a separate intercity journey.',
                  style: TextStyle(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          TextField(
            controller: pickupController,
            decoration: const InputDecoration(
              labelText: 'Departure city / location',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.trip_origin),
            ),
          ),

          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            value: destinationController.text.isEmpty
                ? null
                : destinationController.text,
            decoration: const InputDecoration(
              labelText: 'Destination',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.location_on),
            ),
            items: destinations
                .map(
                  (place) => DropdownMenuItem(
                    value: place,
                    child: Text(place),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  destinationController.text = value;

                  if (value != 'Other') {
                    otherDestinationController.clear();
                  }
                });
              }
            },
          ),

          if (destinationController.text == 'Other') ...[
            const SizedBox(height: 12),
            TextField(
              controller: otherDestinationController,
              decoration: const InputDecoration(
                labelText: 'Enter destination city',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.edit_location_alt),
              ),
            ),
          ],

          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            value: vehicleType,
            decoration: const InputDecoration(
              labelText: 'Vehicle type',
              border: OutlineInputBorder(),
            ),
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
                value: 'Pickup',
                child: Text('Pickup'),
              ),
              DropdownMenuItem(
                value: 'Van',
                child: Text('Van'),
              ),
              DropdownMenuItem(
                value: 'Minibus',
                child: Text('Minibus'),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  vehicleType = value;
                });
              }
            },
          ),

          const SizedBox(height: 12),

          TextField(
            controller: passengerController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Number of passengers',
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 12),

          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(
              Icons.calendar_month,
              color: navy,
            ),
            title: const Text('Travel date'),
            subtitle: Text(
              '${travelDate.day}/${travelDate.month}/${travelDate.year}',
            ),
            trailing: const Icon(Icons.edit_calendar),
            onTap: chooseTravelDate,
          ),

          const SizedBox(height: 12),

          TextField(
            controller: notesController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Additional notes (optional)',
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 18),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: submitRequest,
              icon: const Icon(Icons.send),
              label: const Text('Request intercity trip'),
              style: ElevatedButton.styleFrom(
                backgroundColor: navy,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(15),
              ),
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'Intercity destinations are kept separate from the Addis Ababa '
            'local service-area selector. This request is not yet sent to a live driver.',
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
      'message': 'Your city. Your journey.',
      'date': 'Welcome',
    },
    {
      'title': 'Safety reminder',
      'message': 'Confirm trip details before starting your journey.',
      'date': 'Reminder',
    },
  ];

  void clearNotifications() {
    setState(() {
      notifications.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Clear notifications',
            onPressed: notifications.isEmpty
                ? null
                : clearNotifications,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: notifications.isEmpty
          ? const Center(
              child: Text('No notifications'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notification = notifications[index];

                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: bg,
                      child: Icon(
                        Icons.notifications_active,
                        color: navy,
                      ),
                    ),
                    title: Text(
                      notification['title'] ?? '',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      notification['message'] ?? '',
                    ),
                    trailing: Text(
                      notification['date'] ?? '',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.black45,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class CityGoLanguage {
  static String currentLanguage = 'English';

  static const Map<String, Map<String, String>> translations = {
    'English': {
      'home': 'Home',
      'calendar': 'Calendar',
      'history': 'History',
      'safety': 'Safety',
      'profile': 'Profile',
      'book_ride': 'Book a ride',
      'pickup': 'Pickup location',
      'destination': 'Destination',
      'search': 'Search drivers',
      'reviews': 'Ratings & Reviews',
    },
    'Amharic': {
      'home': 'መነሻ',
      'calendar': 'ቀን መቁጠሪያ',
      'history': 'ታሪክ',
      'safety': 'ደህንነት',
      'profile': 'መገለጫ',
      'book_ride': 'ጉዞ ይጠይቁ',
      'pickup': 'የመነሻ ቦታ',
      'destination': 'መድረሻ',
      'search': 'አሽከርካሪ ፈልግ',
      'reviews': 'ደረጃና ግምገማ',
    },
  };

  static String text(String key) {
    return translations[currentLanguage]?[key] ??
        translations['English']?[key] ??
        key;
  }
}

class CityGoLanguagePage extends StatefulWidget {
  const CityGoLanguagePage({super.key});

  @override
  State<CityGoLanguagePage> createState() =>
      _CityGoLanguagePageState();
}

class _CityGoLanguagePageState
    extends State<CityGoLanguagePage> {
  String selectedLanguage = CityGoLanguage.currentLanguage;

  bool languageLoading = true;
  bool languageSaving = false;

  @override
  void initState() {
    super.initState();
    loadLanguage();
  }

  Future<void> loadLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final savedLanguage =
          prefs.getString('profile_language') ?? 'English';

      if (!mounted) return;

      setState(() {
        selectedLanguage =
            savedLanguage == 'Amharic' ? 'Amharic' : 'English';

        languageLoading = false;
      });

      CityGoLanguage.currentLanguage = selectedLanguage;
    } catch (error) {
      if (!mounted) return;

      setState(() {
        languageLoading = false;
      });
    }
  }

  Future<void> saveLanguage(String language) async {
    if (languageSaving) return;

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
  
