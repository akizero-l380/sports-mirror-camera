import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'dart:io';
import 'overlay_screen.dart';

class CompareScreen extends StatefulWidget {
  final String videoPath1;
  final String videoPath2;

  const CompareScreen({
    super.key,
    required this.videoPath1,
    required this.videoPath2,
  });

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  late VideoPlayerController _controller1;
  late VideoPlayerController _controller2;
  bool _isInitialized = false;
  
  double _startTime1 = 0.0;
  double _endTime1 = 0.0;
  double _startTime2 = 0.0;
  double _endTime2 = 0.0;
  
  double _playbackSpeed1 = 1.0;
  double _playbackSpeed2 = 1.0;

  @override
  void initState() {
    super.initState();
    _initializeVideos();
  }

  Future<void> _initializeVideos() async {
    _controller1 = VideoPlayerController.file(File(widget.videoPath1));
    _controller2 = VideoPlayerController.file(File(widget.videoPath2));
    
    await Future.wait([
      _controller1.initialize(),
      _controller2.initialize(),
    ]);

    setState(() {
      _isInitialized = true;
      _endTime1 = _controller1.value.duration.inMilliseconds.toDouble();
      _endTime2 = _controller2.value.duration.inMilliseconds.toDouble();
    });
  }

  void _playVideo1() {
    _controller1.seekTo(Duration(milliseconds: _startTime1.toInt()));
    _controller1.setPlaybackSpeed(_playbackSpeed1);
    _controller1.play();
  }

  void _playVideo2() {
    _controller2.seekTo(Duration(milliseconds: _startTime2.toInt()));
    _controller2.setPlaybackSpeed(_playbackSpeed2);
    _controller2.play();
  }

  @override
  void dispose() {
    _controller1.dispose();
    _controller2.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('2動画比較'),
        actions: [
          IconButton(
            icon: const Icon(Icons.layers),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => OverlayScreen(
                    videoPath1: widget.videoPath1,
                    videoPath2: widget.videoPath2,
                  ),
                ),
              );
            },
            tooltip: 'オーバーレイモード',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 動画1
            _buildVideoSection(
              controller: _controller1,
              title: '動画1',
              startTime: _startTime1,
              endTime: _endTime1,
              playbackSpeed: _playbackSpeed1,
              onStartTimeChanged: (value) => setState(() => _startTime1 = value),
              onEndTimeChanged: (value) => setState(() => _endTime1 = value),
              onSpeedChanged: (value) {
                setState(() => _playbackSpeed1 = value);
                _controller1.setPlaybackSpeed(value);
              },
              onPlay: _playVideo1,
              onPause: () => _controller1.pause(),
            ),
            const Divider(height: 30, thickness: 2),
            // 動画2
            _buildVideoSection(
              controller: _controller2,
              title: '動画2',
              startTime: _startTime2,
              endTime: _endTime2,
              playbackSpeed: _playbackSpeed2,
              onStartTimeChanged: (value) => setState(() => _startTime2 = value),
              onEndTimeChanged: (value) => setState(() => _endTime2 = value),
              onSpeedChanged: (value) {
                setState(() => _playbackSpeed2 = value);
                _controller2.setPlaybackSpeed(value);
              },
              onPlay: _playVideo2,
              onPause: () => _controller2.pause(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoSection({
    required VideoPlayerController controller,
    required String title,
    required double startTime,
    required double endTime,
    required double playbackSpeed,
    required Function(double) onStartTimeChanged,
    required Function(double) onEndTimeChanged,
    required Function(double) onSpeedChanged,
    required VoidCallback onPlay,
    required VoidCallback onPause,
  }) {
    final duration = controller.value.duration.inMilliseconds.toDouble();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          AspectRatio(
            aspectRatio: controller.value.aspectRatio,
            child: VideoPlayer(controller),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: Icon(controller.value.isPlaying ? Icons.pause : Icons.play_arrow),
                onPressed: controller.value.isPlaying ? onPause : onPlay,
              ),
            ],
          ),
          Text('再生速度: ${playbackSpeed.toStringAsFixed(2)}x'),
          Slider(
            value: playbackSpeed,
            min: 0.25,
            max: 4.0,
            divisions: 15,
            onChanged: onSpeedChanged,
          ),
          const SizedBox(height: 10),
          const Text('再生範囲'),
          RangeSlider(
            values: RangeValues(startTime, endTime),
            min: 0,
            max: duration,
            onChanged: (values) {
              onStartTimeChanged(values.start);
              onEndTimeChanged(values.end);
            },
          ),
          Text(
            '${(startTime / 1000).toStringAsFixed(1)}s - ${(endTime / 1000).toStringAsFixed(1)}s',
          ),
        ],
      ),
    );
  }
}
