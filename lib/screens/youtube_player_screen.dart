// lib/screens/youtube_player_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../models/drama.dart';

class YoutubePlayerScreen extends StatefulWidget {
  final Drama drama;
  final int episodeIndex;

  const YoutubePlayerScreen({
    super.key,
    required this.drama,
    required this.episodeIndex,
  });

  @override
  State<YoutubePlayerScreen> createState() => _YoutubePlayerScreenState();
}

class _YoutubePlayerScreenState extends State<YoutubePlayerScreen> {
  late YoutubePlayerController _controller;
  late int currentEpisodeIndex;
  bool _isMinimized = false;
  double _playbackSpeed = 1.0;

  @override
  void initState() {
    super.initState();
    currentEpisodeIndex = widget.episodeIndex;
    _initializePlayer();
    
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  void _initializePlayer() {
    _controller = YoutubePlayerController(
      initialVideoId: widget.drama.episodes[currentEpisodeIndex].youtubeId,
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
        enableCaption: true,
        hideControls: false,
      ),
    );
  }

  void _playEpisode(int index) {
    if (index >= 0 && index < widget.drama.episodes.length) {
      setState(() {
        currentEpisodeIndex = index;
        _controller.load(widget.drama.episodes[index].youtubeId);
        _isMinimized = false;
      });
    }
  }

  void _toggleMinimize() {
    setState(() {
      _isMinimized = !_isMinimized;
    });
  }

  void _showSpeedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('Скорость', style: TextStyle(color: Colors.white)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildSpeedOption(0.25),
              _buildSpeedOption(0.5),
              _buildSpeedOption(0.75),
              _buildSpeedOption(1.0),
              _buildSpeedOption(1.25),
              _buildSpeedOption(1.5),
              _buildSpeedOption(1.75),
              _buildSpeedOption(2.0),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpeedOption(double speed) {
    return ListTile(
      title: Text(
        '${speed}x',
        style: TextStyle(
          color: _playbackSpeed == speed ? Colors.red : Colors.white,
          fontWeight: _playbackSpeed == speed ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: _playbackSpeed == speed ? const Icon(Icons.check, color: Colors.red) : null,
      onTap: () {
        setState(() {
          _playbackSpeed = speed;
          _controller.setPlaybackRate(speed);
        });
        Navigator.pop(context);
      },
    );
  }

  void _exitPlayer() {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _controller.dispose();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentEpisode = widget.drama.episodes[currentEpisodeIndex];
    
    return YoutubePlayerBuilder(
      player: YoutubePlayer(
        controller: _controller,
        showVideoProgressIndicator: true,
        progressIndicatorColor: Colors.red,
        progressColors: const ProgressBarColors(
          playedColor: Colors.red,
          handleColor: Colors.redAccent,
          backgroundColor: Colors.grey,
          bufferedColor: Colors.white54,
        ),
      ),
      builder: (context, player) {
        return Scaffold(
          backgroundColor: Colors.black,
          body: _isMinimized ? _buildMinimizedView(player, currentEpisode) : _buildFullView(player, currentEpisode),
        );
      },
    );
  }

  Widget _buildMinimizedView(Widget player, Episode currentEpisode) {
    return SafeArea(
      child: Column(
        children: [
          GestureDetector(
            onTap: _toggleMinimize,
            child: Container(
              height: 100,
              color: Colors.grey[900],
              child: Row(
                children: [
                  SizedBox(
                    width: 150,
                    height: 100,
                    child: player,
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.drama.title,
                            style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Серия ${currentEpisode.number}',
                            style: const TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(_controller.value.isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.white),
                    onPressed: () {
                      setState(() {
                        _controller.value.isPlaying ? _controller.pause() : _controller.play();
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
          
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Серии',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    TextButton(
                      onPressed: _exitPlayer,
                      child: const Text('Закрыть', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...widget.drama.episodes.asMap().entries.map((entry) {
                  int index = entry.key;
                  Episode episode = entry.value;
                  final isCurrentEpisode = index == currentEpisodeIndex;
                  
return InkWell(
  onTap: () => _playEpisode(index),
  child: Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: isCurrentEpisode ? Colors.red[900] : Colors.grey[900],
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            'https://img.youtube.com/vi/${episode.youtubeId}/mqdefault.jpg',
            width: 100,
            height: 60,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Серия ${episode.number}',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                episode.duration,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),
        Icon(
          isCurrentEpisode ? Icons.play_circle_filled : Icons.play_circle_outline,
          color: isCurrentEpisode ? Colors.white : Colors.grey,
          size: 28,
        ),
      ],
    ),
  ),
);

                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFullView(Widget player, Episode currentEpisode) {
    return SafeArea(
      child: Column(
        children: [
          Container(
            color: Colors.black,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: _toggleMinimize,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.drama.title,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Серия ${currentEpisode.number}/${widget.drama.episodes.length}',
                        style: const TextStyle(color: Colors.grey, fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          player,
          
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(10),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: currentEpisodeIndex > 0 ? () => _playEpisode(currentEpisodeIndex - 1) : null,
                        icon: const Icon(Icons.skip_previous, size: 16),
                        label: const Text('Пред.', style: TextStyle(fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[800],
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey[900],
                          padding: const EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: currentEpisodeIndex < widget.drama.episodes.length - 1 ? () => _playEpisode(currentEpisodeIndex + 1) : null,
                        icon: const Icon(Icons.skip_next, size: 16),
                        label: const Text('След.', style: TextStyle(fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[800],
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey[900],
                          padding: const EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 8),
                
                ElevatedButton.icon(
                  onPressed: _toggleMinimize,
                  icon: const Icon(Icons.list, size: 16),
                  label: const Text('Все серии', style: TextStyle(fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
                
                const SizedBox(height: 8),
                
                OutlinedButton.icon(
                  onPressed: _showSpeedDialog,
                  icon: const Icon(Icons.speed, size: 14),
                  label: Text('Скорость: ${_playbackSpeed}x', style: const TextStyle(fontSize: 11)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.grey),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
