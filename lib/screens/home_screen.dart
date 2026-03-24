// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/music_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../models/song.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final mp = context.watch<MusicProvider>();
    final songs = mp.songs;
    final view = mp.view;

    return Container(
      decoration: const BoxDecoration(gradient: AppColors.bgGrad),
      child: CustomScrollView(
        slivers: [
          // Top Bar
          SliverToBoxAdapter(child: _TopBar()),
          // Featured (home/trending only)
          if ((view == AppView.home || view == AppView.trending) && mp.searchQuery.isEmpty)
            SliverToBoxAdapter(child: _FeaturedSection(mp: mp)),
          // Playlist header
          if (view == AppView.playlist)
            SliverToBoxAdapter(child: _PlaylistHeader(mp: mp)),
          // Genre chips + Songs
          SliverToBoxAdapter(child: _SongListSection(mp: mp, songs: songs)),
          // Bottom padding
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      ),
    );
  }
}

// ─── Top Bar ───
class _TopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final mp = context.read<MusicProvider>();

    return Container(
      padding: const EdgeInsets.fromLTRB(26, 18, 26, 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          // Search box
          Expanded(
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(50),
                border: Border.all(color: AppColors.border, width: 1.5),
              ),
              child: TextField(
                onChanged: mp.setSearchQuery,
                style: GoogleFonts.outfit(fontSize: 14, color: AppColors.textDark, fontWeight: FontWeight.w500),
                decoration: InputDecoration(
                  hintText: 'Search songs, artists, albums…',
                  hintStyle: GoogleFonts.outfit(color: AppColors.textFaint, fontSize: 14),
                  prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textFaint, size: 20),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // View pills
          _ViewPill(label: '🏠 Home',    v: AppView.home),
          const SizedBox(width: 8),
          _ViewPill(label: '💗 Liked',   v: AppView.liked),
          const SizedBox(width: 8),
          _ViewPill(label: '🕐 Recent',  v: AppView.recent),
        ],
      ),
    );
  }
}

class _ViewPill extends StatelessWidget {
  final String label;
  final AppView v;
  const _ViewPill({required this.label, required this.v});

  @override
  Widget build(BuildContext context) {
    final mp = context.watch<MusicProvider>();
    final active = mp.view == v;
    return GestureDetector(
      onTap: () => mp.setView(v),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          gradient: active ? AppColors.primaryGrad : null,
          color: active ? null : Colors.white,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(color: active ? Colors.transparent : AppColors.border, width: 1.5),
          boxShadow: active
              ? [BoxShadow(color: AppColors.pink.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))]
              : [BoxShadow(color: AppColors.shadow, blurRadius: 6)],
        ),
        child: Text(label,
          style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w700,
            color: active ? Colors.white : AppColors.textMid),
        ),
      ),
    );
  }
}

// ─── Featured Section ───
class _FeaturedSection extends StatelessWidget {
  final MusicProvider mp;
  const _FeaturedSection({required this.mp});

  @override
  Widget build(BuildContext context) {
    final songs = mp.view == AppView.trending ? mp.songs.take(6).toList() : mp.songs.take(6).toList();
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 22, 26, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                mp.view == AppView.trending ? '📈 Trending Now' : '🎵 Featured',
                style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.textDark),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () {},
                child: Text('See all →',
                  style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.pink),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 230,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: songs.length,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (_, i) => SizedBox(width: 160, child: FeaturedCard(song: songs[i])),
            ),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

// ─── Playlist Header ───
class _PlaylistHeader extends StatelessWidget {
  final MusicProvider mp;
  const _PlaylistHeader({required this.mp});

  @override
  Widget build(BuildContext context) {
    final pl = mp.currentPlaylistId != null 
        ? mp.playlists.firstWhere((p) => p.id == mp.currentPlaylistId, orElse: () => mp.playlists.first)
        : null;
    if (pl == null) return const SizedBox();

    const colors = [
      [AppColors.blue, AppColors.pink],
      [Color(0xFF7C3AED), AppColors.blue],
      [AppColors.pink, Color(0xFFFF8C42)],
    ];
    final c = colors[pl.colorIndex % colors.length];

    return Container(
      margin: const EdgeInsets.fromLTRB(26, 22, 26, 0),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border, width: 1.5),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 20, offset: const Offset(0, 6))],
      ),
      child: Row(
        children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: c, begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: c.last.withValues(alpha: 0.4), blurRadius: 18, offset: const Offset(0, 6))],
            ),
            child: Center(child: Text(pl.emoji, style: const TextStyle(fontSize: 40))),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(pl.name,
                  style: GoogleFonts.nunito(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.textDark),
                ),
                const SizedBox(height: 4),
                Text('${pl.songIds.length} songs • Playlist',
                  style: GoogleFonts.outfit(fontSize: 13, color: AppColors.textLight),
                ),
                const SizedBox(height: 12),
                GradientButton(
                  label: 'Play All',
                  icon: Icons.play_arrow_rounded,
                  onTap: () {
                    if (pl.songIds.isNotEmpty) {
                      final s = mp.allSongs.firstWhere((s) => s.id == pl.songIds.first);
                      mp.playSong(s);
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Song List ───
class _SongListSection extends StatelessWidget {
  final MusicProvider mp;
  final List<Song> songs;
  const _SongListSection({required this.mp, required this.songs});

  @override
  Widget build(BuildContext context) {
    final titles = {
      AppView.home: '🎶 All Songs',
      AppView.trending: '📈 Trending',
      AppView.liked: '💗 Liked Songs',
      AppView.recent: '🕐 Recently Played',
      AppView.search: '🔍 Results',
      AppView.playlist: '🎵 Songs',
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 22, 26, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title + count
          Row(
            children: [
              Text(mp.searchQuery.isNotEmpty ? '🔍 Search Results' : (titles[mp.view] ?? '🎶 Songs'),
                style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.textDark),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGrad,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('${songs.length} tracks',
                  style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Genre chips
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: mp.genres.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => GenreChip(
                label: mp.genres[i],
                selected: mp.selectedGenre == mp.genres[i],
                onTap: () => mp.setGenre(mp.genres[i]),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Table header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                SizedBox(width: 32, child: Text('#', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textFaint, letterSpacing: 1))),
                const SizedBox(width: 10),
                const SizedBox(width: 44),
                const SizedBox(width: 14),
                Expanded(child: Text('TITLE', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textFaint, letterSpacing: 1))),
                SizedBox(width: 100, child: Text('GENRE', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textFaint, letterSpacing: 1))),
                const SizedBox(width: 50),
                SizedBox(width: 48, child: Text('TIME', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textFaint, letterSpacing: 1), textAlign: TextAlign.right)),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Songs
          if (songs.isEmpty)
            _EmptyState()
          else
            ...songs.asMap().entries.map((e) => SongTile(
              song: e.value,
              index: e.key,
              isPlaying: mp.isCurrentSong(e.value.id) && mp.isPlaying,
            )),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGrad,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: AppColors.pink.withValues(alpha: 0.3), blurRadius: 20)],
            ),
            child: const Center(child: Text('🎵', style: TextStyle(fontSize: 36))),
          ),
          const SizedBox(height: 16),
          Text('No songs found',
            style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textMid)),
          const SizedBox(height: 6),
          Text('Try a different search or filter',
            style: GoogleFonts.outfit(fontSize: 13, color: AppColors.textFaint)),
        ],
      ),
    ),
  );
}
