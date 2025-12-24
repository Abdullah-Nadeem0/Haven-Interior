import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'database/db_helper.dart';
import 'budget_estimator_screen.dart';
import 'save_design.dart';

class Resultscreen extends StatefulWidget {
  final Future<Uint8List?> Function() startGeneration;

  const Resultscreen({Key? key, required this.startGeneration})
    : super(key: key);

  @override
  State<Resultscreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<Resultscreen> {
  Uint8List? generatedImage;
  bool _isLoading = true;
  bool isPublic = false; // ✅ checkbox state (community flag)

  @override
  void initState() {
    super.initState();
    _generateImage();
  }

  Future<void> _generateImage() async {
    try {
      Uint8List? img = await widget.startGeneration();

      if (mounted) {
        setState(() {
          generatedImage = img;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  // ✅✅ LOCAL SAVE (ALWAYS) + ✅✅ COMMUNITY FLAG SQLITE
  Future<void> saveLocal(bool isPublic) async {
    try {
      if (generatedImage == null) return;

      final dir = await getApplicationDocumentsDirectory();
      final filePath =
          "${dir.path}/design_${DateTime.now().millisecondsSinceEpoch}.png";

      File file = File(filePath);
      await file.writeAsBytes(generatedImage!);

      // ✅ SQLite mein public flag ke saath save
      await DBHelper().insertDesignWithPublic(filePath, isPublic ? 1 : 0);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isPublic ? "Saved & Posted to Community!" : "Saved Locally Only!",
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Local Save Error: $e")));
    }
  }

  // ✅✅ SAVE DIALOG (CORRECT LOGIC)
  void showSaveDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setMyState) {
            return AlertDialog(
              title: const Text("Save Design"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Post this to community?"),
                  CheckboxListTile(
                    title: const Text("Post to Community"),
                    value: isPublic,
                    onChanged: (value) {
                      setMyState(() => isPublic = value ?? false);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () async {
                    await saveLocal(isPublic);

                    Navigator.pop(context); // ✅ close dialog
                    Navigator.pop(context, true); // ✅ refresh home
                  },
                  child: const Text(
                    "Save",
                    style: TextStyle(
                      color: Color(0xFF1C4B1A),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ✅✅ UI (SAME AS BEFORE)
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFECEFEA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1C4B1A),
        title: const Text(
          "Generated Result",
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Center(
        child:
            _isLoading
                ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    CircularProgressIndicator(color: Color(0xFF1C4B1A)),
                    SizedBox(height: 10),
                    Text("Generating..."),
                  ],
                )
                : generatedImage == null
                ? const Text("Error generating image!")
                : Column(
                  children: [
                    const SizedBox(height: 20),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.memory(
                        generatedImage!,
                        height: 350,
                        width: 350,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 20),

                    ElevatedButton.icon(
                      onPressed: showSaveDialog,
                      icon: const Icon(Icons.save, color: Colors.white),
                      label: const Text(
                        "Save Design",
                        style: TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1C4B1A),
                      ),
                    ),

                    const SizedBox(height: 12),

                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SavedDesignsScreen(),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.photo_library,
                        color: Colors.white,
                      ),
                      label: const Text(
                        "Saved Designs",
                        style: TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1C4B1A),
                      ),
                    ),

                    const SizedBox(height: 12),

                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) => BudgetEstimatorScreen(
                                  roomType: "Bedroom",
                                  style: "Modern",
                                  generatedImage: generatedImage,
                                ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.money, color: Colors.white),
                      label: const Text(
                        "Estimated Budget",
                        style: TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 72, 124, 71),
                      ),
                    ),
                  ],
                ),
      ),
    );
  }
}
