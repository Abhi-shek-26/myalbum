import 'photo_model.dart';

class Album {
  final String id;
  final String title;
  final List<Photo> photos;

  Album({required this.id, required this.title, required this.photos, required imageUrl});

  factory Album.fromMap(Map<String, dynamic> map, String id) {
    final photoList = (map['photos'] as List<dynamic>? ?? [])
        .map((p) => Photo.fromMap(p as Map<String, dynamic>, p['id'] ?? ''))
        .toList();
    return Album(
      id: id,
      title: map['title'] ?? 'My Album',
      photos: photoList, imageUrl: 'imageurl',
    );
  }

  Map<String, dynamic> toMap() => {
    'title': title,
    'photos': photos.map((p) => p.toMap()).toList(),
  };

  int get photoCount => photos.length;
}
