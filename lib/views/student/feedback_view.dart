import 'package:flutter/material.dart';
import '../../services/category_services.dart';
import '../../services/feedback_services.dart';
import '../../services/auth_services.dart';
import '../../models/category_model.dart';
import '../auth/login_view.dart';

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  final TextEditingController feedbackController = TextEditingController();

  final CategoryServices categoryServices = CategoryServices();
  final FeedbackServices feedbackServices = FeedbackServices();
  final AuthServices _authService = AuthServices();

  List<CategoryModel> categories = [];
  List<Map<String, dynamic>> teachers = [];
  CategoryModel? selectedCategory;
  int? selectedReceiverId;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchCategories();
    fetchTeachers();
  }

  Future<void> fetchCategories() async {
    try {
      final data = await categoryServices.getCategories();
      setState(() {
        categories = data;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memuat kategori: $e')));
      }
    }
  }

  Future<void> fetchTeachers() async {
    try {
      final data = await feedbackServices.getTeachers();
      setState(() {
        teachers = data;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memuat daftar guru: $e')));
      }
    }
  }

  Future<void> submitFeedback() async {
    if (selectedCategory == null || feedbackController.text.isEmpty || selectedReceiverId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lengkapi semua kolom sebelum mengirim')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await feedbackServices.createFeedback(
        feedbackController.text.trim(),
        selectedReceiverId!,
        selectedCategory!.id,
      );
      feedbackController.clear();
      setState(() {
        selectedCategory = null;
        selectedReceiverId = null;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Feedback terkirim')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengirim feedback: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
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
        title: const Text('Feedback'),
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

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              DropdownButtonFormField<CategoryModel>(
                initialValue: selectedCategory,
                items: categories.map((category) {
                  return DropdownMenuItem<CategoryModel>(
                    value: category,
                    child: Text(category.name),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => selectedCategory = value);
                },
                decoration: const InputDecoration(
                  labelText: 'Pilih Kategori',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: selectedReceiverId,
                items: teachers
                    .where((teacher) => teacher['id'] != null)
                    .map((teacher) => DropdownMenuItem<int>(
                          value: int.parse(teacher['id'].toString()),
                          child: Text('${teacher['name']} (${teacher['email']})'),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() => selectedReceiverId = value);
                },
                decoration: const InputDecoration(
                  labelText: 'Pilih Guru/Penerima',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: TextField(
                  controller: feedbackController,
                  maxLines: null,
                  expands: true,
                  decoration: const InputDecoration(
                    labelText: 'Isi Feedback',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : submitFeedback,
                  child: isLoading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Kirim Feedback'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
