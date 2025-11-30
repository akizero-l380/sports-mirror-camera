import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'camera_screen.dart';
import 'preview_screen.dart';
import 'compare_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<String> _videoFiles = [];

  @override
  void initState() {
    super.initState();
    _loadVideoFiles();
  }

  Future<void> _loadVideoFiles() async {
    final directory = await getApplicationDocumentsDirectory();
    final videoDir = Directory('${directory.path}/videos');
    
    if (!await videoDir.exists()) {
      await videoDir.create(recursive: true);
    }

    final files = videoDir.listSync()
        .where((item) => item.path.endsWith('.mp4'))
        .map((item) => item.path)
        .toList();

    setState(() {
      _videoFiles = files;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('動画エディター'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                ElevatedButton.icon(
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const CameraScreen()),
                    );
                    _loadVideoFiles();
                  },
                  icon: const Icon(Icons.videocam),
                  label: const Text('動画を撮影'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: _videoFiles.length >= 2
                      ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CompareScreen(
                                videoPath1: _videoFiles[0],
                                videoPath2: _videoFiles[1],
                              ),
                            ),
                          );
                        }
                      : null,
                  icon: const Icon(Icons.compare),
                  label: const Text('2動画を比較'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: _videoFiles.isEmpty
                ? const Center(child: Text('動画がありません'))
                : ListView.builder(
                    itemCount: _videoFiles.length,
                    itemBuilder: (context, index) {
                      final file = File(_videoFiles[index]);
                      return ListTile(
                        leading: const Icon(Icons.video_file),
                        title: Text(file.uri.pathSegments.last),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PreviewScreen(
                                videoPath: _videoFiles[index],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
