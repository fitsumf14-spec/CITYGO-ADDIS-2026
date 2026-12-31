// ============================================================
// CITY GO ADDIS
// PART 1 / 12
// APP FOUNDATION • COLORS • LANGUAGE • FIREBASE
// ============================================================

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:geolocator/geolocator.dart';

// ============================================================
// CITY GO ADDIS — BRAND
// ============================================================

const String appName = 'CITY GO ADDIS';
const String appTagline = 'Your city. Your journey.';
const String appMotto = 'Ride smart. Travel safe.';
const String appLocation = 'ADDIS ABABA • ETHIOPIA';

const String appAmharicName = 'ሲቲ ጎ አዲስ';
const String appAmharicMotto = 'በደህንነት ይጓዙ።';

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

// ============================================================
// BUSINESS RULES
// ============================================================

const double defaultRideFare = 200.0;

const double rideCommissionRate = 0.05;
const double driverPaymentRate = 0.95;

const int machineryListingFee = 1000;
const int maximumVideoSeconds = 60;
const int maximumAdvanceBookingDays = 4;

const int minimumRating = 1;
const int maximumRating = 5;

// ============================================================
// LOCAL STORAGE KEYS
// ============================================================

const String pendingReviewsKey = 'citygo_pending_reviews';
const String savedReviewsKey = 'citygo_saved_reviews';

const String savedListingsKey = 'citygo_saved_listings';
const String savedNotificationsKey = 'citygo_saved_notifications';
const String savedLanguageKey = 'citygo_saved_language';

const String savedRideHistoryKey = 'citygo_saved_ride_history';
const String savedRideRequestsKey = 'citygo_saved_ride_requests';

const String savedMessagesKey = 'citygo_saved_messages';
const String savedFavoritesKey = 'citygo_saved_favorites';

const String savedEmergencyContactKey =
    'citygo_saved_emergency_contact';

// ============================================================
// LANGUAGE SYSTEM
// ============================================================

enum CityGoLanguage {
  amharic,
  english,
}

class CityGoStrings {
  static CityGoLanguage currentLanguage = CityGoLanguage.amharic;

  static String text(String am, String en) {
    return currentLanguage == CityGoLanguage.amharic ? am : en;
  }

  static String get home => text('መነሻ', 'Home');

  static String get ride => text('ጉዞ', 'Ride');

  static String get calendar => text('ቀን መቁጠሪያ', 'Calendar');

  static String get history => text('የጉዞ ታሪክ', 'History');

  static String get safety => text('ደህንነት', 'Safety');

  static String get profile => text('መገለጫ', 'Profile');

  static String get services => text('አገልግሎቶች', 'Services');

  static String get machinery => text('ማሽነሪ', 'Machinery');

  static String get heavyTrucks => text('ከባድ መኪናዎች', 'Heavy Trucks');

  static String get cargo => text('ጭነት', 'Cargo');

  static String get lightVehicles => text('ቀላል መኪናዎች', 'Light Vehicles');

  static String get intercity => text('ከተማ አቋራጭ', 'Intercity');

  static String get peopleTransport => text('የሰዎች ትራንስፖርት', 'People Transport');

  static String get sharedRide => text('የጋራ ጉዞ', 'Shared Ride');

  static String get minibus => text('ሚኒባስ', 'Minibus');

  static String get pickup => text('መነሻ', 'Pickup');

  static String get destination => text('መድረሻ', 'Destination');

  static String get bookRide => text('ጉዞ ይጠይቁ', 'Book a Ride');

  static String get chooseLocation => text('ቦታ ይምረጡ', 'Choose Location');

  static String get price => text('ዋጋ', 'Price');

  static String get rentalPeriod => text('የኪራይ ጊዜ', 'Rental Period');

  static String get uploadPhotos => text('ፎቶዎችን ይጫኑ', 'Upload Photos');

  static String get uploadVideo => text('ቪዲዮ ይጫኑ', 'Upload Video');

  static String get listingFee => text('የማስታወቂያ ክፍያ', 'Listing Fee');

  static String get reviews => text('ግምገማዎች', 'Ratings & Reviews');

  static String get settings => text('ቅንብሮች', 'Settings');

  static String get notifications => text('ማሳወቂያዎች', 'Notifications');

  static String get language => text('ቋንቋ', 'Language');

  static String get cancel => text('ይቅር', 'Cancel');

  static String get save => text('አስቀምጥ', 'Save');

  static String get search => text('ፈልግ', 'Search');

  static String get confirm => text('አረጋግጥ', 'Confirm');

  static String get contact => text('ግንኙነት', 'Contact');

  static String get location => text('አካባቢ', 'Location');

  static String get loading => text('በመጫን ላይ...', 'Loading...');

  static String get error => text('ስህተት', 'Error');

  static String get success => text('ተሳክቷል', 'Success');
}

// ============================================================
// APP THEME
// ============================================================

ThemeData cityGoTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: appBackground,
    primaryColor: navy,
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
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: gold,
        foregroundColor: navy,
        minimumSize: const Size(48, 52),
        textStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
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
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: lightBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: lightBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: brightBlue, width: 2),
      ),
    ),
    cardTheme: CardThemeData(
      color: white,
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
    ),
  );
}

// ============================================================
// FIREBASE SERVICE
// ============================================================

class CityGoFirebase {
  static FirebaseAuth? _auth;
  static FirebaseFirestore? _firestore;

  static bool isInitialized = false;

  static FirebaseAuth? get auth => _auth;

  static FirebaseFirestore? get firestore => _firestore;

  static String? get currentUid => _auth?.currentUser?.uid;

  static bool get isSignedIn => _auth?.currentUser != null;

  static Future<void> initialize() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }

      _auth = FirebaseAuth.instance;
      _firestore = FirebaseFirestore.instance;

      isInitialized = true;
    } catch (e) {
      debugPrint('CITY GO ADDIS Firebase initialization: $e');
      isInitialized = false;
    }
  }

  static Future<bool> signInAnonymously() async {
    try {
      if (!isInitialized || _auth == null) {
        return false;
      }

      if (_auth!.currentUser != null) {
        return true;
      }

      await _auth!.signInAnonymously();
      return true;
    } catch (e) {
      debugPrint('Anonymous sign-in error: $e');
      return false;
    }
  }

  static Future<String?> createRide({
    required String pickup,
    required String destination,
    required double fare,
    DateTime? bookingDate,
  }) async {
    try {
      if (_firestore == null || currentUid == null) {
        return null;
      }

      final doc = await _firestore!.collection('rides').add({
        'passengerUid': currentUid,
        'pickup': pickup,
        'destination': destination,
        'fare': fare,
        'commission': fare * rideCommissionRate,
        'driverPayment': fare * driverPaymentRate,
        'bookingDate': bookingDate?.toIso8601String(),
        'status': 'requested',
        'createdAt': FieldValue.serverTimestamp(),
      });

      return doc.id;
    } catch (e) {
      debugPrint('Create ride error: $e');
      return null;
    }
  }

  static Stream<DocumentSnapshot<Map<String, dynamic>>>? watchRide(
    String rideId,
  ) {
    if (_firestore == null) return null;

    return _firestore!
        .collection('rides')
        .doc(rideId)
        .snapshots();
  }

  static Future<bool> acceptRide(String rideId) async {
    try {
      if (_firestore == null || currentUid == null) {
        return false;
      }

      await _firestore!.collection('rides').doc(rideId).update({
        'driverUid': currentUid,
        'status': 'accepted',
        'acceptedAt': FieldValue.serverTimestamp(),
      });

      return true;
    } catch (e) {
      debugPrint('Accept ride error: $e');
      return false;
    }
  }

  static Future<bool> updateRideStatus({
    required String rideId,
    required String status,
  }) async {
    try {
      if (_firestore == null) return false;

      await _firestore!.collection('rides').doc(rideId).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return true;
    } catch (e) {
      debugPrint('Ride status update error: $e');
      return false;
    }
  }

  static Future<bool> cancelRide(String rideId) async {
    return updateRideStatus(
      rideId: rideId,
      status: 'cancelled',
    );
  }
}

// ============================================================
// APP INITIALIZATION
// ============================================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await CityGoFirebase.initialize();

  await CityGoFirebase.signInAnonymously();

  runApp(const CityGoAddisApp());
}

// ============================================================
// ROOT APP
// ============================================================

class CityGoAddisApp extends StatelessWidget {
  const CityGoAddisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      theme: cityGoTheme(),
      home: const CityGoHomeEntry(),
    );
  }
}

// ============================================================
// END PART 1
// NEXT: PART 2 — HOME PAGE / HERO / SERVICES / NAVIGATION
// ============================================================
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

  void openPage(Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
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
              ? CityGoStrings.text('የመነሻ ቦታ', 'Pickup Location')
              : CityGoStrings.text('የመድረሻ ቦታ', 'Destination'),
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
    openPage(
      CityGoRidePage(
        initialPickup: pickupLocation,
        initialDestination: destinationLocation,
      ),
    );
  }

  void onBottomNavigation(int index) {
    setState(() => selectedTab = index);

    switch (index) {
      case 0:
        break;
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
  // CITY GO ADDIS HERO
  // ==========================================================

  Widget homeHero() {
    return Container(
      height: 300,
      margin: const EdgeInsets.all(10),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: gold, width: 2),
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
                  navy.withValues(alpha: 0.88),
                  navy.withValues(alpha: 0.15),
                  navy.withValues(alpha: 0.72),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(15),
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
                        openPage(const CityGoNotificationsPage());
                      },
                      icon: const Icon(
                        Icons.notifications_active,
                        color: gold,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        openPage(const CityGoProfilePage());
                      },
                      icon: const Icon(
                        Icons.account_circle,
                        color: white,
                        size: 30,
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
                        size: 40,
                      ),
                      const Text(
                        appName,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: white,
                          fontSize: 27,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                        ),
                      ),
                      const Text(
                        appMotto,
                        textAlign: TextAlign.center,
                        style: TextStyle(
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
                  child: const Text(
                    appTagline,
                    style: TextStyle(
                      color: navy,
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  appLocation,
                  style: TextStyle(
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

  Widget languageButton(
    String label,
    CityGoLanguage language,
  ) {
    final isSelected = CityGoStrings.currentLanguage == language;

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
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          locationTile(
            icon: Icons.my_location,
            title: CityGoStrings.pickup,
            value: pickupLocation,
            onTap: () => chooseLocation(pickup: true),
          ),
          const Divider(height: 20),
          locationTile(
            icon: Icons.location_on,
            title: CityGoStrings.destination,
            value: destinationLocation,
            onTap: () => chooseLocation(pickup: false),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: openRide,
              icon: const Icon(Icons.local_taxi, size: 30),
              label: Text(
                CityGoStrings.bookRide,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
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
          Icon(icon, color: brightBlue, size: 28),
          const SizedBox(width: 12),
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
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.edit_location_alt, color: navy),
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
                title: CityGoStrings.ride,
                subtitle: 'Ride',
                image: 'assets/images/sedan.png',
                icon: Icons.local_taxi,
                onTap: openRide,
              ),
              serviceCard(
                title: 'SUV',
                subtitle: CityGoStrings.text('ኤስዩቪ', 'SUV'),
                image: 'assets/images/suv.png',
                icon: Icons.directions_car,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'Light Vehicles',
                  ),
                ),
              ),
              serviceCard(
                title: CityGoStrings.minibus,
                subtitle: 'Minibus',
                image: 'assets/images/minibus.png',
                icon: Icons.airport_shuttle,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'Minibus',
                  ),
                ),
              ),
              serviceCard(
                title: CityGoStrings.cargo,
                subtitle: 'Cargo',
                image: 'assets/images/small_cargo.png',
                icon: Icons.local_shipping,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'Cargo',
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
                title: CityGoStrings.machinery,
                subtitle: 'Machinery Rental',
                image: 'assets/images/excavator.png',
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
                image: 'assets/images/tipper_truck.png',
                icon: Icons.fire_truck,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'Heavy Trucks',
                  ),
                ),
              ),
              serviceCard(
                title: CityGoStrings.peopleTransport,
                subtitle: 'People Transport',
                image: 'assets/images/people_transport.png',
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
                image: 'assets/images/intercity_bus.png',
                icon: Icons.directions_bus,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'Intercity',
                  ),
                ),
              ),
              serviceCard(
                title: CityGoStrings.sharedRide,
                subtitle: 'Shared Ride',
                image: 'assets/images/shared_ride.png',
                icon: Icons.people_alt,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'Shared Ride',
                  ),
                ),
              ),
              serviceCard(
                title: CityGoStrings.text(
                  'የኮንትራት መኪና',
                  'Contract Vehicles',
                ),
                subtitle: 'Daily / Regional',
                image: 'assets/images/contract_vehicle.png',
                icon: Icons.car_rental,
                onTap: () => openPage(
                  const CityGoServiceCategoryPage(
                    service: 'Contract Vehicles',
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
          {'name': 'Excavator', 'am': 'ኤክስካቫተር', 'image': 'assets/images/excavator.png'},
          {'name': 'Bulldozer', 'am': 'ቡልዶዘር', 'image': 'assets/images/bulldozer.png'},
          {'name': 'Wheel Loader', 'am': 'ዊል ሎደር', 'image': 'assets/images/wheel_loader.png'},
          {'name': 'Grader', 'am': 'ግሬደር', 'image': 'assets/images/grader.png'},
          {'name': 'Road Roller', 'am': 'ሮድ ሮለር', 'image': 'assets/images/road_roller.png'},
          {'name': 'Crane', 'am': 'ክሬን', 'image': 'assets/images/crane.png'},
          {'name': 'Forklift', 'am': 'ፎርክሊፍት', 'image': 'assets/images/forklift.png'},
          {'name': 'Concrete Mixer', 'am': 'ኮንክሪት ሚክሰር', 'image': 'assets/images/concrete_mixer.png'},
          {'name': 'Backhoe Loader', 'am': 'ባክሆ ሎደር', 'image': 'assets/images/backhoe.png'},
        ];

      case 'Heavy Trucks':
        return [
          {'name': 'Tipper Truck', 'am': 'ቲፐር ትራክ', 'image': 'assets/images/tipper_truck.png'},
          {'name': 'Dump Truck', 'am': 'ዳምፕ ትራክ', 'image': 'assets/images/dump_truck.png'},
          {'name': 'Trailer Truck', 'am': 'ትሬለር', 'image': 'assets/images/trailer_truck.png'},
          {'name': 'Flatbed Truck', 'am': 'ፍላትቤድ', 'image': 'assets/images/flatbed_truck.png'},
          {'name': 'Fuel Tanker', 'am': 'ነዳጅ ታንከር', 'image': 'assets/images/fuel_tanker.png'},
          {'name': 'Water Tanker', 'am': 'ውሃ ታንከር', 'image': 'assets/images/water_tanker.png'},
          {'name': 'Cement Truck', 'am': 'ሲሚንቶ ትራክ', 'image': 'assets/images/cement_truck.png'},
          {'name': 'Container Truck', 'am': 'ኮንቴነር ትራክ', 'image': 'assets/images/container_truck.png'},
        ];

      case 'Light Vehicles':
        return [
          {'name': 'Sedan', 'am': 'ሴዳን', 'image': 'assets/images/sedan.png'},
          {'name': 'SUV', 'am': 'ኤስዩቪ', 'image': 'assets/images/suv.png'},
          {'name': '4x4', 'am': '4x4', 'image': 'assets/images/4x4.png'},
          {'name': 'Pickup', 'am': 'ፒካፕ', 'image': 'assets/images/pickup.png'},
          {'name': 'Station Wagon', 'am': 'ስቴሽን ዋገን', 'image': 'assets/images/station_wagon.png'},
          {'name': 'Van', 'am': 'ቫን', 'image': 'assets/images/van.png'},
        ];

      case 'Cargo':
        return [
          {'name': 'Small Cargo', 'am': 'ትንሽ ጭነት', 'image': 'assets/images/small_cargo.png'},
          {'name': 'Isuzu Mini Truck', 'am': 'ኢሱዙ ሚኒ ትራክ', 'image': 'assets/images/isuzu_mini.png'},
          {'name': 'Toyota Pickup', 'am': 'ቶዮታ ፒካፕ', 'image': 'assets/images/toyota_pickup.png'},
          {'name': 'Suzuki Mini Cargo', 'am': 'ሱዙኪ ሚኒ ጭነት', 'image': 'assets/images/suzuki_cargo.png'},
          {'name': 'Medium Cargo Truck', 'am': 'መካከለኛ ጭነት', 'image': 'assets/images/medium_cargo.png'},
          {'name': 'Large Cargo Truck', 'am': 'ትልቅ ጭነት', 'image': 'assets/images/large_cargo.png'},
          {'name': 'Delivery Van', 'am': 'ዴሊቨሪ ቫን', 'image': 'assets/images/delivery_van.png'},
        ];

      case 'Minibus':
        return [
          {'name': '14 Seat Minibus', 'am': '14 መቀመጫ', 'image': 'assets/images/minibus.png'},
          {'name': '18 Seat Minibus', 'am': '18 መቀመጫ', 'image': 'assets/images/minibus.png'},
          {'name': '22 Seat Minibus', 'am': '22 መቀመጫ', 'image': 'assets/images/minibus.png'},
          {'name': '29 Seat Minibus', 'am': '29 መቀመጫ', 'image': 'assets/images/minibus.png'},
        ];

      case 'Shared Ride':
        return [
          {'name': 'Shared City Ride', 'am': 'የከተማ የጋራ ጉዞ', 'image': 'assets/images/shared_ride.png'},
          {'name': 'Airport Shared Ride', 'am': 'የአየር ማረፊያ የጋራ ጉዞ', 'image': 'assets/images/shared_ride.png'},
          {'name': 'Daily Commute', 'am': 'ዕለታዊ የጋራ ጉዞ', 'image': 'assets/images/shared_ride.png'},
        ];

      case 'People Transport':
        return [
          {'name': 'Staff Transport', 'am': 'የሰራተኞች ትራንስፖርት', 'image': 'assets/images/people_transport.png'},
          {'name': 'School Transport', 'am': 'የትምህርት ቤት ትራንስፖርት', 'image': 'assets/images/people_transport.png'},
          {'name': 'Event Transport', 'am': 'የዝግጅት ትራንስፖርት', 'image': 'assets/images/people_transport.png'},
          {'name': 'Group Transport', 'am': 'የቡድን ትራንስፖርት', 'image': 'assets/images/people_transport.png'},
        ];

      case 'Intercity':
        return [
          {'name': 'Addis Ababa – Adama', 'am': 'አዲስ አበባ – አዳማ', 'image': 'assets/images/intercity_bus.png'},
          {'name': 'Addis Ababa – Hawassa', 'am': 'አዲስ አበባ – ሀዋሳ', 'image': 'assets/images/intercity_bus.png'},
          {'name': 'Addis Ababa – Bahir Dar', 'am': 'አዲስ አበባ – ባህር ዳር', 'image': 'assets/images/intercity_bus.png'},
          {'name': 'Addis Ababa – Dessie', 'am': 'አዲስ አበባ – ደሴ', 'image': 'assets/images/intercity_bus.png'},
          {'name': 'Addis Ababa – Jimma', 'am': 'አዲስ አበባ – ጅማ', 'image': 'assets/images/intercity_bus.png'},
          {'name': 'Addis Ababa – Dire Dawa', 'am': 'አዲስ አበባ – ድሬዳዋ', 'image': 'assets/images/intercity_bus.png'},
          {'name': 'Other Route', 'am': 'ሌላ መዳረሻ', 'image': 'assets/images/intercity_bus.png'},
        ];

      case 'Contract Vehicles':
        return [
          {'name': 'Toyota Land Cruiser V8', 'am': 'ላንድክሩዘር V8', 'image': 'assets/images/land_cruiser_v8.png'},
          {'name': 'Pickup Contract', 'am': 'ፒካፕ ኮንትራት', 'image': 'assets/images/pickup.png'},
          {'name': '12 Seat Contract', 'am': '12 መቀመጫ', 'image': 'assets/images/minibus.png'},
          {'name': '24 Seat Contract', 'am': '24 መቀመጫ', 'image': 'assets/images/minibus.png'},
          {'name': '54 Seat Contract', 'am': '54 መቀመጫ', 'image': 'assets/images/intercity_bus.png'},
          {'name': 'Heavy Truck Contract', 'am': 'ከባድ መኪና ኮንትራት', 'image': 'assets/images/heavy_truck.png'},
          {'name': 'Other Contract Vehicle', 'am': 'ሌላ የኮንትራት መኪና', 'image': 'assets/images/contract_vehicle.png'},
        ];

      default:
        return [
          {'name': service, 'am': service, 'image': 'assets/images/sedan.png'},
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

import 'dart:io';

// Note: Keep this import in PART 1 with the other imports.
// Do not place imports in the middle of main.dart.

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

  Future<void> selectPhotos() async {
    try {
      final images = await picker.pickMultiImage(
        imageQuality: 85,
      );

      if (!mounted) return;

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

      if (video == null) return;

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
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'service': widget.service,
        'vehicleName': widget.item,
        'price': priceController.text.trim(),
        'rentalPeriod': rentalPeriodController.text.trim(),
        'location': locationController.text.trim(),
        'description': descriptionController.text.trim(),
        'ownerPhone': ownerPhoneController.text.trim(),
        'ownerAddress': ownerAddressController.text.trim(),
        'photoPaths': selectedPhotos.map((e) => e.path).toList(),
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
            controller: TextEditingController(
              text: widget.item,
            ),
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
            keyboardType: TextInputType.number,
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
              onPressed: isSubmitting ? null : submitListing,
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
              onPressed: selectPhotos,
              icon: const Icon(Icons.add_photo_alternate),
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
                    margin: const EdgeInsets.only(right: 8),
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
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

                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          },
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: IconButton(
                            onPressed: () {
                              setState(() {
                                selectedPhotos.removeAt(index);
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
              onPressed: selectVideo,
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
                onPressed: () {

                         onPressed: () {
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

  // ==========================================================
  // LISTING FEE INFORMATION
  // ==========================================================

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
        crossAxisAlignment: CrossAxisAlignment.start,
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
   // ==========================================================
// PART 5 / 12
// RIDE BOOKING • DRIVER & PASSENGER
// ==========================================================

class CityGoRidePage extends StatefulWidget {
  final String pickup;
  final String destination;

  const CityGoRidePage({
    super.key,
    this.pickup = '',
    this.destination = '',
  });

  @override
  State<CityGoRidePage> createState() => _CityGoRidePageState();
}

class _CityGoRidePageState extends State<CityGoRidePage> {
  final TextEditingController pickupController = TextEditingController();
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

  double get fare {
    return double.tryParse(fareController.text.trim()) ??
        CityGoRules.defaultRideFare;
  }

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

    final DateTime? selected = await showDatePicker(
      context: context,
      initialDate: bookingDate.isBefore(now) ? now : bookingDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 4)),
    );

    if (selected == null) return;

    setState(() {
      bookingDate = selected;
    });
  }

  Future<void> requestRide() async {
    if (pickupController.text.trim().isEmpty ||
        destinationController.text.trim().isEmpty) {
      showMessage('Please enter pickup and destination.');
      return;
    }

    if (fare <= 0) {
      showMessage('Enter a valid fare.');
      return;
    }

    if (bookingDate.isAfter(
      DateTime.now().add(const Duration(days: 4)),
    )) {
      showMessage('Advance booking is limited to 4 days.');
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      final String rideId = await CityGoFirebase.createRide(
        pickup: pickupController.text.trim(),
        destination: destinationController.text.trim(),
        fare: fare,
        bookingDate: Timestamp.fromDate(bookingDate),
      );

      if (!mounted) return;

      setState(() {
        activeRideId = rideId;
        activePassengerUid = CityGoFirebase.auth.currentUser?.uid;
        rideStatus = 'requested';
      });

      showMessage('Ride request submitted successfully.');
    } catch (e) {
      showMessage('Could not submit ride request. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  Future<void> acceptRide(String rideId) async {
    try {
      await CityGoFirebase.acceptRide(rideId);

      if (!mounted) return;

      setState(() {
        activeRideId = rideId;
        activeDriverUid = CityGoFirebase.auth.currentUser?.uid;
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

    try {
      await CityGoFirebase.updateRideStatus(
        activeRideId!,
        status,
      );

      if (!mounted) return;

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
    if (activeRideId == null) return;

    try {
      await CityGoFirebase.cancelRide(activeRideId!);

      if (!mounted) return;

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
        prefixIcon: Icon(icon, color: CityGoColors.blue),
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total fare'),
                Text('${fare.toStringAsFixed(2)} ETB'),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('CITY GO ADDIS commission (5%)'),
                Text('${commission.toStringAsFixed(2)} ETB'),
              ],
            ),
            const Divider(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Driver receives (95%)',
                  style: TextStyle(fontWeight: FontWeight.bold),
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
          crossAxisAlignment: CrossAxisAlignment.start,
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
        if (rideStatus != 'completed' && rideStatus != 'cancelled')
          TextButton(
            onPressed: cancelActiveRide,
            child: const Text(
              'Cancel ride',
              style: TextStyle(color: CityGoColors.coral),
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
          keyboardType: const TextInputType.numberWithOptions(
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
            onPressed: isSubmitting ? null : requestRide,
            icon: const Icon(Icons.local_taxi),
            label: Text(
              isSubmitting ? 'Submitting...' : 'Request a ride',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: CityGoColors.gold,
              foregroundColor: CityGoColors.navy,
              padding: const EdgeInsets.symmetric(vertical: 16),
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
          'Ride requests will appear here when driver search '
          'and request matching are connected.',
          style: TextStyle(color: CityGoColors.greyText),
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

// END PART 5 / 12
// NEXT: PART 6 — CALENDAR • RIDE HISTORY
