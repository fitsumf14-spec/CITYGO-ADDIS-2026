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
              style: TextStyl