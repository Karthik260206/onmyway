import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SafetyGuidePage extends StatefulWidget {
  const SafetyGuidePage({super.key});

  @override
  State<SafetyGuidePage> createState() => _SafetyGuidePageState();
}

class _SafetyGuidePageState extends State<SafetyGuidePage> {
  final TextEditingController _newChecklistController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String uid = FirebaseAuth.instance.currentUser!.uid;

  List<Map<String, String>> safetyDos = [
    {"title": "Keep your valuables safe", "description": "Use hotel safe or hidden pouches."},
    {"title": "Stay aware of surroundings", "description": "Avoid using phone in crowded areas."},
    {"title": "Use registered taxis", "description": "Always book through official apps."},
    {"title": "Share your location with trusted contacts", "description": "Helps friends/family know you're safe."},
    {"title": "Carry necessary documents", "description": "Keep ID, tickets, and emergency contacts handy."},
  ];

  List<Map<String, String>> safetyDonts = [
    {"title": "Don't accept drinks from strangers", "description": "Could be dangerous or spiked."},
    {"title": "Don't share hotel info publicly", "description": "Keep your location private."},
    {"title": "Don't wander alone at night", "description": "Stay in groups or well-lit areas."},
    {"title": "Don't flaunt expensive items", "description": "Avoid attracting unnecessary attention."},
    {"title": "Don't ignore local laws", "description": "Be aware of cultural norms and legal restrictions."},
  ];

  Stream<List<Map<String, dynamic>>> _getChecklist() {
    return _firestore.collection('users').doc(uid).snapshots().map((snapshot) {
      if (!snapshot.exists || snapshot.data()?['checklist'] == null) return [];
      return List<Map<String, dynamic>>.from(snapshot.data()!['checklist']);
    });
  }

  Future<void> _saveChecklist(List<Map<String, dynamic>> checklist) async {
    await _firestore.collection('users').doc(uid).set({'checklist': checklist}, SetOptions(merge: true));
  }

  void _addChecklistItem(List<Map<String, dynamic>> checklist) {
    if (_newChecklistController.text.trim().isEmpty) return;
    checklist.add({"text": _newChecklistController.text.trim(), "checked": false});
    _newChecklistController.clear();
    _saveChecklist(checklist);
  }

  void _toggleChecklist(List<Map<String, dynamic>> checklist, int index) {
    checklist[index]['checked'] = !checklist[index]['checked'];
    _saveChecklist(checklist);
  }

  void _deleteChecklistItem(List<Map<String, dynamic>> checklist, int index) {
    checklist.removeAt(index);
    _saveChecklist(checklist);
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Stack(
        children: [
          SizedBox(
            height: screenHeight,
            width: double.infinity,
            child: Image.asset('assets/images/bg2.jpg', fit: BoxFit.cover),
          ),
          SafeArea(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _getChecklist(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final checklist = snapshot.data!;
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      const Text(
                        "Safety Guide",
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 16),

                      // Checklist
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.85),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Customizable Checklist", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 12),
                            ...checklist.asMap().entries.map((entry) => Card(
                              color: Colors.white.withOpacity(0.9),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              child: ListTile(
                                leading: Checkbox(
                                  value: entry.value['checked'],
                                  onChanged: (val) => _toggleChecklist(checklist, entry.key),
                                ),
                                title: Text(entry.value['text']),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _deleteChecklistItem(checklist, entry.key),
                                ),
                              ),
                            )),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _newChecklistController,
                                    decoration: InputDecoration(
                                      hintText: "Add new item",
                                      filled: true,
                                      fillColor: Colors.white.withOpacity(0.9),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide.none,
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: () => _addChecklistItem(checklist),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF00A6FB),
                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  child: const Text("Add"),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Do's
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.85),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Do's", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            ...safetyDos.map((tip) => Card(
                              color: Colors.white.withOpacity(0.9),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              child: ExpansionTile(
                                leading: const Icon(Icons.check_circle, color: Colors.green),
                                title: Text(tip['title']!),
                                children: [Padding(padding: const EdgeInsets.all(12), child: Text(tip['description']!))],
                              ),
                            )),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Don'ts
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.85), // same as Do's
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Don'ts", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            ...safetyDonts.map((tip) => Card(
                              color: Colors.white.withOpacity(0.9),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              child: ExpansionTile(
                                leading: const Icon(Icons.cancel, color: Colors.red),
                                title: Text(tip['title']!),
                                children: [Padding(padding: const EdgeInsets.all(12), child: Text(tip['description']!))],
                              ),
                            )),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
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
