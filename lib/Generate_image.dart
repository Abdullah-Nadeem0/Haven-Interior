import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'resultscreen.dart';

class GenerateImageScreen extends StatefulWidget {
  final File? selectedImage;
  final Uint8List? webImage;

  const GenerateImageScreen({super.key, this.selectedImage, this.webImage});

  @override
  State<GenerateImageScreen> createState() => _GenerateImageScreenState();
}

class _GenerateImageScreenState extends State<GenerateImageScreen> {
  String? selectedStyle;
  final TextEditingController _preferenceController = TextEditingController();

  final String apiUrl =
      "https://bessie-microminiature-repellently.ngrok-free.dev/generate";

  Future<Uint8List?> _generateDesignAndReturnImage() async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse(apiUrl));

      if (kIsWeb && widget.webImage != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'image',
            widget.webImage!,
            filename: 'upload.png',
          ),
        );
      } else if (widget.selectedImage != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'image',
            widget.selectedImage!.path,
          ),
        );
      }

      request.fields['prompt'] =
          "Style: $selectedStyle, Preferences: ${_preferenceController.text}";

      var response = await request.send();
      var responseBody = await response.stream.bytesToString();

      final data = json.decode(responseBody);
      return base64Decode(data['image']);
    } catch (e) {
      return null;
    }
  }

  void _goToResultScreen() {
    if ((widget.selectedImage == null && widget.webImage == null) ||
        selectedStyle == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Image & style dono select karo!")),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => Resultscreen(startGeneration: _generateDesignAndReturnImage),
      ),
    );
  }

  @override
  void dispose() {
    _preferenceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: const Text(
          'Generated Design',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1C4B1A),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/images/1wall.png', fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.3)),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text(
                      'Your Uploaded Image',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1C4B1A),
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (widget.selectedImage != null || widget.webImage != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child:
                            kIsWeb
                                ? Image.memory(
                                  widget.webImage!,
                                  height: 200,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                )
                                : Image.file(
                                  widget.selectedImage!,
                                  height: 200,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                      ),

                    const SizedBox(height: 25),

                    DropdownButtonFormField<String>(
                      value: selectedStyle,
                      decoration: InputDecoration(
                        labelText: "Select Room Style",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: "Modern",
                          child: Text("Modern"),
                        ),
                        DropdownMenuItem(
                          value: "Minimalist",
                          child: Text("Minimalist"),
                        ),
                        DropdownMenuItem(
                          value: "Classic",
                          child: Text("Classic"),
                        ),
                        DropdownMenuItem(
                          value: "Bohemian",
                          child: Text("Bohemian"),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          selectedStyle = value;
                        });
                      },
                    ),

                    const SizedBox(height: 20),

                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _preferenceController,
                            decoration: InputDecoration(
                              labelText: "Enter preferences",
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            maxLines: 2,
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                    ),

                    const SizedBox(height: 25),

                    ElevatedButton(
                      onPressed: _goToResultScreen,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1C4B1A),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "Generate Design",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
