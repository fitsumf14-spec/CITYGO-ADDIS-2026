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
  static const String reportsStorageKey =
      'city_go_addis_safety_reports';

  final TextEditingController reportController =
      TextEditingController();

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

      final saved = await prefs.setString(
        reportsStorageKey,
        jsonEncode(updatedReports),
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
            'Report saved on this device. '
            'Emergency services were not contacted.',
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
            'The SOS report below is a local report log only. '
                'It does not call emergency services.',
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
                reportSaving
                    ? 'Saving report...'
                    : 'Submit report',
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
  static const String profileKey = 'city_go_addis_profile';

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
            'Driver license number is required for driver accounts.',
          ),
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
        emailController.text.trim(),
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

      await prefs.setString(
        profileKey,
        jsonEncode({
          'name': nameController.text.trim(),
          'phone': phoneController.text.trim(),
          'email': emailController.text.trim(),
          'fayda': faydaController.text.trim(),
          'license': licenseController.text.trim(),
          'accountType': accountType,
          'language': language,
          'hasOwnVehicle': hasOwnVehicle,
        }),
      );

      if (!mounted) return;

      CityGoLanguage.currentLanguage = language;

      setState(() {
        profileSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile saved on this device.'),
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
    required IconData icon,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(
          icon,
          color: brightBlue,
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(
          Icons.pending,
          color: Colors.orange,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (profileLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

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

          const SizedBox(height: 12),

          SwitchListTile(
            value: hasOwnVehicle,
            onChanged: profileSaving
                ? null
                : (value) {
                    setState(() {
                      hasOwnVehicle = value;
                    });
                  },
            title: const Text('I have my own vehicle'),
            activeColor: brightBlue,
          ),

          const SizedBox(height: 10),

          verificationCard(
            title: 'Fayda identity verification',
            subtitle: 'Backend verification pending',
            icon: Icons.badge,
          ),
          verificationCard(
            title: 'Driver license verification',
            subtitle: 'Backend verification pending',
            icon: Icons.drive_eta,
          ),

          const SizedBox(height: 10),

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
                profileSaving ? 'Saving profile...' : 'Save profile',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: navy,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),

          const SizedBox(height: 18),

          const Text(
            'Registration OTP, Fayda identity verification, '
            'driver-license validation and secure cloud profile '
            'storage require backend integration. '
            'This profile is currently saved on this device.',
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
// CITY GO ADDIS — INTERCITY PAGE
// ------------------------------------------------------------

class CityGoIntercityPage extends StatefulWidget {
  const CityGoIntercityPage({super.key});

  @override
  State<CityGoIntercityPage> createState() =>
      _CityGoIntercityPageState();
}

class _CityGoIntercityPageState
    extends State<CityGoIntercityPage> {
  static const String storageKey =
      'city_go_addis_intercity_requests';

  final TextEditingController pickupController =
      TextEditingController();
  final TextEditingController destinationController =
      TextEditingController();
  final TextEditingController passengersController =
      TextEditingController(text: '1');
  final TextEditingController notesController =
      TextEditingController();

  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  bool bookingSaving = false;

  final List<Map<String, String>> bookings = [];

  @override
  void initState() {
    super.initState();
    loadBookings();
  }

  @override
  void dispose() {
    pickupController.dispose();
    destinationController.dispose();
    passengersController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Future<void> loadBookings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(storageKey);

      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);

        if (decoded is List) {
          bookings.addAll(
            decoded.whereType<Map>().map(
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
      debugPrint('Intercity bookings loading error: $error');
    }

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> selectTravelDate() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 1),
      helpText: 'Select travel date',
    );

    if (picked != null && mounted) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> selectTravelTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
      helpText: 'Select departure time',
    );

    if (picked != null && mounted) {
      setState(() {
        selectedTime = picked;
      });
    }
  }

  Future<void> submitBooking() async {
    if (bookingSaving) return;

    final pickup = pickupController.text.trim();
    final destination = destinationController.text.trim();
    final passengerCount =
        int.tryParse(passengersController.text.trim());

    if (pickup.isEmpty || destination.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter pickup and destination.',
          ),
        ),
      );
      return;
    }

    if (pickup.toLowerCase() == destination.toLowerCase()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pickup and destination cannot be the same.',
          ),
        ),
      );
      return;
    }

    if (selectedDate == null || selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select travel date and departure time.',
          ),
        ),
      );
      return;
    }

    if (passengerCount == null ||
        passengerCount < 1 ||
        passengerCount > 50) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Enter a valid passenger count (1–50).',
          ),
        ),
      );
      return;
    }

    final departure = DateTime(
      selectedDate!.year,
      selectedDate!.month,
      selectedDate!.day,
      selectedTime!.hour,
      selectedTime!.minute,
    );

    if (departure.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Departure time must be in the future.',
          ),
        ),
      );
      return;
    }

    setState(() {
      bookingSaving = true;
    });

    final booking = <String, String>{
      'pickup': pickup,
      'destination': destination,
      'passengers': passengerCount.toString(),
      'date': selectedDate!.toIso8601String(),
      'time': selectedTime!.format(context),
      'notes': notesController.text.trim(),
      'status': 'Pending backend confirmation',
      'createdAt': DateTime.now().toIso8601String(),
    };

    try {
      final prefs = await SharedPreferences.getInstance();

      final updatedBookings = [
        booking,
        ...bookings,
      ];

      final saved = await prefs.setString(
        storageKey,
        jsonEncode(updatedBookings),
      );

      if (!mounted) return;

      if (!saved) {
        throw Exception('Booking could not be saved.');
      }

      setState(() {
        bookings.insert(0, booking);
        bookingSaving = false;
        pickupController.clear();
        destinationController.clear();
        passengersController.text = '1';
        notesController.clear();
        selectedDate = null;
        selectedTime = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Intercity request saved on this device. '
            'Driver confirmation is not connected yet.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        bookingSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save request: $error'),
        ),
      );
    }
  }

  Widget intercityInput({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: brightBlue),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
      ),
    );
  }

  Widget bookingHistoryCard(
    Map<String, String> booking,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.directions_bus,
                  color: brightBlue,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${booking['pickup']} → ${booking['destination']}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Passengers: ${booking['passengers']}'),
            Text('Date: ${booking['date']?.split('T').first ?? ''}'),
            Text('Departure: ${booking['time'] ?? ''}'),
            const SizedBox(height: 6),
            Text(
              booking['status'] ?? '',
              style: const TextStyle(
                color: Colors.orange,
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
        title: const Text(
          'Intercity Travel / ከተማ አቋራጭ ጉዞ',
        ),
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
                  Icons.directions_bus_filled,
                  color: gold,
                  size: 38,
                ),
                SizedBox(height: 10),
                Text(
                  'Travel between cities',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Plan your journey and submit an intercity '
                  'travel request with CITY GO ADDIS.',
                  style: TextStyle(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          const Text(
            'Travel details',
            style: TextStyle(
              color: navy,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          intercityInput(
            label: 'Pickup city / location',
            controller: pickupController,
            icon: Icons.my_location,
          ),

          intercityInput(
            label: 'Destination city / location',
            controller: destinationController,
            icon: Icons.location_on,
          ),

          intercityInput(
            label: 'Number of passengers',
            controller: passengersController,
            icon: Icons.people,
            keyboardType: TextInputType.number,
          ),

          Card(
            child: ListTile(
              leading: const Icon(
                Icons.calendar_month,
                color: brightBlue,
              ),
              title: const Text('Travel date'),
              subtitle: Text(
                selectedDate == null
                    ? 'Select travel date'
                    : '${selectedDate!.day}/'
                        '${selectedDate!.month}/'
                        '${selectedDate!.year}',
              ),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: bookingSaving ? null : selectTravelDate,
            ),
          ),

          const SizedBox(height: 8),

          Card(
            child: ListTile(
              leading: const Icon(
                Icons.access_time,
                color: brightBlue,
              ),
              title: const Text('Departure time'),
              subtitle: Text(
                selectedTime == null
                    ? 'Select departure time'
                    : selectedTime!.format(context),
              ),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: bookingSaving ? null : selectTravelTime,
            ),
          ),

          const SizedBox(height: 12),

          intercityInput(
            label: 'Additional notes (optional)',
            controller: notesController,
            icon: Icons.note_alt_outlined,
            maxLines: 3,
          ),

          const SizedBox(height: 8),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed:
                  bookingSaving ? null : submitBooking,
              icon: bookingSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send),
              label: Text(
                bookingSaving
                    ? 'Saving request...'
                    : 'Submit travel request',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: gold,
                foregroundColor: navy,
                padding: const EdgeInsets.symmetric(
                  vertical: 15,
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'Requests are currently stored on this device. '
            'Driver matching, live availability, fare quotes, '
            'online payments and booking confirmation require '
            'backend integration.',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),

          if (bookings.isNotEmpty) ...[
            const SizedBox(height: 24),
            const Text(
              'My intercity requests',
              style: TextStyle(
                color: navy,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            ...bookings.map(bookingHistoryCard),
          ],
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
      'title': 'Ride smart. Travel safe.',
      'message':
          'Please verify your trip details before starting your journey.',
      'date': 'Today',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications / ማሳወቂያዎች'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      body: notifications.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.notifications_none,
                    size: 55,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text('No notifications yet.'),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notification = notifications[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFE8F0FE),
                      child: Icon(
                        Icons.notifications_active,
                        color: brightBlue,
                      ),
                    ),
                    title: Text(
                      notification['title'] ?? '',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: navy,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        notification['message'] ?? '',
                      ),
                    ),
                    trailing: Text(
                      notification['date'] ?? '',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
// ------------------------------------------------------------
// CITY GO ADDIS — LANGUAGE PAGE
// ------------------------------------------------------------

class CityGoLanguagePage extends StatefulWidget {
  const CityGoLanguagePage({super.key});

  @override
  State<CityGoLanguagePage> createState() =>
      _CityGoLanguagePageState();
}

class _CityGoLanguagePageState
    extends State<CityGoLanguagePage> {
  String selectedLanguage = 'English';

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
        selectedLanguage = savedLanguage;
        languageLoading = false;
      });

      CityGoLanguage.currentLanguage = savedLanguage;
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

      await prefs.setString('profile_language', language);

      CityGoLanguage.currentLanguage = language;

      if (!mounted) return;

      setState(() {
        selectedLanguage = language;
        languageSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            language == 'Amharic'
                ? 'ቋንቋው ተቀይሯል።'
                : 'Language saved successfully.',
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

  Widget languageOption({
    required String value,
    required String title,
    required String subtitle,
    required String flag,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selectedLanguage == value
              ? brightBlue
              : Colors.grey.shade300,
          width: selectedLanguage == value ? 1.5 : 1,
        ),
      ),
      child: RadioListTile<String>(
        value: value,
        groupValue: selectedLanguage,
        activeColor: brightBlue,
        onChanged: languageSaving
            ? null
            : (newValue) {
                if (newValue != null) {
                  saveLanguage(newValue);
                }
              },
        title: Text(
          '$flag  $title',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
        subtitle: Text(subtitle),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Language / ቋንቋ'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
      ),
      body: languageLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: navy,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.language,
                        color: gold,
                        size: 36,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Choose your language',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'የሚመችዎትን ቋንቋ ይምረጡ።',
                        style: TextStyle(
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                const Text(
                  'Available languages',
                  style: TextStyle(
                    color: navy,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                languageOption(
                  value: 'English',
                  title: 'English',
                  subtitle: 'Use CITY GO ADDIS in English',
                  flag: '🇬🇧',
                ),

                languageOption(
                  value: 'Amharic',
                  title: 'አማርኛ',
                  subtitle: 'CITY GO ADDISን በአማርኛ ይጠቀሙ',
                  flag: '🇪🇹',
                ),

                if (languageSaving)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),

                const SizedBox(height: 12),

                const Text(
                  'Your language preference is saved on this device. '
                  'Some screens may still require translation '
                  'integration.',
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
// CITY GO ADDIS — TRIP MESSAGES / BILINGUAL MESSAGES
// ------------------------------------------------------------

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

  static String newYearGreeting() => 'እንኳን አደረሳችሁ';
}