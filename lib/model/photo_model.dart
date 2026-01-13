class Photo {
  final String id;
  final String imageUrl;

  Photo({required this.id, required this.imageUrl});

  factory Photo.fromMap(Map<String, dynamic> map, String id) {
    return Photo(
      id: id,
      imageUrl: map['imageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() => {'imageUrl': imageUrl};
}

