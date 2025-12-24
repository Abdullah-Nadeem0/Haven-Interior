import 'dart:io' show File;
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:testtt/save_design.dart';

class GenerateImageScreen extends StatefulWidget {
  final File? selectedImage; // for mobile
  final Uint8List? webImage; // for web

  const GenerateImageScreen({super.key, this.selectedImage, this.webImage});

  @override
  State<GenerateImageScreen> createState() => _GenerateImageScreenState();
}

class _GenerateImageScreenState extends State<GenerateImageScreen> {
  File? _currentImage; // for mobile
  Uint8List? _webImage; // for web

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      _webImage = widget.webImage;
    } else {
      _currentImage = widget.selectedImage;
    }
  }

  /// ✅ Image picker
  Future<void> _retryPickImage() async {
    final picker = ImagePicker();

    // Ask source
    final source = await showDialog<ImageSource>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text("Choose Image Source"),
            content: const Text(
              "Pick an image from gallery or capture using camera",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, ImageSource.camera),
                child: const Text("Camera"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, ImageSource.gallery),
                child: const Text("Gallery"),
              ),
            ],
          ),
    );

    if (source != null) {
      try {
        final pickedFile = await picker.pickImage(source: source);

        if (pickedFile != null) {
          if (kIsWeb) {
            // web case
            final bytes = await pickedFile.readAsBytes();
            setState(() {
              _webImage = bytes;
            });
          } else {
            // mobile case
            setState(() {
              _currentImage = File(pickedFile.path);
            });
          }
        }
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error picking image: $e")));
      }
    }
  }

  void _generateImage() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Generate button clicked")));

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SavedDesignsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar with back button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.black,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),
            ),

            // ✅ Image preview (different for web vs mobile)
            Expanded(
              flex: 4,
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.grey.shade200,
                  image:
                      (_webImage != null)
                          ? DecorationImage(
                            image: MemoryImage(_webImage!),
                            fit: BoxFit.cover,
                          )
                          : (_currentImage != null
                              ? DecorationImage(
                                image: FileImage(_currentImage!),
                                fit: BoxFit.cover,
                              )
                              : null),
                ),
                child:
                    (_webImage == null && _currentImage == null)
                        ? const Center(child: Text("No Image Selected"))
                        : null,
              ),
            ),

            const SizedBox(height: 20),

            // Text description
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                height: 120,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: const TextField(
                  maxLines: null,
                  expands: true,
                  decoration: InputDecoration.collapsed(
                    hintText: 'Text Description',
                    hintStyle: TextStyle(color: Colors.grey),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Back"),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _retryPickImage,
                      child: const Text("Pick Image"),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _generateImage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1B4332),
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Color(0xFF1B4332)),
                      ),
                      child: const Text("Generate"),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
