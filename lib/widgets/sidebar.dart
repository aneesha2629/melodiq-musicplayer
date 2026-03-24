// lib/widgets/sidebar.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/music_provider.dart';
import '../models/playlist.dart';
import '../theme/app_theme.dart';
import 'common_widgets.dart';

class AppSidebar extends StatelessWidget {
  const AppSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: AppColors.border, width: 1.5)),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 20, offset: const Offset(4, 0))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo
          _LogoSection(),
          const SizedBox(height: 8),
          // Navigation
          _NavSection(),
          const SizedBox(height: 8),
          // Divider
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Divider(color: AppColors.border, height: 1),
          ),
          const SizedBox(height: 12),
          // Playlists
          _PlaylistsSection(),
        ],
      ),
    );
  }
}

// ─── Logo ───
class _LogoSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
    child: Row(
      children: [
        Container(
          width: 42, height: 42,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGrad,
            borderRadius: BorderRadius.circular(13),
            boxShadow: [
              BoxShadow(color: AppColors.pink.withOpacity(.4), blurRadius: 14, offset: const Offset(0, 5)),
              BoxShadow(color: AppColors.blue.withOpacity(.2), blurRadius: 8),
            ],
          ),
          child: const Center(child: Text('🎵', style: TextStyle(fontSize: 22))),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GradientText(
              'MelodIQ',
              style: GoogleFonts.nunito(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -.3),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGrad,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text('PRO', style: GoogleFonts.outfit(fontSize: 8, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 1.5)),
            ),
          ],
        ),
      ],
    ),
  );
}

// ─── Nav ───
class _NavSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final mp = context.watch<MusicProvider>();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SbLabel('BROWSE'),
          _NavItem(icon: Icons.home_rounded,       label: 'Home',            active: mp.view == AppView.home,     onTap: () => mp.setView(AppView.home)),
          _NavItem(icon: Icons.trending_up_rounded, label: 'Trending',        active: mp.view == AppView.trending,  onTap: () => mp.setView(AppView.trending), badge: 'Hot'),
          _NavItem(icon: Icons.favorite_rounded,    label: 'Liked Songs',     active: mp.view == AppView.liked,    onTap: () => mp.setView(AppView.liked)),
          _NavItem(icon: Icons.history_rounded,     label: 'Recently Played', active: mp.view == AppView.recent,   onTap: () => mp.setView(AppView.recent)),
          _NavItem(icon: Icons.album_rounded,       label: 'Albums',          active: mp.view == AppView.search,   onTap: () => mp.setView(AppView.search)),
          const SizedBox(height: 8),
          _SbLabel('MUSIC LIBRARY'),
          _ImportMusicButton(),
        ],
      ),
    );
  }
}

class _SbLabel extends StatelessWidget {
  final String label;
  const _SbLabel(this.label);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
    child: Text(label,
      style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.8, color: AppColors.textFaint),
    ),
  );
}

class _NavItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  final String? badge;
  const _NavItem({required this.icon, required this.label, required this.active, required this.onTap, this.badge});
  @override State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _hov = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hov = true),
    onExit:  (_) => setState(() => _hov = false),
    child: GestureDetector(
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          gradient: widget.active ? AppColors.primaryGrad : null,
          color: !widget.active && _hov ? AppColors.surfaceCard : null,
          borderRadius: BorderRadius.circular(12),
          boxShadow: widget.active
              ? [BoxShadow(color: AppColors.pink.withOpacity(.28), blurRadius: 12, offset: const Offset(0, 4))]
              : null,
        ),
        child: Row(
          children: [
            Icon(widget.icon, size: 19, color: widget.active ? Colors.white : AppColors.textMid),
            const SizedBox(width: 12),
            Expanded(
              child: Text(widget.label,
                style: GoogleFonts.outfit(
                  fontSize: 13.5, fontWeight: FontWeight.w600,
                  color: widget.active ? Colors.white : AppColors.textMid,
                ),
              ),
            ),
            if (widget.badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: widget.active ? Colors.white.withOpacity(.25) : AppColors.pink,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(widget.badge!,
                  style: GoogleFonts.outfit(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 0.5),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

// ─── Playlists ───
class _PlaylistsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final mp = context.watch<MusicProvider>();

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 12, 8),
            child: Row(
              children: [
                Expanded(child: _SbLabel('MY PLAYLISTS')),
                GestureDetector(
                  onTap: () => _showCreateDialog(context, mp),
                  child: Container(
                    width: 28, height: 28,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGrad,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: mp.playlists.length,
              itemBuilder: (_, i) => _PlaylistRow(pl: mp.playlists[i]),
            ),
          ),
        ],
      ),
    );
  }

  void _showCreateDialog(BuildContext context, MusicProvider mp) {
    String name = '';
    String emoji = '🎵';
    const emojis = ['🎵','🎸','🎹','🎷','🎺','🥁','🎤','🎧','🌊','🔮','⚡','🌸','💫','💙','🌙','🎆','🦩','🎨'];

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setState) => Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GradientText('✨ New Playlist',
                  style: GoogleFonts.nunito(fontSize: 22, fontWeight: FontWeight.w900)),
                const SizedBox(height: 20),
                // Emoji grid
                Wrap(
                  spacing: 8, runSpacing: 8,
                  children: emojis.map((e) => GestureDetector(
                    onTap: () => setState(() => emoji = e),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        gradient: emoji == e ? AppColors.primaryGrad : null,
                        color: emoji == e ? null : AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: emoji == e ? Colors.transparent : AppColors.border, width: 1.5),
                      ),
                      child: Center(child: Text(e, style: const TextStyle(fontSize: 22))),
                    ),
                  )).toList(),
                ),
                const SizedBox(height: 16),
                // Name input
                TextField(
                  onChanged: (v) => name = v,
                  style: GoogleFonts.outfit(fontSize: 14, color: AppColors.textDark, fontWeight: FontWeight.w600),
                  decoration: InputDecoration(
                    hintText: 'Playlist name…',
                    hintStyle: GoogleFonts.outfit(color: AppColors.textFaint),
                    filled: true, fillColor: AppColors.surfaceCard,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.pink, width: 2),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Cancel', style: GoogleFonts.outfit(color: AppColors.textLight, fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(width: 10),
                    GradientButton(
                      label: 'Create',
                      icon: Icons.add_rounded,
                      onTap: () {
                        if (name.trim().isNotEmpty) {
                          mp.createPlaylist(name.trim(), emoji);
                          Navigator.pop(context);
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlaylistRow extends StatefulWidget {
  final Playlist pl;
  const _PlaylistRow({required this.pl});
  @override State<_PlaylistRow> createState() => _PlaylistRowState();
}

class _PlaylistRowState extends State<_PlaylistRow> {
  bool _hov = false;
  static const List<List<Color>> _colors = [
    [AppColors.blue, AppColors.pink],
    [Color(0xFF7C3AED), AppColors.blue],
    [AppColors.pink, Color(0xFFFF8C42)],
    [Color(0xFF0891B2), Color(0xFF7C3AED)],
    [Color(0xFF059669), AppColors.blue],
  ];

  @override
  Widget build(BuildContext context) {
    final mp = context.watch<MusicProvider>();
    final isActive = mp.view == AppView.playlist && mp.currentPlaylistId == widget.pl.id;
    final cols = _colors[widget.pl.colorIndex % _colors.length];

    return MouseRegion(
      onEnter: (_) => setState(() => _hov = true),
      onExit:  (_) => setState(() => _hov = false),
      child: GestureDetector(
        onTap: () {
          mp.setCurrentPlaylist(widget.pl.id);
          mp.setView(AppView.playlist);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.only(bottom: 3),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? AppColors.pink.withOpacity(.08) : (_hov ? AppColors.surfaceCard : null),
            borderRadius: BorderRadius.circular(12),
            border: isActive ? Border.all(color: AppColors.pink.withOpacity(.25), width: 1.5) : null,
          ),
          child: Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: cols, begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(child: Text(widget.pl.emoji, style: const TextStyle(fontSize: 20))),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.pl.name,
                      style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w800,
                        color: isActive ? AppColors.pink : AppColors.textDark),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text('${widget.pl.songIds.length} songs',
                      style: GoogleFonts.outfit(fontSize: 11, color: AppColors.textFaint),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Import Music Button ───
class _ImportMusicButton extends StatefulWidget {
  @override
  State<_ImportMusicButton> createState() => _ImportMusicButtonState();
}

class _ImportMusicButtonState extends State<_ImportMusicButton> {
  bool _isImporting = false;

  @override
  Widget build(BuildContext context) {
    final mp = context.read<MusicProvider>();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          // Import from Files
          GestureDetector(
            onTap: _isImporting ? null : () => _importFiles(mp),
            child: Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border, width: 1),
              ),
              child: Row(
                children: [
                  Icon(
                    _isImporting ? Icons.hourglass_empty : Icons.file_upload_outlined,
                    size: 19,
                    color: AppColors.textMid,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _isImporting ? 'Importing...' : 'Import Music Files',
                      style: GoogleFonts.outfit(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMid,
                      ),
                    ),
                  ),
                  if (mp.localSongs.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.pink,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${mp.localSongs.length}',
                        style: GoogleFonts.outfit(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          // Scan Device
          GestureDetector(
            onTap: _isImporting ? null : () => _scanDevice(mp),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border, width: 1),
              ),
              child: Row(
                children: [
                  Icon(
                    _isImporting ? Icons.hourglass_empty : Icons.search_rounded,
                    size: 19,
                    color: AppColors.textMid,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _isImporting ? 'Scanning...' : 'Scan Device',
                      style: GoogleFonts.outfit(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMid,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _importFiles(MusicProvider mp) async {
    setState(() => _isImporting = true);
    try {
      await mp.importAudioFiles();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Music files imported successfully!'),
            backgroundColor: AppColors.pink,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error importing files: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isImporting = false);
    }
  }

  Future<void> _scanDevice(MusicProvider mp) async {
    setState(() => _isImporting = true);
    try {
      await mp.scanDeviceForMusic();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Device scan completed!'),
            backgroundColor: AppColors.pink,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error scanning device: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isImporting = false);
    }
  }
}