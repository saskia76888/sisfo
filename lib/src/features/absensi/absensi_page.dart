import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// --- 0. KONFIGURASI SUPABASE ---
class SupabaseConfig {
  static const String supabaseUrl = 'https://lbhlqjjbrrygtoofileb.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImxiaGxxampicnJ5Z3Rvb2ZpbGViIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzU0MjAxMTcsImV4cCI6MjA5MDk5NjExN30.ZQ-RCU2xnw2s5xkZUiffNvEh82nQxAbkoZ65tC85R7k';

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey, // bisa diganti publishable key kalau sudah siap
    );
  }
}

final supabase = Supabase.instance.client;

// --- 1. LOGIKA STATUS ABSENSI ---
enum AbsenStatus {
  belumWaktunyaMasuk,
  waktunyaMasuk,
  belumWaktunyaPulang,
  waktunyaPulang,
  hariLibur
}

class AttendanceLogic {
  static AbsenStatus getStatus() {
    DateTime now = DateTime.now();
    int hour = now.hour;
    int weekday = now.weekday;

    if (weekday == DateTime.saturday || weekday == DateTime.sunday) {
      return AbsenStatus.hariLibur;
    }

    if (hour < 7) {
      return AbsenStatus.belumWaktunyaMasuk;
    } else if (hour >= 7 && hour < 9) {
      return AbsenStatus.waktunyaMasuk;
    } else if (hour >= 9 && hour < 16) {
      return AbsenStatus.belumWaktunyaPulang;
    } else if (hour >= 16 && hour < 20) {
      return AbsenStatus.waktunyaPulang;
    } else {
      return AbsenStatus.belumWaktunyaMasuk;
    }
  }
}

// --- 2. HALAMAN ABSENSI ---
class AbsensiPage extends StatelessWidget {
  const AbsensiPage({super.key});

  @override
  Widget build(BuildContext context) {
    final status = AttendanceLogic.getStatus();

    String judulTombol;
    Color warnaTema;
    IconData ikonTombol;
    String deskripsiStatus;

    switch (status) {
      case AbsenStatus.waktunyaMasuk:
        judulTombol = "Absen Masuk";
        warnaTema = Colors.green;
        ikonTombol = Icons.login;
        deskripsiStatus = "Waktunya absen masuk";
        break;
      case AbsenStatus.waktunyaPulang:
        judulTombol = "Absen Pulang";
        warnaTema = Colors.orange;
        ikonTombol = Icons.logout;
        deskripsiStatus = "Waktunya absen pulang";
        break;
      case AbsenStatus.belumWaktunyaMasuk:
        judulTombol = "Belum Waktunya";
        warnaTema = Colors.grey;
        ikonTombol = Icons.timer_outlined;
        deskripsiStatus = "Absen dibuka jam 07:00 WIB";
        break;
      case AbsenStatus.belumWaktunyaPulang:
        judulTombol = "Belum Pulang";
        warnaTema = Colors.blueGrey;
        ikonTombol = Icons.lock_clock;
        deskripsiStatus = "Pulang mulai jam 16:00 WIB";
        break;
      case AbsenStatus.hariLibur:
        judulTombol = "Hari Libur";
        warnaTema = Colors.redAccent;
        ikonTombol = Icons.event_busy;
        deskripsiStatus = "Selamat berakhir pekan!";
        break;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Absensi PKL"),
        backgroundColor: warnaTema,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushReplacementNamed(context, '/login');
            },
          )
        ],
      ),
      backgroundColor: const Color(0xFFF9FBF9),
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            Center(
              child: Column(
                children: [
                  Container(
                    width: 230,
                    height: 230,
                    decoration: BoxDecoration(
                      color: warnaTema.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: InkWell(
                        onTap: () {
                          if (status == AbsenStatus.waktunyaMasuk ||
                              status == AbsenStatus.waktunyaPulang) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Berhasil $judulTombol!")),
                            );
                          }
                        },
                        borderRadius: BorderRadius.circular(100),
                        child: Container(
                          width: 180,
                          height: 180,
                          decoration: BoxDecoration(
                            color: warnaTema,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                  color: warnaTema.withOpacity(0.3),
                                  blurRadius: 25,
                                  spreadRadius: 5)
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(ikonTombol, color: Colors.white, size: 55),
                              const SizedBox(height: 12),
                              Text(
                                judulTombol,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    deskripsiStatus,
                    style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 15,
                        fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}

// --- 3. HALAMAN LOGIN DENGAN SUPABASE ---
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  Future<void> _login() async {
    try {
      final response = await supabase.auth.signInWithPassword(
        email: emailController.text,
        password: passwordController.text,
      );

      if (response.session != null) {
        Navigator.pushReplacementNamed(context, '/absensi');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Login gagal, cek email/password")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login Supabase")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: "Email")),
            TextField(
                controller: passwordController,
                decoration: const InputDecoration(labelText: "Password"),
                obscureText: true),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _login, child: const Text("Login")),
          ],
        ),
      ),
    );
  }
}

// --- 4. MAIN APP ---
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize(); // inisialisasi Supabase
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'K-MOB Sagar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF006400)),
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginPage(),
        '/absensi': (context) => const AbsensiPage(),
      },
    );
  }
}
