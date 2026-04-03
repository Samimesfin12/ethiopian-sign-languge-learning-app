import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_colors.dart';
import '../../data/ethsl_content.dart';
import '../../data/db/app_database.dart';
import '../../i18n/translations.dart';
import '../../state/auth_controller.dart';
import '../../state/language_controller.dart';

class DictionaryScreen extends StatefulWidget {
  final void Function(LessonCategory category, LessonSign sign) onSelectVideo;

  const DictionaryScreen({super.key, required this.onSelectVideo});

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  String searchQuery = '';
  bool showFavoritesOnly = false;

  List<String> favoriteSignIds = [];

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final auth = context.read<AuthController>();
    final user = auth.user;
    if (user == null) return;

    final db = context.read<AppDatabase>();
    final favs = await db.getFavoriteSigns(user.id);
    if (!mounted) return;
    setState(() => favoriteSignIds = favs);
  }

  Future<void> _toggleFavorite(LessonCategory category, LessonSign sign) async {
    final auth = context.read<AuthController>();
    final user = auth.user;
    if (user == null) return;

    final db = context.read<AppDatabase>();
    final isFav = favoriteSignIds.contains(sign.id);

    if (isFav) {
      await db.removeFavoriteSign(user.id, sign.id);
      setState(() => favoriteSignIds = favoriteSignIds.where((id) => id != sign.id).toList());
    } else {
      await db.addFavoriteSign(user.id, sign.id);
      setState(() => favoriteSignIds = [sign.id, ...favoriteSignIds]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageController>();

    // Flatten all signs with category context
    final entries = <_DictionaryEntry>[];
    for (final cat in categories) {
      final list = lessons[cat.id] ?? const <LessonSign>[];
      for (final sign in list) {
        entries.add(_DictionaryEntry(category: cat, sign: sign));
      }
    }

    // Filter by tab
    var filtered = entries.where((e) => showFavoritesOnly ? favoriteSignIds.contains(e.sign.id) : true).toList();

    // Filter by search
    final query = searchQuery.trim().toLowerCase();
    if (query.isNotEmpty) {
      filtered = filtered.where((e) {
        final a = e.sign.sign.toLowerCase();
        final b = e.sign.signAm.toLowerCase();
        return a.contains(query) || b.contains(query);
      }).toList();
    }

    // Group alphabetically
    final Map<String, List<_DictionaryEntry>> grouped = {};
    for (final e in filtered) {
      final letter = _firstLetter(lang.language, e);
      grouped.putIfAbsent(letter, () => []);
      grouped[letter]!.add(e);
    }

    final sortedLetters = grouped.keys.toList()..sort((a, b) => a.compareTo(b));

    return Scaffold(
      backgroundColor: AppColors.bgGray,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primaryGreen, AppColors.darkerGreen],
                ),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lang.t('dictionary'),
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 14),
                  // Search bar
                  TextField(
                    onChanged: (v) => setState(() => searchQuery = v),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search, color: Colors.white70),
                      suffixIcon: searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close, color: Colors.white70),
                              onPressed: () => setState(() => searchQuery = ''),
                            )
                          : null,
                      hintText: lang.t('search'),
                      hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.16),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    ),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 14),
                  // Tabs
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: Text(
                            lang.language == AppLanguage.en
                                ? 'All Signs (${entries.length})'
                                : 'ሁሉም ምልክቶች (${entries.length})',
                            style: TextStyle(
                              color: showFavoritesOnly ? Colors.white.withOpacity(0.85) : AppColors.primaryGreen,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          selected: !showFavoritesOnly,
                          onSelected: (_) => setState(() => showFavoritesOnly = false),
                          selectedColor: Colors.white,
                          backgroundColor: Colors.white.withOpacity(0.18),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ChoiceChip(
                          label: Text(
                            '❤️ ${favoriteSignIds.length} ${lang.language == AppLanguage.en ? 'Favorites' : 'ተወዳጆች'}',
                            style: TextStyle(
                              color: showFavoritesOnly ? AppColors.primaryGreen : Colors.white.withOpacity(0.85),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          selected: showFavoritesOnly,
                          onSelected: (_) => setState(() => showFavoritesOnly = true),
                          selectedColor: Colors.white,
                          backgroundColor: Colors.white.withOpacity(0.18),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Results
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          showFavoritesOnly
                              ? (lang.language == AppLanguage.en
                                  ? 'No favorites yet. Tap ❤️ on any sign to add it here!'
                                  : 'እስካሁን ተወዳጆች የሉም። ማንኛውንም ምልክት ላይ ❤️ ንካ ለማከል!')
                              : (lang.language == AppLanguage.en ? 'No signs found' : 'ምንም ምልክቶች አልተገኙም'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w700, fontSize: 14),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
                      itemCount: sortedLetters.length,
                      itemBuilder: (context, idx) {
                        final letter = sortedLetters[idx];
                        final group = grouped[letter]!;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                              child: Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryGreen,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Center(
                                      child: Text(
                                        letter,
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(child: Container(height: 1, color: Colors.black12)),
                                ],
                              ),
                            ),
                            ...group.map((e) {
                              final title = lang.language == AppLanguage.en ? e.sign.sign : e.sign.signAm;
                              final subtitle = lang.language == AppLanguage.en ? e.sign.signAm : e.sign.sign;
                              final isFav = favoriteSignIds.contains(e.sign.id);

                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Row(
                                  children: [
                                    InkWell(
                                      onTap: () => widget.onSelectVideo(e.category, e.sign),
                                      borderRadius: BorderRadius.circular(16),
                                      child: Container(
                                        width: 54,
                                        height: 54,
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryGreen.withOpacity(0.10),
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                        child: Center(child: Text(e.sign.thumbnail, style: const TextStyle(fontSize: 26))),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: InkWell(
                                        onTap: () => widget.onSelectVideo(e.category, e.sign),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.textDark)),
                                            const SizedBox(height: 4),
                                            Text(subtitle, style: const TextStyle(fontSize: 13, color: Colors.black54)),
                                          ],
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () => _toggleFavorite(e.category, e.sign),
                                      icon: Icon(Icons.favorite, color: isFav ? AppColors.red : Colors.black38),
                                    ),
                                    InkWell(
                                      onTap: () => widget.onSelectVideo(e.category, e.sign),
                                      borderRadius: BorderRadius.circular(999),
                                      child: Container(
                                        width: 38,
                                        height: 38,
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryGreen,
                                          borderRadius: BorderRadius.circular(999),
                                        ),
                                        child: const Icon(Icons.play_arrow_rounded, size: 20, color: Colors.white),
                                      ),
                                    )
                                  ],
                                ),
                              );
                            }).toList(),
                          ],
                        );
                      },
                    ),
            ),

            if (filtered.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Colors.black12)),
                ),
                child: Text(
                  lang.language == AppLanguage.en
                      ? 'Showing ${filtered.length} sign${filtered.length == 1 ? '' : 's'}'
                      : '${filtered.length} ምልክቶች በማሳየት ላይ',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _firstLetter(AppLanguage lang, _DictionaryEntry e) {
    final s = lang == AppLanguage.en ? e.sign.sign : e.sign.signAm;
    if (s.isEmpty) return '#';
    final first = s.characters.first;
    return lang == AppLanguage.en ? first.toUpperCase() : first;
  }
}

class _DictionaryEntry {
  final LessonCategory category;
  final LessonSign sign;

  const _DictionaryEntry({required this.category, required this.sign});
}

