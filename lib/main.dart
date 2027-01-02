
// ============================================================
// CITY GO ADDIS
// PART 1 / 13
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
const Color bg = appBackground;
const Color teal = brightBlue;

// ============================================================
// BRAND TEXT
// ============================================================

const String appName = 'CITY GO ADDIS';
const String appMotto = 'Ride smart. Travel safe.';
const String appTagline = 'Your city. Your journey.';
const String appLocation = 'ADDIS ABABA • ETHIOPIA';

// ============================================================
// CITY GO COLORS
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
// SHARED UI DESIGN SYSTEM
// ============================================================

class CityGoDesign {
  static const double pagePadding = 16;
  static const double cardRadius = 18;
  static const double buttonRadius = 14;
  static const double sectionSpacing = 22;
  static const double cardSpacing = 12;

  static const EdgeInsets pageInsets =
      EdgeInsets.all(pagePadding);

  static const BorderRadius cardBorderRadius =
      BorderRadius.all(Radius.circular(cardRadius));

  static const BorderRadius buttonBorderRadius =
      BorderRadius.all(Radius.circular(buttonRadius));

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: appBackground,
      colorScheme: ColorScheme.fromSeed(
        seedColor: navy,
        primary: navy,
        secondary: gold,
        surface: white,
        error: coral,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: navy,
        foregroundColor: white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: white,
          fontSize: 19,
          fontWeight: FontWeight.bold,
        ),
      ),
      cardTheme: CardThemeData(
        color: white,
        elevation: 1,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: cardBorderRadius,
          side: const BorderSide(
            color: lightBorder,
            width: 0.6,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: cardBorderRadius,
          borderSide: const BorderSide(
            color: lightBorder,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: cardBorderRadius,
          borderSide: const BorderSide(
            color: lightBorder,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: cardBorderRadius,
          borderSide: const BorderSide(
            color: brightBlue,
            width: 1.6,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: cardBorderRadius,
          borderSide: const BorderSide(
            color: coral,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: navy,
          elevation: 0,
          minimumSize: const Size(
            double.infinity,
            52,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: buttonBorderRadius,
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
      bottomNavigationBarTheme:
          const BottomNavigationBarThemeData(
        backgroundColor: white,
        selectedItemColor: navy,
        unselectedItemColor: greyText,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      dividerTheme: const DividerThemeData(
        color: lightBorder,
        thickness: 1,
        space: 1,
      ),
    );
  }
}

// ============================================================
// LANGUAGE SETTINGS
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

  static Future<void> loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();

    final saved = prefs.getString(savedLanguageKey);

    currentLanguage = saved == 'amharic'
        ? CityGoLanguage.amharic
        : CityGoLanguage.english;
  }

  static Future<void> changeLanguage(
    CityGoLanguage language,
  ) async {
    currentLanguage = language;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      savedLanguageKey,
      language == CityGoLanguage.amharic
          ? 'amharic'
          : 'english',
    );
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
// LOCAL STORAGE KEYS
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

const String pendingReviewsKey =
    'citygo_pending_reviews';

const double machineryListingFee = 1000.0;

const double defaultRideFare = 200.0;

const double rideCommissionRate = 0.05;

const int maximumAdvanceBookingDays = 4;

// ============================================================
// CITY GO ADDIS FIREBASE SERVICES
// ============================================================

class CityGoFirebase {
  static final FirebaseAuth auth =
      FirebaseAuth.instance;

  static final FirebaseFirestore db =
      FirebaseFirestore.instance;

  static User? get currentUser => auth.currentUser;

  static bool get isSignedIn =>
      auth.currentUser != null;

  // ----------------------------------------------------------
  // BOOKING DATE VALIDATION
  // Today through four days ahead.
  // ----------------------------------------------------------

  static bool isValidBookingDate(
    DateTime bookingDate,
  ) {
    final now = DateTime.now();

    final today = DateTime(
      now.year,
      now.month,
      now.day,
    );

    final selectedDate = DateTime(
      bookingDate.year,
      bookingDate.month,
      bookingDate.day,
    );

    final lastAllowedDate = today.add(
      const Duration(
        days: maximumAdvanceBookingDays,
      ),
    );

    return !selectedDate.isBefore(today) &&
        !selectedDate.isAfter(lastAllowedDate);
  }

  // ----------------------------------------------------------
  // EMAIL AND PASSWORD SIGN-IN
  // ----------------------------------------------------------

  static Future<UserCredential>
      signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final normalizedEmail =
        email.trim().toLowerCase();

    if (normalizedEmail.isEmpty ||
        password.isEmpty) {
      throw Exception(
        'Email and password are required.',
      );
    }

    return await auth.signInWithEmailAndPassword(
      email: normalizedEmail,
      password: password,
    );
  }

  // ----------------------------------------------------------
  // ANONYMOUS SIGN-IN FOR INITIAL TESTING
  // ----------------------------------------------------------

  static Future<UserCredential>
      signInAnonymously() async {
    return await auth.signInAnonymously();
  }

  // ----------------------------------------------------------
  // CREATE RIDE REQUEST
  // ----------------------------------------------------------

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
      throw Exception(
        'Pickup and destination are required',
      );
    }

    if (pickup.trim().toLowerCase() ==
        destination.trim().toLowerCase()) {
      throw Exception(
        'Pickup and destination cannot be the same',
      );
    }

    if (!fare.isFinite || fare <= 0) {
      throw Exception(
        'Fare must be greater than zero',
      );
    }

    if (!isValidBookingDate(bookingDate)) {
      throw Exception(
        'Booking must be today or within the next four days',
      );
    }

    if (!RegExp(r'^\d{4}$').hasMatch(tripPin)) {
      throw Exception(
        'Trip PIN must contain 4 digits',
      );
    }

    final ride = await db.collection('rides').add({
      'passengerUid': user.uid,
      'pickup': pickup.trim(),
      'destination': destination.trim(),
      'fare': fare,
      'commission': fare * rideCommissionRate,
      'driverReceives': fare * (1 - rideCommissionRate),
      'bookingDate': Timestamp.fromDate(bookingDate),
      'tripPin': tripPin,
      'tripPinVerified': false,
      'driverUid': null,
      'status': 'requested',
      'createdAt': FieldValue.serverTimestamp(),
    });

    return ride.id;
  }

  // ----------------------------------------------------------
  // LISTEN TO ONE RIDE
  // ----------------------------------------------------------

  static Stream<
      DocumentSnapshot<Map<String, dynamic>>> watchRide(
    String rideId,
  ) {
    return db
        .collection('rides')
        .doc(rideId)
        .snapshots();
  }

  // ----------------------------------------------------------
  // LISTEN TO AVAILABLE RIDE REQUESTS
  // ----------------------------------------------------------

  static Stream<
      QuerySnapshot<Map<String, dynamic>>>
      watchOpenRideRequests() {
    return db
        .collection('rides')
        .where(
          'status',
          isEqualTo: 'requested',
        )
        .orderBy(
          'createdAt',
          descending: true,
        )
        .snapshots();
  }

  // ----------------------------------------------------------
  // DRIVER ACCEPTS A RIDE
  // ----------------------------------------------------------

  static Future<bool> acceptRide(
    String rideId,
  ) async {
    final user = auth.currentUser;

    if (user == null || user.isAnonymous) {
      throw Exception(
        'A signed-in driver account is required',
      );
    }

    if (rideId.trim().isEmpty) {
      throw Exception('Ride ID is required');
    }

    final rideRef =
        db.collection('rides').doc(rideId);

    return await db.runTransaction<bool>(
      (transaction) async {
        final snapshot =
            await transaction.get(rideRef);

        if (!snapshot.exists) {
          throw Exception('Ride not found');
        }

        final data = snapshot.data();

        if (data == null ||
            data['status'] != 'requested' ||
            data['passengerUid'] == user.uid ||
            data['driverUid'] != null) {
          throw Exception(
            'This ride is no longer available',
          );
        }

        transaction.update(rideRef, {
          'driverUid': user.uid,
          'status': 'accepted',
          'acceptedAt':
              FieldValue.serverTimestamp(),
        });

        return true;
      },
    );
  }

  // ----------------------------------------------------------
  // UPDATE RIDE STATUS
  // Starting requires the passenger's Trip PIN.
  // ----------------------------------------------------------

  static Future<bool> updateRideStatus({
    required String rideId,
    required String status,
    String? tripPin,
  }) async {
    final user = auth.currentUser;

    if (user == null || user.isAnonymous) {
      throw Exception(
        'A signed-in driver account is required',
      );
    }

    if (rideId.trim().isEmpty) {
      throw Exception('Ride ID is required');
    }

    const allowedStatuses = {
      'arrived',
      'started',
      'completed',
    };

    if (!allowedStatuses.contains(status)) {
      throw Exception('Invalid ride status');
    }

    final rideRef =
        db.collection('rides').doc(rideId);

    return await db.runTransaction<bool>(
      (transaction) async {
        final snapshot =
            await transaction.get(rideRef);

        if (!snapshot.exists) {
          throw Exception('Ride not found');
        }

        final data = snapshot.data();

        if (data == null ||
            data['driverUid'] != user.uid) {
          throw Exception(
            'You are not the assigned driver',
          );
        }

        final currentStatus = data['status'];

        if (status == 'arrived' &&
            currentStatus != 'accepted') {
          throw Exception(
            'Ride must be accepted first',
          );
        }

        if (status == 'started') {
          if (currentStatus != 'arrived') {
            throw Exception(
              'Driver must arrive before starting',
            );
          }

          if (tripPin == null ||
              !RegExp(r'^\d{4}$')
                  .hasMatch(tripPin) ||
              tripPin != data['tripPin']) {
            throw Exception('Incorrect Trip PIN');
          }

          transaction.update(rideRef, {
            'tripPinVerified': true,
            'tripPinVerifiedAt':
                FieldValue.serverTimestamp(),
          });
        }

        if (status == 'completed' &&
            currentStatus != 'started') {
          throw Exception(
            'Trip must be started before completion',
          );
        }

        transaction.update(rideRef, {
          'status': status,
          'updatedAt':
              FieldValue.serverTimestamp(),
        });

        return true;
      },
    );
  }

  // ----------------------------------------------------------
  // CANCEL RIDE
  // Only requested, accepted or arrived rides.
  // ----------------------------------------------------------

  static Future<bool> cancelRide(
    String rideId,
  ) async {
    final user = auth.currentUser;

    if (user == null) {
      throw Exception('User is not signed in');
    }

    if (rideId.trim().isEmpty) {
      throw Exception('Ride ID is required');
    }

    final rideRef =
        db.collection('rides').doc(rideId);

    return await db.runTransaction<bool>(
      (transaction) async {
        final snapshot =
            await transaction.get(rideRef);

        if (!snapshot.exists) {
          throw Exception('Ride not found');
        }

        final data = snapshot.data();

        if (data == null) {
          throw Exception(
            'Ride data is unavailable',
          );
        }

        final isPassenger =
            data['passengerUid'] == user.uid;

        final isDriver =
            data['driverUid'] == user.uid;

        if (!isPassenger && !isDriver) {
          throw Exception(
            'You cannot cancel this ride',
          );
        }

        const cancellableStatuses = {
          'requested',
          'accepted',
          'arrived',
        };

        if (!cancellableStatuses
            .contains(data['status'])) {
          throw Exception(
            'This ride can no longer be cancelled',
          );
        }

        transaction.update(rideRef, {
          'status': 'cancelled',
          'cancelledBy': user.uid,
          'cancelledAt':
              FieldValue.serverTimestamp(),
        });

        return true;
      },
    );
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
      theme: CityGoDesign.theme,
      home: const CityGoRegistrationGate(),
    );
  }
}

// ============================================================
// END PART 1 / 13
// NEXT: PART 2 / 13 — HOME PAGE • HERO • SERVICES
// ============================================================
// ============================================================
// CITY GO ADDIS
// PART 2 / 13
// HOME PAGE • HERO • SERVICE CARDS • BOTTOM NAVIGATION
// ============================================================

class CityGoHomeEntry extends StatefulWidget {
  const CityGoHomeEntry({super.key});

  @override
  State<CityGoHomeEntry> createState() =>
      _CityGoHomeEntryState();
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

  Future<void> chooseLocation({
    required bool pickup,
  }) async {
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
          autofocus: true,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            hintText: CityGoStrings.text(
              'አካባቢ ወይም አድራሻ ያስገቡ',
              'Enter area or address',
            ),
            prefixIcon: const Icon(Icons.location_on),
          ),
          onSubmitted: (value) {
            Navigator.pop(context, value.trim());
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(CityGoStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(
                context,
                controller.text.trim(),
              );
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

    if (pickupLocation.trim().toLowerCase() ==
        destinationLocation.trim().toLowerCase()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            CityGoStrings.text(
              'የመነሻና የመድረሻ ቦታ አንድ መሆን አይችልም።',
              'Pickup and destination cannot be the same.',
            ),
          ),
        ),
      );
      return;
    }

    openPage(
      CityGoRidePage(
        pickup: pickupLocation.trim(),
        destination: destinationLocation.trim(),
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
        border: Border.all(
          color: gold,
          width: 3,
        ),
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
        await CityGoStrings.changeLanguage(language);

        if (mounted) {
          setState(() {});
        }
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
                  onTap: () => chooseLocation(
                    pickup: true,
                  ),
                ),
                const Divider(height: 14),
                locationTile(
                  icon: Icons.location_on,
                  title: CityGoStrings.destination,
                  value: destinationLocation,
                  onTap: () => chooseLocation(
                    pickup: false,
                  ),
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
                  onTap: () => chooseLocation(
                    pickup: true,
                  ),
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
                  onTap: () => chooseLocation(
                    pickup: false,
                  ),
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
          Icon(
            icon,
            color: brightBlue,
            size: 29,
          ),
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
            CityGoStrings.text(
              'አገልግሎቶቻችን',
              'Our Services',
            ),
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
                title: CityGoStrings.text(
                  'ማሽነሪ',
                  'Machinery',
                ),
                image: 'assets/images/excavator.png',
                icon: Icons.precision_manufacturing,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'Machinery',
                  ),
                ),
              ),
              serviceCard(
                title: CityGoStrings.text(
                  'ከባድ መኪናዎች',
                  'Heavy Trucks',
                ),
                image: 'assets/images/tipper.png',
                icon: Icons.local_shipping,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'Heavy Trucks',
                  ),
                ),
              ),
              serviceCard(
                title: CityGoStrings.text(
                  'ጭነት',
                  'Cargo',
                ),
                image: 'assets/images/large_cargo.png',
                icon: Icons.inventory_2,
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
            CityGoStrings.text(
              'ተጨማሪ አገልግሎቶች',
              'More Services',
            ),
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
                title: CityGoStrings.text(
                  'ሚኒባስ',
                  'Minibus',
                ),
                image: 'assets/images/minibus.png',
                icon: Icons.airport_shuttle,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'Minibus',
                  ),
                ),
              ),
              serviceCard(
                title: CityGoStrings.text(
                  'የጋራ ጉዞ',
                  'Shared Ride',
                ),
                image: 'assets/images/shared_ride.png',
                icon: Icons.people,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'Shared Ride',
                  ),
                ),
              ),
              serviceCard(
                title: CityGoStrings.text(
                  'የሰዎች ማጓጓዣ',
                  'People Transport',
                ),
                image: 'assets/images/people_transport.png',
                icon: Icons.groups,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'People Transport',
                  ),
                ),
              ),
              serviceCard(
                title: CityGoStrings.text(
                  'ከከተማ ወደ ከተማ',
                  'Intercity',
                ),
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
                    Icon(
                      icon,
                      color: gold,
                      size: 21,
                    ),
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

  Widget sectionHeader(
    String title,
    String subtitle,
  ) {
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
            border: Border.all(
              color: gold,
              width: 1.5,
            ),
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
          top: BorderSide(
            color: gold,
            width: 2,
          ),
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
              label: CityGoStrings.text(
                'መነሻ',
                'Home',
              ),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.calendar_month),
              label: CityGoStrings.text(
                'ቀጠሮ',
                'Calendar',
              ),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.history),
              label: CityGoStrings.text(
                'ታሪክ',
                'History',
              ),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.shield),
              label: CityGoStrings.text(
                'ደህንነት',
                'Safety',
              ),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person),
              label: CityGoStrings.text(
                'ፕሮፋይል',
                'Profile',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// END PART 2 / 13
// NEXT: PART 3 / 13 — SERVICE CATEGORY / VEHICLE SELECTION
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
// PART 4 / 13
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

  // ----------------------------------------------------------
  // PHOTO SELECTION
  // ----------------------------------------------------------

  Future<void> selectPhotos() async {
    try {
      final images = await picker.pickMultiImage(
        imageQuality: 85,
      );

      if (!mounted || images.isEmpty) return;

      setState(() {
        for (final image in images) {
          if (selectedPhotos.length >= 10) break;

          final alreadySelected = selectedPhotos.any(
            (photo) => photo.path == image.path,
          );

          if (!alreadySelected) {
            selectedPhotos.add(image);
          }
        }
      });

      if (selectedPhotos.length >= 10) {
        showMessage('Maximum 10 photos allowed.');
      }
    } catch (e) {
      showMessage('Photo selection failed: $e');
    }
  }

  void removePhoto(int index) {
    setState(() {
      selectedPhotos.removeAt(index);
    });
  }

  // ----------------------------------------------------------
  // VIDEO SELECTION — MAXIMUM 60 SECONDS
  // ----------------------------------------------------------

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

  void removeVideo() {
    setState(() {
      selectedVideo = null;
    });
  }

  // ----------------------------------------------------------
  // RENTAL DATE
  // ----------------------------------------------------------

  Future<void> chooseRentalDate() async {
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: rentalDate ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );

    if (date != null && mounted) {
      setState(() {
        rentalDate = date;
      });
    }
  }

  // ----------------------------------------------------------
  // MESSAGE
  // ----------------------------------------------------------

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // ----------------------------------------------------------
  // SUBMIT LISTING
  // ----------------------------------------------------------

  Future<void> submitListing() async {
    if (isSubmitting) return;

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

    if (rentalDate == null) {
      showMessage(
        CityGoStrings.text(
          'የኪራይ መጀመሪያ ቀን ይምረጡ',
          'Choose the rental start date',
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
      final prefs =
          await SharedPreferences.getInstance();

      final listings =
          prefs.getStringList(savedListingsKey) ?? [];

      final listing = <String, dynamic>{
        'id': DateTime.now()
            .millisecondsSinceEpoch
            .toString(),

        'service': widget.service,
        'vehicleName': vehicleNameController.text.trim(),
        'price': price,
        'rentalPeriod':
            rentalPeriodController.text.trim(),
        'location': locationController.text.trim(),
        'description':
            descriptionController.text.trim(),

        // PRIVATE OWNER INFORMATION
        'ownerPhone':
            ownerPhoneController.text.trim(),
        'ownerAddress':
            ownerAddressController.text.trim(),

        // LOCAL DEVICE FILE PATHS
        // Cloud upload is still required.
        'photoPaths':
            selectedPhotos.map((e) => e.path).toList(),
        'videoPath': selectedVideo?.path,

        'hasOperator':
            widget.service == 'Machinery'
                ? hasOperator
                : false,

        'rentalDate': rentalDate!.toIso8601String(),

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

  // ----------------------------------------------------------
  // TEXT FIELD
  // ----------------------------------------------------------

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
        prefixIcon: Icon(icon, color: navy),
        filled: true,
        fillColor: white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // SECTION TITLE
  // ----------------------------------------------------------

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

  // ----------------------------------------------------------
  // PHOTO UPLOAD CARD
  // ----------------------------------------------------------

  Widget photoUploadCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.add_photo_alternate,
                color: brightBlue,
                size: 28,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  CityGoStrings.text(
                    'የመኪናውን ፎቶዎች ይጨምሩ',
                    'Add vehicle photos',
                  ),
                  style: const TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              TextButton(
                onPressed: selectPhotos,
                child: const Text('ADD PHOTOS'),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            '${selectedPhotos.length} / 10 photos selected',
            style: const TextStyle(
              color: greyText,
              fontSize: 12,
            ),
          ),

          if (selectedPhotos.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...List.generate(
              selectedPhotos.length,
              (index) {
                final photo = selectedPhotos[index];

                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.image,
                    color: brightBlue,
                  ),
                  title: Text(
                    photo.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: IconButton(
                    onPressed: () => removePhoto(index),
                    icon: const Icon(
                      Icons.delete_outline,
                      color: coral,
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // VIDEO UPLOAD CARD
  // ----------------------------------------------------------

  Widget videoUploadCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: requiresVideo ? gold : lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.video_library,
                color: brightBlue,
                size: 28,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Listing Video',
                  style: TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              TextButton(
                onPressed: selectVideo,
                child: const Text('SELECT VIDEO'),
              ),
            ],
          ),

          const SizedBox(height: 5),

          Text(
            requiresVideo
                ? 'Required • Maximum 60 seconds'
                : 'Optional • Maximum 60 seconds',
            style: const TextStyle(
              color: greyText,
              fontSize: 12,
            ),
          ),

          if (selectedVideo != null) ...[
            const SizedBox(height: 10),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.video_file,
                color: brightBlue,
              ),
              title: Text(
                selectedVideo!.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: IconButton(
                onPressed: removeVideo,
                icon: const Icon(
                  Icons.delete_outline,
                  color: coral,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // LISTING FEE INFORMATION
  // ----------------------------------------------------------

  Widget feeInformationCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6DD),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: gold),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.payments,
                color: navy,
              ),
              SizedBox(width: 9),
              Text(
                'LISTING PAYMENT',
                style: TextStyle(
                  color: navy,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          if (requiresListingFee) ...[
            const Text(
              'Required listing fee',
              style: TextStyle(
                color: navy,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              '${machineryListingFee.toStringAsFixed(0)} ETB',
              style: const TextStyle(
                color: navy,
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Payment verification is required before '
              'the listing becomes publicly visible.',
              style: TextStyle(
                color: navy,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ] else ...[
            const Text(
              'No listing fee is currently required '
              'for this service.',
              style: TextStyle(
                color: navy,
                fontSize: 13,
              ),
            ),
          ],

          const SizedBox(height: 10),

          const Text(
            'Payment status: PENDING VERIFICATION',
            style: TextStyle(
              color: Colors.deepOrange,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // DISPOSE
  // ----------------------------------------------------------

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

  // ----------------------------------------------------------
  // BUILD
  // ----------------------------------------------------------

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

          sectionTitle(
            CityGoStrings.text('የመኪና ስም', 'Vehicle Name'),
          ),

          field(
            controller: vehicleNameController,
            label: widget.item,
            icon: Icons.directions_car,
            readOnly: true,
          ),

          sectionTitle(
            CityGoStrings.text('የመኪና ፎቶዎች', 'Vehicle Photos'),
          ),

          photoUploadCard(),

          if (requiresVideo) ...[
            sectionTitle(
              CityGoStrings.text(
                'እስከ 60 ሰከንድ ቪዲዮ',
                'Required Video (up to 60 seconds)',
              ),
            ),
            videoUploadCard(),
          ] else ...[
            sectionTitle('Optional Video'),
            videoUploadCard(),
          ],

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
                  : rentalDate!.toString().split(' ').first,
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
            label: CityGoStrings.text('አካባቢ', 'Area'),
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
              icon: isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.publish),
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
}

// ============================================================
// END PART 4 / 13
// NEXT: PART 5 — RIDE SYSTEM
// ============================================================

// ============================================================
// CITY GO ADDIS
// PART 5 / 13
// RIDE SYSTEM • DRIVER • PASSENGER • BOOKING
// ============================================================

// ============================================================
// CITY GO ADDIS
// PART 5 / 13
// RIDE SYSTEM • DRIVER • PASSENGER • BOOKING
// ============================================================

class CityGoRidePage extends StatefulWidget {
  final String? pickup;
  final String? destination;

  const CityGoRidePage({
    super.key,
    this.pickup,
    this.destination,
  });

  @override
  State<CityGoRidePage> createState() => _CityGoRidePageState();
}

class _CityGoRidePageState extends State<CityGoRidePage> {
  late final TextEditingController pickupController;
  late final TextEditingController destinationController;

  final TextEditingController fareController =
      TextEditingController(text: '200');

  final TextEditingController tripPinController =
      TextEditingController();

  bool isDriver = false;
  bool isDriverOnline = false;
  bool isSearching = false;

  DateTime? bookingDate;

  String rideStatus = 'No active trip';
  String tripPin = '';
  String requestMessage = '';

  double get fare {
    final value = double.tryParse(fareController.text.trim());
    return value != null && value.isFinite && value > 0
        ? value
        : 200;
  }

  double get commission => fare * 0.05;

  double get driverEarnings => fare - commission;

  bool get hasActiveTrip => rideStatus != 'No active trip';

  final List<String> rideStatuses = [
    'Requested',
    'Accepted',
    'Arrived',
    'Started',
    'Completed',
  ];

  @override
  void initState() {
    super.initState();

    pickupController = TextEditingController(
      text: widget.pickup ?? '',
    );

    destinationController = TextEditingController(
      text: widget.destination ?? '',
    );
  }

  @override
  void dispose() {
    pickupController.dispose();
    destinationController.dispose();
    fareController.dispose();
    tripPinController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message)),
      );
  }

  // ----------------------------------------------------------
  // BOOKING DATE — MAXIMUM 4 DAYS AHEAD
  // ----------------------------------------------------------

  Future<void> chooseBookingDate() async {
    if (hasActiveTrip) return;

    final DateTime now = DateTime.now();
    final DateTime today =
        DateTime(now.year, now.month, now.day);

    DateTime initialDate = bookingDate ?? today;

    if (initialDate.isBefore(today)) {
      initialDate = today;
    }

    final DateTime? selected = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: today,
      lastDate: today.add(const Duration(days: 4)),
    );

    if (!mounted || selected == null) return;

    setState(() {
      bookingDate = selected;
    });
  }

  // ----------------------------------------------------------
  // ROLE SWITCH
  // ----------------------------------------------------------

  void switchRole(bool driver) {
    if (hasActiveTrip) {
      showMessage(
        'Complete or cancel your active trip before changing role.',
      );
      return;
    }

    setState(() {
      isDriver = driver;
      requestMessage = '';
      isSearching = false;
    });
  }

  // ----------------------------------------------------------
  // DRIVER ONLINE / OFFLINE
  // ----------------------------------------------------------

  void toggleDriverOnline(bool value) {
    if (!isDriver) return;

    setState(() {
      isDriverOnline = value;

      if (!value) {
        isSearching = false;
        requestMessage = 'You are offline.';
      }
    });

    showMessage(
      value
          ? 'You are now online.'
          : 'You are now offline.',
    );
  }

  // ----------------------------------------------------------
  // PASSENGER RIDE REQUEST
  // ----------------------------------------------------------

  void requestRide() {
    if (isDriver || hasActiveTrip) return;

    if (pickupController.text.trim().isEmpty) {
      showMessage('Enter your pickup location.');
      return;
    }

    if (destinationController.text.trim().isEmpty) {
      showMessage('Enter your destination.');
      return;
    }

    final parsedFare =
        double.tryParse(fareController.text.trim());

    if (parsedFare == null ||
        !parsedFare.isFinite ||
        parsedFare <= 0) {
      showMessage('Enter a valid fare.');
      return;
    }

    setState(() {
      rideStatus = 'Requested';
      isSearching = true;
      requestMessage =
          'Searching for available drivers...';
      tripPin = '';
      tripPinController.clear();
    });

    showMessage('Ride request created.');
  }

  // ----------------------------------------------------------
  // DRIVER SEARCH
  // ----------------------------------------------------------

  void searchDrivers() {
    if (!isDriver) return;

    if (!isDriverOnline) {
      showMessage(
        'Go online before searching for requests.',
      );
      return;
    }

    if (hasActiveTrip) {
      showMessage(
        'Finish your current trip before searching for another.',
      );
      return;
    }

    setState(() {
      isSearching = true;
      requestMessage =
          'Searching for available ride requests...';
    });
  }

  // ----------------------------------------------------------
  // ACCEPT RIDE
  // ----------------------------------------------------------

  void acceptRide() {
    if (!isDriver || !isDriverOnline) {
      showMessage(
        'You must be online to accept a ride.',
      );
      return;
    }

    if (rideStatus != 'Requested') return;

    setState(() {
      rideStatus = 'Accepted';
      isSearching = false;

      // Demo PIN only.
      // Production PIN must be generated and verified
      // securely by the backend.
      tripPin =
          (1000 + DateTime.now().millisecond % 9000)
              .toString();

      requestMessage = 'Ride accepted.';
    });

    showMessage(
      'Ride accepted. Trip PIN generated.',
    );
  }

  // ----------------------------------------------------------
  // UPDATE TRIP STATUS
  // ----------------------------------------------------------

  void updateRideStatus(String nextStatus) {
    if (!rideStatuses.contains(nextStatus)) return;

    final int currentIndex =
        rideStatuses.indexOf(rideStatus);

    final int nextIndex =
        rideStatuses.indexOf(nextStatus);

    if (nextIndex != currentIndex + 1) {
      showMessage(
        'Complete the previous trip step first.',
      );
      return;
    }

    if (nextStatus == 'Started') {
      showMessage(
        'Verify the passenger Trip PIN before starting.',
      );
      return;
    }

    if (nextStatus == 'Completed' &&
        rideStatus != 'Started') {
      showMessage(
        'The trip must be started before completion.',
      );
      return;
    }

    setState(() {
      rideStatus = nextStatus;

      if (nextStatus == 'Completed') {
        isSearching = false;
        tripPin = '';
        tripPinController.clear();
        requestMessage = 'Trip completed successfully.';
      } else {
        requestMessage = 'Trip status: $nextStatus';
      }
    });

    showMessage('Trip status: $nextStatus');
  }

  // ----------------------------------------------------------
  // VERIFY TRIP PIN
  // ----------------------------------------------------------

  void verifyTripPin() {
    if (rideStatus != 'Accepted' &&
        rideStatus != 'Arrived') {
      return;
    }

    if (ridePinIsEmpty()) {
      showMessage('Enter the 4-digit Trip PIN.');
      return;
    }

    if (tripPinController.text.trim() != tripPin) {
      showMessage('Incorrect Trip PIN.');
      return;
    }

    tripPinController.clear();

    if (rideStatus == 'Accepted') {
      updateRideStatus('Started');
    } else {
      showMessage(
        'Trip PIN already verified. The trip can start.',
      );
    }
  }

  bool ridePinIsEmpty() {
    final String pin = tripPinController.text.trim();

    return pin.length != 4 ||
        int.tryParse(pin) == null;
  }

  // ----------------------------------------------------------
  // CANCEL RIDE
  // ----------------------------------------------------------

  void cancelRide() {
    if (!hasActiveTrip) return;

    setState(() {
      rideStatus = 'No active trip';
      isSearching = false;
      tripPin = '';
      tripPinController.clear();
      requestMessage = 'Ride cancelled.';
    });

    showMessage('Ride cancelled.');
  }

  // ----------------------------------------------------------
  // SECTION TITLE
  // ----------------------------------------------------------

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 18,
        bottom: 10,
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

  // ----------------------------------------------------------
  // LOCATION FIELD
  // ----------------------------------------------------------

  Widget locationField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        enabled: !hasActiveTrip,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: navy),
          filled: true,
          fillColor: white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(
              color: lightBorder,
            ),
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // ROLE SELECTOR
  // ----------------------------------------------------------

  Widget roleSelector() {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: _roleButton(
              label: 'Passenger',
              selected: !isDriver,
              onTap: () => switchRole(false),
            ),
          ),
          Expanded(
            child: _roleButton(
              label: 'Driver',
              selected: isDriver,
              onTap: () => switchRole(true),
            ),
          ),
        ],
      ),
    );
  }

  Widget _roleButton({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: selected ? navy : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: selected ? white : navy,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // FARE CARD
  // ----------------------------------------------------------

  Widget fareCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ride Fare (ETB)',
            style: TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: fareController,
            enabled: !hasActiveTrip,
            keyboardType:
                const TextInputType.numberWithOptions(
              decimal: true,
            ),
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              prefixIcon: Icon(
                Icons.payments,
                color: navy,
              ),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          _fareRow('Total fare', fare),
          _fareRow(
            'Platform commission (5%)',
            commission,
          ),
          _fareRow(
            'Driver receives (95%)',
            driverEarnings,
          ),
        ],
      ),
    );
  }

  Widget _fareRow(String label, double amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: navy),
            ),
          ),
          Text(
            '${amount.toStringAsFixed(2)} ETB',
            style: const TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // BOOKING DATE CARD
  // ----------------------------------------------------------

  Widget bookingDateCard() {
    return OutlinedButton.icon(
      onPressed:
          hasActiveTrip ? null : chooseBookingDate,
      icon: const Icon(Icons.calendar_month),
      label: Text(
        bookingDate == null
            ? 'Book a ride date (maximum 4 days ahead)'
            : '${bookingDate!.day}/${bookingDate!.month}/${bookingDate!.year}',
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: navy,
        minimumSize: const Size(double.infinity, 48),
      ),
    );
  }

  // ----------------------------------------------------------
  // DRIVER ONLINE CARD
  // ----------------------------------------------------------

  Widget driverOnlineCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text(
          'Driver Availability',
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          isDriverOnline ? 'You are online' : 'You are offline',
        ),
        value: isDriverOnline,
        activeColor: brightBlue,
        onChanged: toggleDriverOnline,
      ),
    );
  }

  // ----------------------------------------------------------
  // TRIP STATUS CARD
  // ----------------------------------------------------------

  Widget tripStatusCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'TRIP STATUS',
            style: TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            rideStatus,
            style: const TextStyle(
              color: brightBlue,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (requestMessage.isNotEmpty) ...[
            const SizedBox(height: 7),
            Text(requestMessage),
          ],
          const SizedBox(height: 12),
          if (hasActiveTrip)
            ...rideStatuses.map((status) {
              final int current =
                  rideStatuses.indexOf(rideStatus);
              final int index =
                  rideStatuses.indexOf(status);

              final bool completed = index <= current;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Icon(
                      completed
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: completed
                          ? Colors.green
                          : Colors.grey,
                      size: 19,
                    ),
                    const SizedBox(width: 9),
                    Text(status),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // TRIP PIN CARD
  // ----------------------------------------------------------

  Widget tripPinCard() {
    if (rideStatus != 'Accepted' &&
        rideStatus != 'Arrived') {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: gold),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '4-DIGIT TRIP PIN',
            style: TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'The passenger must provide the PIN before the trip starts.',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: tripPinController,
            keyboardType: TextInputType.number,
            maxLength: 4,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Enter Trip PIN',
              border: OutlineInputBorder(),
            ),
          ),
          ElevatedButton(
            onPressed: verifyTripPin,
            style: ElevatedButton.styleFrom(
              backgroundColor: navy,
              foregroundColor: white,
            ),
            child: const Text('VERIFY PIN & START TRIP'),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // ACTION BUTTONS
  // ----------------------------------------------------------

  Widget actionButtons() {
    if (isDriver) {
      if (!isDriverOnline) {
        return const SizedBox.shrink();
      }

      if (rideStatus == 'Requested') {
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: acceptRide,
            style: ElevatedButton.styleFrom(
              backgroundColor: gold,
              foregroundColor: navy,
              minimumSize:
                  const Size(double.infinity, 50),
            ),
            child: const Text('ACCEPT RIDE'),
          ),
        );
      }

      if (rideStatus == 'Accepted') {
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () =>
                updateRideStatus('Arrived'),
            child: const Text('I HAVE ARRIVED'),
          ),
        );
      }

      if (rideStatus == 'Started') {
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () =>
                updateRideStatus('Completed'),
            child: const Text('COMPLETE TRIP'),
          ),
        );
      }
    }

    if (!isDriver && !hasActiveTrip) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: requestRide,
          style: ElevatedButton.styleFrom(
            backgroundColor: gold,
            foregroundColor: navy,
            minimumSize:
                const Size(double.infinity, 52),
          ),
          child: const Text(
            'REQUEST RIDE / ሲቲጎ መጥራት',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  // ----------------------------------------------------------
  // BUILD
  // ----------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBackground,
      appBar: AppBar(
        title: const Text('CITY GO ADDIS • RIDE'),
        backgroundColor: navy,
        foregroundColor: white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              roleSelector(),

              if (isDriver) ...[
                sectionTitle('Driver Mode'),
                driverOnlineCard(),
              ],

              sectionTitle(
                isDriver
                    ? 'Ride Requests'
                    : 'Book Your Ride',
              ),

              if (!isDriver) ...[
                locationField(
                  controller: pickupController,
                  label: 'Pickup Location',
                  icon: Icons.my_location,
                ),
                locationField(
                  controller: destinationController,
                  label: 'Destination',
                  icon: Icons.location_on,
                ),
                bookingDateCard(),
                sectionTitle('Fare Details'),
                fareCard(),
              ],

              if (isDriver) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: searchDrivers,
                    icon: const Icon(Icons.search),
                    label: const Text(
                      'SEARCH RIDE REQUESTS',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: gold,
                      foregroundColor: navy,
                      minimumSize:
                          const Size(double.infinity, 50),
                    ),
                  ),
                ),
              ],

              sectionTitle('Current Trip'),
              tripStatusCard(),

              tripPinCard(),

              const SizedBox(height: 15),
              actionButtons(),

              if (hasActiveTrip) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: cancelRide,
                    child: const Text('CANCEL RIDE'),
                  ),
                ),
              ],

              const SizedBox(height: 25),
              const Text(
                'Ride requests, driver matching, PIN verification '
                'and trip updates require secure Firebase backend '
                'integration before real-world operation.',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// END PART 5 / 13
// NEXT: PART 6 — SAFETY & EMERGENCY
// ============================================================
// ============================================================
// CITY GO ADDIS
// PART 6 / 12
// SAFETY • EMERGENCY • SOS
// ============================================================

class CityGoSafetyPage extends StatefulWidget {
  const CityGoSafetyPage({super.key});

  @override
  State<CityGoSafetyPage> createState() =>
      _CityGoSafetyPageState();
}

class _CityGoSafetyPageState extends State<CityGoSafetyPage> {
  bool sosConfirmationRequired = true;

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void showEmergencyDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Colors.red,
              ),
              SizedBox(width: 8),
              Expanded(child: Text('Emergency Assistance')),
            ],
          ),
          content: const Text(
            'If you are in immediate danger, contact the local '
            'emergency services directly.\n\n'
            'Keep yourself in a safe place and share your location '
            'with someone you trust.\n\n'
            'CITY GO ADDIS emergency alerts require backend '
            'integration before an SOS notification can be sent.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('CLOSE'),
            ),
          ],
        );
      },
    );
  }

  void showSosConfirmation() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.sos, color: Colors.red, size: 30),
              SizedBox(width: 8),
              Text('SOS Emergency'),
            ],
          ),
          content: const Text(
            'Are you in immediate danger?\n\n'
            'This button currently displays emergency guidance. '
            'It does not yet send an alert to drivers, contacts, '
            'or emergency services.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('CANCEL'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                showEmergencyDialog();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: white,
              ),
              child: const Text('CONTINUE'),
            ),
          ],
        );
      },
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 20,
        bottom: 11,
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

  Widget safetyCard({
    required IconData icon,
    required String title,
    required String description,
    Color iconColor = navy,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: lightBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: appBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 25,
            ),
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
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget sosCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEEEE),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: Colors.red.shade300,
          width: 1.3,
        ),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.health_and_safety,
            color: Colors.red,
            size: 42,
          ),
          const SizedBox(height: 9),
          const Text(
            'EMERGENCY SOS',
            style: TextStyle(
              color: Colors.red,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Use emergency assistance guidance if you feel unsafe.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black87,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: showSosConfirmation,
              icon: const Icon(Icons.sos),
              label: const Text(
                'SOS EMERGENCY',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'SOS backend connection: Pending',
            style: TextStyle(
              color: Colors.red,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget emergencyInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: navy,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.emergency,
                color: gold,
                size: 25,
              ),
              SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Emergency Information',
                  style: TextStyle(
                    color: white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            'If you are in immediate danger:',
            style: TextStyle(
              color: gold,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 7),
          Text(
            '• Move to a safe and public location.\n'
            '• Contact local emergency services.\n'
            '• Inform a trusted person.\n'
            '• Do not share your Trip PIN with anyone except '
            'as required for the trip verification process.\n'
            '• Keep your phone accessible.',
            style: TextStyle(
              color: white,
              height: 1.6,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget driverSafetySection() {
    return Column(
      children: [
        safetyCard(
          icon: Icons.badge,
          title: 'Verify Passenger Details',
          description:
              'Check the trip details and passenger information '
              'available in the app before accepting a request.',
        ),
        safetyCard(
          icon: Icons.lock,
          title: 'Protect Your Trip PIN',
          description:
              'Never disclose your Trip PIN to an unknown person. '
              'Follow the app verification process.',
        ),
        safetyCard(
          icon: Icons.directions_car,
          title: 'Drive Responsibly',
          description:
              'Follow traffic laws, avoid phone use while driving, '
              'and never drive when tired or impaired.',
        ),
      ],
    );
  }

  Widget passengerSafetySection() {
    return Column(
      children: [
        safetyCard(
          icon: Icons.directions_car,
          title: 'Check the Vehicle',
          description:
              'Before entering, confirm that the vehicle matches '
              'the trip information shown in the app.',
        ),
        safetyCard(
          icon: Icons.person_search,
          title: 'Verify Your Driver',
          description:
              'Check the available driver details before starting '
              'your journey.',
        ),
        safetyCard(
          icon: Icons.share_location,
          title: 'Share Your Journey',
          description:
              'Where possible, tell a trusted person your pickup '
              'location and destination.',
        ),
        safetyCard(
          icon: Icons.pin,
          title: 'Trip PIN Protection',
          description:
              'Only provide your Trip PIN through the official '
              'trip-start verification process.',
        ),
      ],
    );
  }

  Widget safetyNotice() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6DD),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: gold),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            color: navy,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Safety features shown here are currently a UI '
              'foundation. Real-time SOS alerts, location sharing, '
              'emergency contact notifications and incident '
              'reporting require secure backend integration.',
              style: TextStyle(
                color: navy,
                fontSize: 11,
                height: 1.5,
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
      backgroundColor: appBackground,
      appBar: AppBar(
        title: const Text('Safety & Emergency'),
        backgroundColor: navy,
        foregroundColor: white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sosCard(),

              sectionTitle('Emergency Guidance'),
              emergencyInfoCard(),

              sectionTitle('Passenger Safety'),
              passengerSafetySection(),

              sectionTitle('Driver Safety'),
              driverSafetySection(),

              sectionTitle('Important Notice'),
              safetyNotice(),

              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// END PART 6 / 12
// NEXT: PART 7 / 12 — PROFILE & ACCOUNT
// ============================================================
// ============================================================
// CITY GO ADDIS
// PART 7 / 13
// PROFILE • ACCOUNT • PERSONAL INFORMATION
// ============================================================


// ============================================================
// CITY GO ADDIS
// PART 7 / 13
// PROFILE • ACCOUNT • PERSONAL INFORMATION
// ============================================================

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

  final TextEditingController passwordController =
      TextEditingController();

  bool isLoading = true;
  bool isSaving = false;
  bool isSigningIn = false;
  bool isOwnerSigningIn = false;
  bool hidePassword = true;

  static const String ownerEmail = 'fitsumf14@gmail.com';

  static const String profileNameKey = 'citygo_profile_name';
  static const String profilePhoneKey = 'citygo_profile_phone';
  static const String profileEmailKey = 'citygo_profile_email';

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
    passwordController.dispose();
    super.dispose();
  }

  Future<void> loadProfile() async {
    try {
      final SharedPreferences prefs =
          await SharedPreferences.getInstance();

      if (!mounted) return;

      nameController.text =
          prefs.getString(profileNameKey) ?? '';

      phoneController.text =
          prefs.getString(profilePhoneKey) ?? '';

      emailController.text =
          prefs.getString(profileEmailKey) ?? '';
    } catch (e) {
      if (mounted) {
        showMessage('Could not load profile information.');
      }
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> saveProfile() async {
    if (isSaving || isLoading || isSigningIn ||
        isOwnerSigningIn) {
      return;
    }

    if (nameController.text.trim().isEmpty) {
      showMessage('Please enter your full name.');
      return;
    }

    if (phoneController.text.trim().isEmpty) {
      showMessage('Please enter your phone number.');
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final SharedPreferences prefs =
          await SharedPreferences.getInstance();

      final bool nameSaved = await prefs.setString(
        profileNameKey,
        nameController.text.trim(),
      );

      final bool phoneSaved = await prefs.setString(
        profilePhoneKey,
        phoneController.text.trim(),
      );

      final bool emailSaved = await prefs.setString(
        profileEmailKey,
        emailController.text.trim(),
      );

      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      if (nameSaved && phoneSaved && emailSaved) {
        showMessage('Profile saved successfully.');
      } else {
        showMessage('Profile could not be saved completely.');
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      showMessage('Profile could not be saved.');
    }
  }

  // NORMAL SIGN IN — AVAILABLE TO ALL REGISTERED USERS
  Future<void> signIn() async {
    if (isSigningIn || isSaving || isLoading ||
        isOwnerSigningIn) {
      return;
    }

    final String email =
        emailController.text.trim().toLowerCase();

    final String password = passwordController.text;

    if (email.isEmpty) {
      showMessage('Please enter your email address.');
      return;
    }

    if (password.isEmpty) {
      showMessage('Please enter your password.');
      return;
    }

    setState(() {
      isSigningIn = true;
    });

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      passwordController.clear();

      if (!mounted) return;

      showMessage('Sign in successful.');
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      if (e.code == 'user-not-found' ||
          e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {
        showMessage('Incorrect email or password.');
      } else if (e.code == 'invalid-email') {
        showMessage('Invalid email address.');
      } else if (e.code == 'user-disabled') {
        showMessage('This account has been disabled.');
      } else if (e.code == 'too-many-requests') {
        showMessage('Too many attempts. Please try again later.');
      } else if (e.code == 'network-request-failed') {
        showMessage('Network error. Please check your connection.');
      } else {
        showMessage('Sign in failed: ${e.message ?? e.code}');
      }
    } catch (e) {
      if (mounted) {
        showMessage('Could not sign in. Please try again.');
      }
    } finally {
      if (mounted) {
        setState(() {
          isSigningIn = false;
        });
      }
    }
  }

  // OWNER SIGN IN — RESTRICTED TO OWNER EMAIL
  Future<void> openOwnerPage() async {
    if (isOwnerSigningIn || isSaving || isLoading ||
        isSigningIn) {
      return;
    }

    final String email =
        emailController.text.trim().toLowerCase();

    final String password = passwordController.text;

    if (email != ownerEmail) {
      showMessage('This email is not authorized for Owner access.');
      return;
    }

    if (password.isEmpty) {
      showMessage('Please enter your password.');
      return;
    }

    setState(() {
      isOwnerSigningIn = true;
    });

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: ownerEmail,
        password: password,
      );

      passwordController.clear();

      if (!mounted) return;

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              const CityGoOwnerControlCenterPage(),
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      if (e.code == 'user-not-found' ||
          e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {
        showMessage('Incorrect email or password.');
      } else if (e.code == 'invalid-email') {
        showMessage('Invalid email address.');
      } else if (e.code == 'too-many-requests') {
        showMessage('Too many attempts. Please try again later.');
      } else {
        showMessage('Owner sign-in failed: ${e.message ?? e.code}');
      }
    } catch (e) {
      if (mounted) {
        showMessage('Could not open Owner Page.');
      }
    } finally {
      if (mounted) {
        setState(() {
          isOwnerSigningIn = false;
        });
      }
    }
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 20,
        bottom: 11,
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

  Widget profileField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        enabled: !isSaving &&
            !isSigningIn &&
            !isOwnerSigningIn,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: navy),
          suffixIcon: suffixIcon,
          filled: true,
          fillColor: white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(
              color: lightBorder,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(
              color: brightBlue,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget profileHeader() {
    final String name = nameController.text.trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: navy,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        children: [
          Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              color: white,
              shape: BoxShape.circle,
              border: Border.all(
                color: gold,
                width: 3,
              ),
            ),
            child: const Icon(
              Icons.person,
              size: 45,
              color: navy,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            name.isEmpty ? 'CITY GO ADDIS USER' : name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: white,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Your city. Your journey.',
            style: TextStyle(
              color: gold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget accountInformationCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: lightBorder),
      ),
      child: Column(
        children: [
          profileField(
            controller: nameController,
            label: 'Full Name',
            icon: Icons.person_outline,
          ),
          profileField(
            controller: phoneController,
            label: 'Phone Number',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
          ),
          profileField(
            controller: emailController,
            label: 'Email Address',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
          ),
          profileField(
            controller: passwordController,
            label: 'Password',
            icon: Icons.lock_outline,
            obscureText: hidePassword,
            suffixIcon: IconButton(
              onPressed: isSaving ||
                      isSigningIn ||
                      isOwnerSigningIn
                  ? null
                  : () {
                      setState(() {
                        hidePassword = !hidePassword;
                      });
                    },
              icon: Icon(
                hidePassword
                    ? Icons.visibility_off
                    : Icons.visibility,
                color: navy,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget saveButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: isSaving ||
                isLoading ||
                isSigningIn ||
                isOwnerSigningIn
            ? null
            : saveProfile,
        style: ElevatedButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: navy,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
        child: isSaving
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: navy,
                ),
              )
            : const Text(
                'SAVE PROFILE',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
      ),
    );
  }

  // NEW NORMAL SIGN IN BUTTON
  Widget signInButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton.icon(
        onPressed: isSigningIn ||
                isSaving ||
                isLoading ||
                isOwnerSigningIn
            ? null
            : signIn,
        icon: isSigningIn
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: white,
                ),
              )
            : const Icon(Icons.login),
        label: Text(
          isSigningIn ? 'SIGNING IN...' : 'SIGN IN',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: brightBlue,
          foregroundColor: white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
      ),
    );
  }

  Widget ownerPageButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton.icon(
        onPressed: isOwnerSigningIn ||
                isSaving ||
                isLoading ||
                isSigningIn
            ? null
            : openOwnerPage,
        icon: isOwnerSigningIn
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: white,
                ),
              )
            : const Icon(Icons.admin_panel_settings),
        label: Text(
          isOwnerSigningIn
              ? 'VERIFYING OWNER...'
              : 'OWNER PAGE',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: navy,
          foregroundColor: white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
      ),
    );
  }

  Widget accountNotice() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6DD),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: gold),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: navy),
          SizedBox(width: 9),
          Expanded(
            child: Text(
              'Profile information is currently saved on this '
              'device. Passwords are verified securely through '
              'Firebase Authentication and are not saved in '
              'profile storage.',
              style: TextStyle(
                color: navy,
                fontSize: 11,
                height: 1.5,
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
      backgroundColor: appBackground,
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: navy,
        foregroundColor: white,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    profileHeader(),

                    sectionTitle('Personal Information'),
                    accountInformationCard(),

                    const SizedBox(height: 17),
                    saveButton(),

                    const SizedBox(height: 10),
                    signInButton(),

                    sectionTitle('Owner Access'),
                    ownerPageButton(),

                    sectionTitle('Account Information'),
                    accountNotice(),

                    const SizedBox(height: 25),
                  ],
                ),
              ),
            ),
    );
  }
}

// ============================================================
// END PART 7 / 13
// NEXT: PART 8 / 13 — INTERCITY TRAVEL
// ============================================================

// ============================================================
// END PART 7 / 13
// NEXT: PART 8 / 13 — INTERCITY TRAVEL
// ============================================================
// ============================================================
// ============================================================
// CITY GO ADDIS
// PART 8 / 13
// INTERCITY TRAVEL • CITY TO CITY BOOKING
// ============================================================

class CityGoIntercityPage extends StatefulWidget {
  const CityGoIntercityPage({super.key});

  @override
  State<CityGoIntercityPage> createState() =>
      _CityGoIntercityPageState();
}

class _CityGoIntercityPageState
    extends State<CityGoIntercityPage> {
  final TextEditingController pickupController =
      TextEditingController();

  final TextEditingController destinationController =
      TextEditingController();

  final TextEditingController passengerController =
      TextEditingController(text: '1');

  final TextEditingController notesController =
      TextEditingController();

  DateTime? travelDate;

  String selectedVehicle = 'Minibus';
  bool isSaving = false;

  static const String intercityBookingsKey =
      'citygo_intercity_bookings';

  final List<String> vehicleTypes = [
    'Minibus',
    'Sedan',
    'SUV',
    '4x4',
    'Van',
  ];

  @override
  void dispose() {
    pickupController.dispose();
    destinationController.dispose();
    passengerController.dispose();
    notesController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> chooseTravelDate() async {
    if (isSaving) return;

    final DateTime now = DateTime.now();
    final DateTime today =
        DateTime(now.year, now.month, now.day);

    final DateTime? selected = await showDatePicker(
      context: context,
      initialDate: travelDate != null &&
              !travelDate!.isBefore(today)
          ? travelDate!
          : today,
      firstDate: today,
      lastDate: DateTime(now.year + 1),
    );

    if (!mounted || selected == null) return;

    setState(() {
      travelDate = selected;
    });
  }

  void swapLocations() {
    if (isSaving) return;

    final String oldPickup = pickupController.text;
    final String oldDestination = destinationController.text;

    setState(() {
      pickupController.text = oldDestination;
      destinationController.text = oldPickup;
    });
  }

  Future<void> submitBooking() async {
    if (isSaving) return;

    final String pickup = pickupController.text.trim();
    final String destination =
        destinationController.text.trim();

    final int? passengers =
        int.tryParse(passengerController.text.trim());

    if (pickup.isEmpty) {
      showMessage('Please enter your departure city.');
      return;
    }

    if (destination.isEmpty) {
      showMessage('Please enter your destination city.');
      return;
    }

    if (pickup.toLowerCase() == destination.toLowerCase()) {
      showMessage('Departure and destination must be different.');
      return;
    }

    if (passengers == null ||
        passengers < 1 ||
        passengers > 20) {
      showMessage('Enter a passenger number between 1 and 20.');
      return;
    }

    if (travelDate == null) {
      showMessage('Please select your travel date.');
      return;
    }

    final DateTime now = DateTime.now();
    final DateTime today =
        DateTime(now.year, now.month, now.day);

    if (travelDate!.isBefore(today)) {
      showMessage('Travel date cannot be in the past.');
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final SharedPreferences prefs =
          await SharedPreferences.getInstance();

      final List<String> bookings =
          prefs.getStringList(intercityBookingsKey) ?? [];

      final Map<String, dynamic> booking = {
        'id': DateTime.now().microsecondsSinceEpoch.toString(),
        'departure': pickup,
        'destination': destination,
        'travelDate': travelDate!.toIso8601String(),
        'passengers': passengers,
        'vehicleType': selectedVehicle,
        'notes': notesController.text.trim(),
        'status': 'pending',
        'createdAt': DateTime.now().toIso8601String(),
      };

      bookings.add(jsonEncode(booking));

      final bool saved = await prefs.setStringList(
        intercityBookingsKey,
        bookings,
      );

      if (!mounted) return;

      if (!saved) {
        setState(() {
          isSaving = false;
        });
        showMessage('Could not save your booking.');
        return;
      }

      setState(() {
        isSaving = false;
        travelDate = null;
        selectedVehicle = 'Minibus';
      });

      pickupController.clear();
      destinationController.clear();
      passengerController.text = '1';
      notesController.clear();

      showMessage(
        'Intercity booking saved. Driver confirmation is pending.',
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      showMessage('Could not save your booking.');
    }
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 20,
        bottom: 11,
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

  Widget locationField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        enabled: !isSaving,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: navy),
          filled: true,
          fillColor: white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(
              color: lightBorder,
            ),
          ),
        ),
      ),
    );
  }

  Widget routeCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: lightBorder),
      ),
      child: Column(
        children: [
          locationField(
            controller: pickupController,
            label: 'Departure City',
            icon: Icons.trip_origin,
          ),
          Center(
            child: IconButton(
              onPressed: isSaving ? null : swapLocations,
              icon: const Icon(
                Icons.swap_vert_circle,
                color: brightBlue,
                size: 32,
              ),
            ),
          ),
          locationField(
            controller: destinationController,
            label: 'Destination City',
            icon: Icons.location_on,
          ),
        ],
      ),
    );
  }

  Widget travelDateCard() {
    return OutlinedButton.icon(
      onPressed: isSaving ? null : chooseTravelDate,
      icon: const Icon(Icons.calendar_month),
      label: Text(
        travelDate == null
            ? 'Select Travel Date'
            : '${travelDate!.day}/${travelDate!.month}/${travelDate!.year}',
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: navy,
        minimumSize: const Size(double.infinity, 49),
      ),
    );
  }

  Widget vehicleSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: lightBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: vehicleTypes.contains(selectedVehicle)
              ? selectedVehicle
              : vehicleTypes.first,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: navy,
          ),
          items: vehicleTypes.map((vehicle) {
            return DropdownMenuItem<String>(
              value: vehicle,
              child: Text(vehicle),
            );
          }).toList(),
          onChanged: isSaving
              ? null
              : (value) {
                  if (value == null) return;

                  setState(() {
                    selectedVehicle = value;
                  });
                },
        ),
      ),
    );
  }

  Widget passengerField() {
    return TextField(
      controller: passengerController,
      enabled: !isSaving,
      keyboardType: TextInputType.number,
      inputFormatters: const [],
      decoration: InputDecoration(
        labelText: 'Number of Passengers',
        prefixIcon: const Icon(
          Icons.people_outline,
          color: navy,
        ),
        filled: true,
        fillColor: white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: lightBorder,
          ),
        ),
      ),
    );
  }

  Widget notesField() {
    return TextField(
      controller: notesController,
      enabled: !isSaving,
      maxLines: 3,
      decoration: InputDecoration(
        labelText: 'Additional Notes (Optional)',
        prefixIcon: const Icon(
          Icons.notes,
          color: navy,
        ),
        filled: true,
        fillColor: white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
        ),
      ),
    );
  }

  Widget bookingNotice() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6DD),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: gold),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: navy),
          SizedBox(width: 9),
          Expanded(
            child: Text(
              'Your request is saved locally as pending. '
              'Vehicle availability, live fare calculation, '
              'driver matching and confirmation require backend '
              'integration.',
              style: TextStyle(
                color: navy,
                fontSize: 11,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget submitButton() {
    return SizedBox(
      width: double.infinity,
      height: 53,
      child: ElevatedButton(
        onPressed: isSaving ? null : submitBooking,
        style: ElevatedButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: navy,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
        child: isSaving
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: navy,
                ),
              )
            : const Text(
                'REQUEST INTERCITY TRIP',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBackground,
      appBar: AppBar(
        title: const Text('Intercity Travel'),
        backgroundColor: navy,
        foregroundColor: white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: navy,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TRAVEL BETWEEN CITIES',
                      style: TextStyle(
                        color: gold,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 7),
                    Text(
                      'Plan your journey with CITY GO ADDIS.',
                      style: TextStyle(
                        color: white,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              sectionTitle('Your Route'),
              routeCard(),

              sectionTitle('Travel Date'),
              travelDateCard(),

              sectionTitle('Vehicle Type'),
              vehicleSelector(),

              sectionTitle('Passengers'),
              passengerField(),

              sectionTitle('Additional Information'),
              notesField(),

              sectionTitle('Booking Information'),
              bookingNotice(),

              const SizedBox(height: 20),
              submitButton(),

              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// END PART 8 / 13
// NEXT: PART 9 / 13 — NOTIFICATIONS
// ============================================================
// ============================================================
// CITY GO ADDIS
// PART 9 / 13
// NOTIFICATIONS • ALERTS • ACTIVITY
// ============================================================

class CityGoNotificationsPage extends StatefulWidget {
  const CityGoNotificationsPage({super.key});

  @override
  State<CityGoNotificationsPage> createState() =>
      _CityGoNotificationsPageState();
}

class _CityGoNotificationsPageState
    extends State<CityGoNotificationsPage> {
  static const String notificationsKey =
      'citygo_notifications';

  static const String notificationsEnabledKey =
      'citygo_notifications_enabled';

  List<Map<String, dynamic>> notifications = [];

  bool notificationsEnabled = true;
  bool isLoading = true;
  bool isUpdating = false;

  @override
  void initState() {
    super.initState();
    loadNotifications();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> loadNotifications() async {
    try {
      final SharedPreferences prefs =
          await SharedPreferences.getInstance();

      final bool enabled =
          prefs.getBool(notificationsEnabledKey) ?? true;

      final List<String> stored =
          prefs.getStringList(notificationsKey) ?? [];

      final List<Map<String, dynamic>> loaded = [];

      for (final String item in stored) {
        try {
          final dynamic decoded = jsonDecode(item);

          if (decoded is Map) {
            loaded.add(
              Map<String, dynamic>.from(decoded),
            );
          }
        } catch (_) {
          // Ignore invalid stored notification entries.
        }
      }

      if (!mounted) return;

      setState(() {
        notificationsEnabled = enabled;
        notifications = loaded;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      showMessage('Could not load notifications.');
    }
  }

  Future<bool> _persistNotifications(
    List<Map<String, dynamic>> items,
  ) async {
    try {
      final SharedPreferences prefs =
          await SharedPreferences.getInstance();

      return await prefs.setStringList(
        notificationsKey,
        items.map((item) => jsonEncode(item)).toList(),
      );
    } catch (e) {
      return false;
    }
  }

  Future<void> saveNotifications() async {
    final bool saved =
        await _persistNotifications(notifications);

    if (!saved) {
      showMessage('Could not save notifications.');
    }
  }

  Future<void> setNotificationsEnabled(bool value) async {
    if (isUpdating || isLoading) return;

    setState(() {
      isUpdating = true;
    });

    try {
      final SharedPreferences prefs =
          await SharedPreferences.getInstance();

      final bool saved = await prefs.setBool(
        notificationsEnabledKey,
        value,
      );

      if (!mounted) return;

      setState(() {
        isUpdating = false;

        if (saved) {
          notificationsEnabled = value;
        }
      });

      if (saved) {
        showMessage(
          value
              ? 'Notifications enabled.'
              : 'Notifications disabled.',
        );
      } else {
        showMessage('Could not update notification settings.');
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isUpdating = false;
      });

      showMessage('Could not update notification settings.');
    }
  }

  Future<void> addDemoNotification({
    required String title,
    required String message,
    required String type,
  }) async {
    if (isUpdating || isLoading) return;

    final Map<String, dynamic> item = {
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'title': title,
      'message': message,
      'type': type,
      'createdAt': DateTime.now().toIso8601String(),
      'read': false,
    };

    final List<Map<String, dynamic>> updated = [
      item,
      ...notifications,
    ];

    setState(() {
      isUpdating = true;
    });

    final bool saved = await _persistNotifications(updated);

    if (!mounted) return;

    setState(() {
      isUpdating = false;

      if (saved) {
        notifications = updated;
      }
    });

    showMessage(
      saved
          ? 'Notification added.'
          : 'Could not save notification.',
    );
  }

  Future<void> markAsRead(int index) async {
    if (isUpdating ||
        index < 0 ||
        index >= notifications.length) {
      return;
    }

    if (notifications[index]['read'] == true) return;

    final List<Map<String, dynamic>> updated =
        notifications.map((item) {
      return Map<String, dynamic>.from(item);
    }).toList();

    updated[index]['read'] = true;

    setState(() {
      isUpdating = true;
    });

    final bool saved = await _persistNotifications(updated);

    if (!mounted) return;

    setState(() {
      isUpdating = false;

      if (saved) {
        notifications = updated;
      }
    });

    if (!saved) {
      showMessage('Could not update notification.');
    }
  }

  Future<void> markAllAsRead() async {
    if (isUpdating || unreadCount == 0) return;

    final List<Map<String, dynamic>> updated =
        notifications.map((item) {
      final Map<String, dynamic> copy =
          Map<String, dynamic>.from(item);

      copy['read'] = true;
      return copy;
    }).toList();

    setState(() {
      isUpdating = true;
    });

    final bool saved = await _persistNotifications(updated);

    if (!mounted) return;

    setState(() {
      isUpdating = false;

      if (saved) {
        notifications = updated;
      }
    });

    showMessage(
      saved
          ? 'All notifications marked as read.'
          : 'Could not update notifications.',
    );
  }

  Future<void> deleteNotification(int index) async {
    if (isUpdating ||
        index < 0 ||
        index >= notifications.length) {
      return;
    }

    final List<Map<String, dynamic>> updated =
        List<Map<String, dynamic>>.from(notifications);

    updated.removeAt(index);

    setState(() {
      isUpdating = true;
    });

    final bool saved = await _persistNotifications(updated);

    if (!mounted) return;

    setState(() {
      isUpdating = false;

      if (saved) {
        notifications = updated;
      }
    });

    if (!saved) {
      showMessage('Could not delete notification.');
    }
  }

  Future<void> clearAllNotifications() async {
    if (isUpdating || notifications.isEmpty) return;

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Clear Notifications'),
          content: const Text(
            'Are you sure you want to delete all notifications?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('CANCEL'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('DELETE ALL'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirm != true) return;

    setState(() {
      isUpdating = true;
    });

    final bool saved =
        await _persistNotifications([]);

    if (!mounted) return;

    setState(() {
      isUpdating = false;

      if (saved) {
        notifications.clear();
      }
    });

    showMessage(
      saved
          ? 'Notifications cleared.'
          : 'Could not clear notifications.',
    );
  }

  int get unreadCount {
    return notifications.where(
      (item) => item['read'] != true,
    ).length;
  }

  IconData iconForType(String type) {
    switch (type) {
      case 'ride':
        return Icons.directions_car;
      case 'payment':
        return Icons.payments;
      case 'listing':
        return Icons.inventory_2;
      case 'safety':
        return Icons.security;
      case 'booking':
        return Icons.calendar_month;
      default:
        return Icons.notifications;
    }
  }

  Color colorForType(String type) {
    switch (type) {
      case 'ride':
        return brightBlue;
      case 'payment':
        return Colors.green;
      case 'listing':
        return Colors.orange;
      case 'safety':
        return Colors.red;
      case 'booking':
        return Colors.purple;
      default:
        return navy;
    }
  }

  String formattedDate(dynamic value) {
    if (value == null) return '';

    final DateTime? date =
        DateTime.tryParse(value.toString());

    if (date == null) return '';

    final String day =
        date.day.toString().padLeft(2, '0');

    final String month =
        date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 18,
        bottom: 10,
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

  Widget notificationSettingsCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: lightBorder),
      ),
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text(
          'Enable Notifications',
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: const Text(
          'Control notification preferences on this device.',
        ),
        value: notificationsEnabled,
        activeColor: brightBlue,
        onChanged: isUpdating
            ? null
            : setNotificationsEnabled,
      ),
    );
  }

  Widget notificationCard(
    Map<String, dynamic> item,
    int index,
  ) {
    final String type =
        item['type']?.toString() ?? 'general';

    final String title =
        item['title']?.toString() ?? 'Notification';

    final String message =
        item['message']?.toString() ?? '';

    final bool read = item['read'] == true;

    final Color accent = colorForType(type);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: read ? white : const Color(0xFFEAF2FF),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: read ? lightBorder : brightBlue,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 7,
        ),
        leading: CircleAvatar(
          backgroundColor: accent.withValues(alpha: 0.12),
          child: Icon(
            iconForType(type),
            color: accent,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: navy,
            fontWeight:
                read ? FontWeight.normal : FontWeight.bold,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message),
              const SizedBox(height: 5),
              Text(
                formattedDate(item['createdAt']),
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
        trailing: PopupMenuButton<String>(
          enabled: !isUpdating,
          onSelected: (value) {
            if (value == 'read') {
              markAsRead(index);
            } else if (value == 'delete') {
              deleteNotification(index);
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: 'read',
              child: Text('Mark as read'),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Text('Delete'),
            ),
          ],
        ),
        onTap: isUpdating
            ? null
            : () => markAsRead(index),
      ),
    );
  }

  Widget emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 35,
        horizontal: 20,
      ),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.notifications_none,
            color: brightBlue,
            size: 55,
          ),
          SizedBox(height: 12),
          Text(
            'No Notifications Yet',
            style: TextStyle(
              color: navy,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Your ride, booking and account updates will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget notificationActions() {
    return Row(
      children: [
        Expanded(
          child: TextButton.icon(
            onPressed: unreadCount == 0 || isUpdating
                ? null
                : markAllAsRead,
            icon: const Icon(Icons.done_all),
            label: const Text('Read All'),
          ),
        ),
        Expanded(
          child: TextButton.icon(
            onPressed: notifications.isEmpty || isUpdating
                ? null
                : clearAllNotifications,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Clear All'),
          ),
        ),
      ],
    );
  }

  Widget backendNotice() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6DD),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: gold),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: navy),
          SizedBox(width: 9),
          Expanded(
            child: Text(
              'Notifications are currently stored locally. '
              'Real-time push notifications, driver alerts and '
              'payment updates require Firebase and push service '
              'integration.',
              style: TextStyle(
                color: navy,
                fontSize: 11,
                height: 1.5,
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
      backgroundColor: appBackground,
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: navy,
        foregroundColor: white,
        actions: [
          if (!isLoading)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 15),
                child: Text(
                  '$unreadCount unread',
                  style: const TextStyle(
                    color: white,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    notificationSettingsCard(),

                    sectionTitle('Your Notifications'),
                    notificationActions(),

                    if (notifications.isEmpty)
                      emptyState()
                    else
                      ...List.generate(
                        notifications.length,
                        (index) => notificationCard(
                          notifications[index],
                          index,
                        ),
                      ),

                    sectionTitle('System Information'),
                    backendNotice(),

                    const SizedBox(height: 25),
                  ],
                ),
              ),
            ),
    );
  }
}

// ============================================================
// END PART 9 / 13
// NEXT: PART 10 / 13 — LANGUAGE SETTINGS
// ============================================================
// ============================================================
// ============================================================
// CITY GO ADDIS
// PART 10 / 12
// LANGUAGE SETTINGS • AMHARIC • ENGLISH
// ============================================================

// ============================================================
// CITY GO ADDIS
// PART 10 / 13
// LANGUAGE SETTINGS • AMHARIC • ENGLISH
// ============================================================

class CityGoLanguagePage extends StatefulWidget {
  const CityGoLanguagePage({super.key});

  @override
  State<CityGoLanguagePage> createState() =>
      _CityGoLanguagePageState();
}

class _CityGoLanguagePageState
    extends State<CityGoLanguagePage> {
  static const String languageKey = 'citygo_language';

  String selectedLanguage = 'English';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadLanguage();
  }

  Future<void> loadLanguage() async {
    try {
      final SharedPreferences prefs =
          await SharedPreferences.getInstance();

      selectedLanguage =
          prefs.getString(languageKey) ?? 'English';
    } catch (e) {
      selectedLanguage = 'English';
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  Future<void> selectLanguage(String language) async {
    setState(() {
      selectedLanguage = language;
    });

    try {
      final SharedPreferences prefs =
          await SharedPreferences.getInstance();

      await prefs.setString(languageKey, language);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            language == 'Amharic'
                ? 'ቋንቋው ተመርጧል።'
                : 'Language preference saved.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save language preference.'),
        ),
      );
    }
  }

  Widget languageOption({
    required String language,
    required String nativeName,
    required String description,
    required String flag,
  }) {
    final bool selected = selectedLanguage == language;

    return InkWell(
      onTap: () => selectLanguage(language),
      borderRadius: BorderRadius.circular(15),
      child: Container(
        margin: const EdgeInsets.only(bottom: 13),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: selected ? brightBlue : lightBorder,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(
              flag,
              style: const TextStyle(fontSize: 30),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nativeName,
                    style: const TextStyle(
                      color: navy,
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: selected ? brightBlue : Colors.grey,
              size: 25,
            ),
          ],
        ),
      ),
    );
  }

  Widget languageNotice() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6DD),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: gold),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: navy),
          SizedBox(width: 9),
          Expanded(
            child: Text(
              'Your language preference is saved on this device. '
              'Full translation of every app page requires the '
              'language setting to be connected throughout the app.',
              style: TextStyle(
                color: navy,
                fontSize: 11,
                height: 1.5,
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
      backgroundColor: appBackground,
      appBar: AppBar(
        title: const Text('Language / ቋንቋ'),
        backgroundColor: navy,
        foregroundColor: white,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: navy,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CHOOSE YOUR LANGUAGE',
                            style: TextStyle(
                              color: gold,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 7),
                          Text(
                            'የሚመችዎትን ቋንቋ ይምረጡ።',
                            style: TextStyle(
                              color: white,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    languageOption(
                      language: 'Amharic',
                      nativeName: 'አማርኛ',
                      description: 'Amharic language',
                      flag: '🇪🇹',
                    ),

                    languageOption(
                      language: 'English',
                      nativeName: 'English',
                      description: 'English language',
                      flag: '🇬🇧',
                    ),

                    const SizedBox(height: 12),
                    languageNotice(),

                    const SizedBox(height: 25),
                  ],
                ),
              ),
            ),
    );
  }
}

// ============================================================
// END PART 10 / 13
// NEXT: PART 11 / 13 — TRIP MESSAGES
// ============================================================

// ============================================================
// CITY GO ADDIS
// PART 11 / 12
// TRIP MESSAGES • PASSENGER & DRIVER CHAT
// ============================================================

class CityGoTripMessages extends StatefulWidget {
  final String? tripId;
  final String? otherPartyName;

  const CityGoTripMessages({
    super.key,
    this.tripId,
    this.otherPartyName,
  });

  @override
  State<CityGoTripMessages> createState() =>
      _CityGoTripMessagesState();
}

class _CityGoTripMessagesState
    extends State<CityGoTripMessages> {
  static const String messagesKey = 'citygo_trip_messages';

  final TextEditingController messageController =
      TextEditingController();

  final ScrollController scrollController =
      ScrollController();

  List<Map<String, dynamic>> messages = [];

  bool isLoading = true;

  String get currentTripId =>
      widget.tripId ?? 'local_trip';

  String get conversationTitle =>
      widget.otherPartyName ?? 'Trip conversation';

  @override
  void initState() {
    super.initState();
    loadMessages();
  }

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  Future<void> loadMessages() async {
    try {
      final SharedPreferences prefs =
          await SharedPreferences.getInstance();

      final String? stored =
          prefs.getString(messagesKey);

      if (stored != null && stored.isNotEmpty) {
        final decoded = jsonDecode(stored);

        if (decoded is List) {
          messages = decoded
              .whereType<Map>()
              .map(
                (item) => Map<String, dynamic>.from(item),
              )
              .where(
                (item) =>
                    item['tripId']?.toString() ==
                    currentTripId,
              )
              .toList();
        }
      }
    } catch (e) {
      messages = [];
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    scrollToBottom();
  }

  Future<void> saveMessages() async {
    final SharedPreferences prefs =
        await SharedPreferences.getInstance();

    final String? stored =
        prefs.getString(messagesKey);

    List<Map<String, dynamic>> allMessages = [];

    if (stored != null && stored.isNotEmpty) {
      try {
        final decoded = jsonDecode(stored);

        if (decoded is List) {
          allMessages = decoded
              .whereType<Map>()
              .map(
                (item) => Map<String, dynamic>.from(item),
              )
              .toList();
        }
      } catch (e) {
        allMessages = [];
      }
    }

    allMessages.removeWhere(
      (item) =>
          item['tripId']?.toString() == currentTripId,
    );

    allMessages.addAll(messages);

    await prefs.setString(
      messagesKey,
      jsonEncode(allMessages),
    );
  }

  Future<void> sendMessage() async {
    final String text =
        messageController.text.trim();

    if (text.isEmpty) return;

    final Map<String, dynamic> newMessage = {
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'tripId': currentTripId,
      'message': text,
      'sender': 'me',
      'createdAt': DateTime.now().toIso8601String(),
      'read': false,
    };

    setState(() {
      messages.add(newMessage);
    });

    messageController.clear();

    try {
      await saveMessages();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Message could not be saved.'),
        ),
      );
    }

    scrollToBottom();
  }

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scrollController.hasClients) {
        return;
      }

      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  String formatMessageTime(dynamic value) {
    try {
      final DateTime date =
          DateTime.parse(value.toString());

      final String hour =
          date.hour.toString().padLeft(2, '0');

      final String minute =
          date.minute.toString().padLeft(2, '0');

      return '$hour:$minute';
    } catch (e) {
      return '';
    }
  }

  Widget messageBubble(Map<String, dynamic> message) {
    final bool isMine =
        message['sender']?.toString() == 'me';

    return Align(
      alignment: isMine
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(
          maxWidth: 290,
        ),
        margin: const EdgeInsets.symmetric(
          vertical: 5,
          horizontal: 12,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 11,
        ),
        decoration: BoxDecoration(
          color: isMine ? navy : white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(15),
            topRight: const Radius.circular(15),
            bottomLeft: Radius.circular(
              isMine ? 15 : 3,
            ),
            bottomRight: Radius.circular(
              isMine ? 3 : 15,
            ),
          ),
          border: isMine
              ? null
              : Border.all(color: lightBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                message['message']?.toString() ?? '',
                style: TextStyle(
                  color: isMine ? white : navy,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              formatMessageTime(message['createdAt']),
              style: TextStyle(
                color: isMine
                    ? Colors.white70
                    : Colors.grey,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget emptyMessages() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.chat_bubble_outline,
              size: 55,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 12),
            const Text(
              'No messages yet',
              style: TextStyle(
                color: navy,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Send a message about your trip.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
                fontSize: 13,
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
      backgroundColor: appBackground,
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              conversationTitle,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text(
              'CITY GO ADDIS • Trip chat',
              style: TextStyle(
                fontSize: 10,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 9,
            ),
            color: const Color(0xFFFFF6DD),
            child: const Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: navy,
                  size: 17,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Share only information needed for your trip.',
                    style: TextStyle(
                      color: navy,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : messages.isEmpty
                    ? emptyMessages()
                    : ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          return messageBubble(
                            messages[index],
                          );
                        },
                      ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(
                12,
                10,
                12,
                10,
              ),
              decoration: BoxDecoration(
                color: white,
                border: Border(
                  top: BorderSide(color: lightBorder),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: messageController,
                      minLines: 1,
                      maxLines: 4,
                      textCapitalization:
                          TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        filled: true,
                        fillColor: appBackground,
                        contentPadding:
                            const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onSubmitted: (_) => sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: sendMessage,
                    style: IconButton.styleFrom(
                      backgroundColor: gold,
                      foregroundColor: navy,
                      minimumSize: const Size(48, 48),
                    ),
                    icon: const Icon(Icons.send),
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

// ============================================================
// END PART 11 / 12
// NEXT: PART 12 / 12 — APP FINAL INTEGRATION
// ============================================================

// ============================================================
// CITY GO ADDIS
// PART 12 / 13
// CALENDAR • RIDE HISTORY • RATINGS & REVIEWS
// ============================================================

// ============================================================
// CALENDAR PAGE
// ============================================================

class CityGoCalendarPage extends StatefulWidget {
  const CityGoCalendarPage({super.key});

  @override
  State<CityGoCalendarPage> createState() =>
      _CityGoCalendarPageState();
}

class _CityGoCalendarPageState
    extends State<CityGoCalendarPage> {
  DateTime selectedDate = DateTime.now();
  bool isLoading = true;

  List<Map<String, dynamic>> bookings = [];

  @override
  void initState() {
    super.initState();
    loadBookings();
  }

  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Future<void> loadBookings() async {
    try {
      final SharedPreferences prefs =
          await SharedPreferences.getInstance();

      final String? stored =
          prefs.getString(savedRideHistoryKey);

      if (stored != null && stored.isNotEmpty) {
        final decoded = jsonDecode(stored);

        if (decoded is List) {
          bookings = decoded
              .whereType<Map>()
              .map(
                (item) => Map<String, dynamic>.from(item),
              )
              .toList();
        }
      }
    } catch (e) {
      bookings = [];
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  List<Map<String, dynamic>> get selectedBookings {
    return bookings.where((booking) {
      final value = booking['date'] ??
          booking['bookingDate'] ??
          booking['createdAt'];

      if (value == null) return false;

      try {
        final date = DateTime.parse(value.toString());

        return date.year == selectedDate.year &&
            date.month == selectedDate.month &&
            date.day == selectedDate.day;
      } catch (e) {
        return false;
      }
    }).toList();
  }

  Future<void> chooseDate() async {
    final now = DateTime.now();

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime.now().add(
        const Duration(days: maximumAdvanceBookingDays),
      ),
      helpText: 'Select booking date',
    );

    if (picked == null || !mounted) return;

    setState(() {
      selectedDate = picked;
    });
  }

  Widget bookingCard(Map<String, dynamic> booking) {
    final String pickup =
        booking['pickup']?.toString() ?? 'Pickup not available';

    final String destination =
        booking['destination']?.toString() ??
            'Destination not available';

    final String status =
        booking['status']?.toString() ?? 'Booked';

    return Card(
      color: white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
      ),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFFFF6DD),
          child: Icon(
            Icons.directions_car,
            color: navy,
          ),
        ),
        title: Text(
          '$pickup → $destination',
          style: const TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
        subtitle: Text('Status: $status'),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 14,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBackground,
      appBar: AppBar(
        title: const Text('Calendar / ቀን መቁጠሪያ'),
        backgroundColor: navy,
        foregroundColor: white,
        actions: [
          IconButton(
            onPressed: loadBookings,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: loadBookings,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: navy,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'YOUR TRAVEL CALENDAR',
                          style: TextStyle(
                            color: gold,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          formatDate(selectedDate),
                          style: const TextStyle(
                            color: white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: chooseDate,
                            icon: const Icon(
                              Icons.calendar_month,
                            ),
                            label: const Text('SELECT DATE'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: gold,
                              foregroundColor: navy,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Bookings for ${formatDate(selectedDate)}',
                    style: const TextStyle(
                      color: navy,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (selectedBookings.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(25),
                      child: Column(
                        children: [
                          Icon(
                            Icons.event_available,
                            size: 55,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'No bookings for this date.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...selectedBookings.map(bookingCard),
                ],
              ),
            ),
    );
  }
}

// ============================================================
// RIDE HISTORY PAGE
// ============================================================

class CityGoHistoryPage extends StatefulWidget {
  const CityGoHistoryPage({super.key});

  @override
  State<CityGoHistoryPage> createState() =>
      _CityGoHistoryPageState();
}

class _CityGoHistoryPageState
    extends State<CityGoHistoryPage> {
  bool isLoading = true;

  List<Map<String, dynamic>> rideHistory = [];

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  Future<void> loadHistory() async {
    try {
      final SharedPreferences prefs =
          await SharedPreferences.getInstance();

      final String? stored =
          prefs.getString(savedRideHistoryKey);

      if (stored != null && stored.isNotEmpty) {
        final decoded = jsonDecode(stored);

        if (decoded is List) {
          rideHistory = decoded
              .whereType<Map>()
              .map(
                (item) => Map<String, dynamic>.from(item),
              )
              .toList();
        }
      }
    } catch (e) {
      rideHistory = [];
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  String displayValue(
    Map<String, dynamic> item,
    String key,
    String fallback,
  ) {
    final value = item[key];

    if (value == null || value.toString().trim().isEmpty) {
      return fallback;
    }

    return value.toString();
  }

  Widget historyCard(Map<String, dynamic> ride) {
    final String pickup =
        displayValue(ride, 'pickup', 'Pickup unavailable');

    final String destination =
        displayValue(
          ride,
          'destination',
          'Destination unavailable',
        );

    final String status =
        displayValue(ride, 'status', 'Completed');

    final String fare =
        displayValue(ride, 'fare', 'Not available');

    final String date =
        displayValue(
          ride,
          'date',
          displayValue(
            ride,
            'createdAt',
            'Date unavailable',
          ),
        );

    return Card(
      color: white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.directions_car,
                  color: brightBlue,
                  size: 25,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    status.toUpperCase(),
                    style: const TextStyle(
                      color: navy,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  '$fare ETB',
                  style: const TextStyle(
                    color: green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 22),
            Text(
              'From: $pickup',
              style: const TextStyle(
                color: navy,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              'To: $destination',
              style: const TextStyle(
                color: navy,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 9),
            Text(
              date,
              style: const TextStyle(
                color: Colors.grey,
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
      backgroundColor: appBackground,
      appBar: AppBar(
        title: const Text('Ride History / የጉዞ ታሪክ'),
        backgroundColor: navy,
        foregroundColor: white,
        actions: [
          IconButton(
            onPressed: loadHistory,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: loadHistory,
              child: rideHistory.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 100),
                        Icon(
                          Icons.history,
                          size: 65,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 15),
                        Center(
                          child: Text(
                            'No ride history yet.',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: rideHistory.length,
                      itemBuilder: (context, index) {
                        return historyCard(
                          rideHistory[index],
                        );
                      },
                    ),
            ),
    );
  }
}

// ============================================================
// MY RATINGS & REVIEWS PAGE
// ============================================================

class CityGoMyReviewsPage extends StatefulWidget {
  const CityGoMyReviewsPage({super.key});

  @override
  State<CityGoMyReviewsPage> createState() =>
      _CityGoMyReviewsPageState();
}

class _CityGoMyReviewsPageState
    extends State<CityGoMyReviewsPage> {
  bool isLoading = true;

  List<Map<String, dynamic>> savedReviews = [];
  List<Map<String, dynamic>> pendingReviews = [];

  @override
  void initState() {
    super.initState();
    loadReviews();
  }

  Future<void> loadReviews() async {
    try {
      final SharedPreferences prefs =
          await SharedPreferences.getInstance();

      final String? saved =
          prefs.getString(savedReviewsKey);

      final String? pending =
          prefs.getString(pendingReviewsKey);

      if (saved != null && saved.isNotEmpty) {
        final decoded = jsonDecode(saved);

        if (decoded is List) {
          savedReviews = decoded
              .whereType<Map>()
              .map(
                (item) => Map<String, dynamic>.from(item),
              )
              .toList();
        }
      }

      if (pending != null && pending.isNotEmpty) {
        final decoded = jsonDecode(pending);

        if (decoded is List) {
          pendingReviews = decoded
              .whereType<Map>()
              .map(
                (item) => Map<String, dynamic>.from(item),
              )
              .toList();
        }
      }
    } catch (e) {
      savedReviews = [];
      pendingReviews = [];
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  String reviewText(
    Map<String, dynamic> review,
    String key,
    String fallback,
  ) {
    final value = review[key];

    if (value == null || value.toString().trim().isEmpty) {
      return fallback;
    }

    return value.toString();
  }

  Widget reviewCard(Map<String, dynamic> review) {
    final String title = reviewText(
      review,
      'driverName',
      reviewText(
        review,
        'vehicleName',
        reviewText(review, 'title', 'Trip Review'),
      ),
    );

    final String comment =
        reviewText(review, 'comment', 'No comment');

    final dynamic ratingValue =
        review['rating'] ?? review['stars'] ?? 0;

    final int rating =
        (ratingValue is num
                ? ratingValue.toInt()
                : int.tryParse(ratingValue.toString()) ?? 0)
            .clamp(0, 5);

    final String date =
        reviewText(review, 'date', '');

    return Card(
      color: white,
      margin: const EdgeInsets.only(bottom: 11),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: navy,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 7),
            Row(
              children: List.generate(
                5,
                (index) => Icon(
                  index < rating
                      ? Icons.star
                      : Icons.star_border,
                  color: gold,
                  size: 21,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              comment,
              style: const TextStyle(
                color: navy,
                fontSize: 13,
              ),
            ),
            if (date.isNotEmpty) ...[
              const SizedBox(height: 7),
              Text(
                date,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 11,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget pendingCard(Map<String, dynamic> review) {
    final String title = reviewText(
      review,
      'driverName',
      reviewText(
        review,
        'vehicleName',
        reviewText(review, 'title', 'Trip Review'),
      ),
    );

    return Card(
      color: const Color(0xFFFFF6DD),
      margin: const EdgeInsets.only(bottom: 9),
      child: ListTile(
        leading: const Icon(
          Icons.rate_review,
          color: navy,
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: const Text(
          'Review pending',
          style: TextStyle(color: Colors.grey),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBackground,
      appBar: AppBar(
        title: const Text('My Reviews / አስተያየቶቼ'),
        backgroundColor: navy,
        foregroundColor: white,
        actions: [
          IconButton(
            onPressed: loadReviews,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: loadReviews,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(17),
                    decoration: BoxDecoration(
                      color: navy,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'RATINGS & REVIEWS',
                          style: TextStyle(
                            color: gold,
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(height: 9),
                        Text(
                          'Saved reviews: ${savedReviews.length}',
                          style: const TextStyle(
                            color: white,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          'Pending reviews: ${pendingReviews.length}',
                          style: const TextStyle(
                            color: white,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  const Text(
                    'PENDING REVIEWS',
                    style: TextStyle(
                      color: navy,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(height: 10),

                  if (pendingReviews.isEmpty)
                    const Text(
                      'No pending reviews.',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                      ),
                    )
                  else
                    ...pendingReviews.map(pendingCard),

                  const SizedBox(height: 22),

                  const Text(
                    'SAVED REVIEWS',
                    style: TextStyle(
                      color: navy,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(height: 10),

                  if (savedReviews.isEmpty)
                    const Text(
                      'You have not submitted any reviews yet.',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                      ),
                    )
                  else
                    ...savedReviews.map(reviewCard),
                ],
              ),
            ),
    );
  }
}

// ============================================================
// END PART 12 / 13
// NEXT: PART 13 / 13 — OWNER / SUPER ADMIN
// ============================================================
// CITY GO ADDIS
// PART 13 / 13
// OWNER / SUPER ADMIN CONTROL CENTER
// ============================================================

class CityGoOwnerControlCenterPage extends StatefulWidget {
  const CityGoOwnerControlCenterPage({super.key});

  @override
  State<CityGoOwnerControlCenterPage> createState() =>
      _CityGoOwnerControlCenterPageState();
}

class _CityGoOwnerControlCenterPageState
    extends State<CityGoOwnerControlCenterPage> {
  static const String ownerEmail = 'fitsumf14@gmail.com';

  bool isCheckingAccess = true;
  bool isOwner = false;
  bool isVerifying = false;

  String accessMessage = 'Checking owner authorization...';

  @override
  void initState() {
    super.initState();
    verifyOwnerAccess();
  }

  // ==========================================================
  // OWNER AUTHORIZATION
  // ==========================================================

  Future<void> verifyOwnerAccess() async {
    if (isVerifying || !mounted) return;

    isVerifying = true;

    setState(() {
      isCheckingAccess = true;
      accessMessage = 'Checking owner authorization...';
    });

    bool authorized = false;
    String message = 'Access denied.';

    try {
      final User? user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        message = 'Please sign in first.';
      } else {
        final String? accountEmail =
            user.email?.trim().toLowerCase();

        if (accountEmail != ownerEmail.toLowerCase()) {
          message =
              'This account is not the registered owner account.';
        } else {
          // Force refresh to retrieve the latest Firebase claims.
          final IdTokenResult token =
              await user.getIdTokenResult(true);

          final Map<String, dynamic> claims =
              token.claims ?? <String, dynamic>{};

          final bool emailMatches =
              user.email?.trim().toLowerCase() ==
                  ownerEmail.toLowerCase();

          final bool ownerClaim =
              claims['owner'] == true;

          final bool superAdminClaim =
              claims['superAdmin'] == true;

          // Both custom claims and registered owner email
          // are required for dashboard access.
          authorized = emailMatches &&
              ownerClaim &&
              superAdminClaim;

          if (authorized) {
            message = 'Owner authorization verified.';
          } else {
            message =
                'Owner permissions are missing. Contact Firebase administrator.';
          }
        }
      }
    } catch (e) {
      debugPrint('Owner authorization error: $e');

      message =
          'Could not verify owner authorization. Please try again.';
    }

    if (!mounted) return;

    isVerifying = false;

    setState(() {
      isOwner = authorized;
      accessMessage = message;
      isCheckingAccess = false;
    });
  }

  // ==========================================================
  // BACKEND PENDING MESSAGE
  // ==========================================================

  void showBackendPending(String section) {
    if (!mounted || !isOwner) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(
          '$section: Backend integration pending.',
        ),
      ),
    );
  }

  // ==========================================================
  // OWNER HEADER
  // ==========================================================

  Widget ownerHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF082B70),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.admin_panel_settings,
                color: Color(0xFFFFC928),
                size: 35,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'CITY GO ADDIS',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 21,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 17),

          const Text(
            'OWNER CONTROL CENTER',
            style: TextStyle(
              color: Color(0xFFFFC928),
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Super Admin Dashboard',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 15),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.verified_user,
                  color: Color(0xFFFFC928),
                  size: 18,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'OWNER ACCESS',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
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
  // SECTION TITLE
  // ==========================================================

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 23,
        bottom: 11,
      ),
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFF082B70),
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // ==========================================================
  // ADMIN TILE
  // ==========================================================

  Widget adminTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color iconColor = const Color(0xFF0864E8),
  }) {
    return Card(
      elevation: 1,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(
          color: Color(0xFFE2E6ED),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 7,
        ),

        leading: Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: iconColor,
            size: 24,
          ),
        ),

        title: Text(
          title,
          style: const TextStyle(
            color: Color(0xFF082B70),
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),

        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            subtitle,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 11,
            ),
          ),
        ),

        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 15,
          color: Colors.grey,
        ),

        onTap: isOwner ? onTap : null,
      ),
    );
  }

  // ==========================================================
  // ACCESS DENIED
  // ==========================================================

  Widget accessDenied() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.lock_outline,
              color: Colors.red,
              size: 65,
            ),

            const SizedBox(height: 15),

            const Text(
              'OWNER ACCESS DENIED',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF082B70),
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 9),

            Text(
              accessMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed:
                  isVerifying ? null : verifyOwnerAccess,
              icon: const Icon(Icons.refresh),
              label: const Text('TRY AGAIN'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF082B70),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // OWNER DASHBOARD
  // ==========================================================

  Widget ownerDashboard() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ownerHeader(),

          // ----------------------------------------------------
          // PLATFORM MANAGEMENT
          // ----------------------------------------------------

          sectionTitle('PLATFORM MANAGEMENT'),

          adminTile(
            icon: Icons.people_alt,
            title: 'Users Management',
            subtitle: 'Manage and review registered users',
            onTap: () => showBackendPending(
              'Users Management',
            ),
          ),

          adminTile(
            icon: Icons.local_taxi,
            title: 'Drivers Management',
            subtitle: 'Driver verification and account control',
            onTap: () => showBackendPending(
              'Drivers Management',
            ),
          ),

          adminTile(
            icon: Icons.directions_car,
            title: 'Rides Management',
            subtitle: 'Monitor ride requests and trip activity',
            onTap: () => showBackendPending(
              'Rides Management',
            ),
          ),

          adminTile(
            icon: Icons.inventory_2,
            title: 'Listings Management',
            subtitle:
                'Review machinery, trucks and vehicle listings',
            onTap: () => showBackendPending(
              'Listings Management',
            ),
          ),

          // ----------------------------------------------------
          // FINANCE & PAYMENTS
          // ----------------------------------------------------

          sectionTitle('FINANCE & PAYMENTS'),

          adminTile(
            icon: Icons.account_balance_wallet,
            title: 'Payments & Commission',
            subtitle:
                '5% ride commission and payment records',
            iconColor: Colors.green,
            onTap: () => showBackendPending(
              'Payments & Commission',
            ),
          ),

          adminTile(
            icon: Icons.receipt_long,
            title: 'Listing Fee Management',
            subtitle: 'Manage the 1,000 ETB listing fee',
            iconColor: Colors.orange,
            onTap: () => showBackendPending(
              'Listing Fee Management',
            ),
          ),

          adminTile(
            icon: Icons.verified,
            title: 'Telebirr Verification',
            subtitle:
                'Review and verify submitted payments',
            iconColor: Colors.green,
            onTap: () => showBackendPending(
              'Telebirr Verification',
            ),
          ),

          // ----------------------------------------------------
          // REPORTS & CONTROL
          // ----------------------------------------------------

          sectionTitle('REPORTS & CONTROL'),

          adminTile(
            icon: Icons.analytics,
            title: 'Reports & Analytics',
            subtitle:
                'Platform activity, income and statistics',
            onTap: () => showBackendPending(
              'Reports & Analytics',
            ),
          ),

          adminTile(
            icon: Icons.settings,
            title: 'App Settings',
            subtitle: 'Manage platform configuration',
            onTap: () => showBackendPending(
              'App Settings',
            ),
          ),

          adminTile(
            icon: Icons.support_agent,
            title: 'Support & Complaints',
            subtitle: 'Review user reports and complaints',
            onTap: () => showBackendPending(
              'Support & Complaints',
            ),
          ),

          const SizedBox(height: 15),

          // ----------------------------------------------------
          // SECURITY NOTICE
          // ----------------------------------------------------

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF6DD),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFFFFC928),
              ),
            ),
            child: const Text(
              'SECURITY NOTICE\n'
              'Owner authorization is checked using Firebase '
              'custom claims. Each management action still '
              'requires secure backend authorization and '
              'verified data access.',
              style: TextStyle(
                color: Color(0xFF082B70),
                fontSize: 11,
                height: 1.6,
              ),
            ),
          ),

          const SizedBox(height: 25),
        ],
      ),
    );
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F8),

      appBar: AppBar(
        backgroundColor: const Color(0xFF082B70),
        foregroundColor: Colors.white,
        title: const Text(
          'Owner / Super Admin',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh authorization',
            onPressed:
                isVerifying ? null : verifyOwnerAccess,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: isCheckingAccess
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : isOwner
              ? ownerDashboard()
              : accessDenied(),
    );
  }
}

// ============================================================
// END PART 13 / 13
// OWNER / SUPER ADMIN CONTROL CENTER
// ============================================================
// ============================================================
// CITY GO ADDIS
// PART 14 / 14
// REGISTRATION • SIGN IN
// ============================================================

class CityGoRegistrationGate extends StatelessWidget {
  const CityGoRegistrationGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final user = snapshot.data;

        if (user == null || user.isAnonymous) {
          return const CityGoRegistrationPage();
        }

        return const CityGoHomeEntry();
      },
    );
  }
}

// ============================================================
// REGISTRATION PAGE
// ============================================================

class CityGoRegistrationPage extends StatefulWidget {
  const CityGoRegistrationPage({super.key});

  @override
  State<CityGoRegistrationPage> createState() =>
      _CityGoRegistrationPageState();
}

class _CityGoRegistrationPageState
    extends State<CityGoRegistrationPage> {
  final formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final phoneController = TextEditingController();
  final identityController = TextEditingController();
  final licenseController = TextEditingController();

  bool isDriver = false;
  bool isRegistering = true;
  bool isLoading = false;
  bool obscurePassword = true;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    phoneController.dispose();
    identityController.dispose();
    licenseController.dispose();
    super.dispose();
  }

  // ==========================================================
  // REGISTER OR SIGN IN
  // ==========================================================

  Future<void> submitForm() async {
    if (isLoading) return;

    if (!formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      final email =
          emailController.text.trim().toLowerCase();

      final password = passwordController.text;

      if (!isRegistering) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else {
        final credential =
            EmailAuthProvider.credential(
          email: email,
          password: password,
        );

        UserCredential account;

        final currentUser =
            FirebaseAuth.instance.currentUser;

        if (currentUser != null &&
            currentUser.isAnonymous) {
          try {
            account = await currentUser.linkWithCredential(
              credential,
            );
          } on FirebaseAuthException catch (e) {
            if (e.code == 'credential-already-in-use' ||
                e.code == 'email-already-in-use') {
              account = await FirebaseAuth.instance
                  .signInWithEmailAndPassword(
                email: email,
                password: password,
              );
            } else {
              rethrow;
            }
          }
        } else {
          account = await FirebaseAuth.instance
              .createUserWithEmailAndPassword(
            email: email,
            password: password,
          );
        }

        final user = account.user;

        if (user == null) {
          throw Exception('Account creation failed.');
        }

        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set({
          'email': email,
          'phoneNumber': phoneController.text.trim(),
          'identityNumber': identityController.text.trim(),
          'role': isDriver ? 'driver' : 'passenger',
          if (isDriver)
            'drivingLicenseNumber':
                licenseController.text.trim(),
          'updatedAt': FieldValue.serverTimestamp(),
          'createdAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isRegistering
                ? 'Registration successful.'
                : 'Sign in successful.',
          ),
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String message = 'Authentication failed.';

      if (e.code == 'email-already-in-use') {
        message = 'This email is already registered.';
      } else if (e.code == 'weak-password') {
        message = 'Password is too weak.';
      } else if (e.code == 'invalid-email') {
        message = 'Invalid email address.';
      } else if (e.code == 'user-not-found' ||
          e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {
        message = 'Email or password is incorrect.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  // ==========================================================
  // INPUT FIELD
  // ==========================================================

  Widget inputField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword && obscurePassword,
        keyboardType: keyboardType,
        enabled: !isLoading,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: navy),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    obscurePassword
                        ? Icons.visibility
                        : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() {
                      obscurePassword = !obscurePassword;
                    });
                  },
                )
              : null,
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return '$label is required.';
          }

          if (isPassword && value.length < 6) {
            return 'Password must be at least 6 characters.';
          }

          return null;
        },
      ),
    );
  }

  // ==========================================================
  // PAGE UI
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBackground,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.directions_car,
                    size: 65,
                    color: navy,
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'CITY GO ADDIS',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: navy,
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    'Your city. Your journey.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: greyText,
                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(height: 28),

                  Text(
                    isRegistering
                        ? 'Create Account'
                        : 'Sign In',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: navy,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  if (isRegistering) ...[
                    const Text(
                      'Select Account Type',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: navy,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('Passenger'),
                            selected: !isDriver,
                            onSelected: isLoading
                                ? null
                                : (_) {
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
                            onSelected: isLoading
                                ? null
                                : (_) {
                                    setState(() {
                                      isDriver = true;
                                    });
                                  },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),
                  ],

                  inputField(
                    label: 'Email',
                    controller: emailController,
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                  ),

                  inputField(
                    label: 'Password',
                    controller: passwordController,
                    icon: Icons.lock_outline,
                    isPassword: true,
                  ),

                  if (isRegistering) ...[
                    inputField(
                      label: 'Phone Number',
                      controller: phoneController,
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                    ),

                    inputField(
                      label: 'Identity Number / Passport Number',
                      controller: identityController,
                      icon: Icons.badge_outlined,
                    ),

                    if (isDriver)
                      inputField(
                        label: 'Driving License Number',
                        controller: licenseController,
                        icon: Icons.drive_eta_outlined,
                      ),
                  ],

                  const SizedBox(height: 12),

                  ElevatedButton(
                    onPressed: isLoading ? null : submitForm,
                    child: isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: navy,
                            ),
                          )
                        : Text(
                            isRegistering
                                ? 'REGISTER'
                                : 'SIGN IN',
                          ),
                  ),

                  const SizedBox(height: 18),

                  TextButton(
                    onPressed: isLoading
                        ? null
                        : () {
                            setState(() {
                              isRegistering = !isRegistering;
                              isDriver = false;
                              formKey.currentState?.reset();
                            });
                          },
                    child: Text(
                      isRegistering
                          ? 'Already have an account? Sign In'
                          : 'Create a new account',
                      style: const TextStyle(
                        color: navy,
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
    );
  }
}

// ============================================================
// END PART 14 / 14
// ============================================================