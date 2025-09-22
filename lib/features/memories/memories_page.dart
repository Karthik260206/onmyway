import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'memories_service.dart';

class MemoriesPage extends StatefulWidget {
  const MemoriesPage({super.key});

  @override
  State<MemoriesPage> createState() => _MemoriesPageState();
}

class _MemoriesPageState extends State<MemoriesPage> {
  final MemoriesService _service = MemoriesService();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  File? _selectedImage;
  bool _isUploading = false;
  List<Map<String, dynamic>> _memories = [];

  @override
  void initState() {
    super.initState();
    _loadMemories();
  }

  Future<void> _loadMemories() async {
    final data = await _service.getMemories();
    setState(() {
      _memories = data;
    });
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile =
    await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  void _clearInputs() {
    _titleController.clear();
    _notesController.clear();
    setState(() {
      _selectedImage = null;
    });
  }

  Future<void> _addMemory() async {
    if (_titleController.text.isEmpty && _notesController.text.isEmpty) return;

    setState(() {
      _isUploading = true;
    });

    await _service.addMemory(
      title: _titleController.text.trim(),
      notes: _notesController.text.trim(),
      imageFile: _selectedImage,
    );

    _clearInputs();
    await _loadMemories();

    setState(() {
      _isUploading = false;
    });
  }

  Future<void> _deleteMemory(String id) async {
    await _service.deleteMemory(id);
    await _loadMemories();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SizedBox.expand(
            child: Image.asset('assets/images/bg2.jpg', fit: BoxFit.cover),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  const Text("My Memories",
                      style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                  const SizedBox(height: 16),

                  // Add Memory Form
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        TextField(
                          controller: _titleController,
                          decoration: const InputDecoration(
                              labelText: "Title",
                              border: OutlineInputBorder()),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _notesController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                              labelText: "Notes",
                              border: OutlineInputBorder()),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            ElevatedButton.icon(
                              onPressed: _pickImage,
                              icon: const Icon(Icons.image),
                              label: const Text("Pick Image"),
                            ),
                            const SizedBox(width: 12),
                            _selectedImage != null
                                ? Image.file(_selectedImage!,
                                width: 60, height: 60, fit: BoxFit.cover)
                                : const SizedBox(),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _isUploading ? null : _addMemory,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00A6FB),
                            minimumSize: const Size.fromHeight(48),
                          ),
                          child: _isUploading
                              ? const CircularProgressIndicator(
                              color: Colors.white)
                              : const Text("Add Memory"),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Memories List
                  ..._memories.map((memory) {
                    return Container(
                      margin: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.85),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Stack(
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(16),
                                    topRight: Radius.circular(16)),
                                child: memory['publicImagePath'] != ''
                                    ? Image.file(
                                  File(memory['publicImagePath']),
                                  width: double.infinity,
                                  height: 200,
                                  fit: BoxFit.contain,
                                )
                                    : Container(
                                  width: double.infinity,
                                  height: 200,
                                  color: Colors.grey[300],
                                  child: const Icon(
                                    Icons.image,
                                    size: 80,
                                    color: Colors.white54,
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 8,
                                right: 8,
                                child: CircleAvatar(
                                  backgroundColor: Colors.red,
                                  child: IconButton(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.white),
                                    onPressed: () =>
                                        _deleteMemory(memory['id']),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(memory['title'] ?? '',
                                    style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                Text(memory['notes'] ?? '',
                                    style: const TextStyle(fontSize: 16)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}