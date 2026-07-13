import 'package:flutter/material.dart';
import '../../services/auth_services.dart';
import '../Admin/dashboard_view.dart';
import '../Admin/teacher_view.dart';
import '../Teacher/teacher_view.dart';
import '../auth/login_view.dart';
import 'feedback_view.dart';
import 'profile_view.dart';
import '../../services/feedback_services.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final AuthServices _authService = AuthServices();
  int currentIndex = 0;
  bool isLoading = true;
  String role = 'student';
  String name = '';

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    try {
      final user = await _authService.me();
      if (!mounted) return;
      setState(() {
        role = user['role'] ?? 'student';
        name = user['name'] ?? '';
        isLoading = false;
        currentIndex = 0;
      });
    } catch (_) {
      final cached = await _authService.getSavedUser();
      if (!mounted) return;
      setState(() {
        role = cached['role'] ?? 'student';
        name = cached['name'] ?? '';
        isLoading = false;
        currentIndex = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final pages = _buildPages();
    final navItems = _buildNavItems();
    if (currentIndex >= pages.length) {
      currentIndex = 0;
    }

    return Scaffold(
      body: pages[currentIndex],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) => setState(() => currentIndex = index),
        items: navItems,
      ),
    );
  }

  // Logout dipindahkan ke masing-masing view role (AppBar kanan) untuk alignment.


  List<Widget> _buildPages() {
    if (role == 'admin') {
      return const [
        AdminDashboardView(),
        AdminTeacherView(),
        ProfilePage(),
      ];
    }
    if (role == 'teacher') {
      return const [
        TeacherView(),
        ProfilePage(),
      ];
    }
    return [
      StudentHomePage(name: name),
      const FeedbackPage(),
      const ProfilePage(),
    ];
  }

  List<BottomNavigationBarItem> _buildNavItems() {
    if (role == 'admin') {
      return const [
        BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
        BottomNavigationBarItem(icon: Icon(Icons.person_add), label: 'Teacher'),
        BottomNavigationBarItem(icon: Icon(Icons.account_circle), label: 'Profil'),
      ];
    }
    if (role == 'teacher') {
      return const [
        BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Teacher'),
        BottomNavigationBarItem(icon: Icon(Icons.account_circle), label: 'Profil'),
      ];
    }
    return const [
      BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
      BottomNavigationBarItem(icon: Icon(Icons.feedback), label: 'Feedback'),
      BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
    ];
  }
}

class StudentHomePage extends StatefulWidget {
  final String name;
  const StudentHomePage({required this.name, super.key});

  @override
  State<StudentHomePage> createState() => _StudentHomePageState();
}

class _StudentHomePageState extends State<StudentHomePage> {
  final FeedbackServices _feedbackServices = FeedbackServices();
  final AuthServices _authService = AuthServices();
  bool isLoading = true;
  int sentCount = 0;
  int receivedCount = 0;

  @override
  void initState() {
    super.initState();
    _loadFeedbackCounts();
  }

  Future<void> _loadFeedbackCounts() async {
    try {
      final sent = await _feedbackServices.getMyFeedback(sent: true);
      final received = await _feedbackServices.getMyFeedback(sent: false);
      if (!mounted) return;
      setState(() {
        sentCount = sent.length;
        receivedCount = received.length;
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        sentCount = 0;
        receivedCount = 0;
        isLoading = false;
      });
    }
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginView()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda'),
        actions: [
          Padding( 
          padding:  const EdgeInsets.only(right: 16),
          child: IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          )
        ),
      ],
    ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Halo, ${widget.name}',
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Kirim feedback, pantau status, dan tetap produktif.',
                    style: TextStyle(fontSize: 16, color: Colors.black54),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      _buildStatCard('Terkirim', sentCount, Colors.indigo),
                      const SizedBox(width: 16),
                      _buildStatCard('Diterima', receivedCount, Colors.teal),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(color: Colors.black12, blurRadius: 12, offset: const Offset(0, 4)),
                        ],
                      ),
                      padding: const EdgeInsets.all(20),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Langkah cepat', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          SizedBox(height: 12),
                          Text('1. Pilih kategori pada tab Feedback.'),
                          Text('2. Pilih penerima guru dari daftar yang tersedia.'),
                          Text('3. Kirim feedback dan periksa status di profil.'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildStatCard(String title, int value, Color color) {
    return Expanded(
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: Colors.white70)),
            const Spacer(),
            Text('$value', style: const TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
