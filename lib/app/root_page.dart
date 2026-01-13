import 'package:flutter/material.dart';
import 'package:myalbum/app/album_card.dart';
import 'package:myalbum/app/provider/album_provider.dart';
import 'package:myalbum/app/upload_page.dart';
import 'package:provider/provider.dart';


class RootPage extends StatefulWidget {
  const RootPage({super.key});

  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<AlbumProvider>();
      provider.fetchAlbums();
      provider.fetchUploadedPhotos();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AlbumProvider>(
      builder: (context, provider, _) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          title: const Text('Photo App',
          style: TextStyle(
            color: Colors.white70
          ),),
          bottom: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'My Albums',),
              Tab(text: 'My Uploads'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            // Albums tab
            Stack(
              children: [
                provider.albums.isEmpty
                    ? const Center(
                    child: Text(
                      "No albums yet",
                      style: TextStyle(color: Colors.white),
                    ))
                    : Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: GridView.builder(
                    itemCount: provider.albums.length,
                    gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.8,
                    ),
                    itemBuilder: (context, index) {
                      return AlbumCard(album: provider.albums[index]);
                    },
                  ),
                ),
                Positioned(
                  bottom: 25,
                  right: 25,
                  child: FloatingActionButton(
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const UploadedImagesPage())),
                    child: const Icon(Icons.add),
                  ),
                ),
              ],
            ),

            // Uploads tab
            Stack(
              children: [
                provider.uploadedPhotos.isEmpty
                    ? const Center(
                    child: Text(
                      "No uploads yet",
                      style: TextStyle(color: Colors.white),
                    ))
                    : GridView.builder(
                  padding: const EdgeInsets.all(10),
                  gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 5,
                    crossAxisSpacing: 5,
                  ),
                  itemCount: provider.uploadedPhotos.length,
                  itemBuilder: (context, index) {
                    final photo = provider.uploadedPhotos[index];
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        photo.imageUrl,
                        fit: BoxFit.cover,
                      ),
                    );
                  },
                ),
                Positioned(
                  bottom: 25,
                  right: 25,
                  child: FloatingActionButton(
                    onPressed: () => provider.pickAndUpload(context),
                    child: provider.isUploading
                        ? const CircularProgressIndicator(
                      color: Colors.white,
                    )
                        : const Icon(Icons.add),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
