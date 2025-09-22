import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:path/path.dart' as path;

class MemoriesService {
  final String uid = FirebaseAuth.instance.currentUser!.uid;
  late Directory _userDir;
  late File _metadataFile;
  late Directory _publicDir;

  Future<void> _init() async {
    final appDir = await getApplicationDocumentsDirectory();
    _userDir = Directory('${appDir.path}/memories/$uid');

    if (!(await _userDir.exists())) {
      await _userDir.create(recursive: true);
    }

    _metadataFile = File('${_userDir.path}/memories.json');
    if (!(await _metadataFile.exists())) {
      await _metadataFile.writeAsString(jsonEncode([]));
    }

    // Public folder to view in gallery
    if (Platform.isAndroid) {
      final publicDirPath = '/storage/emulated/0/Pictures/Memories/$uid';
      _publicDir = Directory(publicDirPath);
      if (!(await _publicDir.exists())) {
        await _publicDir.create(recursive: true);
      }
    }
  }

  Future<List<Map<String, dynamic>>> getMemories() async {
    await _init();
    final data = await _metadataFile.readAsString();
    final List<dynamic> jsonList = jsonDecode(data);
    return jsonList.cast<Map<String, dynamic>>();
  }

  Future<void> addMemory({
    required String title,
    required String notes,
    File? imageFile,
  }) async {
    await _init();
    String localPath = '';
    String publicPath = '';

    if (imageFile != null) {
      // Save in app private folder
      final newFile = File(
          '${_userDir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg');
      await imageFile.copy(newFile.path);
      localPath = newFile.path;

      // Copy to public folder
      if (Platform.isAndroid) {
        final publicFile = File(path.join(
            _publicDir.path, path.basename(newFile.path))); // same name
        await imageFile.copy(publicFile.path);
        publicPath = publicFile.path;
      }
    }

    final newMemory = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'title': title,
      'notes': notes,
      'imagePath': localPath,
      'publicImagePath': publicPath,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };

    final memories = await getMemories();
    memories.insert(0, newMemory); // newest first
    await _metadataFile.writeAsString(jsonEncode(memories));
  }

  Future<void> deleteMemory(String id) async {
    await _init();
    final memories = await getMemories();
    final updated = memories.where((m) => m['id'] != id).toList();

    // delete image files if exist
    try {
      final memory = memories.firstWhere((m) => m['id'] == id);
      if (memory['imagePath'] != null &&
          memory['imagePath'].toString().isNotEmpty) {
        final file = File(memory['imagePath']);
        if (await file.exists()) await file.delete();
      }
      if (memory['publicImagePath'] != null &&
          memory['publicImagePath'].toString().isNotEmpty) {
        final file = File(memory['publicImagePath']);
        if (await file.exists()) await file.delete();
      }
    } catch (_) {}

    await _metadataFile.writeAsString(jsonEncode(updated));
  }
}