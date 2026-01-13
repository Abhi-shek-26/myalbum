import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:myalbum/model/album_model.dart';
import 'package:myalbum/model/photo_model.dart';
import '../model/album_model.dart';
import '../model/photo_model.dart';

class AlbumProvider extends ChangeNotifier {
  List<Album> albums = [];
  List<Photo> uploadedPhotos = []; // staging area
  bool isUploading = false;

  final ImagePicker _picker = ImagePicker();

  // Fetch albums
  Future<void> fetchAlbums() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('albums')
          .orderBy('timestamp', descending: true)
          .get();

      albums = snapshot.docs.map((doc) {
        final photos = (doc['photos'] as List<dynamic>?)
            ?.map((p) => Photo.fromMap(p, p['id'] ?? ''))
            .toList() ??
            [];
        final cover = photos.isNotEmpty ? photos[0].imageUrl : '';
        return Album(
          id: doc.id,
          title: doc['title'] ?? 'My Album',
          photos: photos,
          imageUrl: cover,
        );
      }).toList();

      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching albums: $e');
    }
  }

  // Fetch uploaded images
  Future<void> fetchUploadedPhotos() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('uploads')
          .orderBy('timestamp', descending: true)
          .get();

      uploadedPhotos = snapshot.docs
          .map((doc) => Photo(id: doc.id, imageUrl: doc['imageUrl'] ?? ''))
          .toList();

      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching uploaded photos: $e');
    }
  }

  // Pick & upload to staging area
  Future<void> pickAndUpload(BuildContext context) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: Icon(Icons.photo_library),
            title: Text('Gallery'),
            onTap: () => Navigator.pop(context, ImageSource.gallery),
          ),
          ListTile(
            leading: Icon(Icons.camera_alt),
            title: Text('Camera'),
            onTap: () => Navigator.pop(context, ImageSource.camera),
          ),
        ],
      ),
    );

    if (source == null) return;

    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile == null) return;

    isUploading = true;
    notifyListeners();

    try {
      final cloudinaryUrl =
          'https://api.cloudinary.com/v1_1/drwf8he5t/image/upload';
      final uploadPreset = 'ml_default';

      final request = http.MultipartRequest('POST', Uri.parse(cloudinaryUrl));
      request.files
          .add(await http.MultipartFile.fromPath('file', pickedFile.path));
      request.fields['upload_preset'] = uploadPreset;

      final response = await request.send();
      final resBody = await response.stream.bytesToString();
      final data = json.decode(resBody);

      final imageUrl = data['secure_url'] ?? '';
      if (imageUrl.isEmpty) return;

      final docRef =
      await FirebaseFirestore.instance.collection('uploads').add({
        'imageUrl': imageUrl,
        'timestamp': FieldValue.serverTimestamp(),
      });

      uploadedPhotos.insert(0, Photo(id: docRef.id, imageUrl: imageUrl));
      notifyListeners();
    } catch (e) {
      debugPrint('Upload error: $e');
    } finally {
      isUploading = false;
      notifyListeners();
    }
  }

  // Create album from selected photos
  Future<void> createAlbum(String title, List<Photo> selectedPhotos) async {
    try {
      final docRef = await FirebaseFirestore.instance.collection('albums').add({
        'title': title,
        'photos': selectedPhotos.map((p) => p.toMap()).toList(),
        'timestamp': FieldValue.serverTimestamp(),
      });

      final cover = selectedPhotos.isNotEmpty ? selectedPhotos[0].imageUrl : '';
      albums.insert(
          0, Album(id: docRef.id, title: title, photos: selectedPhotos, imageUrl: cover));

      // Remove from staging
      uploadedPhotos.removeWhere((p) => selectedPhotos.contains(p));
      notifyListeners();
    } catch (e) {
      debugPrint('Error creating album: $e');
    }
  }

  Future<DocumentReference> createAlbumInFirestore(Album album) async {
    final docRef = await FirebaseFirestore.instance.collection('albums').add({
      'title': album.title,
      'photos': album.photos.map((p) => p.toMap()).toList(),
      'timestamp': FieldValue.serverTimestamp(),
    });
    return docRef;
  }
}
