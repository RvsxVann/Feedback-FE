import 'package:flutter/material.dart';

import '../services/category_services.dart';
import '../services/feedback_services.dart';
import '../models/category_model.dart';

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {

  final TextEditingController feedbackController = TextEditingController();

  final CategoryServices categoryServices = CategoryServices();
  final FeedbackServices feedbackServices = FeedbackServices();

  List<CategoryModel> categories = [];
  CategoryModel? selectedCategory;
  
  bool isLoading = false;


  @override
  void initState() {
    super.initState();
    fetchCategories();
  }

  void fetchCategories() async {
    final data = await categoryServices.getCategories();

    setState(() {
      categories = data;
    });
  }

  void submitFeedback() async {
    if (selectedCategory == null || feedbackController.text.isEmpty) return;

    setState(() => isLoading = true);

    try {
      await feedbackServices.createFeedback(
        feedbackController.text,
        selectedCategory!.id
      );

      feedbackController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Feedback terkirim"))
      );
    } catch(e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal: $e"))
      );
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Feedback")),


      body: Padding(

        padding: EdgeInsets.all(15),
        child: Column(
          children: [
          DropdownButtonFormField<CategoryModel>(
            value: selectedCategory,
            items: categories.map((categories) {
              return DropdownMenuItem(

                value: categories,
                child: Text(categories.name)

                );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedCategory = value;
              });
            },
          
            decoration: InputDecoration(
              label: Text("Pilih Kategori"),
                border: OutlineInputBorder()
            )
          ),

            SizedBox(height: 15),

            TextField(
              controller: feedbackController,
              maxLines: 4,
              decoration: InputDecoration(
                label: Text("Isi Feedback"),
                border: OutlineInputBorder()
              )
            ),

            SizedBox(height: 20),

            isLoading ? CircularProgressIndicator() : 
            SizedBox(

              width: double.infinity,
              child: ElevatedButton(
                onPressed: submitFeedback,
                child: Text("Kirim Feedback")
                )
              )
          ]
        )
      ),
    );
  }
}
