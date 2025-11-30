import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:ffmpeg_kit_flutter/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter/return_code.dart';

class PreviewScreen extends StatefulWidget {
  final String videoPath;

  const PreviewScreen({super.key, required this.videoPath});

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;
  double _startTime = 0.0;
  double _endTime = 0.0;
  double _playbackSpeed = 1.0;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    _controller = VideoPlayerController.file(File(widget.videoPath));
    await _controller.initialize();
    setState(() {
      _isInitialized = true;
      _endTime = _controller.value.duration.inMilliseconds.toDouble();
    });
    _controller.setPlaybackSpeed(_playbackSpeed);
  }

  Future<void> _exportClip() async {
    final directory = await getApplicationDocumentsDirectory();
    final outputDir = '${directory.path}/videos';
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final outputPath = '$outputDir/clip_$timestamp.mp4';

    final startSeconds = _startTime / 1000;
    final duration = (_endTime - _startTime) / 1000;

    final command = '-i "${widget.videoPath}" -ss $startSeconds -t $duration -c copy "$outputPath"';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 20),
            Text('クリップを書き出し中...'),
          ],
        ),
      ),
    );

    await FFmpegKit.execute(command).then((session) async {
      final returnCode = await session.getReturnCode();
      Navigator.pop(context);

      if (ReturnCode.isSuccess(returnCode)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('クリップを保存しました')),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('エラーが発生しました')),
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final duration = _controller.value.duration.inMilliseconds.toDouble();

    return Scaffold(
      appBar: AppBar(
        title: const Text('プレビュー'),
        actions: [
          IconButton(
            icon: const Icon(Icons.content_cut),
            onPressed: _exportClip,
            tooltip: 'クリップを書き出し',
          ),
        ],
      ),
      body: Column(
        children: [
          AspectRatio(
            aspectRatio: _controller.value.aspectRatio,
            child: VideoPlayer(_controller),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: Icon(_controller.value.isPlaying ? Icons.pause : Icons.play_arrow),
                onPressed: () {
                  setState(() {
                    _controller.value.isPlaying ? _controller.pause() : _controller.play();
                  });
                },
              ),
              IconButton(
                icon: const Icon(Icons.stop),
                onPressed: () {
                  _controller.pause();
                  _controller.seekTo(Duration(milliseconds: _startTime.toInt()));
                },
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text('再生速度: ${_playbackSpeed.toStringAsFixed(2)}x'),
                Slider(
                  value: _playbackSpeed,
                  min: 0.25,
                  max: 4.0,
                  divisions: 15,
                  label: '${_playbackSpeed.toStringAsFixed(2)}x',
                  onChanged: (value) {
                    setState(() {
                      _playbackSpeed = value;
                      _controller.setPlaybackSpeed(value);
                    });
                  },
                ),
                const SizedBox(height: 20),
                const Text('クリップ範囲'),
                RangeSlider(
                  values: RangeValues(_startTime, _endTime),
                  min: 0,
                  max: duration,
                  onChanged: (values) {
                    setState(() {
                      _startTime = values.start;
                      _endTime = values.end;
                    });
                  },
                ),
                Text(
                  '開始: ${(_startTime / 1000).toStringAsFixed(1)}s - 終了: ${(_endTime / 1000).toStringAsFixed(1)}s',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
