import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'pages/live_page.dart';
import 'pages/log_page.dart';
import 'pages/report_page.dart';
import 'pages/settings_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // Firebase
  await Firebase.initializeApp();            
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Air Quality Monitor',
      
      // TEMA TERPUSAT
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F111A),
        
        //Card Global
        cardColor: const Color(0xFF1E202E), 
        
        //Warna Global
        colorScheme: const ColorScheme.dark(
          primary: Colors.blueAccent,       // Warna Utama
          secondary: Color(0xFF00E676),     // Status Aktif/Aman
          error: Colors.redAccent,          // Error/Live/Bahaya
          surface: Color(0xFF1C1C1E),       // Warna Card
          onSurface: Colors.white,          // Warna Teks Surface
          outline: Colors.white12,          // Warna Border
          tertiary: Color(0xFF29B6F6),      // Jam/info tambahan
        ),

        textTheme: const TextTheme(
          headlineSmall: TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Colors.white),
          titleMedium: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
          bodySmall: TextStyle(color: Colors.grey, fontSize: 12),
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0F111A),
          elevation: 0,
          titleTextStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),

        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: const Color(0xFF1E202E),
          selectedItemColor: Color(0xFF3B82F6),
          unselectedItemColor: Colors.grey,
        ),
      ),
      
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  //Data Kamera Aktif
  String _currentCameraName = "Hikvision Camera";
  String _currentCameraLoc = "Primary Stream";

  //Pindah ke Tab Live
  void _switchAndSetLiveCamera(String name, String loc) {
    setState(() {
      _currentCameraName = name;
      _currentCameraLoc = loc;
      _selectedIndex = 0;
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    //Membaca current camera name dan loc
    final List<Widget> pages = [
      LivePage(
        cameraName: _currentCameraName,
        location: _currentCameraLoc,
        isDetailPage: false,
      ),
      
      LogPage(
        onSwitchToLive: (name, loc) {
          _switchAndSetLiveCamera(name, loc);
        },
      ),
      
      const ReportPage(),
      const SettingsPage(),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        height: 24, width: 8,
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "Air Quality Monitor",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: colorScheme.surface,
                    child: const Text("AF", style: TextStyle(fontSize: 10, color: Colors.white)),
                  )
                ],
              ),
            ),
            Expanded(child: pages[_selectedIndex]),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.sensors), label: 'Live'),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'Logs'),
          BottomNavigationBarItem(icon: Icon(Icons.warning_amber_rounded), label: 'Report'),
          BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), label: 'Settings'),
        ],
      ),
    );
  }
}