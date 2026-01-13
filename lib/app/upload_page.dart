import 'package:flutter/material.dart';
import 'package:myalbum/app/provider/album_provider.dart';
import 'package:provider/provider.dart';
import '../model/photo_model.dart';
import '../model/album_model.dart';

class UploadedImagesPage extends StatefulWidget {
  const UploadedImagesPage({super.key});

  @override
  State<UploadedImagesPage> createState() => _UploadedImagesPageState();
}

class _UploadedImagesPageState extends State<UploadedImagesPage> {
  final List<Photo> selectedPhotos = [];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AlbumProvider>();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Uploaded Images'),
        actions: [
          if (selectedPhotos.isNotEmpty)
            TextButton(
              onPressed: () async {
                final albumNameController = TextEditingController();
                final albumName = await showDialog<String>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text("Enter Album Name"),
                    content: TextField(
                      controller: albumNameController,
                      decoration: const InputDecoration(hintText: "Album name"),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, null),
                        child: const Text("Cancel"),
                      ),
                      TextButton(
                        onPressed: () =>
                            Navigator.pop(context, albumNameController.text.trim()),
                        child: const Text("Create"),
                      ),
                    ],
                  ),
                );

                if (albumName == null || albumName.isEmpty) return;

                await provider.createAlbum(albumName, List.from(selectedPhotos));

                selectedPhotos.clear();
                setState(() {});

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Album "$albumName" created!')),
                );
              },
              child: const Text(
                'Create Album',
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: provider.uploadedPhotos.isEmpty
          ? const Center(child: Text("No uploads yet"))
          : GridView.builder(
        padding: const EdgeInsets.all(10),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 5,
          mainAxisSpacing: 5,
        ),
        itemCount: provider.uploadedPhotos.length,
        itemBuilder: (context, index) {
          final photo = provider.uploadedPhotos[index];
          final isSelected = selectedPhotos.contains(photo);

          return GestureDetector(
            onTap: () {
              setState(() {
                if (isSelected) {
                  selectedPhotos.remove(photo);
                } else {
                  selectedPhotos.add(
                    Photo(id: photo.id, imageUrl: photo.imageUrl),
                  );
                }
              });
            },
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    photo.imageUrl,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                    errorBuilder: (_, __, ___) =>
                        Container(color: Colors.grey.shade300, child: const Icon(Icons.broken_image)),
                  ),
                ),
                if (isSelected)
                  Positioned(
                    top: 5,
                    right: 5,
                    child: Icon(Icons.check_circle, color: Colors.orange.shade400),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
