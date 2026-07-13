import 'package:flutter/material.dart';
import '../../models/feedback_model.dart';
import '../../services/feedback_services.dart';
import '../../services/auth_services.dart';
import '../auth/login_view.dart';

class AdminDashboardView extends StatefulWidget {
  const AdminDashboardView({super.key});

  @override
  State<AdminDashboardView> createState() => _AdminDashboardViewState();
}

class _AdminDashboardViewState extends State<AdminDashboardView> {
  final AuthServices _authService = AuthServices();
  final FeedbackServices _feedbackServices = FeedbackServices();
  bool isLoading = true;
  Map<String, dynamic> stats = {};
  List<FeedbackModel> feedbackList = [];
  int page = 1;
  int totalPages = 1;
  bool hasMore = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData({bool refresh = false}) async {
    if (refresh) {
      page = 1;
      feedbackList = [];
    }

    setState(() => isLoading = true);
    try {
      final statData = await _feedbackServices.getStats();
      final allFeedback = await _feedbackServices.getAllFeedback(page: page);
      if (!mounted) return;
      setState(() {
        stats = statData;
        feedbackList = refresh ? allFeedback : [...feedbackList, ...allFeedback];
        hasMore = page < totalPages;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memuat data: $e')));
    }
  }

  Future<void> _export(String type) async {
    try {
      final message = await _feedbackServices.exportReport(type);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ekspor gagal: $e')));
    }
  }

  Future<void> _loadMore() async {
    if (isLoading || !hasMore) return;
    page += 1;
    await _loadData();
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

  Future<void> _showDetail(FeedbackModel feedback) async {
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Detail Feedback'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pesan: ${feedback.message}'),
              const SizedBox(height: 8),
              Text('Status: ${feedback.status}'),
              const SizedBox(height: 8),
              Text('Kategori: ${feedback.categoryName}'),
              const SizedBox(height: 8),
              Text('Sender: ${feedback.senderName}'),
              const SizedBox(height: 8),
              Text('Receiver: ${feedback.receiverName}'),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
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
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Statistik Feedback', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        _statCard('Total', stats['total'] ?? 0, Colors.indigo),
                        _statCard('Pending', stats['pending'] ?? 0, Colors.orange),
                        _statCard('Approved', stats['approved'] ?? 0, Colors.green),
                        _statCard('Rejected', stats['rejected'] ?? 0, Colors.red),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(onPressed: () => _export('pdf'), child: const Text('Ekspor PDF')),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(onPressed: () => _export('excel'), child: const Text('Ekspor Excel')),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text('Daftar Feedback', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    ...feedbackList.map((feedback) => GestureDetector(
                          onTap: () => _showDetail(feedback),
                          child: _feedbackTile(feedback),
                        )),
                    if (hasMore)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(onPressed: _loadMore, child: const Text('Muatan lebih banyak')),
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _statCard(String title, int value, Color color) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 12),
          Text('$value', style: const TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _feedbackTile(FeedbackModel feedback) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(feedback.message, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text('Kategori: ${feedback.categoryName}', style: const TextStyle(color: Colors.black54)),
          Text('Status: ${feedback.status}', style: const TextStyle(color: Colors.black54)),
          Text('Sender: ${feedback.senderId} • Receiver: ${feedback.receiverId}', style: const TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }
}
