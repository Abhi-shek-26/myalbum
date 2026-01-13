import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:myalbum/model/album_model.dart';
import 'package:myalbum/model/photo_model.dart';

class AlbumProvider extends ChangeNotifier {
  List<Album> albums = [];
  bool isUploading = false;

  final picker = ImagePicker();

  // Fetch albums from Firestore
  Future<void> fetchAlbums() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('albums')
        .orderBy('timestamp', descending: true)
        .get();

    albums = snapshot.docs.map((doc) {
      final photosData = doc['photos'] as List<dynamic>? ?? [];
      final photos = photosData.map((p) => Photo.fromMap(p as Map<String, dynamic>, p['id'] ?? '')).toList();

      return Album(
        id: doc.id,
        title: doc['title'] ?? 'My Photo',
        photos: photos, imageUrl: 'imageurl',
      );
    }).toList();


    notifyListeners();
  }

  // Pick image, upload to Cloudinary, and store in Firestore
  Future<void> pickAndUploadImage(BuildContext context) async {
    // 1️⃣ Ask user to choose image source
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: const Text('Gallery'),
            onTap: () => Navigator.pop(context, ImageSource.gallery),
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt),
            title: const Text('Camera'),
            onTap: () => Navigator.pop(context, ImageSource.camera),
          ),
        ],
      ),
    );

    if (source == null) return;

    // 2️⃣ Pick image
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile == null) return;

    isUploading = true;
    notifyListeners();

    try {
      // 3️⃣ Upload to Cloudinary
      final cloudinaryUrl = 'https://api.cloudinary.com/v1_1/drwf8he5t/image/upload';
      final uploadPreset = 'ml_default';

      final request = http.MultipartRequest('POST', Uri.parse(cloudinaryUrl));
      request.files.add(await http.MultipartFile.fromPath('file', pickedFile.path));
      request.fields['upload_preset'] = uploadPreset;

      final response = await request.send();
      final resBody = await response.stream.bytesToString();
      final data = json.decode(resBody);

      if (response.statusCode == 200) {
        final imageUrl = data['secure_url'];

        // 4️⃣ Save to Firestore
        final docRef = await FirebaseFirestore.instance.collection('albums').add({
          'title': 'My Photo',
          'photos': [
            {'id': '', 'imageUrl': imageUrl} // empty id, Firestore doc ID will be album ID
          ],
          'timestamp': FieldValue.serverTimestamp(),
        });

        // 5️⃣ Add to local list
        albums.insert(
          0,
          Album(
            id: docRef.id,
            title: 'My Photo',
            photos: [Photo(id: docRef.id, imageUrl: imageUrl)], imageUrl: 'iamgeurl',
          ),
        );

        notifyListeners();
      } else {
        debugPrint('Cloudinary upload failed: $resBody');
      }
    } catch (e) {
      debugPrint('Upload error: $e');
    } finally {
      isUploading = false;
      notifyListeners();
    }
  }

}
