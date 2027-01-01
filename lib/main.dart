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
// PART 2 / 12
// HOME PAGE • HERO • SERVICE CARDS • BOTTOM NAVIGATION
// ============================================================



class CityGoHomeEntry extends StatefulWidget {
  const CityGoHomeEntry({super.key});

  @override
  State<CityGoHomeEntry> createState() => _CityGoHomeEntryState();
}

class _CityGoHomeEntryState extends State<CityGoHomeEntry> {
  int selectedTab = 0;

  String pickupLocation = '';
  String destinationLocation = '';

  // ==========================================================
  // NAVIGATION
  // ==========================================================

  void openPage(Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    ).then((_) {
      if (mounted && selectedTab != 0) {
        setState(() => selectedTab = 0);
      }
    });
  }

  Future<void> chooseLocation({required bool pickup}) async {
    final controller = TextEditingController(
      text: pickup ? pickupLocation : destinationLocation,
    );

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          pickup
              ? CityGoStrings.text(
                  'የመነሻ ቦታ',
                  'Pickup Location',
                )
              : CityGoStrings.text(
                  'የመድረሻ ቦታ',
                  'Destination',
                ),
        ),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: CityGoStrings.text(
              'አካባቢ ወይም አድራሻ ያስገቡ',
              'Enter area or address',
            ),
            prefixIcon: const Icon(Icons.location_on),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(CityGoStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context, controller.text.trim());
            },
            child: Text(CityGoStrings.confirm),
          ),
        ],
      ),
    );

    controller.dispose();

    if (result != null && result.isNotEmpty && mounted) {
      setState(() {
        if (pickup) {
          pickupLocation = result;
        } else {
          destinationLocation = result;
        }
      });
    }
  }

  void openRide() {
    if (pickupLocation.trim().isEmpty ||
        destinationLocation.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            CityGoStrings.text(
              'እባክዎ የመነሻና የመድረሻ ቦታ ይምረጡ።',
              'Please select pickup and destination.',
            ),
          ),
        ),
      );
      return;
    }

    openPage(
      CityGoRidePage(
        pickup: pickupLocation,
        destination: destinationLocation,
      ),
    );
  }

  void onBottomNavigation(int index) {
    if (index == 0) {
      setState(() => selectedTab = 0);
      return;
    }

    setState(() => selectedTab = index);

    switch (index) {
      case 1:
        openPage(const CityGoCalendarPage());
        break;
      case 2:
        openPage(const CityGoHistoryPage());
        break;
      case 3:
        openPage(const CityGoSafetyPage());
        break;
      case 4:
        openPage(const CityGoProfilePage());
        break;
    }
  }

  // ==========================================================
  // HOME BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBackground,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: homeHero()),
            SliverToBoxAdapter(child: rideBookingCard()),
            SliverToBoxAdapter(child: servicesSection()),
            SliverToBoxAdapter(child: moreServicesSection()),
            SliverToBoxAdapter(child: reviewsHomeCard()),
            const SliverToBoxAdapter(
              child: SizedBox(height: 18),
            ),
          ],
        ),
      ),
      bottomNavigationBar: bottomNavigation(),
    );
  }

  // ==========================================================
  // HOME HERO
  // ==========================================================

  Widget homeHero() {
    return Container(
      height: 300,
      margin: const EdgeInsets.all(8),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: gold, width: 3),
        color: navy,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/addis_modern.png',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Image.asset(
                'assets/images/city_go_home_hero-1.png',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) {
                  return Container(
                    color: navy,
                    child: const Center(
                      child: Icon(
                        Icons.location_city,
                        color: gold,
                        size: 100,
                      ),
                    ),
                  );
                },
              );
            },
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  navy.withValues(alpha: 0.78),
                  navy.withValues(alpha: 0.08),
                  navy.withValues(alpha: 0.68),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    languageButton(
                      'አማርኛ',
                      CityGoLanguage.amharic,
                    ),
                    const SizedBox(width: 8),
                    languageButton(
                      'EN',
                      CityGoLanguage.english,
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () {
                        openPage(
                          const CityGoNotificationsPage(),
                        );
                      },
                      icon: const Icon(
                        Icons.notifications_active,
                        color: gold,
                        size: 28,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        openPage(
                          const CityGoProfilePage(),
                        );
                      },
                      icon: const Icon(
                        Icons.account_circle,
                        color: white,
                        size: 32,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Center(
                  child: Column(
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: gold,
                        size: 42,
                      ),
                      Text(
                        appName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: white,
                          fontSize: 27,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                        ),
                      ),
                      Text(
                        appMotto,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: gold,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    appTagline,
                    style: const TextStyle(
                      color: navy,
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  appLocation,
                  style: const TextStyle(
                    color: white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // LANGUAGE BUTTON
  // ==========================================================

  Widget languageButton(
    String label,
    CityGoLanguage language,
  ) {
    final isSelected =
        CityGoStrings.currentLanguage == language;

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () async {
        setState(() {
          CityGoStrings.currentLanguage = language;
        });

        final prefs = await SharedPreferences.getInstance();

        await prefs.setString(
          savedLanguageKey,
          language.name,
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: isSelected ? gold : navy,
          border: Border.all(color: white),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? navy : white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // PICKUP AND DESTINATION
  // ==========================================================

  Widget rideBookingCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: lightBorder),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 480;

          if (compact) {
            return Column(
              children: [
                locationTile(
                  icon: Icons.location_on,
                  title: CityGoStrings.pickup,
                  value: pickupLocation,
                  onTap: () => chooseLocation(pickup: true),
                ),
                const Divider(height: 14),
                locationTile(
                  icon: Icons.location_on,
                  title: CityGoStrings.destination,
                  value: destinationLocation,
                  onTap: () => chooseLocation(pickup: false),
                ),
                const SizedBox(height: 10),
                bookRideButton(),
              ],
            );
          }

          return Row(
            children: [
              Expanded(
                child: locationTile(
                  icon: Icons.location_on,
                  title: CityGoStrings.pickup,
                  value: pickupLocation,
                  onTap: () => chooseLocation(pickup: true),
                ),
              ),
              const SizedBox(
                height: 55,
                child: VerticalDivider(
                  color: lightBorder,
                  thickness: 2,
                ),
              ),
              Expanded(
                child: locationTile(
                  icon: Icons.location_on,
                  title: CityGoStrings.destination,
                  value: destinationLocation,
                  onTap: () => chooseLocation(pickup: false),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 180,
                child: bookRideButton(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget bookRideButton() {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton.icon(
        onPressed: openRide,
        icon: const Icon(
          Icons.local_taxi,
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
  // MAIN SERVICES
  // ==========================================================

  Widget servicesSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 0),
      child: Column(
        children: [
          sectionHeader(
            CityGoStrings.services,
            CityGoStrings.text(
              'ሁሉንም ይመልከቱ',
              'View all',
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.25,
            children: [
              serviceCard(
                title: CityGoStrings.machinery,
                subtitle: 'Machinery Rental',
                image: 'assets/images/excavator.jpg',
                icon: Icons.construction,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'Machinery',
                  ),
                ),
              ),
              serviceCard(
                title: CityGoStrings.heavyTrucks,
                subtitle: 'Heavy Truck Rental',
                image: 'assets/images/tipper_truck.jpg',
                icon: Icons.fire_truck,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'Heavy Trucks',
                  ),
                ),
              ),
              serviceCard(
                title: CityGoStrings.cargo,
                subtitle: 'Cargo Transport',
                image: 'assets/images/small_cargo.jpg',
                icon: Icons.local_shipping,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'Cargo',
                  ),
                ),
              ),
              serviceCard(
                title: CityGoStrings.text(
                  'ቀላል ተሽከርካሪዎች',
                  'Light Vehicles',
                ),
                subtitle: 'Sedan • SUV • 4x4',
                image: 'assets/images/suv.jpg',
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
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 0),
      child: Column(
        children: [
          sectionHeader(
            CityGoStrings.text(
              'ተጨማሪ አገልግሎቶች',
              'More Services',
            ),
            CityGoStrings.text(
              'ሁሉንም ይመልከቱ',
              'View all',
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.25,
            children: [
              serviceCard(
                title: CityGoStrings.minibus,
                subtitle: 'Minibus Transport',
                image: 'assets/images/minibus.jpg',
                icon: Icons.airport_shuttle,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'Minibus',
                  ),
                ),
              ),
              serviceCard(
                title: CityGoStrings.sharedRide,
                subtitle: 'Shared Ride',
                image: 'assets/images/minibus.jpg',
                icon: Icons.people_alt,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'Shared Ride',
                  ),
                ),
              ),
              serviceCard(
                title: CityGoStrings.peopleTransport,
                subtitle: 'People Transport',
                image: 'assets/images/minibus.jpg',
                icon: Icons.groups,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'People Transport',
                  ),
                ),
              ),
              serviceCard(
                title: CityGoStrings.intercity,
                subtitle: 'Intercity Travel',
                image: 'assets/images/minibus.jpg',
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
    required String subtitle,
    required String image,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: lightBorder),
            boxShadow: [
              BoxShadow(
                color: navy.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              Expanded(
                child: Image.asset(
                  image,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) {
                    return Icon(
                      icon,
                      color: brightBlue,
                      size: 55,
                    );
                  },
                ),
              ),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: navy,
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
              ),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: greyText,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // SECTION HEADER
  // ==========================================================

  Widget sectionHeader(String title, String action) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: navy,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: white,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
          ),
          Text(
            action,
            style: const TextStyle(
              color: gold,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const Icon(
            Icons.chevron_right,
            color: gold,
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // RATINGS AND REVIEWS
  // ==========================================================

  Widget reviewsHomeCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 20, 12, 0),
      child: Material(
        color: white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => openPage(
            const CityGoMyReviewsPage(),
          ),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: lightBorder),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.star_rate_rounded,
                  color: gold,
                  size: 42,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        CityGoStrings.reviews,
                        style: const TextStyle(
                          color: navy,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        CityGoStrings.text(
                          'ሹፌርና ተሽከርካሪ ይገምግሙ',
                          'Rate drivers and vehicles',
                        ),
                        style: const TextStyle(
                          color: greyText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  color: navy,
                  size: 18,
                ),
              ],
            ),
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
            fontSize: 11,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 11,
          ),
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home),
              label: CityGoStrings.home,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.calendar_month),
              label: CityGoStrings.calendar,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.history),
              label: CityGoStrings.history,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.verified_user),
              label: CityGoStrings.safety,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person),
              label: CityGoStrings.profile,
            ),
          ],
        ),
      ),
    );
  }
}



  // ==========================================================
  // MAIN SERVICES
  // ==========================================================

  Widget servicesSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 0),
      child: Column(
        children: [
          sectionHeader(
            CityGoStrings.services,
            CityGoStrings.text(
              'ሁሉንም ይመልከቱ',
              'View all',
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.25,
            children: [
              serviceCard(
                title: CityGoStrings.machinery,
                subtitle: 'Machinery Rental',
                image: 'assets/images/excavator.jpg',
                icon: Icons.construction,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'Machinery',
                  ),
                ),
              ),
              serviceCard(
                title: CityGoStrings.heavyTrucks,
                subtitle: 'Heavy Truck Rental',
                image: 'assets/images/tipper_truck.jpg',
                icon: Icons.fire_truck,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'Heavy Trucks',
                  ),
                ),
              ),
              serviceCard(
                title: CityGoStrings.cargo,
                subtitle: 'Cargo Transport',
                image: 'assets/images/small_cargo.jpg',
                icon: Icons.local_shipping,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'Cargo',
                  ),
                ),
              ),
              serviceCard(
                title: CityGoStrings.text(
                  'ቀላል ተሽከርካሪዎች',
                  'Light Vehicles',
                ),
                subtitle: 'Sedan • SUV • 4x4',
                image: 'assets/images/suv.jpg',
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
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 0),
      child: Column(
        children: [
          sectionHeader(
            CityGoStrings.text(
              'ተጨማሪ አገልግሎቶች',
              'More Services',
            ),
            CityGoStrings.text(
              'ሁሉንም ይመልከቱ',
              'View all',
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.25,
            children: [
              serviceCard(
                title: CityGoStrings.minibus,
                subtitle: 'Minibus Transport',
                image: 'assets/images/minibus.jpg',
                icon: Icons.airport_shuttle,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'Minibus',
                  ),
                ),
              ),
              serviceCard(
                title: CityGoStrings.sharedRide,
                subtitle: 'Shared Ride',
                image: 'assets/images/minibus.jpg',
                icon: Icons.people_alt,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'Shared Ride',
                  ),
                ),
              ),
              serviceCard(
                title: CityGoStrings.peopleTransport,
                subtitle: 'People Transport',
                image: 'assets/images/minibus.jpg',
                icon: Icons.groups,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'People Transport',
                  ),
                ),
              ),
              serviceCard(
                title: CityGoStrings.intercity,
                subtitle: 'Intercity Travel',
                image: 'assets/images/minibus.jpg',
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
    required String subtitle,
    required String image,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: lightBorder),
            boxShadow: [
              BoxShadow(
                color: navy.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              Expanded(
                child: Image.asset(
                  image,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) {
                    return Icon(
                      icon,
                      color: brightBlue,
                      size: 55,
                    );
                  },
                ),
              ),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: navy,
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
              ),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: greyText,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // SECTION HEADER
  // ==========================================================

  Widget sectionHeader(String title, String action) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: navy,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: white,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
          ),
          Text(
            action,
            style: const TextStyle(
              color: gold,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const Icon(
            Icons.chevron_right,
            color: gold,
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // RATINGS AND REVIEWS
  // ==========================================================

  Widget reviewsHomeCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 20, 12, 0),
      child: Material(
        color: white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => openPage(
            const CityGoMyReviewsPage(),
          ),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: lightBorder),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.star_rate_rounded,
                  color: gold,
                  size: 42,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        CityGoStrings.reviews,
                        style: const TextStyle(
                          color: navy,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        CityGoStrings.text(
                          'ሹፌርና ተሽከርካሪ ይገምግሙ',
                          'Rate drivers and vehicles',
                        ),
                        style: const TextStyle(
                          color: greyText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  color: navy,
                  size: 18,
                ),
              ],
            ),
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
            fontSize: 11,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 11,
          ),
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home),
              label: CityGoStrings.home,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.calendar_month),
              label: CityGoStrings.calendar,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.history),
              label: CityGoStrings.history,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.verified_user),
              label: CityGoStrings.safety,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person),
              label: CityGoStrings.profile,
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
        activeDriverUid =
            CityGoFirebase.auth?.currentUser?.uid;
        rideStatus = 'accepted';
      });

      showMessage('Ride accepted.');
    } catch (e) {
      showMessage('Could not accept this ride.');
    }
  }

  Future<void> updateRide(String status) async {
    if (activeRideId == null) {
      showMessage('There is no active ride.');
      return;
    }

    const allowedStatuses = {
      'arrived',
      'started',
      'completed',
    };

    if (!allowedStatuses.contains(status)) {
      showMessage('Invalid ride status.');
      return;
    }

    try {
      final bool updated =
          await CityGoFirebase.updateRideStatus(
        rideId: activeRideId!,
        status: status,
      );

      if (!mounted) return;

      if (!updated) {
        showMessage('Could not update ride status.');
        return;
      }

      setState(() {
        rideStatus = status;
      });

      if (status == 'completed') {
        showMessage('Trip completed. Thank you!');
      } else {
        showMessage('Ride status updated.');
      }
    } catch (e) {
      showMessage('Could not update ride status.');
    }
  }

  Future<void> cancelActiveRide() async {
    if (activeRideId == null) {
      showMessage('There is no active ride.');
      return;
    }

    final String rideId = activeRideId!;

    try {
      final bool cancelled =
          await CityGoFirebase.cancelRide(rideId);

      if (!mounted) return;

      if (!cancelled) {
        showMessage('Could not cancel ride.');
        return;
      }

      setState(() {
        rideStatus = 'cancelled';
        activeRideId = null;
      });

      showMessage('Ride cancelled.');
    } catch (e) {
      showMessage('Could not cancel ride.');
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget inputField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(
          icon,
          color: CityGoColors.blue,
        ),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: CityGoColors.lightBorder,
          ),
        ),
      ),
    );
  }

  Widget fareInformation() {
    return Card(
      elevation: 0,
      color: CityGoColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Fare breakdown',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: CityGoColors.navy,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total fare'),
                Text(
                  '${fare.toStringAsFixed(2)} ETB',
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'CITY GO ADDIS commission (5%)',
                ),
                Text(
                  '${commission.toStringAsFixed(2)} ETB',
                ),
              ],
            ),
            const Divider(height: 18),
            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Driver receives (95%)',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${driverPayment.toStringAsFixed(2)} ETB',
                  style: const TextStyle(
                    color: CityGoColors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget bookingDateCard() {
    return Card(
      elevation: 0,
      child: ListTile(
        leading: const Icon(
          Icons.calendar_month,
          color: CityGoColors.blue,
        ),
        title: const Text('Booking date'),
        subtitle: Text(
          '${bookingDate.day}/${bookingDate.month}/${bookingDate.year}',
        ),
        trailing: const Icon(Icons.edit_calendar),
        onTap: chooseBookingDate,
      ),
    );
  }

  Widget roleSelector() {
    return Row(
      children: [
        Expanded(
          child: ChoiceChip(
            label: const Text('Passenger'),
            selected: !isDriver,
            onSelected: (_) {
              setState(() {
                isDriver = false;
              });
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ChoiceChip(
            label: const Text('Driver'),
            selected: isDriver,
            onSelected: (_) {
              setState(() {
                isDriver = true;
              });
            },
          ),
        ),
      ],
    );
  }

  Widget driverOnlineCard() {
    return Card(
      child: SwitchListTile(
        value: isOnline,
        activeThumbColor: CityGoColors.green,
        title: const Text('Driver availability'),
        subtitle: Text(
          isOnline ? 'You are online' : 'You are offline',
        ),
        secondary: Icon(
          Icons.directions_car,
          color: isOnline
              ? CityGoColors.green
              : CityGoColors.greyText,
        ),
        onChanged: (value) {
          setState(() {
            isOnline = value;
          });
          showMessage(
            isOnline
                ? 'Online status is currently local only; server matching is pending.'
                : 'You are offline.',
          );
        },
      ),
    );
  }

  Widget rideStatusCard() {
    return Card(
      elevation: 0,
      color: CityGoColors.background,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            const Text(
              'Current ride status',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: CityGoColors.navy,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              rideStatus.toUpperCase(),
              style: const TextStyle(
                color: CityGoColors.blue,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (activeRideId != null) ...[
              const SizedBox(height: 6),
              Text(
                'Ride ID: $activeRideId',
                style: const TextStyle(fontSize: 11),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget rideActionButtons() {
    if (activeRideId == null) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        if (rideStatus == 'accepted')
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => updateRide('arrived'),
              child: const Text('I have arrived'),
            ),
          ),
        if (rideStatus == 'arrived')
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => updateRide('started'),
              child: const Text('Start trip'),
            ),
          ),
        if (rideStatus == 'started')
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => updateRide('completed'),
              child: const Text('Complete trip'),
            ),
          ),
        if (rideStatus != 'completed' &&
            rideStatus != 'cancelled')
          TextButton(
            onPressed: cancelActiveRide,
            child: const Text(
              'Cancel ride',
              style: TextStyle(
                color: CityGoColors.coral,
              ),
            ),
          ),
      ],
    );
  }

  Widget passengerBookingForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        inputField(
          label: 'Pickup location',
          controller: pickupController,
          icon: Icons.my_location,
        ),
        const SizedBox(height: 12),
        inputField(
          label: 'Destination',
          controller: destinationController,
          icon: Icons.location_on,
        ),
        const SizedBox(height: 12),
        inputField(
          label: 'Fare (ETB)',
          controller: fareController,
          icon: Icons.payments,
          keyboardType:
              const TextInputType.numberWithOptions(
            decimal: true,
          ),
        ),
        const SizedBox(height: 12),
        bookingDateCard(),
        const SizedBox(height: 12),
        fareInformation(),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed:
                isSubmitting ? null : requestRide,
            icon: const Icon(Icons.local_taxi),
            label: Text(
              isSubmitting
                  ? 'Submitting...'
                  : 'Request a ride',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: CityGoColors.gold,
              foregroundColor: CityGoColors.navy,
              padding: const EdgeInsets.symmetric(
                vertical: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget driverPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        driverOnlineCard(),
        const SizedBox(height: 12),
        const Text(
          'Ride requests will appear here when driver '
          'search and request matching are connected.',
          style: TextStyle(
            color: CityGoColors.greyText,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CITY GO ADDIS • Rides'),
        backgroundColor: CityGoColors.navy,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            roleSelector(),
            const SizedBox(height: 18),
            if (isDriver)
              driverPanel()
            else
              passengerBookingForm(),
            const SizedBox(height: 18),
            rideStatusCard(),
            const SizedBox(height: 10),
            rideActionButtons(),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// END PART 5
// NEXT: PART 6 — CALENDAR • RIDE HISTORY
// ============================================================

// ==========================================================
// PART 6 / 12
// CALENDAR • RIDE HISTORY
// ==========================================================

class CityGoCalendarPage extends StatefulWidget {
  const CityGoCalendarPage({super.key});

  @override
  State<CityGoCalendarPage> createState() =>
      _CityGoCalendarPageState();
}

class _CityGoCalendarPageState
    extends State<CityGoCalendarPage> {
  DateTime selectedDate = DateTime.now();

  final List<Map<String, String>> events = [
    {
      'title': 'Ethiopian New Year',
      'date': '09-11',
      'description': 'Ethiopian New Year celebration.',
    },
    {
      'title': 'Meskel',
      'date': '09-27',
      'description': 'Finding of the True Cross.',
    },
    {
      'title': 'Christmas (Genna)',
      'date': '01-07',
      'description': 'Ethiopian Christmas celebration.',
    },
    {
      'title': 'Epiphany (Timket)',
      'date': '01-19',
      'description': 'Ethiopian Epiphany celebration.',
    },
    {
      'title': 'Victory of Adwa',
      'date': '03-02',
      'description': 'Adwa Victory Day.',
    },
    {
      'title': 'Labour Day',
      'date': '05-01',
      'description': 'International Workers’ Day.',
    },
    {
      'title': 'Patriots’ Victory Day',
      'date': '05-05',
      'description': 'Ethiopian Patriots’ Victory Day.',
    },
    {
      'title': 'Downfall of the Derg',
      'date': '05-28',
      'description': 'National celebration day.',
    },
  ];

  Future<void> chooseDate() async {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2040),
    );

    if (date == null || !mounted) return;

    setState(() {
      selectedDate = date;
    });
  }

  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  List<Map<String, String>> get upcomingEvents {
    return events.where((event) {
      final parts = event['date']!.split('-');
      final month = int.parse(parts[0]);
      final day = int.parse(parts[1]);

      final date = DateTime(
        selectedDate.year,
        month,
        day,
      );

      return !date.isBefore(
        DateTime(
          selectedDate.year,
          selectedDate.month,
          selectedDate.day,
        ),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar & Holidays'),
        backgroundColor: CityGoColors.navy,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.calendar_month,
                color: CityGoColors.blue,
              ),
              title: const Text('Selected date'),
              subtitle: Text(formatDate(selectedDate)),
              trailing: const Icon(Icons.edit_calendar),
              onTap: chooseDate,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Ethiopian public holidays',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: CityGoColors.navy,
            ),
          ),
          const SizedBox(height: 10),
          ...upcomingEvents.map((event) {
            return Card(
              child: ListTile(
                leading: const Icon(
                  Icons.event,
                  color: CityGoColors.gold,
                ),
                title: Text(event['title']!),
                subtitle: Text(event['description']!),
                trailing: Text(event['date']!),
              ),
            );
          }),
          const SizedBox(height: 12),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                'Holiday dates are shown as calendar reminders. '
                'Official date confirmation and automatic notifications '
                'require a connected holiday calendar and backend service.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================================
// RIDE HISTORY
// ==========================================================

class CityGoHistoryPage extends StatefulWidget {
  const CityGoHistoryPage({super.key});

  @override
  State<CityGoHistoryPage> createState() =>
      _CityGoHistoryPageState();
}

class _CityGoHistoryPageState
    extends State<CityGoHistoryPage> {
  List<Map<String, dynamic>> history = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  Future<void> loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(savedRideHistoryKey);

      if (saved != null && saved.isNotEmpty) {
        final decoded = jsonDecode(saved) as List;

        history = decoded.map((item) {
          return Map<String, dynamic>.from(item as Map);
        }).toList();
      }
    } catch (e) {
      history = [];
      debugPrint('Ride history load error: $e');
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  Future<void> saveHistory() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      savedRideHistoryKey,
      jsonEncode(history),
    );
  }

  Future<void> addHistoryRecord({
    required String pickup,
    required String destination,
    required double fare,
    required String status,
  }) async {
    history.insert(0, {
      'pickup': pickup,
      'destination': destination,
      'fare': fare,
      'status': status,
      'date': DateTime.now().toIso8601String(),
    });

    await saveHistory();

    if (!mounted) return;

    setState(() {});
  }

  String displayDate(dynamic value) {
    if (value == null) return '';

    try {
      final date = DateTime.parse(
        value.toString(),
      ).toLocal();

      return '${date.day}/${date.month}/${date.year} '
          '${date.hour.toString().padLeft(2, '0')}:'
          '${date.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '';
    }
  }

  Widget historyCard(Map<String, dynamic> item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.local_taxi,
                  color: CityGoColors.blue,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item['status']
                            ?.toString()
                            .toUpperCase() ??
                        'RIDE',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: CityGoColors.navy,
                    ),
                  ),
                ),
                Text(
                  '${item['fare'] ?? 0} ETB',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: CityGoColors.green,
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            Text('Pickup: ${item['pickup'] ?? ''}'),
            const SizedBox(height: 6),
            Text(
              'Destination: ${item['destination'] ?? ''}',
            ),
            const SizedBox(height: 8),
            Text(
              displayDate(item['date']),
              style: const TextStyle(
                color: CityGoColors.greyText,
                fontSize: 12,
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
        title: const Text('Ride History'),
        backgroundColor: CityGoColors.navy,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : history.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.history,
                          size: 60,
                          color: CityGoColors.greyText,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'No ride history yet.',
                          style: TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: history
                      .map(historyCard)
                      .toList(),
                ),
    );
  }
}

// ==========================================================
// END PART 6 / 12
// NEXT: PART 7 — SAFETY • EMERGENCY CONTACT
// ==========================================================

// ==========================================================
// PART 7 / 12
// SAFETY • EMERGENCY CONTACT
// ==========================================================

class CityGoSafetyPage extends StatefulWidget {
  const CityGoSafetyPage({super.key});

  @override
  State<CityGoSafetyPage> createState() =>
      _CityGoSafetyPageState();
}

class _CityGoSafetyPageState extends State<CityGoSafetyPage> {
  final TextEditingController contactNameController =
      TextEditingController();
  final TextEditingController contactPhoneController =
      TextEditingController();

  bool isSaving = false;
  bool hasEmergencyContact = false;

  @override
  void initState() {
    super.initState();
    loadEmergencyContact();
  }

  @override
  void dispose() {
    contactNameController.dispose();
    contactPhoneController.dispose();
    super.dispose();
  }

  Future<void> loadEmergencyContact() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      contactNameController.text =
          prefs.getString('citygo_emergency_contact_name') ?? '';

      contactPhoneController.text =
          prefs.getString('citygo_emergency_contact_phone') ?? '';

      if (!mounted) return;

      setState(() {
        hasEmergencyContact =
            contactNameController.text.isNotEmpty &&
            contactPhoneController.text.isNotEmpty;
      });
    } catch (e) {
      debugPrint('Emergency contact load error: $e');
    }
  }

  Future<void> saveEmergencyContact() async {
    final name = contactNameController.text.trim();
    final phone = contactPhoneController.text.trim();

    if (name.isEmpty || phone.isEmpty) {
      showMessage('Enter the contact name and phone number.');
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        'citygo_emergency_contact_name',
        name,
      );
      await prefs.setString(
        'citygo_emergency_contact_phone',
        phone,
      );

      if (!mounted) return;

      setState(() {
        hasEmergencyContact = true;
      });

      showMessage('Emergency contact saved.');
    } catch (e) {
      showMessage('Could not save emergency contact.');
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  Future<void> deleteEmergencyContact() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.remove('citygo_emergency_contact_name');
      await prefs.remove('citygo_emergency_contact_phone');

      contactNameController.clear();
      contactPhoneController.clear();

      if (!mounted) return;

      setState(() {
        hasEmergencyContact = false;
      });

      showMessage('Emergency contact removed.');
    } catch (e) {
      showMessage('Could not remove emergency contact.');
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget safetyFeature({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Card(
      elevation: 0,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: CityGoColors.background,
          child: Icon(
            icon,
            color: CityGoColors.blue,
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

  Widget emergencyContactForm() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Emergency contact',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: CityGoColors.navy,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: contactNameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Contact name',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: contactPhoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Contact phone number',
                prefixIcon: Icon(Icons.phone),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isSaving
                    ? null
                    : saveEmergencyContact,
                style: ElevatedButton.styleFrom(
                  backgroundColor: CityGoColors.navy,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                  ),
                ),
                child: Text(
                  isSaving
                      ? 'Saving...'
                      : 'Save emergency contact',
                ),
              ),
            ),
            if (hasEmergencyContact)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: isSaving
                      ? null
                      : deleteEmergencyContact,
                  icon: const Icon(
                    Icons.delete_outline,
                    color: CityGoColors.coral,
                  ),
                  label: const Text(
                    'Remove contact',
                    style: TextStyle(
                      color: CityGoColors.coral,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget emergencyButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          showMessage(
            'Emergency calling and live location sharing '
            'require a verified emergency service integration.',
          );
        },
        icon: const Icon(
          Icons.warning_amber_rounded,
        ),
        label: const Text('EMERGENCY / SOS'),
        style: ElevatedButton.styleFrom(
          backgroundColor: CityGoColors.coral,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(
            vertical: 17,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Safety Center'),
        backgroundColor: CityGoColors.navy,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: CityGoColors.navy,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.shield_outlined,
                  color: CityGoColors.gold,
                  size: 38,
                ),
                SizedBox(height: 10),
                Text(
                  'Your safety matters',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Ride smart. Travel safe.',
                  style: TextStyle(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          emergencyButton(),
          const SizedBox(height: 18),
          emergencyContactForm(),
          const SizedBox(height: 18),
          const Text(
            'Safety features',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: CityGoColors.navy,
            ),
          ),
          const SizedBox(height: 10),
          safetyFeature(
            icon: Icons.pin,
            title: 'Trip PIN',
            description:
                'Use a four-digit PIN to confirm the start of your trip.',
          ),
          safetyFeature(
            icon: Icons.location_on,
            title: 'Trip location',
            description:
                'Live trip tracking requires GPS and backend integration.',
          ),
          safetyFeature(
            icon: Icons.phone_android,
            title: 'Privacy protection',
            description:
                'Keep personal contact details private during a trip.',
          ),
          safetyFeature(
            icon: Icons.support_agent,
            title: 'Customer support',
            description:
                'Support contact details will be added when the service is configured.',
          ),
          const SizedBox(height: 12),
          const Text(
            'Important: The SOS button is currently a display action. '
            'It does not place an emergency call or share your location. '
            'For immediate danger, contact local emergency services.',
            style: TextStyle(
              color: CityGoColors.greyText,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================================
// END PART 7 / 12
// NEXT: PART 8 — PROFILE • SETTINGS
// ==========================================================

// ==========================================================
// PART 8 / 12
// PROFILE • SETTINGS
// ==========================================================



// ==========================================================
// PART 8 / 12
// PROFILE • SETTINGS
// ==========================================================




class CityGoProfilePage extends StatefulWidget {
  const CityGoProfilePage({super.key});

  @override
  State<CityGoProfilePage> createState() =>
      _CityGoProfilePageState();
}

class _CityGoProfilePageState extends State<CityGoProfilePage> {
  static const String ownerEmail = 'fitsumf14@gmail.com';

  final TextEditingController nameController =
      TextEditingController();
  final TextEditingController phoneController =
      TextEditingController();
  final TextEditingController emailController =
      TextEditingController();

  bool isEditing = false;
  bool isSaving = false;
  bool isSigningOut = false;

  bool get isOwner {
    final user = CityGoFirebase.auth.currentUser;

    return user != null &&
        !user.isAnonymous &&
        user.email?.trim().toLowerCase() ==
            ownerEmail.toLowerCase();
  }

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
    super.dispose();
  }

  Future<void> loadProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      nameController.text =
          prefs.getString('citygo_profile_name') ?? '';
      phoneController.text =
          prefs.getString('citygo_profile_phone') ?? '';
      emailController.text =
          prefs.getString('citygo_profile_email') ?? '';

      if (!mounted) return;
      setState(() {});
    } catch (e) {
      debugPrint('Profile load error: $e');
    }
  }

  Future<void> saveProfile() async {
    if (isSaving) return;

    setState(() {
      isSaving = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        'citygo_profile_name',
        nameController.text.trim(),
      );
      await prefs.setString(
        'citygo_profile_phone',
        phoneController.text.trim(),
      );
      await prefs.setString(
        'citygo_profile_email',
        emailController.text.trim(),
      );

      if (!mounted) return;

      setState(() {
        isEditing = false;
      });

      showMessage('Profile saved.');
    } catch (e) {
      showMessage('Could not save profile.');
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void openPage(Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  Widget profileHeader() {
    final user = CityGoFirebase.auth.currentUser;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: CityGoColors.navy,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 42,
            backgroundColor: Colors.white,
            child: Icon(
              Icons.person,
              size: 48,
              color: CityGoColors.navy,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            nameController.text.trim().isEmpty
                ? 'CITY GO ADDIS User'
                : nameController.text.trim(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            user?.isAnonymous == true
                ? 'Guest account'
                : (user?.email ?? 'CITY GO ADDIS member'),
            style: const TextStyle(
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your city. Your journey.',
            style: TextStyle(
              color: CityGoColors.gold,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget ownerControlCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: CityGoColors.navy,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: CityGoColors.gold,
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.admin_panel_settings,
                color: CityGoColors.gold,
                size: 34,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'OWNER / SUPER ADMIN',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ),
              const Icon(
                Icons.verified_user,
                color: CityGoColors.gold,
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'CITY GO ADDIS OWNER CONTROL CENTER',
            style: TextStyle(
              color: CityGoColors.gold,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Manage listings, payments, users, rides and app operations.',
            style: TextStyle(
              color: Colors.white,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: CityGoColors.gold,
                foregroundColor: CityGoColors.navy,
              ),
              onPressed: () {
                openPage(
                  const CityGoOwnerControlCenterPage(),
                );
              },
              icon: const Icon(Icons.dashboard),
              label: const Text(
                'OPEN OWNER DASHBOARD',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget profileForm() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Personal information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: CityGoColors.navy,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: nameController,
              enabled: isEditing,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Full name',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneController,
              enabled: isEditing,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone number',
                prefixIcon: Icon(Icons.phone_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailController,
              enabled: isEditing,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email address',
                prefixIcon: Icon(Icons.email_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isSaving
                    ? null
                    : isEditing
                        ? saveProfile
                        : () {
                            setState(() {
                              isEditing = true;
                            });
                          },
                icon: Icon(
                  isEditing ? Icons.save : Icons.edit,
                ),
                label: Text(
                  isSaving
                      ? 'Saving...'
                      : isEditing
                          ? 'Save profile'
                          : 'Edit profile',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget settingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: CityGoColors.background,
          child: Icon(
            icon,
            color: CityGoColors.blue,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  Future<void> signOut() async {
    if (isSigningOut) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Sign out'),
          content: const Text(
            'Do you want to sign out of CITY GO ADDIS?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Sign out'),
            ),
          ],
        );
      },
    );

    if (confirm != true || !mounted) return;

    setState(() {
      isSigningOut = true;
    });

    try {
      final auth = CityGoFirebase.auth;
      final prefs = await SharedPreferences.getInstance();

      await auth.signOut();

      await prefs.remove('citygo_profile_name');
      await prefs.remove('citygo_profile_phone');
      await prefs.remove('citygo_profile_email');

      nameController.clear();
      phoneController.clear();
      emailController.clear();

      if (!mounted) return;

      setState(() {
        isEditing = false;
      });

      Navigator.of(context).popUntil(
        (route) => route.isFirst,
      );

      showMessage(
        'Signed out successfully. Profile information cleared.',
      );
    } catch (e) {
      debugPrint('Sign out error: $e');
      showMessage('Could not sign out. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          isSigningOut = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: CityGoColors.navy,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          profileHeader(),
          const SizedBox(height: 16),

          if (isOwner) ...[
            ownerControlCard(),
            const SizedBox(height: 16),

            settingsTile(
              icon: Icons.admin_panel_settings,
              title: 'Owner / Super Admin Login',
              subtitle: 'Authorized owner access only',
              onTap: () => openPage(
                const CityGoOwnerLoginPage(),
              ),
            ),
          ],

          const SizedBox(height: 12),
          profileForm(),
          const SizedBox(height: 18),

          const Text(
            'My account',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: CityGoColors.navy,
            ),
          ),
          const SizedBox(height: 8),

          settingsTile(
            icon: Icons.star_outline,
            title: 'Ratings & Reviews',
            subtitle: 'View your submitted ratings and reviews',
            onTap: () => openPage(
              const CityGoMyReviewsPage(),
            ),
          ),

          settingsTile(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            subtitle: 'View app notifications',
            onTap: () => openPage(
              const CityGoNotificationsPage(),
            ),
          ),

          settingsTile(
            icon: Icons.language,
            title: 'Language',
            subtitle: 'Amharic and English',
            onTap: () => openPage(
              const CityGoLanguagePage(),
            ),
          ),

          settingsTile(
            icon: Icons.directions_car_outlined,
            title: 'Intercity transport',
            subtitle: 'Explore regional transport services',
            onTap: () => openPage(
              const CityGoIntercityPage(),
            ),
          ),

          settingsTile(
            icon: Icons.history,
            title: 'Ride history',
            subtitle: 'See your previous trips',
            onTap: () => openPage(
              const CityGoHistoryPage(),
            ),
          ),

          const SizedBox(height: 18),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: isSigningOut ? null : signOut,
              icon: const Icon(
                Icons.logout,
                color: CityGoColors.coral,
              ),
              label: Text(
                isSigningOut
                    ? 'Signing out...'
                    : 'Sign out',
                style: const TextStyle(
                  color: CityGoColors.coral,
                ),
              ),
            ),
          ),

          const SizedBox(height: 18),

          const Center(
            child: Text(
              'CITY GO ADDIS\nRide smart. Travel safe.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: CityGoColors.greyText,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}






// ==========================================================
// END PART 8 / 12
// NEXT: PART 9 — INTERCITY • NOTIFICATIONS
// ==========================================================

// ==========================================================
// PART 9 / 12
// INTERCITY TRANSPORT
// ==========================================================

class CityGoIntercityPage extends StatefulWidget {
  const CityGoIntercityPage({super.key});

  @override
  State<CityGoIntercityPage> createState() =>
      _CityGoIntercityPageState();
}

class _CityGoIntercityPageState
    extends State<CityGoIntercityPage> {
  final TextEditingController fromController =
      TextEditingController(text: 'Addis Ababa');
  final TextEditingController toController =
      TextEditingController();
  final TextEditingController passengerController =
      TextEditingController(text: '1');

  DateTime travelDate = DateTime.now();

  String selectedVehicle = 'Minibus';
  bool isSubmitting = false;

  final List<String> vehicleTypes = [
    'Minibus',
    '12-seat Bus',
    '24-seat Bus',
    '54-seat Bus',
    'Pickup',
    'Land Cruiser V8',
    'Contract Vehicle',
    'Heavy Truck',
  ];

  @override
  void dispose() {
    fromController.dispose();
    toController.dispose();
    passengerController.dispose();
    super.dispose();
  }

  Future<void> chooseTravelDate() async {
    final DateTime? selected = await showDatePicker(
      context: context,
      initialDate: travelDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(
        const Duration(days: 365),
      ),
    );

    if (selected == null || !mounted) return;

    setState(() {
      travelDate = selected;
    });
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> submitIntercityRequest() async {
    if (isSubmitting) return;

    final from = fromController.text.trim();
    final to = toController.text.trim();

    if (from.isEmpty || to.isEmpty) {
      showMessage('Enter departure and destination.');
      return;
    }

    if (from.toLowerCase() == to.toLowerCase()) {
      showMessage('Departure and destination must be different.');
      return;
    }

    final int? passengers =
        int.tryParse(passengerController.text.trim());

    if (passengers == null || passengers < 1) {
      showMessage('Enter a valid passenger number.');
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();

      final saved =
          prefs.getString('citygo_intercity_requests');

      List<dynamic> requests = [];

      if (saved != null && saved.isNotEmpty) {
        try {
          final decoded = jsonDecode(saved);
          if (decoded is List) {
            requests = decoded;
          }
        } catch (_) {
          requests = [];
        }
      }

      requests.insert(0, {
        'from': from,
        'to': to,
        'passengers': passengers,
        'vehicle': selectedVehicle,
        'travelDate': travelDate.toIso8601String(),
        'status': 'pending',
        'createdAt': DateTime.now().toIso8601String(),
      });

      await prefs.setString(
        'citygo_intercity_requests',
        jsonEncode(requests),
      );

      if (!mounted) return;

      showMessage(
        'Intercity request saved locally. Booking is not confirmed.',
      );
    } catch (e) {
      showMessage('Could not save your request.');
      debugPrint('Intercity request error: $e');
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  Widget intercityField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(
          icon,
          color: CityGoColors.blue,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Intercity Transport'),
        backgroundColor: CityGoColors.navy,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: CityGoColors.navy,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.directions_bus,
                  color: CityGoColors.gold,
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
                SizedBox(height: 6),
                Text(
                  'Book regional transport and contract vehicles.',
                  style: TextStyle(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          intercityField(
            label: 'Departure location',
            controller: fromController,
            icon: Icons.my_location,
          ),
          const SizedBox(height: 12),
          intercityField(
            label: 'Destination',
            controller: toController,
            icon: Icons.location_on,
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.calendar_month,
                color: CityGoColors.blue,
              ),
              title: const Text('Travel date'),
              subtitle: Text(
                '${travelDate.day}/${travelDate.month}/${travelDate.year}',
              ),
              trailing: const Icon(Icons.edit_calendar),
              onTap: chooseTravelDate,
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: selectedVehicle,
            decoration: const InputDecoration(
              labelText: 'Vehicle type',
              prefixIcon: Icon(Icons.directions_bus),
              border: OutlineInputBorder(),
            ),
            items: vehicleTypes.map((vehicle) {
              return DropdownMenuItem<String>(
                value: vehicle,
                child: Text(vehicle),
              );
            }).toList(),
            onChanged: (value) {
              if (value == null || !mounted) return;

              setState(() {
                selectedVehicle = value;
              });
            },
          ),
          const SizedBox(height: 12),
          intercityField(
            label: 'Number of passengers',
            controller: passengerController,
            icon: Icons.people,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isSubmitting
                  ? null
                  : submitIntercityRequest,
              icon: const Icon(Icons.send),
              label: Text(
                isSubmitting
                    ? 'Submitting...'
                    : 'Submit transport request',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: CityGoColors.gold,
                foregroundColor: CityGoColors.navy,
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Requests are saved locally. Driver matching, pricing, '
            'availability and booking confirmation require backend integration.',
            style: TextStyle(
              color: CityGoColors.greyText,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================================
// NOTIFICATIONS
// ==========================================================

class CityGoNotificationsPage extends StatefulWidget {
  const CityGoNotificationsPage({super.key});

  @override
  State<CityGoNotificationsPage> createState() =>
      _CityGoNotificationsPageState();
}

class _CityGoNotificationsPageState
    extends State<CityGoNotificationsPage> {
  List<Map<String, dynamic>> notifications = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(savedNotificationsKey);

      if (saved != null && saved.isNotEmpty) {
        try {
          final decoded = jsonDecode(saved);

          if (decoded is List) {
            notifications = decoded.map((item) {
              return Map<String, dynamic>.from(item as Map);
            }).toList();
          }
        } catch (e) {
          notifications = [];
          debugPrint('Notifications decode error: $e');
        }
      }

      if (notifications.isEmpty) {
        notifications = [
          {
            'title': 'Welcome to CITY GO ADDIS',
            'message': 'Your city. Your journey.',
            'date': DateTime.now().toIso8601String(),
            'read': false,
          },
          {
            'title': 'Travel safely',
            'message': 'Remember to confirm your trip PIN.',
            'date': DateTime.now().toIso8601String(),
            'read': false,
          },
        ];

        await saveNotifications();
      }

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Notifications load error: $e');

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> saveNotifications() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      savedNotificationsKey,
      jsonEncode(notifications),
    );
  }

  Future<void> markAsRead(int index) async {
    if (index < 0 || index >= notifications.length) return;

    notifications[index]['read'] = true;

    await saveNotifications();

    if (!mounted) return;
    setState(() {});
  }

  Future<void> markAllAsRead() async {
    for (final notification in notifications) {
      notification['read'] = true;
    }

    await saveNotifications();

    if (!mounted) return;
    setState(() {});
  }

  Future<void> deleteNotification(int index) async {
    if (index < 0 || index >= notifications.length) return;

    notifications.removeAt(index);

    await saveNotifications();

    if (!mounted) return;
    setState(() {});
  }

  String formatNotificationDate(dynamic value) {
    if (value == null) return '';

    try {
      final date = DateTime.parse(
        value.toString(),
      ).toLocal();

      return '${date.day}/${date.month}/${date.year} '
          '${date.hour.toString().padLeft(2, '0')}:'
          '${date.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '';
    }
  }

  Widget notificationCard(
    Map<String, dynamic> notification,
    int index,
  ) {
    final bool isRead = notification['read'] == true;

    return Card(
      color: isRead
          ? Colors.white
          : CityGoColors.background,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: CityGoColors.navy,
          child: Icon(
            isRead
                ? Icons.notifications_none
                : Icons.notifications_active,
            color: CityGoColors.gold,
          ),
        ),
        title: Text(
          notification['title']?.toString() ?? '',
          style: TextStyle(
            fontWeight:
                isRead ? FontWeight.normal : FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              notification['message']?.toString() ?? '',
            ),
            const SizedBox(height: 5),
            Text(
              formatNotificationDate(notification['date']),
              style: const TextStyle(
                fontSize: 11,
                color: CityGoColors.greyText,
              ),
            ),
          ],
        ),
        onTap: () => markAsRead(index),
        trailing: IconButton(
          onPressed: () => deleteNotification(index),
          icon: const Icon(
            Icons.delete_outline,
            color: CityGoColors.coral,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: CityGoColors.navy,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Mark all as read',
            onPressed: notifications.isEmpty
                ? null
                : markAllAsRead,
            icon: const Icon(Icons.done_all),
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : notifications.isEmpty
              ? const Center(
                  child: Text('No notifications yet.'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: notifications.length,
                  itemBuilder: (context, index) {
                    return notificationCard(
                      notifications[index],
                      index,
                    );
                  },
                ),
    );
  }
}

// ==========================================================
// END PART 9 / 12
// NEXT: PART 10 — LANGUAGE • REVIEWS
// ==========================================================

// ==========================================================
// PART 10 / 12
// LANGUAGE SETTINGS
// ==========================================================

class CityGoLanguagePage extends StatefulWidget {
  const CityGoLanguagePage({super.key});

  @override
  State<CityGoLanguagePage> createState() =>
      _CityGoLanguagePageState();
}

class _CityGoLanguagePageState
    extends State<CityGoLanguagePage> {
  CityGoLanguage selectedLanguage = CityGoLanguage.english;

  @override
  void initState() {
    super.initState();
    loadLanguage();
  }

  Future<void> loadLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(savedLanguageKey);

      if (!mounted) return;

      setState(() {
        selectedLanguage = saved == 'amharic'
            ? CityGoLanguage.amharic
            : CityGoLanguage.english;
      });
    } catch (e) {
      debugPrint('Language load error: $e');
    }
  }

  Future<void> changeLanguage(
    CityGoLanguage language,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        savedLanguageKey,
        language == CityGoLanguage.amharic
            ? 'amharic'
            : 'english',
      );

      if (!mounted) return;

      setState(() {
        selectedLanguage = language;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            language == CityGoLanguage.amharic
                ? 'ቋንቋው ወደ አማርኛ ተቀይሯል።'
                : 'Language changed to English.',
          ),
        ),
      );
    } catch (e) {
      debugPrint('Language save error: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save language preference.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Language / ቋንቋ'),
        backgroundColor: CityGoColors.navy,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Icon(
              Icons.language,
              size: 64,
              color: CityGoColors.blue,
            ),
            const SizedBox(height: 16),
            const Text(
              'Choose your language',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: CityGoColors.navy,
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: RadioListTile<CityGoLanguage>(
                value: CityGoLanguage.amharic,
                groupValue: selectedLanguage,
                title: const Text('አማርኛ'),
                subtitle: const Text('Amharic'),
                onChanged: (value) {
                  if (value != null) {
                    changeLanguage(value);
                  }
                },
              ),
            ),
            Card(
              child: RadioListTile<CityGoLanguage>(
                value: CityGoLanguage.english,
                groupValue: selectedLanguage,
                title: const Text('English'),
                subtitle: const Text('English language'),
                onChanged: (value) {
                  if (value != null) {
                    changeLanguage(value);
                  }
                },
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Your language preference is saved on this device.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: CityGoColors.greyText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================================
// RATINGS & REVIEWS
// ==========================================================

class CityGoMyReviewsPage extends StatefulWidget {
  const CityGoMyReviewsPage({super.key});

  @override
  State<CityGoMyReviewsPage> createState() =>
      _CityGoMyReviewsPageState();
}

class _CityGoMyReviewsPageState
    extends State<CityGoMyReviewsPage> {
  List<Map<String, dynamic>> reviews = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadReviews();
  }

  Future<void> loadReviews() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(savedReviewsKey);

      if (saved != null && saved.isNotEmpty) {
        final decoded = jsonDecode(saved);

        if (decoded is List) {
          reviews = decoded.map((item) {
            return Map<String, dynamic>.from(item as Map);
          }).toList();
        }
      }
    } catch (e) {
      reviews = [];
      debugPrint('Reviews load error: $e');
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  String formatReviewDate(dynamic value) {
    if (value == null) return '';

    try {
      final date = DateTime.parse(
        value.toString(),
      ).toLocal();

      return '${date.day}/${date.month}/${date.year}';
    } catch (_) {
      return '';
    }
  }

  Widget starDisplay(int rating) {
    final safeRating = rating.clamp(0, 5);

    return Row(
      children: List.generate(5, (index) {
        return Icon(
          index < safeRating
              ? Icons.star
              : Icons.star_border,
          color: CityGoColors.gold,
          size: 20,
        );
      }),
    );
  }

  Widget reviewCard(Map<String, dynamic> review) {
    final int rating =
        (review['rating'] as num?)?.toInt() ?? 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    review['reviewType']?.toString() ??
                        'Trip review',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: CityGoColors.navy,
                    ),
                  ),
                ),
                Text(
                  formatReviewDate(review['date']),
                  style: const TextStyle(
                    color: CityGoColors.greyText,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            starDisplay(rating),
            const SizedBox(height: 8),
            Text(
              review['reviewedPersonOrVehicle']?.toString() ?? '',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              review['comment']?.toString() ?? '',
            ),
            const SizedBox(height: 8),
            const Text(
              'Submitted review',
              style: TextStyle(
                color: CityGoColors.green,
                fontSize: 12,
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
      appBar: AppBar(
        title: const Text('Ratings & Reviews'),
        backgroundColor: CityGoColors.navy,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : reviews.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.rate_review_outlined,
                          size: 60,
                          color: CityGoColors.greyText,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'You have not submitted any reviews yet.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: reviews.map(reviewCard).toList(),
                ),
    );
  }
}

// ==========================================================
// REVIEW SUBMISSION
// ==========================================================

class CityGoReviewForm extends StatefulWidget {
  final String rideId;
  final String reviewType;
  final String reviewedPersonOrVehicle;

  const CityGoReviewForm({
    super.key,
    required this.rideId,
    required this.reviewType,
    required this.reviewedPersonOrVehicle,
  });

  @override
  State<CityGoReviewForm> createState() =>
      _CityGoReviewFormState();
}

class _CityGoReviewFormState
    extends State<CityGoReviewForm> {
  int rating = 5;
  bool isSubmitting = false;

  final TextEditingController commentController =
      TextEditingController();

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  Future<void> submitReview() async {
    if (isSubmitting || rating < 1 || rating > 5) return;

    setState(() {
      isSubmitting = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();

      final saved = prefs.getString(savedReviewsKey);
      List<dynamic> existing = [];

      if (saved != null && saved.isNotEmpty) {
        try {
          final decoded = jsonDecode(saved);

          if (decoded is List) {
            existing = decoded;
          }
        } catch (_) {
          existing = [];
        }
      }

      final alreadyReviewed = existing.any((item) {
        return item is Map &&
            item['rideId'] == widget.rideId &&
            item['reviewType'] == widget.reviewType;
      });

      if (alreadyReviewed) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'You have already reviewed this trip.',
            ),
          ),
        );
        return;
      }

      existing.insert(0, {
        'rideId': widget.rideId,
        'reviewType': widget.reviewType,
        'reviewedPersonOrVehicle':
            widget.reviewedPersonOrVehicle,
        'rating': rating,
        'comment': commentController.text.trim(),
        'date': DateTime.now().toIso8601String(),
      });

      await prefs.setString(
        savedReviewsKey,
        jsonEncode(existing),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Thank you for your review.'),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      debugPrint('Review submission error: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not submit review.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Write a Review'),
        backgroundColor: CityGoColors.navy,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text(
            'Review ${widget.reviewedPersonOrVehicle}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: CityGoColors.navy,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Your rating',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              return IconButton(
                onPressed: isSubmitting
                    ? null
                    : () {
                        setState(() {
                          rating = index + 1;
                        });
                      },
                icon: Icon(
                  index < rating
                      ? Icons.star
                      : Icons.star_border,
                  color: CityGoColors.gold,
                  size: 36,
                ),
              );
            }),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: commentController,
            maxLines: 5,
            maxLength: 500,
            decoration: const InputDecoration(
              labelText: 'Comment (optional)',
              hintText: 'Share your experience...',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isSubmitting ? null : submitReview,
              style: ElevatedButton.styleFrom(
                backgroundColor: CityGoColors.gold,
                foregroundColor: CityGoColors.navy,
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                ),
              ),
              child: Text(
                isSubmitting
                    ? 'Submitting...'
                    : 'Submit review',
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Reviews are currently stored on this device. '
            'Server-side review verification and permanent protection '
            'against duplicate submissions require backend integration.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: CityGoColors.greyText,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================================
// END PART 10 / 12
// NEXT: PART 11 — TRIP MESSAGES • TRIP PIN
// ==========================================================

// ==========================================================
// PART 11 / 12
// TRIP MESSAGES • TRIP PIN
// ==========================================================

class CityGoTripMessages extends StatefulWidget {
  final String rideId;
  final String otherUserName;

  const CityGoTripMessages({
    super.key,
    required this.rideId,
    this.otherUserName = 'Trip participant',
  });

  @override
  State<CityGoTripMessages> createState() =>
      _CityGoTripMessagesState();
}

class _CityGoTripMessagesState
    extends State<CityGoTripMessages> {
  final TextEditingController messageController =
      TextEditingController();

  List<Map<String, dynamic>> messages = [];
  bool isLoading = true;
  bool isSending = false;

  String get currentUid =>
      CityGoFirebase.auth?.currentUser?.uid ?? '';

  @override
  void initState() {
    super.initState();
    loadMessages();
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  Future<void> loadMessages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(savedMessagesKey);

      if (saved != null && saved.isNotEmpty) {
        final decoded = jsonDecode(saved);

        if (decoded is List) {
          messages = decoded
              .where(
                (item) =>
                    item is Map &&
                    item['rideId'] == widget.rideId,
              )
              .map(
                (item) =>
                    Map<String, dynamic>.from(item as Map),
              )
              .toList();
        }
      }
    } catch (e) {
      messages = [];
      debugPrint('Message loading error: $e');
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  Future<void> sendMessage() async {
    final message = messageController.text.trim();

    if (message.isEmpty || isSending) return;

    setState(() {
      isSending = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(savedMessagesKey);

      List<dynamic> allMessages = [];

      if (saved != null && saved.isNotEmpty) {
        try {
          final decoded = jsonDecode(saved);

          if (decoded is List) {
            allMessages = decoded;
          }
        } catch (_) {
          allMessages = [];
        }
      }

      final newMessage = <String, dynamic>{
        'rideId': widget.rideId,
        'senderUid': currentUid,
        'message': message,
        'createdAt': DateTime.now().toIso8601String(),
      };

      allMessages.add(newMessage);

      await prefs.setString(
        savedMessagesKey,
        jsonEncode(allMessages),
      );

      if (!mounted) return;

      setState(() {
        messages.add(newMessage);
        messageController.clear();
      });
    } catch (e) {
      debugPrint('Message sending error: $e');
      showMessage('Could not send message.');
    } finally {
      if (mounted) {
        setState(() {
          isSending = false;
        });
      }
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget messageBubble(Map<String, dynamic> item) {
    final bool isMine =
        item['senderUid'] == currentUid;

    return Align(
      alignment:
          isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 290),
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isMine
              ? CityGoColors.navy
              : CityGoColors.background,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item['message']?.toString() ?? '',
              style: TextStyle(
                color: isMine
                    ? Colors.white
                    : CityGoColors.darkText,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              item['createdAt']?.toString() ?? '',
              style: TextStyle(
                fontSize: 9,
                color: isMine
                    ? Colors.white70
                    : CityGoColors.greyText,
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
        title: Text(widget.otherUserName),
        backgroundColor: CityGoColors.navy,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : messages.isEmpty
                    ? const Center(
                        child: Text('No messages yet.'),
                      )
                    : ListView(
                        padding: const EdgeInsets.all(14),
                        children:
                            messages.map(messageBubble).toList(),
                      ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: messageController,
                      minLines: 1,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'Type a message...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: isSending ? null : sendMessage,
                    icon: const Icon(
                      Icons.send,
                      color: CityGoColors.blue,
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
}

// ==========================================================
// FOUR-DIGIT TRIP PIN
// ==========================================================

class CityGoTripPinPage extends StatefulWidget {
  final String rideId;
  final String? expectedPin;

  const CityGoTripPinPage({
    super.key,
    required this.rideId,
    this.expectedPin,
  });

  @override
  State<CityGoTripPinPage> createState() =>
      _CityGoTripPinPageState();
}

class _CityGoTripPinPageState
    extends State<CityGoTripPinPage> {
  final TextEditingController pinController =
      TextEditingController();

  bool isChecking = false;

  @override
  void dispose() {
    pinController.dispose();
    super.dispose();
  }

  void verifyPin() {
    if (isChecking) return;

    final enteredPin = pinController.text.trim();

    if (!RegExp(r'^\d{4}$').hasMatch(enteredPin)) {
      showMessage('Enter a valid four-digit PIN.');
      return;
    }

    if (widget.expectedPin == null) {
      showMessage(
        'Trip PIN verification requires a secure backend.',
      );
      return;
    }

    setState(() {
      isChecking = true;
    });

    final bool isCorrect =
        enteredPin == widget.expectedPin;

    if (!mounted) return;

    setState(() {
      isChecking = false;
    });

    if (isCorrect) {
      Navigator.pop(context, true);
    } else {
      showMessage('Incorrect PIN. Try again.');
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trip PIN Verification'),
        backgroundColor: CityGoColors.navy,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.lock_outline,
                size: 64,
                color: CityGoColors.blue,
              ),
              const SizedBox(height: 18),
              const Text(
                'Enter your 4-digit Trip PIN',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: CityGoColors.navy,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Confirm your trip securely before starting.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 22),
              TextField(
                controller: pinController,
                keyboardType: TextInputType.number,
                maxLength: 4,
                obscureText: true,
                textAlign: TextAlign.center,
                decoration: const InputDecoration(
                  counterText: '',
                  hintText: '••••',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed:
                      isChecking ? null : verifyPin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CityGoColors.gold,
                    foregroundColor: CityGoColors.navy,
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                    ),
                  ),
                  child: const Text('Verify PIN'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================================
// END PART 11 / 12
// NEXT: PART 12 — FINAL APP INTEGRATION
// ==========================================================

// ==========================================================
// PART 12 / 12
// OWNER DASHBOARD • FINAL APP INTEGRATION • APP HELPERS
// ==========================================================

// ----------------------------------------------------------
// OWNER CONTROL CENTER
// ----------------------------------------------------------


// ==========================================================
// CITY GO ADDIS — USER AUTHENTICATION GATE
// ==========================================================

class CityGoAuthGate extends StatelessWidget {
  const CityGoAuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;

        if (user == null || user.isAnonymous) {
          return const CityGoAuthPage();
        }

        return const CityGoHomeEntry();
      },
    );
  }
}

// ==========================================================
// CITY GO ADDIS — USER REGISTRATION / LOGIN
// ==========================================================

class CityGoAuthPage extends StatefulWidget {
  const CityGoAuthPage({super.key});

  @override
  State<CityGoAuthPage> createState() => _CityGoAuthPageState();
}

class _CityGoAuthPageState extends State<CityGoAuthPage> {
  static const String ownerEmail = 'fitsumf14@gmail.com';

  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final countryController = TextEditingController();
  final passwordController = TextEditingController();

  String selectedIdType = 'Fayda';
  bool isLogin = true;
  bool isLoading = false;
  bool obscurePassword = true;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    countryController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String? validateRequired(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required.';
    }
    return null;
  }

  Future<void> submitAuth() async {
    if (isLoading) return;

    if (!_formKey.currentState!.validate()) return;

    final email = emailController.text.trim().toLowerCase();
    final password = passwordController.text;

    // Owner uses the separate Owner Login page.
    if (email == ownerEmail) {
      showMessage(
        'Please use the separate Owner Login.',
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      if (isLogin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else {
        final fullName = nameController.text.trim();
        final phone = phoneController.text.trim();
        final country = countryController.text.trim();

        final credential =
            await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        final user = credential.user;

        if (user == null) {
          throw Exception('Account creation failed.');
        }

        await user.updateDisplayName(fullName);

        try {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .set({
            'uid': user.uid,
            'fullName': fullName,
            'email': email,
            'phoneNumber': phone,
            'idType': selectedIdType,
            'idIssuingCountry': country,
            'role': 'user',
            'createdAt': FieldValue.serverTimestamp(),
          });
        } catch (e) {
          // Do not leave an account signed in without its profile.
          await user.delete();
          rethrow;
        }
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      switch (e.code) {
        case 'email-already-in-use':
          showMessage('This email is already registered.');
          break;
        case 'weak-password':
          showMessage('Please choose a stronger password.');
          break;
        case 'invalid-email':
          showMessage('Please enter a valid email address.');
          break;
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          showMessage('Incorrect email or password.');
          break;
        case 'network-request-failed':
          showMessage('Network error. Please try again.');
          break;
        default:
          showMessage(e.message ?? 'Authentication failed.');
      }
    } catch (e) {
      if (!mounted) return;
      showMessage(
        'Could not save your account profile. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Widget inputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator ??
            (value) => validateRequired(value, label),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CityGoColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Icon(
                          Icons.directions_car_filled,
                          size: 58,
                          color: CityGoColors.navy,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'CITY GO ADDIS',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: CityGoColors.navy,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Your city. Your journey.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        Text(
                          isLogin ? 'USER LOGIN' : 'CREATE ACCOUNT',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: CityGoColors.blue,
                          ),
                        ),
                        const SizedBox(height: 22),

                        if (!isLogin) ...[
                          inputField(
                            controller: nameController,
                            label: 'Full Name (First and Family Name)',
                            icon: Icons.person_outline,
                          ),
                          inputField(
                            controller: phoneController,
                            label: 'Phone Number',
                            icon: Icons.phone_outlined,
                            keyboardType: TextInputType.phone,
                          ),
                          const SizedBox(height: 2),
                          DropdownButtonFormField<String>(
                            value: selectedIdType,
                            decoration: const InputDecoration(
                              labelText: 'ID Type',
                              prefixIcon: Icon(Icons.badge_outlined),
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'Fayda',
                                child: Text('Fayda'),
                              ),
                              DropdownMenuItem(
                                value: 'National ID',
                                child: Text('National ID'),
                              ),
                              DropdownMenuItem(
                                value: 'Passport',
                                child: Text('Passport'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => selectedIdType = value);
                              }
                            },
                          ),
                          const SizedBox(height: 14),
                          inputField(
                            controller: countryController,
                            label: 'Country of Issue',
                            icon: Icons.public,
                          ),
                        ],

                        inputField(
                          controller: emailController,
                          label: 'Email Address',
                          icon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Email is required.';
                            }
                            if (!RegExp(
                              r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                            ).hasMatch(value.trim())) {
                              return 'Enter a valid email address.';
                            }
                            return null;
                          },
                        ),

                        TextFormField(
                          controller: passwordController,
                          obscureText: obscurePassword,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Password is required.';
                            }
                            if (!isLogin && value.length < 6) {
                              return 'Password must be at least 6 characters.';
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline),
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  obscurePassword = !obscurePassword;
                                });
                              },
                              icon: Icon(
                                obscurePassword
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                            ),
                          ),
                          onFieldSubmitted: (_) {
                            if (!isLoading) submitAuth();
                          },
                        ),

                        const SizedBox(height: 22),

                        ElevatedButton(
                          onPressed: isLoading ? null : submitAuth,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: CityGoColors.navy,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              vertical: 16,
                            ),
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  isLogin ? 'LOGIN' : 'CREATE ACCOUNT',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),

                        const SizedBox(height: 12),

                        TextButton(
                          onPressed: isLoading
                              ? null
                              : () {
                                  setState(() {
                                    isLogin = !isLogin;
                                    _formKey.currentState?.reset();
                                  });
                                },
                          child: Text(
                            isLogin
                                ? 'New user? Create an account'
                                : 'Already registered? Login',
                          ),
                        ),

                        const Divider(height: 28),

                        OutlinedButton.icon(
                          onPressed: isLoading
                              ? null
                              : () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const CityGoOwnerLoginPage(),
                                    ),
                                  );
                                },
                          icon: const Icon(Icons.admin_panel_settings),
                          label: const Text('OWNER / SUPER ADMIN LOGIN'),
                        ),
                      ],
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
}


class CityGoOwnerLoginPage extends StatefulWidget {
  const CityGoOwnerLoginPage({super.key});

  @override
  State<CityGoOwnerLoginPage> createState() =>
      _CityGoOwnerLoginPageState();
}

class _CityGoOwnerLoginPageState
    extends State<CityGoOwnerLoginPage> {
  static const String ownerEmail = 'fitsumf14@gmail.com';

  final TextEditingController emailController =
      TextEditingController(text: ownerEmail);

  final TextEditingController passwordController =
      TextEditingController();

  bool isLoading = false;
  bool obscurePassword = true;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> loginOwner() async {
    if (isLoading) return;

    final email = emailController.text.trim().toLowerCase();
    final password = passwordController.text;

    if (email != ownerEmail) {
      showMessage('This email is not the authorized owner email.');
      return;
    }

    if (password.isEmpty) {
      showMessage('Please enter your password.');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final credential =
          await CityGoFirebase.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user;

      if (user == null ||
          user.isAnonymous ||
          user.email?.trim().toLowerCase() != ownerEmail) {
        await CityGoFirebase.auth.signOut();

        if (mounted) {
          showMessage('Owner account verification failed.');
        }
        return;
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              const CityGoOwnerControlCenterPage(),
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      showMessage(
        e.code == 'user-not-found' ||
                e.code == 'wrong-password' ||
                e.code == 'invalid-credential'
            ? 'Incorrect email or password.'
            : e.message ?? 'Login failed.',
      );
    } catch (e) {
      if (!mounted) return;
      showMessage('Login failed. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CityGoColors.background,
      appBar: AppBar(
        title: const Text('Owner Login'),
        backgroundColor: CityGoColors.navy,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.admin_panel_settings,
                      size: 60,
                      color: CityGoColors.navy,
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'CITY GO ADDIS',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: CityGoColors.navy,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'OWNER / SUPER ADMIN',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: CityGoColors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 28),
                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Owner Email',
                        prefixIcon: Icon(Icons.email_outlined),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: passwordController,
                      obscureText: obscurePassword,
                      onSubmitted: (_) {
                        if (!isLoading) loginOwner();
                      },
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              obscurePassword = !obscurePassword;
                            });
                          },
                          icon: Icon(
                            obscurePassword
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: isLoading ? null : loginOwner,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: CityGoColors.navy,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                        ),
                      ),
                      child: isLoading
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : const Text(
                              'OWNER SIGN IN',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CityGoOwnerControlCenterPage extends StatelessWidget {
  const CityGoOwnerControlCenterPage({super.key});

  static const String ownerEmail = 'fitsumf14@gmail.com';

  bool get isOwner {
    final user = CityGoFirebase.auth.currentUser;

    return user != null &&
        !user.isAnonymous &&
        user.email?.trim().toLowerCase() ==
            ownerEmail.toLowerCase();
  }

  void showBackendPending(
    BuildContext context,
    String section,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(section),
          content: const Text(
            'Backend integration is pending. '
            'Live records and administrative actions '
            'will appear after secure backend authorization '
            'and database integration.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget dashboardItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        leading: CircleAvatar(
          backgroundColor: CityGoColors.background,
          child: Icon(
            icon,
            color: CityGoColors.navy,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: CityGoColors.navy,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => showBackendPending(context, title),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!isOwner) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Owner Dashboard'),
          backgroundColor: CityGoColors.navy,
          foregroundColor: Colors.white,
        ),
        body: const CityGoEmptyState(
          icon: Icons.lock_outline,
          title: 'Access restricted',
          message:
              'This area is available to the authorized owner account.',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Owner Control Center'),
        backgroundColor: CityGoColors.navy,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: CityGoColors.navy,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.admin_panel_settings,
                  color: CityGoColors.gold,
                  size: 38,
                ),
                SizedBox(height: 12),
                Text(
                  'CITY GO ADDIS',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'OWNER CONTROL CENTER',
                  style: TextStyle(
                    color: CityGoColors.gold,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Manage and monitor the platform.',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'PLATFORM MANAGEMENT',
            style: TextStyle(
              color: CityGoColors.greyText,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 12),
          dashboardItem(
            context: context,
            icon: Icons.inventory_2_outlined,
            title: 'Listings Management',
            subtitle: 'Review and manage service listings',
          ),
          dashboardItem(
            context: context,
            icon: Icons.payments_outlined,
            title: 'Payments & Telebirr',
            subtitle: 'Payment verification and receipts',
          ),
          dashboardItem(
            context: context,
            icon: Icons.people_outline,
            title: 'Users Management',
            subtitle: 'User accounts and access status',
          ),
          dashboardItem(
            context: context,
            icon: Icons.directions_car_outlined,
            title: 'Rides Management',
            subtitle: 'Ride requests and trip status',
          ),
          dashboardItem(
            context: context,
            icon: Icons.account_balance_wallet_outlined,
            title: 'Commission & Revenue',
            subtitle: 'Platform 5% commission and revenue',
          ),
          dashboardItem(
            context: context,
            icon: Icons.analytics_outlined,
            title: 'Reports & Analytics',
            subtitle: 'Platform activity and performance',
          ),
          dashboardItem(
            context: context,
            icon: Icons.security_outlined,
            title: 'Security & Permissions',
            subtitle: 'Owner access and administrative security',
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: CityGoColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: CityGoColors.lightBorder,
              ),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  color: CityGoColors.blue,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Backend pending: these dashboard sections '
                    'are UI foundations. Live data, payment approval, '
                    'user administration and financial actions must '
                    'be connected to Firebase and protected by '
                    'server-side authorization.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


// ----------------------------------------------------------
// COMMON MESSAGE HELPER
// ----------------------------------------------------------

void cityGoShowMessage(
  BuildContext context,
  String message,
) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

// ----------------------------------------------------------
// CITY GO EMPTY STATE
// ----------------------------------------------------------

class CityGoEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const CityGoEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 58,
              color: CityGoColors.greyText,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: CityGoColors.navy,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: CityGoColors.greyText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------------
// CITY GO SECTION HEADER
// ----------------------------------------------------------

class CityGoSectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;

  const CityGoSectionHeader({
    super.key,
    required this.title,
    this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: CityGoColors.navy,
            ),
          ),
        ),
        if (onSeeAll != null)
          TextButton(
            onPressed: onSeeAll,
            child: const Text('See all'),
          ),
      ],
    );
  }
}

// ----------------------------------------------------------
// CITY GO CONFIRMATION DIALOG
// ----------------------------------------------------------

Future<bool> cityGoConfirmAction({
  required BuildContext context,
  required String title,
  required String message,
  String confirmText = 'Confirm',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: CityGoColors.gold,
              foregroundColor: CityGoColors.navy,
            ),
            child: Text(confirmText),
          ),
        ],
      );
    },
  );

  return result ?? false;
}

// ----------------------------------------------------------
// CITY GO APP VERSION INFORMATION
// ----------------------------------------------------------

class CityGoAboutPage extends StatelessWidget {
  const CityGoAboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About CITY GO ADDIS'),
        backgroundColor: CityGoColors.navy,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 20),
          const Icon(
            Icons.directions_car_filled,
            size: 76,
            color: CityGoColors.blue,
          ),
          const SizedBox(height: 18),
          const Text(
            'CITY GO ADDIS',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: CityGoColors.navy,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your city. Your journey.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 5),
          const Text(
            'Ride smart. Travel safe.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: CityGoColors.greyText,
            ),
          ),
          const SizedBox(height: 28),
          const ListTile(
            leading: Icon(Icons.location_on_outlined),
            title: Text('ADDIS ABABA • ETHIOPIA'),
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.language),
            title: Text('Amharic | English'),
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.verified_user_outlined),
            title: Text('CITY GO ADDIS'),
            subtitle: Text('Ride smart. Travel safe.'),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------
// END PART 12 / 12
// ==========================================================
