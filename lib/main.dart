// ============================================================
// CITY GO ADDIS
// PART 1 / 12
// APP FOUNDATION • COLORS • FIREBASE
// ============================================================

import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// ============================================================
// BRAND COLORS
// ============================================================

const Color navy = Color(0xFF082B70);
const Color blue = Color(0xFF063B91);
const Color brightBlue = Color(0xFF0864E8);
const Color gold = Color(0xFFFFC928);
const Color coral = Color(0xFFE92732);
const Color appBackground = Color(0xFFF2F4F8);
const Color appGreen = Color(0xFF159447);

const Color white = Colors.white;
const Color darkText = Color(0xFF172033);
const Color greyText = Color(0xFF687386);
const Color lightBorder = Color(0xFFE0E6EF);

const Color green = appGreen;

// Existing shared color aliases used by earlier pages.
const Color bg = appBackground;
const Color teal = brightBlue;

// CITY GO ADDIS BRAND TEXT
const String appName = 'CITY GO ADDIS';
const String appMotto = 'Ride smart. Travel safe.';
const String appTagline = 'Your city. Your journey.';
const String appLocation = 'ADDIS ABABA • ETHIOPIA';

// ============================================================
// CITY GO COLORS — SHARED COLOR REFERENCES
// ============================================================

class CityGoColors {
  static const Color navy = Color(0xFF082B70);
  static const Color blue = Color(0xFF063B91);
  static const Color brightBlue = Color(0xFF0864E8);
  static const Color gold = Color(0xFFFFC928);
  static const Color coral = Color(0xFFE92732);
  static const Color background = Color(0xFFF2F4F8);
  static const Color green = Color(0xFF159447);
  static const Color white = Colors.white;
  static const Color darkText = Color(0xFF172033);
  static const Color greyText = Color(0xFF687386);
  static const Color lightBorder = Color(0xFFE0E6EF);
}

// ============================================================
// CITY GO ADDIS — LANGUAGE SETTINGS
// ============================================================

enum CityGoLanguage {
  amharic,
  english,
}

const String savedLanguageKey = 'citygo_saved_language';

class CityGoStrings {
  static CityGoLanguage currentLanguage =
      CityGoLanguage.english;

  static String text(
    String amharic, [
    String? english,
  ]) {
    return currentLanguage == CityGoLanguage.amharic
        ? amharic
        : (english ?? amharic);
  }

  static String get cancel =>
      text('ሰርዝ', 'Cancel');

  static String get confirm =>
      text('አረጋግጥ', 'Confirm');

  static String get pickup =>
      text('የመነሻ ቦታ', 'Pickup');

  static String get destination =>
      text('የመድረሻ ቦታ', 'Destination');

  static String get bookRide =>
      text('ጉዞ ይጠይቁ', 'Book a Ride');

  static String get services =>
      text('አገልግሎቶች', 'Services');

  static String get machinery =>
      text('ማሽነሪ', 'Machinery');

  static String get heavyTrucks =>
      text('ከባድ መኪናዎች', 'Heavy Trucks');

  static String get cargo =>
      text('የጭነት አገልግሎት', 'Cargo');

  static String get minibus =>
      text('ሚኒባስ', 'Minibus');

  static String get sharedRide =>
      text('የጋራ ጉዞ', 'Shared Ride');

  static String get peopleTransport =>
      text('የሰው ማጓጓዣ', 'People Transport');

  static String get intercity =>
      text('ከከተማ ወደ ከተማ', 'Intercity');

  static String get reviews =>
      text('ደረጃዎችና አስተያየቶች', 'Ratings & Reviews');

  static String get home =>
      text('መነሻ', 'Home');

  static String get calendar =>
      text('ቀን መቁጠሪያ', 'Calendar');

  static String get history =>
      text('የጉዞ ታሪክ', 'History');

  static String get safety =>
      text('ደህንነት', 'Safety');

  static String get profile =>
      text('መገለጫ', 'Profile');
}

// ============================================================
// CITY GO ADDIS — LOCAL STORAGE KEYS
// ============================================================

const String savedListingsKey =
    'citygo_saved_listings';

const String savedRideHistoryKey =
    'citygo_saved_ride_history';

const String savedNotificationsKey =
    'citygo_saved_notifications';

const String savedReviewsKey =
    'citygo_saved_reviews';

const String savedMessagesKey =
    'citygo_saved_messages';

const double machineryListingFee = 1000.0;

const double defaultRideFare = 200.0;

// ============================================================
// CITY GO ADDIS FIREBASE SERVICES
// ============================================================

class CityGoFirebase {
  static final FirebaseAuth auth = FirebaseAuth.instance;
  static final FirebaseFirestore db = FirebaseFirestore.instance;

  static User? get currentUser => auth.currentUser;

  // Owner email and password sign-in.
  static Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (normalizedEmail.isEmpty || password.isEmpty) {
      throw Exception('Email and password are required.');
    }

    return await auth.signInWithEmailAndPassword(
      email: normalizedEmail,
      password: password,
    );
  }

  // Anonymous sign-in for initial testing.
  static Future<UserCredential> signInAnonymously() async {
    return await auth.signInAnonymously();
  }

  // Create a ride request with booking date and Trip PIN.
  static Future<String> createRide({
    required String pickup,
    required String destination,
    required double fare,
    required DateTime bookingDate,
    required String tripPin,
  }) async {
    final user = auth.currentUser;

    if (user == null) {
      throw Exception('User is not signed in');
    }

    if (pickup.trim().isEmpty ||
        destination.trim().isEmpty) {
      throw Exception('Pickup and destination are required');
    }

    if (!fare.isFinite || fare <= 0) {
      throw Exception('Fare must be greater than zero');
    }

    if (!RegExp(r'^\d{4}$').hasMatch(tripPin)) {
      throw Exception('Trip PIN must contain 4 digits');
    }

    final ride = await db.collection('rides').add({
      'passengerUid': user.uid,
      'pickup': pickup.trim(),
      'destination': destination.trim(),
      'fare': fare,
      'commission': fare * 0.05,
      'driverReceives': fare * 0.95,
      'bookingDate': Timestamp.fromDate(bookingDate),
      'tripPin': tripPin,
      'tripPinVerified': false,
      'driverUid': null,
      'status': 'requested',
      'createdAt': FieldValue.serverTimestamp(),
    });

    return ride.id;
  }

  // Listen to one ride.
  static Stream<DocumentSnapshot<Map<String, dynamic>>> watchRide(
    String rideId,
  ) {
    return db.collection('rides').doc(rideId).snapshots();
  }

  // Listen to available ride requests for drivers.
  static Stream<QuerySnapshot<Map<String, dynamic>>>
      watchOpenRideRequests() {
    return db
        .collection('rides')
        .where('status', isEqualTo: 'requested')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Driver accepts a ride.
  static Future<bool> acceptRide(String rideId) async {
    final user = auth.currentUser;

    if (user == null || user.isAnonymous) {
      throw Exception('A signed-in driver account is required');
    }

    if (rideId.trim().isEmpty) {
      throw Exception('Ride ID is required');
    }

    final rideRef = db.collection('rides').doc(rideId);

    return await db.runTransaction<bool>((transaction) async {
      final snapshot = await transaction.get(rideRef);

      if (!snapshot.exists) {
        throw Exception('Ride not found');
      }

      final data = snapshot.data();

      if (data == null ||
          data['status'] != 'requested' ||
          data['passengerUid'] == user.uid) {
        throw Exception('This ride is no longer available');
      }

      transaction.update(rideRef, {
        'driverUid': user.uid,
        'status': 'accepted',
        'acceptedAt': FieldValue.serverTimestamp(),
      });

      return true;
    });
  }

  // Update ride status.
  // Starting the trip requires the passenger's 4-digit PIN.
  static Future<bool> updateRideStatus({
    required String rideId,
    required String status,
    String? tripPin,
  }) async {
    final user = auth.currentUser;

    if (user == null || user.isAnonymous) {
      throw Exception('A signed-in driver account is required');
    }

    const allowedStatuses = {
      'arrived',
      'started',
      'completed',
    };

    if (!allowedStatuses.contains(status)) {
      throw Exception('Invalid ride status');
    }

    final rideRef = db.collection('rides').doc(rideId);

    return await db.runTransaction<bool>((transaction) async {
      final snapshot = await transaction.get(rideRef);

      if (!snapshot.exists) {
        throw Exception('Ride not found');
      }

      final data = snapshot.data();

      if (data == null || data['driverUid'] != user.uid) {
        throw Exception('You are not the assigned driver');
      }

      final currentStatus = data['status'];

      if (status == 'arrived' && currentStatus != 'accepted') {
        throw Exception('Ride must be accepted first');
      }

      if (status == 'started') {
        if (currentStatus != 'arrived') {
          throw Exception('Driver must arrive before starting');
        }

        if (tripPin == null ||
            !RegExp(r'^\d{4}$').hasMatch(tripPin) ||
            tripPin != data['tripPin']) {
          throw Exception('Incorrect Trip PIN');
        }

        transaction.update(rideRef, {
          'tripPinVerified': true,
          'tripPinVerifiedAt': FieldValue.serverTimestamp(),
        });
      }

      if (status == 'completed' && currentStatus != 'started') {
        throw Exception('Trip must be started before completion');
      }

      transaction.update(rideRef, {
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return true;
    });
  }

  // Cancel a ride that has not started.
  static Future<bool> cancelRide(String rideId) async {
    final user = auth.currentUser;

    if (user == null) {
      throw Exception('User is not signed in');
    }

    final rideRef = db.collection('rides').doc(rideId);

    return await db.runTransaction<bool>((transaction) async {
      final snapshot = await transaction.get(rideRef);

      if (!snapshot.exists) {
        throw Exception('Ride not found');
      }

      final data = snapshot.data();

      if (data == null) {
        throw Exception('Ride data is unavailable');
      }

      final isPassenger = data['passengerUid'] == user.uid;
      final isDriver = data['driverUid'] == user.uid;

      if (!isPassenger && !isDriver) {
        throw Exception('You cannot cancel this ride');
      }

      if (data['status'] == 'started' ||
          data['status'] == 'completed') {
        throw Exception('This ride can no longer be cancelled');
      }

      transaction.update(rideRef, {
        'status': 'cancelled',
        'cancelledBy': user.uid,
        'cancelledAt': FieldValue.serverTimestamp(),
      });

      return true;
    });
  }
}

// ============================================================
// MAIN — FIREBASE INITIALIZATION
// ============================================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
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
      debugPrint('Firebase authentication error: $e');
    }
  } catch (e, stackTrace) {
    debugPrint('Firebase initialization error: $e');
    debugPrintStack(stackTrace: stackTrace);
  }

  runApp(const CityGoAddisApp());
}

// ============================================================
// APP ROOT
// ============================================================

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

      // HOME PAGE FIRST — NO REGISTRATION SCREEN AT STARTUP
      home: const CityGoHomeEntry(),
    );
  }
}

// ============================================================
// CITY GO ADDIS
          size: 27,
          color: navy,
        ),
        label: Text(
          CityGoStrings.bookRide,
          style: const TextStyle(
            color: navy,
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: navy,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget locationTile({
    required IconData icon,
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: brightBlue, size: 29),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: greyText,
                    fontSize: 12,
                  ),
                ),
                Text(
                  value.isEmpty
                      ? CityGoStrings.text(
                          'ቦታ ይምረጡ',
                          'Choose location',
                        )
                      : value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: darkText,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.edit_location_alt,
            color: navy,
            size: 19,
          ),
        ],
      ),
    );
  }


  // ==========================================================
  // SERVICES SECTION
  // ==========================================================

  Widget servicesSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 18, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionHeader(
            CityGoStrings.text('አገልግሎቶቻችን', 'Our Services'),
            CityGoStrings.text(
              'የሚፈልጉትን አገልግሎት ይምረጡ',
              'Choose the service you need',
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.12,
            children: [
              serviceCard(
                title: CityGoStrings.text('ማሽነሪ', 'Machinery'),
                image: 'assets/images/excavator.png',
                icon: Icons.precision_manufacturing,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'Machinery',
                  ),
                ),
              ),
              serviceCard(
                title: CityGoStrings.text('ከባድ መኪናዎች', 'Heavy Trucks'),
                image: 'assets/images/tipper.png',
                icon: Icons.local_shipping,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'Heavy Trucks',
                  ),
                ),
              ),
              serviceCard(
                title: CityGoStrings.text('ጭነት', 'Cargo'),
                image: 'assets/images/large_cargo.png',
                icon: Icons.inventory_2,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'Cargo',
                  ),
                ),
              ),
              serviceCard(
                title: CityGoStrings.text('ቀላል ተሽከርካሪዎች', 'Light Vehicles'),
                image: 'assets/images/sedan.png',
                icon: Icons.directions_car,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'Light Vehicles',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // MORE SERVICES
  // ==========================================================

  Widget moreServicesSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionHeader(
            CityGoStrings.text('ተጨማሪ አገልግሎቶች', 'More Services'),
            CityGoStrings.text(
              'ሌሎች የጉዞ አማራጮች',
              'More travel options',
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.5,
            children: [
              serviceCard(
                title: CityGoStrings.text('ሚኒባስ', 'Minibus'),
                image: 'assets/images/minibus.png',
                icon: Icons.airport_shuttle,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'Minibus',
                  ),
                ),
              ),
              serviceCard(
                title: CityGoStrings.text('የጋራ ጉዞ', 'Shared Ride'),
                image: 'assets/images/shared_ride.png',
                icon: Icons.people,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'Shared Ride',
                  ),
                ),
              ),
              serviceCard(
                title: CityGoStrings.text('የሰዎች ማጓጓዣ', 'People Transport'),
                image: 'assets/images/people_transport.png',
                icon: Icons.groups,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'People Transport',
                  ),
                ),
              ),
              serviceCard(
                title: CityGoStrings.text('ከከተማ ወደ ከተማ', 'Intercity'),
                image: 'assets/images/intercity.png',
                icon: Icons.directions_bus,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'Intercity',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // SERVICE CARD
  // ==========================================================

  Widget serviceCard({
    required String title,
    required String image,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: lightBorder),
          boxShadow: [
            BoxShadow(
              color: navy.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              image,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: const Color(0xFFEAF0FA),
                  child: Icon(
                    icon,
                    size: 48,
                    color: navy,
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
                    navy.withValues(alpha: 0.02),
                    navy.withValues(alpha: 0.78),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    Icon(icon, color: gold, size: 21),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: white,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios,
                      color: white,
                      size: 14,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // SECTION HEADER
  // ==========================================================

  Widget sectionHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: navy,
            fontSize: 19,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: const TextStyle(
            color: greyText,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // RATINGS AND REVIEWS HOME CARD
  // ==========================================================

  Widget reviewsHomeCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          openPage(const CityGoMyReviewsPage());
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: navy,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: gold, width: 1.5),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.star_rate_rounded,
                color: gold,
                size: 38,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      CityGoStrings.text(
                        'ደረጃዎች እና አስተያየቶች',
                        'Ratings & Reviews',
                      ),
                      style: const TextStyle(
                        color: white,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      CityGoStrings.text(
                        'የጉዞ አስተያየትዎን ይመልከቱ',
                        'View your trip ratings and reviews',
                      ),
                      style: const TextStyle(
                        color: white,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: gold,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // BOTTOM NAVIGATION
  // ==========================================================

  Widget bottomNavigation() {
    return Container(
      decoration: const BoxDecoration(
        color: navy,
        border: Border(
          top: BorderSide(color: gold, width: 2),
        ),
      ),
      child: SafeArea(
        child: BottomNavigationBar(
          currentIndex: selectedTab,
          onTap: onBottomNavigation,
          type: BottomNavigationBarType.fixed,
          backgroundColor: navy,
          selectedItemColor: gold,
          unselectedItemColor: white,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home),
              label: CityGoStrings.text('መነሻ', 'Home'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.calendar_month),
              label: CityGoStrings.text('ቀጠሮ', 'Calendar'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.history),
              label: CityGoStrings.text('ታሪክ', 'History'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.shield),
              label: CityGoStrings.text('ደህንነት', 'Safety'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person),
              label: CityGoStrings.text('ፕሮፋይል', 'Profile'),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// END PART 2
// NEXT: PART 3 — SERVICE CATEGORY / VEHICLE SELECTION
// ============================================================
// ============================================================
// CITY GO ADDIS
``<badge color="success">PART 2 ተጠናቋል</badge>

ይህ ከPART 1 በኋላ ያለው ሙሉ ክፍል ነው። የDart አወቃቀሩን በእይታ መርምሬዋለሁ፤ `flutter analyze` ግን አልሮጥኩበትም።
// PART 3 / 12
// SERVICE CATEGORY • VEHICLE SELECTION
// ============================================================

class CityGoServiceCategoryPage extends StatelessWidget {
  final String service;

  const CityGoServiceCategoryPage({
    super.key,
    required this.service,
  });

  List<Map<String, dynamic>> get items {
    switch (service) {
      case 'Machinery':
        return [
          {'name': 'Excavator', 'am': 'ኤክስካቫተር', 'image': 'assets/images/excavator.jpg'},
          {'name': 'Bulldozer', 'am': 'ቡልዶዘር', 'image': 'assets/images/bulldozer.jpg'},
          {'name': 'Wheel Loader', 'am': 'ዊል ሎደር', 'image': 'assets/images/Wheel Loader.jpg'},
          {'name': 'Grader', 'am': 'ግሬደር', 'image': 'assets/images/grader.jpg'},
          {'name': 'Road Roller', 'am': 'ሮድ ሮለር', 'image': 'assets/images/road_roller.jpg'},
          {'name': 'Crane', 'am': 'ክሬን', 'image': 'assets/images/crane.jpg'},
          {'name': 'Forklift', 'am': 'ፎርክሊፍት', 'image': 'assets/images/forklift.jpg'},
          {'name': 'Concrete Mixer', 'am': 'ኮንክሪት ሚክሰር', 'image': 'assets/images/concrete_mixer.jpg'},
          {'name': 'Backhoe Loader', 'am': 'ባክሆ ሎደር', 'image': 'assets/images/backhoe_loader.jpg'},
        ];

      case 'Heavy Trucks':
        return [
          {'name': 'Tipper Truck', 'am': 'ቲፐር ትራክ', 'image': 'assets/images/tipper_truck.jpg'},
          {'name': 'Dump Truck', 'am': 'ዳምፕ ትራክ', 'image': 'assets/images/large_cargo.jpg'},
          {'name': 'Trailer Truck', 'am': 'ትሬለር', 'image': 'assets/images/trailer_truck.jpg'},
          {'name': 'Flatbed Truck', 'am': 'ፍላትቤድ', 'image': 'assets/images/flatbed_truck.jpg'},
          {'name': 'Fuel Tanker', 'am': 'ነዳጅ ታንከር', 'image': 'assets/images/fuel_tanker.jpg'},
          {'name': 'Water Tanker', 'am': 'ውሃ ታንከር', 'image': 'assets/images/water_tanker.jpg'},
          {'name': 'Cement Truck', 'am': 'ሲሚንቶ ትራክ', 'image': 'assets/images/concrete_mixer.jpg'},
          {'name': 'Container Truck', 'am': 'ኮንቴነር ትራክ', 'image': 'assets/images/container_truck.jpg'},
        ];

      case 'Light Vehicles':
        return [
          {'name': 'Sedan', 'am': 'ሴዳን', 'image': 'assets/images/sedan.jpg'},
          {'name': 'SUV', 'am': 'ኤስዩቪ', 'image': 'assets/images/suv.jpg'},
          {'name': '4x4', 'am': '4x4', 'image': 'assets/images/4x4.jpg'},
          {'name': 'Pickup', 'am': 'ፒካፕ', 'image': 'assets/images/pickup.jpg'},
          {'name': 'Station Wagon', 'am': 'ስቴሽን ዋገን', 'image': 'assets/images/van.jpg'},
          {'name': 'Van', 'am': 'ቫን', 'image': 'assets/images/van.jpg'},
        ];

      case 'Cargo':
        return [
          {'name': 'Small Cargo', 'am': 'ትንሽ ጭነት', 'image': 'assets/images/small_cargo.jpg'},
          {'name': 'Isuzu Mini Truck', 'am': 'ኢሱዙ ሚኒ ትራክ', 'image': 'assets/images/small_cargo.jpg'},
          {'name': 'Toyota Pickup', 'am': 'ቶዮታ ፒካፕ', 'image': 'assets/images/pickup.jpg'},
          {'name': 'Suzuki Mini Cargo', 'am': 'ሱዙኪ ሚኒ ጭነት', 'image': 'assets/images/small_cargo.jpg'},
          {'name': 'Medium Cargo Truck', 'am': 'መካከለኛ ጭነት', 'image': 'assets/images/large_cargo.jpg'},
          {'name': 'Large Cargo Truck', 'am': 'ትልቅ ጭነት', 'image': 'assets/images/large_cargo.jpg'},
          {'name': 'Delivery Van', 'am': 'ዴሊቨሪ ቫን', 'image': 'assets/images/van.jpg'},
        ];

      case 'Minibus':
        return [
          {'name': '14 Seat Minibus', 'am': '14 መቀመጫ', 'image': 'assets/images/minibus.jpg'},
          {'name': '18 Seat Minibus', 'am': '18 መቀመጫ', 'image': 'assets/images/minibus.jpg'},
          {'name': '22 Seat Minibus', 'am': '22 መቀመጫ', 'image': 'assets/images/minibus.jpg'},
          {'name': '29 Seat Minibus', 'am': '29 መቀመጫ', 'image': 'assets/images/minibus.jpg'},
        ];

      case 'Shared Ride':
        return [
          {'name': 'Shared City Ride', 'am': 'የከተማ የጋራ ጉዞ', 'image': 'assets/images/minibus.jpg'},
          {'name': 'Airport Shared Ride', 'am': 'የአየር ማረፊያ የጋራ ጉዞ', 'image': 'assets/images/minibus.jpg'},
          {'name': 'Daily Commute', 'am': 'ዕለታዊ የጋራ ጉዞ', 'image': 'assets/images/minibus.jpg'},
        ];

      case 'People Transport':
        return [
          {'name': 'Staff Transport', 'am': 'የሰራተኞች ትራንስፖርት', 'image': 'assets/images/minibus.jpg'},
          {'name': 'School Transport', 'am': 'የትምህርት ቤት ትራንስፖርት', 'image': 'assets/images/minibus.jpg'},
          {'name': 'Event Transport', 'am': 'የዝግጅት ትራንስፖርት', 'image': 'assets/images/minibus.jpg'},
          {'name': 'Group Transport', 'am': 'የቡድን ትራንስፖርት', 'image': 'assets/images/minibus.jpg'},
        ];

      case 'Intercity':
        return [
          {'name': 'Addis Ababa – Adama', 'am': 'አዲስ አበባ – አዳማ', 'image': 'assets/images/minibus.jpg'},
          {'name': 'Addis Ababa – Hawassa', 'am': 'አዲስ አበባ – ሀዋሳ', 'image': 'assets/images/minibus.jpg'},
          {'name': 'Addis Ababa – Bahir Dar', 'am': 'አዲስ አበባ – ባህር ዳር', 'image': 'assets/images/minibus.jpg'},
          {'name': 'Addis Ababa – Dessie', 'am': 'አዲስ አበባ – ደሴ', 'image': 'assets/images/minibus.jpg'},
          {'name': 'Addis Ababa – Jimma', 'am': 'አዲስ አበባ – ጅማ', 'image': 'assets/images/minibus.jpg'},
          {'name': 'Addis Ababa – Dire Dawa', 'am': 'አዲስ አበባ – ድሬዳዋ', 'image': 'assets/images/minibus.jpg'},
          {'name': 'Other Route', 'am': 'ሌላ መዳረሻ', 'image': 'assets/images/minibus.jpg'},
        ];

      case 'Contract Vehicles':
        return [
          {'name': 'Toyota Land Cruiser V8', 'am': 'ላንድክሩዘር V8', 'image': 'assets/images/4x4.jpg'},
          {'name': 'Pickup Contract', 'am': 'ፒካፕ ኮንትራት', 'image': 'assets/images/pickup.jpg'},
          {'name': '12 Seat Contract', 'am': '12 መቀመጫ', 'image': 'assets/images/minibus.jpg'},
          {'name': '24 Seat Contract', 'am': '24 መቀመጫ', 'image': 'assets/images/minibus.jpg'},
          {'name': '54 Seat Contract', 'am': '54 መቀመጫ', 'image': 'assets/images/minibus.jpg'},
          {'name': 'Heavy Truck Contract', 'am': 'ከባድ መኪና ኮንትራት', 'image': 'assets/images/trailer_truck.jpg'},
          {'name': 'Other Contract Vehicle', 'am': 'ሌላ የኮንትራት መኪና', 'image': 'assets/images/van.jpg'},
        ];

      default:
        return [
          {'name': service, 'am': service, 'image': 'assets/images/sedan.jpg'},
        ];
    }
  }

  String get amharicServiceName {
    switch (service) {
      case 'Machinery':
        return 'ማሽነሪ';
      case 'Heavy Trucks':
        return 'ከባድ መኪናዎች';
      case 'Cargo':
        return 'ጭነት';
      case 'Light Vehicles':
        return 'ቀላል መኪናዎች';
      case 'Minibus':
        return 'ሚኒባስ';
      case 'Shared Ride':
        return 'የጋራ ጉዞ';
      case 'People Transport':
        return 'የሰዎች ትራንስፖርት';
      case 'Intercity':
        return 'ከተማ አቋራጭ';
      case 'Contract Vehicles':
        return 'የኮንትራት መኪናዎች';
      default:
        return service;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBackground,
      appBar: AppBar(
        title: Text(
          CityGoStrings.currentLanguage == CityGoLanguage.amharic
              ? amharicServiceName
              : service,
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              color: navy,
              border: Border(
                bottom: BorderSide(color: gold, width: 3),
              ),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.directions_car,
                  color: gold,
                  size: 44,
                ),
                const SizedBox(height: 8),
                Text(
                  CityGoStrings.text(
                    'የሚፈልጉትን አገልግሎት ይምረጡ',
                    'Choose your service',
                  ),
                  style: const TextStyle(
                    color: white,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.95,
              ),
              itemBuilder: (context, index) {
                final item = items[index];

                final title =
                    CityGoStrings.currentLanguage ==
                            CityGoLanguage.amharic
                        ? item['am'] as String
                        : item['name'] as String;

                return InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CityGoServiceItemPage(
                          service: service,
                          item: item['name'] as String,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: lightBorder),
                      boxShadow: [
                        BoxShadow(
                          color: navy.withValues(alpha: 0.06),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: Image.asset(
                            item['image'] as String,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) {
                              return const Icon(
                                Icons.directions_car,
                                color: brightBlue,
                                size: 55,
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: navy,
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Icon(
                          Icons.arrow_forward,
                          color: gold,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// END PART 3
// NEXT: PART 4 — LISTING / RENTAL AD / PHOTO & VIDEO UPLOAD
// ============================================================
// ============================================================
// END PART 3
// NEXT: PART 4 — LISTING / RENTAL AD / PHOTO & VIDEO UPLOAD
// ============================================================

// ============================================================
// CITY GO ADDIS
// PART 4 / 12
// RENTAL LISTING • PHOTOS • VIDEO • LISTING FEE
// ============================================================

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
  final ImagePicker picker = ImagePicker();

  late final TextEditingController vehicleNameController;
  final TextEditingController priceController =
      TextEditingController();
  final TextEditingController locationController =
      TextEditingController();
  final TextEditingController rentalPeriodController =
      TextEditingController();
  final TextEditingController descriptionController =
      TextEditingController();
  final TextEditingController ownerPhoneController =
      TextEditingController();
  final TextEditingController ownerAddressController =
      TextEditingController();

  final List<XFile> selectedPhotos = [];
  XFile? selectedVideo;

  DateTime? rentalDate;
  bool hasOperator = false;
  bool isSubmitting = false;

  bool get requiresListingFee =>
      widget.service == 'Machinery' ||
      widget.service == 'Heavy Trucks';

  bool get requiresVideo => requiresListingFee;

  @override
  void initState() {
    super.initState();
    vehicleNameController =
        TextEditingController(text: widget.item);
  }

  Future<void> selectPhotos() async {
    try {
      final images = await picker.pickMultiImage(
        imageQuality: 85,
      );

      if (!mounted || images.isEmpty) return;

      setState(() {
        selectedPhotos.addAll(images);
      });
    } catch (e) {
      showMessage('Photo selection failed: $e');
    }
  }

  Future<void> selectVideo() async {
    try {
      final video = await picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(seconds: 60),
      );

      if (!mounted || video == null) return;

      setState(() {
        selectedVideo = video;
      });
    } catch (e) {
      showMessage('Video selection failed: $e');
    }
  }

  Future<void> chooseRentalDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(
        const Duration(days: 365),
      ),
    );

    if (date != null && mounted) {
      setState(() {
        rentalDate = date;
      });
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> submitListing() async {
    if (locationController.text.trim().isEmpty ||
        priceController.text.trim().isEmpty ||
        rentalPeriodController.text.trim().isEmpty) {
      showMessage(
        CityGoStrings.text(
          'አካባቢ፣ ዋጋና የኪራይ ጊዜ ያስገቡ',
          'Enter location, price and rental period',
        ),
      );
      return;
    }

    final price = double.tryParse(
      priceController.text.trim(),
    );

    if (price == null || price <= 0) {
      showMessage(
        CityGoStrings.text(
          'ትክክለኛ ዋጋ ያስገቡ',
          'Enter a valid price',
        ),
      );
      return;
    }

    if (selectedPhotos.isEmpty) {
      showMessage(
        CityGoStrings.text(
          'ቢያንስ አንድ ፎቶ ያስገቡ',
          'Upload at least one photo',
        ),
      );
      return;
    }

    if (requiresVideo && selectedVideo == null) {
      showMessage(
        CityGoStrings.text(
          'እስከ 60 ሰከንድ ቪዲዮ ያስገቡ',
          'Upload a video up to 60 seconds',
        ),
      );
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();

      final listings =
          prefs.getStringList(savedListingsKey) ?? [];

      final listing = <String, dynamic>{
        'id': DateTime.now()
            .millisecondsSinceEpoch
            .toString(),
        'service': widget.service,
        'vehicleName': widget.item,
        'price': price,
        'rentalPeriod':
            rentalPeriodController.text.trim(),
        'location': locationController.text.trim(),
        'description':
            descriptionController.text.trim(),

        // Private owner information:
        // Do not display these fields in public listing cards.
        'ownerPhone':
            ownerPhoneController.text.trim(),
        'ownerAddress':
            ownerAddressController.text.trim(),

        // Local device paths only.
        // Backend upload is still required for public access.
        'photoPaths':
            selectedPhotos.map((e) => e.path).toList(),
        'videoPath': selectedVideo?.path,

        'hasOperator': hasOperator,
        'rentalDate': rentalDate?.toIso8601String(),
        'listingFee': requiresListingFee
            ? machineryListingFee
            : 0,
        'paymentStatus': 'pending',
        'publicationStatus': 'draft',
        'createdAt': DateTime.now().toIso8601String(),
      };

      listings.add(jsonEncode(listing));

      await prefs.setStringList(
        savedListingsKey,
        listings,
      );

      if (!mounted) return;

      showMessage(
        CityGoStrings.text(
          'ማስታወቂያው ለክፍያ ማረጋገጫ ተቀምጧል።',
          'Listing saved as a draft pending payment verification.',
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      showMessage('Listing error: $e');
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  @override
  void dispose() {
    vehicleNameController.dispose();
    priceController.dispose();
    locationController.dispose();
    rentalPeriodController.dispose();
    descriptionController.dispose();
    ownerPhoneController.dispose();
    ownerAddressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBackground,
      appBar: AppBar(
        title: Text(
          CityGoStrings.text(
            'ኪራይ ማስታወቂያ',
            'Rental Listing',
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: gold,
                width: 2,
              ),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.car_rental,
                  color: gold,
                  size: 45,
                ),
                const SizedBox(height: 10),
                Text(
                  widget.item,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: white,
                    fontWeight: FontWeight.w900,
                    fontSize: 22,
                  ),
                ),
                Text(
                  widget.service,
                  style: const TextStyle(
                    color: gold,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          sectionTitle(
            CityGoStrings.text(
              'የመኪና ስም',
              'Vehicle Name',
            ),
          ),

          field(
            controller: vehicleNameController,
            label: widget.item,
            icon: Icons.directions_car,
            readOnly: true,
          ),

          sectionTitle(
            CityGoStrings.text(
              'የመኪና ፎቶዎች',
              'Vehicle Photos',
            ),
          ),

          photoUploadCard(),

          sectionTitle(
            CityGoStrings.text(
              'እስከ 60 ሰከንድ ቪዲዮ',
              'Video up to 60 seconds',
            ),
          ),

          videoUploadCard(),

          sectionTitle(
            CityGoStrings.text(
              'ዋጋና የኪራይ ጊዜ',
              'Price and Rental Period',
            ),
          ),

          field(
            controller: priceController,
            label: CityGoStrings.text(
              'ዋጋ በ ETB',
              'Price in ETB',
            ),
            icon: Icons.payments,
            keyboardType:
                const TextInputType.numberWithOptions(
              decimal: true,
            ),
          ),

          const SizedBox(height: 12),
          const SizedBox(height: 12),

          field(
            controller: rentalPeriodController,
            label: CityGoStrings.text(
              'ለስንት ቀን / ሰዓት',
              'Rental duration',
            ),
            icon: Icons.schedule,
          ),

          const SizedBox(height: 12),

          OutlinedButton.icon(
            onPressed: chooseRentalDate,
            icon: const Icon(Icons.calendar_month),
            label: Text(
              rentalDate == null
                  ? CityGoStrings.text(
                      'የሚጀምርበትን ቀን ይምረጡ',
                      'Choose rental start date',
                    )
                  : rentalDate!
                      .toString()
                      .split(' ')
                      .first,
            ),
          ),

          sectionTitle(
            CityGoStrings.text(
              'የሚገኝበት አካባቢ',
              'Available Location',
            ),
          ),

          field(
            controller: locationController,
            label: CityGoStrings.text(
              'አካባቢ',
              'Area',
            ),
            icon: Icons.location_on,
          ),

          const SizedBox(height: 12),

          field(
            controller: descriptionController,
            label: CityGoStrings.text(
              'ተጨማሪ መረጃ',
              'Additional information',
            ),
            icon: Icons.description,
            maxLines: 4,
          ),

          if (widget.service == 'Machinery')
            SwitchListTile(
              value: hasOperator,
              onChanged: (value) {
                setState(() {
                  hasOperator = value;
                });
              },
              activeThumbColor: gold,
              title: Text(
                CityGoStrings.text(
                  'ከኦፕሬተር ጋር',
                  'Available with operator',
                ),
              ),
            ),

          sectionTitle(
            CityGoStrings.text(
              'የአከራይ መረጃ',
              'Owner Information',
            ),
          ),

          field(
            controller: ownerPhoneController,
            label: CityGoStrings.text(
              'የአከራይ ስልክ',
              'Owner Phone',
            ),
            icon: Icons.phone,
            keyboardType: TextInputType.phone,
          ),

          const SizedBox(height: 12),

          field(
            controller: ownerAddressController,
            label: CityGoStrings.text(
              'የአከራይ አድራሻ',
              'Owner Address',
            ),
            icon: Icons.home,
          ),

          const SizedBox(height: 16),

          feeInformationCard(),

          const SizedBox(height: 18),

          SizedBox(
            height: 55,
            child: ElevatedButton.icon(
              onPressed:
                  isSubmitting ? null : submitListing,
              icon: const Icon(Icons.publish),
              label: Text(
                CityGoStrings.text(
                  'ማስታወቂያ አስገባ',
                  'Submit Listing',
                ),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 20, 2, 10),
      child: Text(
        title,
        style: const TextStyle(
          color: navy,
          fontSize: 17,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    bool readOnly = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      readOnly: readOnly,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
    );
  }

  Widget photoUploadCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: lightBorder),
      ),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed:
                  isSubmitting ? null : selectPhotos,
              icon: const Icon(
                Icons.add_photo_alternate,
              ),
              label: Text(
                CityGoStrings.text(
                  'ፎቶ ይምረጡ',
                  'Choose Photos',
                ),
              ),
            ),
          ),

          if (selectedPhotos.isNotEmpty)
            SizedBox(
              height: 115,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: selectedPhotos.length,
                itemBuilder: (context, index) {
                  final photo = selectedPhotos[index];

                  return Container(
                    width: 110,
                    margin:
                        const EdgeInsets.only(right: 8),
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      borderRadius:
                          BorderRadius.circular(12),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        FutureBuilder<Uint8List>(
                          future: photo.readAsBytes(),
                          builder: (context, snapshot) {
                            if (snapshot.hasData) {
                              return Image.memory(
                                snapshot.data!,
                                fit: BoxFit.cover,
                              );
                            }

                            if (snapshot.hasError) {
                              return const Center(
                                child: Icon(
                                  Icons.broken_image,
                                ),
                              );
                            }

                            return const Center(
                              child:
                                  CircularProgressIndicator(),
                            );
                          },
                        ),

                        Positioned(
                          top: 4,
                          right: 4,
                          child: IconButton(
                            onPressed: isSubmitting
                                ? null
                                : () {
                                    setState(() {
                                      selectedPhotos
                                          .removeAt(index);
                                    });
                                  },
                            icon: const Icon(
                              Icons.close,
                              color: white,
                            ),
                            style: IconButton.styleFrom(
                              backgroundColor: coral,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget videoUploadCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: lightBorder),
      ),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed:
                  isSubmitting ? null : selectVideo,
              icon: const Icon(Icons.video_library),
              label: Text(
                CityGoStrings.text(
                  'ቪዲዮ ይምረጡ',
                  'Choose Video',
                ),
              ),
            ),
          ),

          if (selectedVideo != null)
            ListTile(
              leading: const Icon(
                Icons.video_file,
                color: brightBlue,
                size: 35,
              ),
              title: Text(
                selectedVideo!.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                CityGoStrings.text(
                  'ቪዲዮ ተመርጧል',
                  'Video selected',
                ),
              ),
              trailing: IconButton(
                onPressed: isSubmitting
                    ? null
                    : () {
                        setState(() {
                          selectedVideo = null;
                        });
                      },
                icon: const Icon(
                  Icons.close,
                  color: coral,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget feeInformationCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: navy,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: gold,
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.payments,
                color: gold,
                size: 28,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  CityGoStrings.text(
                    'የማስታወቂያ ክፍያ',
                    'Listing Fee',
                  ),
                  style: const TextStyle(
                    color: white,
                    fontWeight: FontWeight.w900,
                    fontSize: 17,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            requiresListingFee
                ? 'ETB $machineryListingFee'
                : CityGoStrings.text(
                    'ለዚህ አገልግሎት የማስታወቂያ ክፍያ አልተወሰነም።',
                    'No listing fee is currently assigned to this service.',
                  ),
            style: const TextStyle(
              color: gold,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            CityGoStrings.text(
              'የማሽነሪና ከባድ መኪና ማስታወቂያ ከመታተሙ በፊት ክፍያው በአስተዳደር መረጋገጥ አለበት።',
              'Machinery and heavy truck listings remain unpublished until payment is verified by the administrator.',
            ),
            style: const TextStyle(
              color: white,
              fontSize: 13,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 10),
          const Divider(color: gold),

          Text(
            CityGoStrings.text(
              'ማሳሰቢያ፦ ይህ ክፍያ ከጉዞ 5% ኮሚሽን የተለየ ነው።',
              'Note: This listing fee is separate from the 5% ride commission.',
            ),
            style: const TextStyle(
              color: gold,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// END PART 4
// NEXT: PART 5 — RIDE BOOKING / DRIVER & PASSENGER
// ============================================================
// ============================================================
// PART 5 / 12
// RIDE BOOKING • DRIVER & PASSENGER
// ============================================================

class CityGoRidePage extends StatefulWidget {
  final String pickup;
  final String destination;

  const CityGoRidePage({
    super.key,
    this.pickup = '',
    this.destination = '',
  });

  @override
  State<CityGoRidePage> createState() =>
      _CityGoRidePageState();
}

class _CityGoRidePageState extends State<CityGoRidePage> {
  final TextEditingController pickupController =
      TextEditingController();
  final TextEditingController destinationController =
      TextEditingController();
  final TextEditingController fareController =
      TextEditingController(text: '200');
  final TextEditingController tripPinController =
      TextEditingController();

  bool isDriver = false;
  bool isOnline = false;
  bool isSearching = false;
  bool isSubmitting = false;

  DateTime bookingDate = DateTime.now();

  String rideStatus = 'No active ride';
  String? activeRideId;
  String? activeDriverUid;
  String? activePassengerUid;

  double get fare =>
      double.tryParse(fareController.text.trim()) ??
      defaultRideFare;

  double get commission => fare * 0.05;

  double get driverPayment => fare * 0.95;

  @override
  void initState() {
    super.initState();
    pickupController.text = widget.pickup;
    destinationController.text = widget.destination;
  }

  @override
  void dispose() {
    pickupController.dispose();
    destinationController.dispose();
    fareController.dispose();
    tripPinController.dispose();
    super.dispose();
  }

  Future<void> chooseBookingDate() async {
    final DateTime now = DateTime.now();
    final DateTime today =
        DateTime(now.year, now.month, now.day);

    final DateTime? selected = await showDatePicker(
      context: context,
      initialDate: bookingDate.isBefore(today)
          ? today
          : bookingDate,
      firstDate: today,
      lastDate: today.add(const Duration(days: 4)),
    );

    if (selected == null || !mounted) return;

    setState(() {
      bookingDate = selected;
    });
  }

  Future<void> requestRide() async {
    if (pickupController.text.trim().isEmpty ||
        destinationController.text.trim().isEmpty) {
      showMessage(
        'Please enter pickup and destination.',
      );
      return;
    }

    final double? parsedFare =
        double.tryParse(fareController.text.trim());

    if (parsedFare == null ||
        !parsedFare.isFinite ||
        parsedFare <= 0) {
      showMessage('Enter a valid fare.');
      return;
    }

    final String tripPin =
        tripPinController.text.trim();

    if (!RegExp(r'^\d{4}$').hasMatch(tripPin)) {
      showMessage(
        'Please enter a valid 4-digit Trip PIN.',
      );
      return;
    }

    final DateTime now = DateTime.now();
    final DateTime today =
        DateTime(now.year, now.month, now.day);
    final DateTime lastAllowed =
        today.add(const Duration(days: 4));

    if (bookingDate.isBefore(today) ||
        bookingDate.isAfter(lastAllowed)) {
      showMessage(
        'Advance booking is limited to 4 days.',
      );
      return;
    }

    if (isSubmitting) return;

    setState(() {
      isSubmitting = true;
    });

    try {
      final String? rideId =
          await CityGoFirebase.createRide(
        pickup: pickupController.text.trim(),
        destination: destinationController.text.trim(),
        fare: parsedFare,
        bookingDate: bookingDate,
        tripPin: tripPin,
      );

      if (!mounted) return;

      if (rideId == null || rideId.isEmpty) {
        showMessage(
          'Could not create ride request. Check connection and sign-in.',
        );
        return;
      }

      setState(() {
        activeRideId = rideId;
        activePassengerUid =
            CityGoFirebase.auth?.currentUser?.uid;
        rideStatus = 'requested';
      });

      showMessage('Ride request submitted successfully.');
    } catch (e) {
      showMessage(
        'Could not submit ride request. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  Future<void> acceptRide(String rideId) async {
    if (rideId.trim().isEmpty) {
      showMessage('Invalid ride request.');
      return;
    }

    try {
      final bool accepted =
          await CityGoFirebase.acceptRide(rideId);

      if (!mounted) return;

      if (!accepted) {
        showMessage('Could not accept this ride.');
        return;
      }

      setState(() {
        activeRideId = rideId;
        activeDr