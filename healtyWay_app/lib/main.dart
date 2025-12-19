import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';

// THEME
import 'theme.dart';

// PAGES
import 'pages/home_page.dart';
import 'pages/activity_page.dart';
import 'pages/profile_page.dart';
import 'pages/tips_page.dart';
import 'pages/login_page.dart';

// FIREBASE
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

// CONTROLLER
import 'controllers/health_data_controller.dart';


Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print("📩 BACKGROUND NOTIFICATION → ${message.notification?.title}");
}


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // background listener
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  final prefs = await SharedPreferences.getInstance();
  final savedDark = prefs.getBool("dark_mode") ?? false;

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HealthDataController()..init())
      ],
      child: HealthyWayApp(savedDark: savedDark),
    ),
  );
}


// ======================================================
//               ROOT APP + NOTIFICATIONS
// ======================================================
class HealthyWayApp extends StatefulWidget {
  final bool savedDark;
  const HealthyWayApp({super.key, required this.savedDark});

  static _HealthyWayAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<_HealthyWayAppState>();

  @override
  State<HealthyWayApp> createState() => _HealthyWayAppState();
}

class _HealthyWayAppState extends State<HealthyWayApp> {
  late bool isDark;

  @override
  void initState() {
    super.initState();
    isDark = widget.savedDark;
    initNotifications(); //----------------------🔥 Qo‘shildi
  }


  /// ================== FCM INIT ==================
  Future initNotifications() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    // Ruxsat so‘raydi
    NotificationSettings settings = await messaging.requestPermission(
      alert: true, badge: true, sound: true,
    );

    print("🔔 PERMISSION: ${settings.authorizationStatus}");

    // Device Token olish → Firebase Console test uchun kerak
    String? token = await messaging.getToken();
    print("📌 DEVICE TOKEN: $token");

    // Foreground listener
    FirebaseMessaging.onMessage.listen((message) {
      print("📥 FOREGROUND → ${message.notification?.title}");
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("🔔 ${message.notification?.title}"))
      );
    });
  }


  Future toggleTheme() async {
    setState(() => isDark = !isDark);
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool("dark_mode", isDark);
  }


  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      theme: appTheme,

      darkTheme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xff121212),
        appBarTheme: const AppBarTheme(backgroundColor: Colors.black),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.black,
          selectedItemColor: Colors.white,
          unselectedItemColor: Colors.grey,
        ),
      ),

      home: FirebaseAuth.instance.currentUser == null
          ? const LoginPage()
          : const MainNavigation(),
    );
  }
}


// ======================================================
//              BOTTOM NAVIGATION
// ======================================================
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int index = 0;

  final pages = const [
    HomePage(),
    ActivityPage(),
    TipsPage(),
    ProfilePage()
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[index],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        onTap: (v) => setState(() => index = v),

        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.monitor_heart_sharp), label: "Activity"),
          BottomNavigationBarItem(icon: Icon(Icons.newspaper), label: "Tips"),
          BottomNavigationBarItem(icon: Icon(Icons.person_2_outlined), label: "Profile"),
        ],
      ),
    );
  }
}
