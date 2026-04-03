import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../data/db/app_database.dart';

class OfflineVideoDownloader {
  final AppDatabase db;
  final Dio dio;

  OfflineVideoDownloader({required this.db, Dio? dio}) : dio = dio ?? Dio();

  /// Creates a stable contentId for a lesson video.
  static String contentIdFor(String categoryId, String signId) {
    return 'video_${categoryId}_$signId';
  }

  /// Converts common Google Drive links into a direct download URL.
  /// Assumes videos are publicly accessible.
  static String resolveGoogleDriveDownloadUrl(String url) {
    if (!url.contains('drive.google.com')) return url;

    // Case A: https://drive.google.com/file/d/FILE_ID/view?usp=sharing
    final fileMatch = RegExp(r'/d/([^/]+)/').firstMatch(url);
    if (fileMatch != null) {
      final id = fileMatch.group(1);
      if (id != null && id.isNotEmpty) {
        return 'https://drive.google.com/uc?export=download&id=$id';
      }
    }

    // Case B: https://drive.google.com/uc?id=FILE_ID&export=download
    final idMatch = RegExp(r'[?&]id=([^&]+)').firstMatch(url);
    if (idMatch != null) {
      final id = idMatch.group(1);
      if (id != null && id.isNotEmpty) {
        return 'https://drive.google.com/uc?export=download&id=$id';
      }
    }

    // Fallback: return as-is (may still work depending on the link)
    return url;
  }

  Future<String> _getVideosDir() async {
    final dir = await getApplicationDocumentsDirectory();
    final videosDir = Directory(p.join(dir.path, 'offline_videos'));
    if (!await videosDir.exists()) {
      await videosDir.create(recursive: true);
    }
    return videosDir.path;
  }

  Future<bool> _fileExists(String path) async {
    try {
      return await File(path).exists();
    } catch (_) {
      return false;
    }
  }

  Future<String?> getLocalPathIfDownloaded({
    required String contentId,
  }) async {
    final row = await db.getOfflineContent(contentId);
    if (row == null) return null;
    final localPath = row['localPath'] as String?;
    if (localPath == null) return null;
    if (await _fileExists(localPath)) return localPath;
    return null;
  }

  /// Downloads the video if missing and returns the local file path.
  Future<String> downloadIfNeeded({
    required String categoryId,
    required String signId,
    required String url,
    void Function(int received, int totalBytes)? onProgress,
  }) async {
    final contentId = contentIdFor(categoryId, signId);

    final existing = await getLocalPathIfDownloaded(contentId: contentId);
    if (existing != null) return existing;

    final directUrl = resolveGoogleDriveDownloadUrl(url);
    final videosDir = await _getVideosDir();
    final filePath = p.join(videosDir, '${categoryId}_$signId.mp4');

    // Ensure parent exists (already created in _getVideosDir).
    final outFile = File(filePath);
    if (await outFile.exists()) {
      await outFile.delete();
    }

    await dio.download(
      directUrl,
      filePath,
      onReceiveProgress: (received, total) {
        if (onProgress != null) onProgress(received, total);
      },
      options: Options(
        responseType: ResponseType.stream,
        followRedirects: true,
        validateStatus: (status) => status != null && status >= 200 && status < 400,
      ),
    );

    final sizeBytes = await outFile.length();
    await db.saveOfflineContent(
      contentId: contentId,
      contentType: 'video',
      url: url,
      localPath: filePath,
      sizeBytes: sizeBytes,
    );

    // Safety: confirm file exists.
    if (!await outFile.exists()) {
      throw Exception('Download finished but file is missing.');
    }

    return filePath;
  }
}

