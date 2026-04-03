import '../data/db/app_database.dart';
import '../data/ethsl_content.dart';
import 'offline_video_downloader.dart';

class OfflineVideoPrefetcher {
  final AppDatabase db;

  const OfflineVideoPrefetcher({required this.db});

  Future<void> prefetchAllVideosOnce({
    void Function(int done, int total)? onProgress,
  }) async {
    const kvKey = 'offline_videos_prefetched_v1';

    final existing = await db.getKv(kvKey);
    if (existing == 'true') return;

    final downloader = OfflineVideoDownloader(db: db);

    // Mark started so a crash won't keep re-downloading immediately forever.
    await db.setKv(kvKey, 'started');

    // Flatten all signs to a stable list.
    final all = <({LessonCategory cat, LessonSign sign})>[];
    for (final cat in categories) {
      final list = lessons[cat.id] ?? const <LessonSign>[];
      for (final sign in list) {
        all.add((cat: cat, sign: sign));
      }
    }

    var done = 0;
    final total = all.length;

    for (final entry in all) {
      try {
        await downloader.downloadIfNeeded(
          categoryId: entry.cat.id,
          signId: entry.sign.id,
          url: entry.sign.videoUrl,
        );
      } catch (_) {
        // Ignore individual failures; user can still lazy-download later.
      }
      done += 1;
      onProgress?.call(done, total);
    }

    await db.setKv(kvKey, 'true');
  }
}

