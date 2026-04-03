import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';

import '../../app/app_colors.dart';
import '../../data/db/app_database.dart';
import '../../i18n/translations.dart';
import '../../services/offline_video_downloader.dart';
import '../../state/auth_controller.dart';
import '../../state/language_controller.dart';
import '../../state/progress_controller.dart';
import '../../data/ethsl_content.dart';

class VideoPlayerScreen extends StatefulWidget {
  final LessonCategory category;
  final LessonSign sign;

  final Future<void> Function(String categoryId) onStartQuiz;
  final Future<void> Function()? onStartAIPractice;

  const VideoPlayerScreen({
    super.key,
    required this.category,
    required this.sign,
    required this.onStartQuiz,
    this.onStartAIPractice,
  });

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  double playbackSpeed = 1.0;
  bool showMirror = false;

  bool hasWatched = false;
  bool _markedWatched = false;

  VideoPlayerController? _videoController;
  bool _isPreparing = true;
  double _downloadProgress = 0.0; // 0..1
  String? _error;

  Timer? _watchTimer;

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  @override
  void dispose() {
    _watchTimer?.cancel();
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _prepare() async {
    setState(() {
      _isPreparing = true;
      _error = null;
      _downloadProgress = 0.0;
    });

    final auth = context.read<AuthController>();
    final progress = context.read<ProgressController>();
    final db = context.read<AppDatabase>();
    final downloader = OfflineVideoDownloader(db: db);

    final url = widget.sign.videoUrl;
    if (url.isEmpty) {
      setState(() {
        _isPreparing = false;
        _error = 'Video URL missing';
      });
      return;
    }

    try {
      final localPath = await downloader.downloadIfNeeded(
        categoryId: widget.category.id,
        signId: widget.sign.id,
        url: url,
        onProgress: (received, totalBytes) {
          if (totalBytes <= 0) return;
          final p = received / totalBytes;
          setState(() => _downloadProgress = p.clamp(0.0, 1.0));
        },
      );

      if (!mounted) return;

      final controller = VideoPlayerController.file(File(localPath));
      _videoController?.dispose();
      _videoController = controller;

      await controller.initialize();
      await controller.setLooping(false);
      await controller.setPlaybackSpeed(playbackSpeed);
      await controller.play();

      if (!mounted) return;

      setState(() => _isPreparing = false);

      // Mark watched after ~3 seconds like your React app.
      _watchTimer?.cancel();
      _watchTimer = Timer(const Duration(seconds: 3), () async {
        if (!mounted || _markedWatched) return;
        final user = auth.user;
        if (user == null) return;

        _markedWatched = true;
        setState(() => hasWatched = true);
        await progress.addSignLearned(user.id);
        await progress.completeLesson(
          userId: user.id,
          lessonId: widget.sign.id,
          categoryId: widget.category.id,
        );
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isPreparing = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageController>();

    final signName = lang.language == AppLanguage.en ? widget.sign.sign : widget.sign.signAm;
    final signOther = lang.language == AppLanguage.en ? widget.sign.signAm : widget.sign.sign;

    final culturalNote = widget.sign.sign == 'Injera'
        ? (lang.language == AppLanguage.en
            ? 'Injera is the staple food in Ethiopian cuisine, made from teff flour.'
            : 'እንጀራ በኢትዮጵያ ምግብ ውስጥ ዋናው የምግብ አይነት ሲሆን ከጤፍ ዱቄት የተሰራ ነው።')
        : widget.sign.sign == 'Coffee'
            ? (lang.language == AppLanguage.en
                ? 'The Ethiopian coffee ceremony is an important cultural tradition.'
                : 'የኢትዮጵያ የቡና ስነ ስርዓት ወሳኝ የባህል ወጎች ነው።')
            : (lang.language == AppLanguage.en
                ? 'This sign is commonly used in everyday Ethiopian Sign Language.'
                : 'ይህ ምልክት በዕለት ተዕለት የኢትዮጵያ የምልክት ቋንቋ በብዛት ጥቅም ላይ ይውላል።');

    const speeds = [0.5, 0.75, 1.0, 1.25, 1.5];

    final video = _videoController;
    final bool videoReady = video != null && video.value.isInitialized;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // Top Bar
            Container(
              color: Colors.black.withOpacity(0.45),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        signName,
                        style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 44),
                ],
              ),
            ),

            // Video Area
            Expanded(
              child: Stack(
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF1A1A1A), Color(0xFF2B2B2B)],
                      ),
                    ),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Center(
                      child: Builder(
                        builder: (context) {
                          if (_error != null) {
                            return Padding(
                              padding: const EdgeInsets.all(18),
                              child: Text(
                                'Failed to load video\n$_error',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                                textAlign: TextAlign.center,
                              ),
                            );
                          }

                          if (!videoReady) {
                            return _isPreparing
                                ? Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const CircularProgressIndicator(color: Colors.white),
                                      const SizedBox(height: 12),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 18),
                                        child: Text(
                                          _downloadProgress > 0
                                              ? 'Downloading ${(100 * _downloadProgress).toStringAsFixed(0)}%'
                                              : 'Preparing video...',
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontWeight: FontWeight.w700,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ],
                                  )
                                : Text(widget.sign.thumbnail, style: const TextStyle(fontSize: 90, color: Colors.white));
                          }

                          final player = _videoController!;
                          final child = AspectRatio(
                            aspectRatio: player.value.aspectRatio,
                            child: VideoPlayer(player),
                          );

                          return Transform(
                            alignment: Alignment.center,
                            transform: showMirror ? (Matrix4.identity()..scale(-1.0, 1.0)) : Matrix4.identity(),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(26),
                              child: SizedBox(
                                width: 280,
                                height: 280,
                                child: ColoredBox(
                                  color: Colors.grey.shade800,
                                  child: FittedBox(
                                    fit: BoxFit.cover,
                                    child: child,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // YouTube watermark simulation
                  Positioned(
                    right: 18,
                    bottom: 18,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.85),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'YouTube',
                        style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),

                  if (playbackSpeed != 1.0)
                    Positioned(
                      right: 18,
                      top: 18,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.45),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${playbackSpeed}x',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Bottom Sheet
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    signName,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.textDark),
                  ),
                  const SizedBox(height: 3),
                  Text(signOther, style: const TextStyle(color: Colors.black54, fontSize: 14)),
                  const SizedBox(height: 14),

                  // Control Buttons
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<double>(
                          value: playbackSpeed,
                          items: speeds
                              .map(
                                (s) => DropdownMenuItem(
                                  value: s,
                                  child: Text('${s}x ${lang.language == AppLanguage.en ? 'Speed' : 'ፍጥነት'}'),
                                ),
                              )
                              .toList(),
                          onChanged: (v) async {
                            if (v == null) return;
                            setState(() => playbackSpeed = v);
                            if (_videoController != null && _videoController!.value.isInitialized) {
                              await _videoController!.setPlaybackSpeed(v);
                            }
                          },
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.grey.shade100,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 140,
                        child: TextButton(
                          onPressed: () => setState(() => showMirror = !showMirror),
                          style: TextButton.styleFrom(
                            backgroundColor: showMirror ? AppColors.primaryGreen : Colors.grey.shade200,
                            foregroundColor: showMirror ? Colors.white : AppColors.textDark,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: Text(
                            '🔄 ${lang.language == AppLanguage.en ? 'Mirror' : 'መስተዋት'}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.yellow.withOpacity(0.10),
                      border: Border(left: BorderSide(color: AppColors.yellow, width: 4)),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lang.language == AppLanguage.en ? 'Cultural Note' : 'ባህላዊ ማስታወሻ',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppColors.textDark),
                        ),
                        const SizedBox(height: 6),
                        Text(culturalNote, style: const TextStyle(color: Colors.black54, fontSize: 12)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => widget.onStartQuiz(widget.category.id),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryGreen,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                          ),
                          child: Text(
                            lang.language == AppLanguage.en ? 'Practice Quiz' : 'ፈተና ውሰድ',
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      if (widget.onStartAIPractice != null)
                        Expanded(
                          child: ElevatedButton(
                            onPressed: widget.onStartAIPractice,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF7C3AED),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                            ),
                            child: Text(
                              lang.language == AppLanguage.en ? 'AI Practice' : 'AI ልምምድ',
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                    ],
                  ),

                  if (hasWatched)
                    Container(
                      margin: const EdgeInsets.only(top: 14),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primaryGreen.withOpacity(0.06),
                        border: Border.all(color: AppColors.primaryGreen, width: 1.5),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle, color: AppColors.primaryGreen),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              lang.language == AppLanguage.en
                                  ? 'Sign learned! +1 to your progress'
                                  : 'ምልክት ተምረዋል! +1 ለእድገትዎ',
                              style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.primaryGreen),
                            ),
                          ),
                        ],
                      ),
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

