import 'package:flutter/material.dart';
import '../../models/feedback_model.dart';
import '../../models/category_model.dart';
import '../../services/category_services.dart';
import '../../services/feedback_services.dart';
import '../../services/auth_services.dart';
import '../auth/login_view.dart';

class TeacherView extends StatefulWidget {
  const TeacherView({super.key});

  @override
  State<TeacherView> createState() => _TeacherViewState();
}

class _TeacherViewState extends State<TeacherView> with SingleTickerProviderStateMixin {
  final FeedbackServices _feedbackServices = FeedbackServices();
  final CategoryServices _categoryServices = CategoryServices();
  final AuthServices _authService = AuthServices();
  final categoryController = TextEditingController();

  late TabController _tabController;
  bool isLoading = true;
  List<FeedbackModel> pendingFeedback = [];
  List<CategoryModel> categories = [];
  String selectedStatus = 'pending';
  final List<String> statusOptions = ['pending', 'approved', 'rejected'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => isLoading = true);
    try {
      final feedbackData = await _feedbackServices.getMyFeedback(sent: false, status: selectedStatus);
      final categoryData = await _categoryServices.getCategories();
      if (!mounted) return;
      setState(() {
        pendingFeedback = feedbackData;
        categories = categoryData;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memuat data: $e')));
    }
  }

  Future<void> _approveFeedback(int id) async {
    try {
      await _feedbackServices.approve(id);
      await _loadData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Feedback disetujui')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal approve: $e')));
    }
  }

  Future<void> _rejectFeedback(int id) async {
    try {
      await _feedbackServices.reject(id);
      await _loadData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Feedback ditolak')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal reject: $e')));
    }
  }

  Future<void> _addCategory() async {
    final name = categoryController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Isi nama kategori')));
      return;
    }
    try {
      await _categoryServices.createCategory(name);
      categoryController.clear();
      await _loadData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kategori berhasil dibuat')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal membuat kategori: $e')));
    }
  }

  Future<void> _editCategory(CategoryModel category) async {
    final controller = TextEditingController(text: category.name);
    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Kategori'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            ElevatedButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Simpan')),
          ],
        );
      },
    );

    if (result != null && result.isNotEmpty) {
      try {
        await _categoryServices.updateCategory(category.id, result);
        await _loadData();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kategori diperbarui')));
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memperbarui kategori: $e')));
      }
    }
  }

  Future<void> _deleteCategory(int id) async {
    final category = categories.firstWhere((c) => c.id == id);
    final isCurrentlyActive = category.isActive;
    
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi'),
        content: Text(isCurrentlyActive 
          ? 'Nonaktifkan kategori ini?' 
          : 'Aktifkan kategori ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Ya')),
        ],
      ),
    );

    if (result == true) {
      try {
        await _categoryServices.toggleCategory(id);
        await _loadData();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(isCurrentlyActive ? 'Kategori dinonaktifkan' : 'Kategori diaktifkan'),
        ));
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal: $e')));
      }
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
        title: const Text('Teacher Dashboard'),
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

        bottom: TabBar(
          controller: _tabController,
          tabs: const [Tab(text: 'Feedback'), Tab(text: 'Kategori')],
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildFeedbackTab(),
                _buildCategoryTab(),
              ],
            ),
    );
  }

  Widget _buildFeedbackTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          DropdownButtonFormField<String>(
            initialValue: selectedStatus,
            decoration: const InputDecoration(labelText: 'Filter status', border: OutlineInputBorder()),
            items: statusOptions.map((status) {
              return DropdownMenuItem<String>(
                value: status,
                child: Text(status[0].toUpperCase() + status.substring(1)),
              );
            }).toList(),
            onChanged: (value) async {
              if (value == null) return;
              setState(() => selectedStatus = value);
              await _loadData();
            },
          ),
          const SizedBox(height: 16),
          Expanded(
            child: pendingFeedback.isEmpty
                ? Center(child: Text('Tidak ada feedback ${selectedStatus.toLowerCase()}'))
                : ListView.builder(
                    itemCount: pendingFeedback.length,
                    itemBuilder: (context, index) {
                      final feedback = pendingFeedback[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(feedback.message, style: const TextStyle(fontWeight: FontWeight.w600)),
                              const SizedBox(height: 8),
                              Text('Kategori: ${feedback.categoryName}'),
                              Text('Pengirim: ${feedback.senderId}'),
                              Text('Status: ${feedback.status}'),
                              const SizedBox(height: 12),
                              if (selectedStatus == 'pending')
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () => _approveFeedback(feedback.id),
                                        child: const Text('Setujui'),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () => _rejectFeedback(feedback.id),
                                        child: const Text('Tolak'),
                                      ),
                                    ),
                                  ],
                                )
                              else
                                const SizedBox.shrink(),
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

  Widget _buildCategoryTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: categoryController,
            decoration: const InputDecoration(
              labelText: 'Tambah kategori baru',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(onPressed: _addCategory, child: const Text('Tambah Kategori')),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                return ListTile(
                  title: Text(category.name),
                  subtitle: Text(category.isActive ? 'Aktif' : 'Nonaktif'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(onPressed: () => _editCategory(category), icon: const Icon(Icons.edit)),
                      IconButton(onPressed: () => _deleteCategory(category.id), icon: Icon(category.isActive ? Icons.cancel_outlined : Icons.check_circle_outline)),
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
}
