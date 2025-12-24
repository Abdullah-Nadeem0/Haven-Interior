import 'dart:io';
import 'package:flutter/material.dart';
import 'Database/db_helper.dart';

class SavedDesignsScreen extends StatefulWidget {
  const SavedDesignsScreen({Key? key}) : super(key: key);

  @override
  State<SavedDesignsScreen> createState() => _SavedDesignsScreenState();
}

class _SavedDesignsScreenState extends State<SavedDesignsScreen> {
  List<Map<String, dynamic>> savedDesigns = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadDesigns();
  }

  Future<void> loadDesigns() async {
    final data = await DBHelper().fetchDesigns();
    setState(() {
      savedDesigns = data;
      isLoading = false;
    });
  }

  Future<void> deleteDesign(int id) async {
    await DBHelper().deleteDesign(id);
    loadDesigns();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFECEFEA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1C4B1A),
        title: const Text(
          "Saved Designs",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body:
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : savedDesigns.isEmpty
              ? const Center(
                child: Text(
                  "No saved designs yet!",
                  style: TextStyle(fontSize: 16),
                ),
              )
              : GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                ),
                itemCount: savedDesigns.length,
                itemBuilder: (context, index) {
                  final design = savedDesigns[index];
                  final imagePath = design['imagePath'];
                  return GestureDetector(
                    onLongPress: () {
                      showDialog(
                        context: context,
                        builder:
                            (_) => AlertDialog(
                              title: const Text("Delete Design"),
                              content: const Text(
                                "Are you sure you want to delete?",
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text("Cancel"),
                                ),
                                TextButton(
                                  onPressed: () async {
                                    await deleteDesign(design['id']);
                                    Navigator.pop(context);
                                  },
                                  child: const Text(
                                    "Delete",
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            ),
                      );
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(File(imagePath), fit: BoxFit.cover),
                    ),
                  );
                },
              ),
    );
  }
}
