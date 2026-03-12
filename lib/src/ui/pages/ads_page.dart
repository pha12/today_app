import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

import '../../config/api_config.dart';
import '../../data/api_service.dart';
import '../../models/video_model.dart';
import '../../state/app_state.dart';
import '../../state/video_storage.dart';
import '../../utils/translations.dart';
import '../widgets/today_logo.dart';

class AdsPage extends StatefulWidget {
  const AdsPage({super.key});

  @override
  State<AdsPage> createState() => _AdsPageState();
}

class _AdsPageState extends State<AdsPage> {
  final PageController controller = PageController();
  final List<VideoPost> videos = [];
  bool loading = true;
  String? currentUserId;

  @override
  void initState() {
    super.initState();
    _loadVideos();
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final profileJson = prefs.getString('todayonline.profile.mail');
    if (profileJson != null) {
      setState(() => currentUserId = profileJson);
    }
  }

  Future<void> _loadVideos() async {
    setState(() => loading = true);
    final List<VideoPost> merged = [];
    if (!ApiConfig.baseUrl.contains('votredomaine')) {
      try {
        final apiList = await ApiService.getPubliciteMedia();
        for (final m in apiList) {
          final id = m['id'];
          final mediaUrl = (m['media_url'] as String?) ?? '';
          if (mediaUrl.isEmpty) continue;
          merged.add(VideoPost(
            id: 'pm_${id}',
            userId: (m['client_mail'] as String?) ?? 'client_${m['client_id']}',
            username: (m['client_nom'] as String?) ?? 'Client',
            videoPath: mediaUrl,
            thumbnailPath: (m['thumbnail_url'] as String?)?.isNotEmpty == true ? m['thumbnail_url'] as String : null,
            description: (m['description'] as String?) ?? '',
            status: 'Disponible chez TODAY',
            createdAt: m['created_at'] != null ? DateTime.tryParse(m['created_at'].toString()) ?? DateTime.now() : DateTime.now(),
            totalLikes: (m['likes_count'] is int) ? m['likes_count'] as int : int.tryParse(m['likes_count']?.toString() ?? '0') ?? 0,
          ));
        }
      } catch (_) {}
    }
    final localLoaded = await VideoStorage.loadAllVideos();
    for (final v in localLoaded) {
      if (!merged.any((x) => x.id == v.id)) merged.add(v);
    }
    merged.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    setState(() {
      videos.clear();
      videos.addAll(merged);
      loading = false;
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _addVideo() async {
    final picker = ImagePicker();
    
    // Proposer de prendre une vidéo ou choisir depuis la galerie
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.videocam, color: Color(0xFF8B0000)),
              title: Text(context.t.takeVideo),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.video_library, color: Color(0xFFFFD700)),
              title: Text(context.t.chooseFromGallery),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    
    if (source == null) return;
    
    final pickedFile = await picker.pickVideo(source: source);
    if (pickedFile == null) return;

    final app = AppStateScope.of(context);
    if (app.profile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez créer un compte d\'abord')),
      );
      return;
    }

    // Copier la vidéo vers le dossier local
    final videoDir = await VideoStorage.getVideoDirectory();
    final videoFile = File(pickedFile.path);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final newVideoPath = '$videoDir/video_$timestamp.mp4';
    await videoFile.copy(newVideoPath);

    // Créer une miniature (simulation - dans une vraie app, utiliser un package vidéo)
    final thumbnailPath = '$videoDir/thumb_$timestamp.jpg';
    final profile = app.profile!;

    final newVideo = VideoPost(
      id: 'video_$timestamp',
      userId: profile.mail,
      username: profile.nom,
      videoPath: newVideoPath,
      thumbnailPath: thumbnailPath,
      description: '',
      status: 'Disponible maintenant chez TODAY',
      createdAt: DateTime.now(),
      followers: 0,
      following: 0,
    );

    await VideoStorage.saveVideo(newVideo);
    final clientId = profile.id;
    if (clientId != null && clientId > 0 && !ApiConfig.baseUrl.contains('votredomaine')) {
      try {
        final mediaUrl = await ApiService.uploadPubliciteFile(filePath: newVideoPath, clientId: clientId);
        if (mediaUrl != null) {
          await ApiService.publishPubliciteMedia(
            clientId: clientId,
            mediaUrl: mediaUrl,
            mediaType: 'video',
            thumbnailUrl: thumbnailPath,
          );
        }
      } catch (_) {}
    }
    await _loadVideos();
  }

  Future<void> _addStatus() async {
    final picker = ImagePicker();
    
    // Proposer de prendre une photo ou choisir depuis la galerie
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Color(0xFF8B0000)),
              title: Text(context.t.takePhoto),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Color(0xFFFFD700)),
              title: Text(context.t.chooseFromGallery),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    
    if (source == null) return;
    
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile == null) return;

    final app = AppStateScope.of(context);
    if (app.profile == null) return;
    final profile = app.profile!;

    // Copier l'image vers le dossier local
    final videoDir = await VideoStorage.getVideoDirectory();
    final imageFile = File(pickedFile.path);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final newImagePath = '$videoDir/status_$timestamp.jpg';
    await imageFile.copy(newImagePath);

    // Créer un post vidéo avec l'image comme statut
    final newVideo = VideoPost(
      id: 'status_$timestamp',
      userId: profile.mail,
      username: profile.nom,
      videoPath: newImagePath, // Utiliser l'image comme "vidéo"
      thumbnailPath: newImagePath,
      description: '',
      status: 'Nouveau statut',
      createdAt: DateTime.now(),
      followers: 0,
      following: 0,
    );

    await VideoStorage.saveVideo(newVideo);
    final clientId = profile.id;
    if (clientId != null && clientId > 0 && !ApiConfig.baseUrl.contains('votredomaine')) {
      try {
        final mediaUrl = await ApiService.uploadPubliciteFile(filePath: newImagePath, clientId: clientId);
        if (mediaUrl != null) {
          await ApiService.publishPubliciteMedia(
            clientId: clientId,
            mediaUrl: mediaUrl,
            mediaType: 'image',
            thumbnailUrl: mediaUrl,
          );
        }
      } catch (_) {}
    }
    await _loadVideos();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
    }

    if (videos.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.video_library_outlined, size: 80, color: Colors.white54),
              const SizedBox(height: 16),
              Text(
                context.t.noVideos,
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _addVideo,
                icon: const Icon(Icons.add),
                label: Text(context.t.addVideo),
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _addVideo,
          child: const Icon(Icons.add),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: PageView.builder(
        scrollDirection: Axis.vertical,
        controller: controller,
        itemCount: videos.length,
        itemBuilder: (context, i) => _VideoItem(
          video: videos[i],
          currentUserId: currentUserId ?? '',
          onLike: () async {
            if (currentUserId != null) {
              await VideoStorage.toggleLike(videos[i].id, currentUserId!);
              await _loadVideos();
            }
          },
          onComment: () => _showCommentDialog(videos[i]),
          onProfileTap: () => _showProfile(videos[i]),
        ),
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: 'add_video',
            onPressed: _addVideo,
            backgroundColor: const Color(0xFF8B0000),
            child: const Icon(Icons.video_library),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: 'add_status',
            onPressed: _addStatus,
            backgroundColor: const Color(0xFFFFD700),
            child: const Icon(Icons.camera_alt),
          ),
        ],
      ),
    );
  }

  void _showCommentDialog(VideoPost video) {
    final commentCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
              ),
              child: Row(
                children: [
                  Text(
                    context.t.comments,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  Text(
                    '${video.comments.length}',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: video.comments.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.comment_outlined, size: 64, color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          Text(
                            context.t.noComments,
                            style: TextStyle(color: Colors.grey[600], fontSize: 16),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            context.t.beFirstToComment,
                            style: TextStyle(color: Colors.grey[400], fontSize: 14),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: video.comments.length,
                      itemBuilder: (context, i) {
                        final comment = video.comments[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: const Color(0xFF8B0000),
                                child: Text(
                                  comment.username[0].toUpperCase(),
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          '@${comment.username}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          _formatTime(context, comment.createdAt),
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      comment.text,
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16,
                right: 16,
                top: 12,
              ),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                border: Border(top: BorderSide(color: Colors.grey[300]!)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: commentCtrl,
                      decoration: InputDecoration(
                        hintText: context.t.addComment,
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.send, color: Color(0xFF8B0000)),
                    onPressed: () async {
                      if (commentCtrl.text.trim().isEmpty) return;
                      final app = AppStateScope.of(context);
                      final profile = app.profile;
                      if (profile == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(context.t.loginToComment)),
                        );
                        return;
                      }

                      final comment = VideoComment(
                        id: 'comment_${DateTime.now().millisecondsSinceEpoch}',
                        userId: profile.mail,
                        username: profile.nom,
                        text: commentCtrl.text.trim(),
                        createdAt: DateTime.now(),
                      );
                      await VideoStorage.addComment(video.id, comment);
                      await _loadVideos();
                      commentCtrl.clear();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(context.t.commentAdded),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      }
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

  String _formatTime(BuildContext context, DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays}j';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}min';
    } else {
      return 'Maintenant';
    }
  }

  void _showProfile(VideoPost video) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.white,
              backgroundImage: video.profilePhotoPath != null && File(video.profilePhotoPath!).existsSync()
                  ? FileImage(File(video.profilePhotoPath!))
                  : null,
              child: video.profilePhotoPath == null || !File(video.profilePhotoPath!).existsSync()
                  ? const TodayLogo(size: 40, showSubtitle: false)
                  : null,
            ),
            const SizedBox(height: 16),
            Text(
              '@${video.username}',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(
              video.status,
              style: const TextStyle(fontSize: 14, color: Colors.white70),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ProfileStat(label: context.t.following, value: video.following.toString()),
                _ProfileStat(label: context.t.followers, value: video.followers.toString()),
                _ProfileStat(label: context.t.likes, value: video.totalLikes.toString()),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final String label;
  final String value;
  const _ProfileStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.white70)),
      ],
    );
  }
}

class _VideoItem extends StatefulWidget {
  final VideoPost video;
  final String currentUserId;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onProfileTap;

  const _VideoItem({
    required this.video,
    required this.currentUserId,
    required this.onLike,
    required this.onComment,
    required this.onProfileTap,
  });

  @override
  State<_VideoItem> createState() => _VideoItemState();
}

class _VideoItemState extends State<_VideoItem> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;

  bool get isLiked => widget.video.likedBy.contains(widget.currentUserId);

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  bool get _isNetworkUrl =>
      widget.video.videoPath.startsWith('http://') || widget.video.videoPath.startsWith('https://');

  Future<void> _initializeVideo() async {
    if (_isNetworkUrl) {
      final url = widget.video.videoPath;
      final ext = url.toLowerCase();
      if (!ext.contains('.mp4') && !ext.contains('.mov') && !ext.contains('.avi') && !ext.contains('?')) {
        setState(() => _isInitialized = true);
        return;
      }
      try {
        _controller = VideoPlayerController.networkUrl(Uri.parse(url));
        await _controller!.initialize();
        _controller!.setLooping(true);
        _controller!.play();
        setState(() => _isInitialized = true);
      } catch (e) {
        setState(() => _isInitialized = true);
      }
      return;
    }
    final videoFile = File(widget.video.videoPath);
    if (!videoFile.existsSync()) {
      return;
    }
    final extension = videoFile.path.toLowerCase();
    if (!extension.endsWith('.mp4') && !extension.endsWith('.mov') && !extension.endsWith('.avi')) {
      setState(() => _isInitialized = true);
      return;
    }
    try {
      _controller = VideoPlayerController.file(videoFile);
      await _controller!.initialize();
      _controller!.setLooping(true);
      _controller!.play();
      setState(() => _isInitialized = true);
    } catch (e) {
      setState(() => _isInitialized = true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isNetwork = _isNetworkUrl;
    final videoPath = widget.video.videoPath;
    File? videoFile;
    bool videoFileExists = false;
    bool hasThumbnail = false;
    bool isVideoExt = false;
    if (!isNetwork) {
      videoFile = File(videoPath);
      videoFileExists = videoFile.existsSync();
      hasThumbnail = widget.video.thumbnailPath != null && File(widget.video.thumbnailPath!).existsSync();
      final ext = videoPath.toLowerCase();
      isVideoExt = ext.endsWith('.mp4') || ext.endsWith('.mov') || ext.endsWith('.avi');
    } else {
      final ext = videoPath.toLowerCase();
      isVideoExt = ext.contains('.mp4') || ext.contains('.mov') || ext.contains('.avi');
    }

    final showVideo = isVideoExt && _controller != null && _isInitialized && _controller!.value.isInitialized;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (showVideo)
          GestureDetector(
            onTap: () {
              if (_controller!.value.isPlaying) {
                _controller!.pause();
                setState(() {});
              } else {
                _controller!.play();
                setState(() {});
              }
            },
            child: AspectRatio(
              aspectRatio: _controller!.value.aspectRatio,
              child: VideoPlayer(_controller!),
            ),
          )
        else if (isNetwork)
          Image.network(
            videoPath,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: Colors.grey[900],
                child: const Center(
                  child: Icon(Icons.video_library, size: 80, color: Colors.white54),
                ),
              );
            },
          )
        else if (videoFile != null && videoFileExists)
          Image.file(
            hasThumbnail ? File(widget.video.thumbnailPath!) : videoFile,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: Colors.grey[900],
                child: const Center(
                  child: Icon(Icons.video_library, size: 80, color: Colors.white54),
                ),
              );
            },
          )
        else
          Container(
            color: Colors.grey[900],
            child: const Center(
              child: Icon(Icons.video_library, size: 80, color: Colors.white54),
            ),
          ),

        // Overlay
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                Colors.black.withValues(alpha: 0.8),
                Colors.transparent,
                Colors.transparent,
                Colors.black.withValues(alpha: 0.3),
              ],
              stops: const [0.0, 0.4, 0.6, 1.0],
            ),
          ),
        ),

        // Actions à droite
        Positioned(
          right: 12,
          bottom: 100,
          child: Column(
            children: [
              _ActionButton(
                icon: isLiked ? Icons.favorite : Icons.favorite_border,
                label: _formatNumber(widget.video.totalLikes),
                color: isLiked ? Colors.red : Colors.white,
                onTap: widget.onLike,
              ),
              const SizedBox(height: 16),
              _ActionButton(
                icon: Icons.comment,
                label: _formatNumber(widget.video.comments.length),
                onTap: widget.onComment,
              ),
              const SizedBox(height: 16),
              _ActionButton(
                icon: Icons.share,
                label: context.t.share,
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: widget.onProfileTap,
                child: Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    color: Colors.white,
                    image: widget.video.profilePhotoPath != null && File(widget.video.profilePhotoPath!).existsSync()
                        ? DecorationImage(
                            image: FileImage(File(widget.video.profilePhotoPath!)),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: widget.video.profilePhotoPath == null || !File(widget.video.profilePhotoPath!).existsSync()
                      ? const Padding(
                          padding: EdgeInsets.all(4),
                          child: TodayLogo(size: 20, showSubtitle: false),
                        )
                      : null,
                ),
              ),
            ],
          ),
        ),

        // Infos en bas
        Positioned(
          left: 16,
          right: 70,
          bottom: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: widget.onProfileTap,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.white,
                      backgroundImage: widget.video.profilePhotoPath != null && File(widget.video.profilePhotoPath!).existsSync()
                          ? FileImage(File(widget.video.profilePhotoPath!))
                          : null,
                      child: widget.video.profilePhotoPath == null || !File(widget.video.profilePhotoPath!).existsSync()
                          ? const TodayLogo(size: 14, showSubtitle: false)
                          : null,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '@${widget.video.username}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD700),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  widget.video.status,
                  style: const TextStyle(
                    color: Color(0xFF8B0000),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (widget.video.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  widget.video.description,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),

        // Logo en haut
        const Positioned(
          top: 40,
          left: 16,
          child: Opacity(
            opacity: 0.8,
            child: TodayLogo(size: 40, showSubtitle: false),
          ),
        ),
        
        // Badge lecture automatique
        Positioned(
          top: 40,
          right: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.play_circle_filled, color: Colors.white, size: 16),
                const SizedBox(width: 4),
                Text(
                  context.t.autoPlay,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatNumber(int n) {
    if (n >= 1000) {
      return '${(n / 1000).toStringAsFixed(1)}k';
    }
    return n.toString();
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: color ?? Colors.white, size: 32),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
