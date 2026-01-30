import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Нужно для управления ориентацией
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../models/drama.dart';
import '../services/api_service.dart';

class DetailScreen extends StatefulWidget {
  final Drama drama;
  final Map<String, dynamic>? user;

  const DetailScreen({super.key, required this.drama, this.user});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  bool _isFavorite = false;
  late YoutubePlayerController _controller;
  Episode? _currentEpisode;

  @override
  void initState() {
    super.initState();
    _checkIfFavorite();
    
    if (widget.drama.episodes.isNotEmpty) {
      _currentEpisode = widget.drama.episodes.first;
      _controller = YoutubePlayerController(
        initialVideoId: _currentEpisode!.youtubeId,
        flags: const YoutubePlayerFlags(
          autoPlay: false,
          mute: false,
          useHybridComposition: true, // Улучшает работу на Android
        ),
      )..addListener(_onPlayerStateChange);
    }
  }

  void _onPlayerStateChange() {
    // Если нужно отслеживать состояние плеера
  }

  void _checkIfFavorite() async {
    if (widget.user == null) return;
    final favorites = await ApiService.getFavorites(widget.user!['id']);
    if (mounted) {
      setState(() {
        _isFavorite = favorites.any((d) => d.id == widget.drama.id);
      });
    }
  }

  void _toggleFavorite() async {
    if (widget.user == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Войдите в аккаунт')));
      return;
    }
    final success = await ApiService.toggleFavorite(widget.user!['id'], widget.drama.id!);
    if (success && mounted) {
      setState(() => _isFavorite = !_isFavorite);
    }
  }

  void _changeEpisode(Episode episode) {
    setState(() {
      _currentEpisode = episode;
      _controller.load(episode.youtubeId);
    });
    if (widget.user != null) {
      ApiService.addToHistory(widget.user!['id'], widget.drama.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    // ВАЖНО: Используем YoutubePlayerBuilder для поддержки Fullscreen
    return YoutubePlayerBuilder(
      onExitFullScreen: () {
        // Возвращаем стандартную ориентацию при выходе
        SystemChrome.setPreferredOrientations(DeviceOrientation.values);
      },
      player: YoutubePlayer(
        controller: _controller,
        showVideoProgressIndicator: true,
        progressIndicatorColor: Colors.red,
        topActions: [
          const SizedBox(width: 8.0),
          Expanded(
            child: Text(
              _currentEpisode?.title ?? widget.drama.title,
              style: const TextStyle(color: Colors.white, fontSize: 18.0),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
      builder: (context, player) {
        return Scaffold(
          backgroundColor: Colors.black,
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 250,
                pinned: true,
                backgroundColor: Colors.black,
                actions: [
                  CircleAvatar(
                    backgroundColor: Colors.black.withValues(alpha: 0.5),
                    child: IconButton(
                      icon: Icon(_isFavorite ? Icons.favorite : Icons.favorite_border, 
                                 color: _isFavorite ? Colors.red : Colors.white),
                      onPressed: _toggleFavorite,
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  // Плеер теперь находится здесь
                  background: widget.drama.episodes.isNotEmpty 
                    ? player 
                    : Image.network(widget.drama.poster, fit: BoxFit.cover),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.drama.title, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text('${widget.drama.year} • ${widget.drama.genres.join(", ")}', 
                           style: const TextStyle(color: Colors.grey, fontSize: 16)),
                      const SizedBox(height: 20),
                      const Text('Серии', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: widget.drama.episodes.length,
                        itemBuilder: (context, index) {
                          final ep = widget.drama.episodes[index];
                          final isPlaying = _currentEpisode?.number == ep.number;
                          return ListTile(
                            onTap: () => _changeEpisode(ep),
                            leading: Container(
                              width: 40, height: 40,
                              decoration: BoxDecoration(
                                color: isPlaying ? Colors.red : Colors.grey[900],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(child: Text('${ep.number}', style: const TextStyle(color: Colors.white))),
                            ),
                            title: Text(ep.title ?? 'Серия ${ep.number}', style: const TextStyle(color: Colors.white)),
                            subtitle: Text(ep.duration, style: const TextStyle(color: Colors.grey)),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      const Text('Описание', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(widget.drama.description, style: const TextStyle(color: Colors.grey, height: 1.5)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}