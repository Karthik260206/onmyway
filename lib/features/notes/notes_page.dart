import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'notes_service.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();
  final NotesService _notesService = NotesService();

  Future<void> _addNote() async {
    if (_titleController.text.isEmpty || _bodyController.text.isEmpty) return;

    await _notesService.addNote(
      _titleController.text.trim(),
      _bodyController.text.trim(),
    );

    _titleController.clear();
    _bodyController.clear();
  }

  Future<void> _deleteNote(String id) async {
    await _notesService.deleteNote(id);
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Stack(
        children: [
          // Fullscreen Background Image
          SizedBox(
            height: screenHeight,
            width: double.infinity,
            child: Image.asset(
              'assets/images/bg2.jpg',
              fit: BoxFit.cover,
            ),
          ),

          // Overlay content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Your Notes",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1C1C1C),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Add Note Form
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F7FA).withOpacity(0.85),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        TextField(
                          controller: _titleController,
                          decoration: const InputDecoration(
                            labelText: "Title",
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _bodyController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: "Body",
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _addNote,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00A6FB),
                            minimumSize: const Size.fromHeight(48),
                          ),
                          child: const Text("Add Note"),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Notes List
                  StreamBuilder<List<Map<String, dynamic>>>(
                    stream: _notesService.getNotes(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Center(
                          child: Text("Error loading notes"),
                        );
                      }
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final notes = snapshot.data ?? [];

                      if (notes.isEmpty) {
                        return const Center(
                          child: Text(
                            "No notes added yet",
                            style: TextStyle(color: Color(0xFF6B7280)),
                          ),
                        );
                      }

                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: notes.length,
                        itemBuilder: (context, index) {
                          final note = notes[index];
                          final timestamp = note['timestamp'] != null
                              ? (note['timestamp'] as Timestamp).toDate()
                              : DateTime.now();

                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            color: const Color(0xFFF5F7FA).withOpacity(0.85),
                            child: ListTile(
                              title: Text(
                                note['title'],
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1C1C1C)),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text(
                                    note['body'],
                                    style: const TextStyle(
                                        color: Color(0xFF6B7280)),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    DateFormat.yMMMd().add_jm().format(timestamp),
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF6B7280)),
                                  ),
                                ],
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _deleteNote(note['id']),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

}
