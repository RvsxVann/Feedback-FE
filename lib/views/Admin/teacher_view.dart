import 'package:flutter/material.dart';
import '../../services/auth_services.dart';
import '../auth/login_view.dart';

class AdminTeacherView extends StatefulWidget {
  const AdminTeacherView({super.key});

  @override
  State<AdminTeacherView> createState() => _AdminTeacherViewState();
}

class _AdminTeacherViewState extends State<AdminTeacherView> {
  final AuthServices _authService = AuthServices();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool isLoading = false;
  bool isLoadingUsers = true;
  List<Map<String, dynamic>> teachers = [];

  @override
  void initState() {
    super.initState();
    _loadTeachers();
  }

  Future<void> _createTeacher() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lengkapi semua kolom')));
      return;
    }

    setState(() => isLoading = true);
    try {
      await _authService.createTeacher(name, email, password);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Teacher berhasil dibuat')));
      nameController.clear();
      emailController.clear();
      passwordController.clear();
      await _loadTeachers();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal membuat teacher: $e')));
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _loadTeachers() async {
    setState(() => isLoadingUsers = true);
    try {
      final data = await _authService.getAllUsers(role: 'teacher');
      if (!mounted) return;
      setState(() {
        teachers = data;
        isLoadingUsers = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoadingUsers = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memuat teacher: $e')));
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
        title: const Text('Manajemen Teacher'),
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

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Buat Akun Teacher', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nama Teacher', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'Email Teacher', border: OutlineInputBorder()),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: passwordController,
              decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder()),
              obscureText: true,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _createTeacher,
                child: isLoading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Buat Teacher'),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                const Text('Daftar Teacher', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const Spacer(),
                IconButton(onPressed: _loadTeachers, icon: const Icon(Icons.refresh)),
              ],
            ),
            const SizedBox(height: 12),
            if (isLoadingUsers)
              const Center(child: CircularProgressIndicator())
            else if (teachers.isEmpty)
              const Text('Belum ada teacher')
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: teachers.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final teacher = teachers[index];
                  return Card(
                    child: ListTile(
                      title: Text(teacher['name'] ?? '-'),
                      subtitle: Text(teacher['email'] ?? '-'),
                      trailing: Text((teacher['role'] ?? '').toString().toUpperCase()),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
