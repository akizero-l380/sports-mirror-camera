import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'dart:io';

enum BlendMode { alpha, overlay }

class OverlayScreen extends StatefulWidget {
  final String videoPath1;
  final String videoPath2;

  const OverlayScreen({
    super.key,
    required this.videoPath1,
    required this.videoPath2,
  });

  @override
  State<OverlayScreen> createState() => _OverlayScreenState();
}

class _OverlayScreenState extends State<OverlayScreen> {
  late VideoPlayerController _controller1;
  late VideoPlayerController _controller2;
  bool _isInitialized = false;
  
  double _startTime1 = 0.0;
  double _endTime1 = 0.0;
  double _startTime2 = 0.0;
  double _endTime2 = 0.0;
  
  double _playbackSpeed1 = 1.0;
  double _playbackSpeed2 = 1.0;
  
  double _opacity = 0.5;
  BlendMode _blendMode = BlendMode.alpha;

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

  void _playBoth() {
    _controller1.seekTo(Duration(milliseconds: _startTime1.toInt()));
    _controller2.seekTo(Duration(milliseconds: _startTime2.toInt()));
    _controller1.setPlaybackSpeed(_playbackSpeed1);
    _controller2.setPlaybackSpeed(_playbackSpeed2);
    _controller1.play();
    _controller2.play();
  }

  void _pauseBoth() {
    _controller1.pause();
    _controller2.pause();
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
        title: const Text('オーバーレイモード'),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // オーバーレイ表示
            AspectRatio(
              aspectRatio: _controller1.value.aspectRatio,
              child: Stack(
                children: [
                  VideoPlayer(_controller1),
                  Opacity(
                    opacity: _blendMode == BlendMode.alpha ? _opacity : 0.5,
                    child: VideoPlayer(_controller2),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // コントロール
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: Icon(
                    _controller1.value.isPlaying ? Icons.pause : Icons.play_arrow,
                  ),
                  onPressed: _controller1.value.isPlaying ? _pauseBoth : _playBoth,
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // ブレンドモード選択
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('ブレンドモード: '),
                      SegmentedButton<BlendMode>(
                        segments: const [
                          ButtonSegment(
                            value: BlendMode.alpha,
                            label: Text('アルファ'),
                          ),
                          ButtonSegment(
                            value: BlendMode.overlay,
                            label: Text('オーバーレイ'),
                          ),
                        ],
                        selected: {_blendMode},
                        onSelectionChanged: (Set<BlendMode> newSelection) {
                          setState(() {
                            _blendMode = newSelection.first;
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // 不透明度
                  if (_blendMode == BlendMode.alpha) ...[
                    Text('不透明度: ${_opacity.toStringAsFixed(2)}'),
                    Slider(
                      value: _opacity,
                      min: 0.0,
                      max: 1.0,
                      onChanged: (value) {
                        setState(() {
                          _opacity = value;
                        });
                      },
                    ),
                  ],
                  const Divider(),
                  // 動画1設定
                  const Text('動画1', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('速度: ${_playbackSpeed1.toStringAsFixed(2)}x'),
                  Slider(
                    value: _playbackSpeed1,
                    min: 0.25,
                    max: 4.0,
                    divisions: 15,
                    onChanged: (value) {
                      setState(() {
                        _playbackSpeed1 = value;
                        _controller1.setPlaybackSpeed(value);
                      });
                    },
                  ),
                  RangeSlider(
                    values: RangeValues(_startTime1, _endTime1),
                    min: 0,
                    max: _controller1.value.duration.inMilliseconds.toDouble(),
                    onChanged: (values) {
                      setState(() {
                        _startTime1 = values.start;
                        _endTime1 = values.end;
                      });
                    },
                  ),
                  const Divider(),
                  // 動画2設定
                  const Text('動画2', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('速度: ${_playbackSpeed2.toStringAsFixed(2)}x'),
                  Slider(
                    value: _playbackSpeed2,
                    min: 0.25,
                    max: 4.0,
                    divisions: 15,
                    onChanged: (value) {
                      setState(() {
                        _playbackSpeed2 = value;
                        _controller2.setPlaybackSpeed(value);
                      });
                    },
                  ),
                  RangeSlider(
                    values: RangeValues(_startTime2, _endTime2),
                    min: 0,
                    max: _controller2.value.duration.inMilliseconds.toDouble(),
                    onChanged: (values) {
                      setState(() {
                        _startTime2 = values.start;
                        _endTime2 = values.end;
                      });
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
