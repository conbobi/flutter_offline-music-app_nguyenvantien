import 'package:flutter/material.dart';
import 'package:offline_music_player/models/song_model.dart';
import 'package:offline_music_player/providers/audio_provider.dart';
import 'package:offline_music_player/screens/playlist_screen.dart';
import 'package:offline_music_player/services/permission_service.dart';
import 'package:offline_music_player/services/playlist_service.dart';
import 'package:offline_music_player/utils/constants.dart';
import 'package:offline_music_player/widgets/mini_player.dart';
import 'package:offline_music_player/widgets/song_tile.dart';
import 'package:offline_music_player/widgets/marquee_text.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PlaylistService _playlistService = PlaylistService();
  final PermissionService _permissionService = PermissionService();
  final TextEditingController _searchController = TextEditingController();

  List<SongModel> _allSongs = [];
  List<SongModel> _displaySongs = [];

  bool _isLoading = true;
  bool _hasPermission = false;
  bool _isSearching = false;

  SongSortBy _sortBy = SongSortBy.title;
  bool _ascending = true;

  String? _selectedArtist;
  String? _selectedAlbum;

  bool _restoredSession = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_applyFilters);
    _initializeApp();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _initializeApp() async {
    _hasPermission = await _permissionService.hasPermissions();

    if (!_hasPermission) {
      _hasPermission = await _permissionService.requestNeededPermissions();
    }

    if (_hasPermission) {
      await _loadSongs();
      await _restoreLastSessionOnce();
    }

    setState(() => _isLoading = false);
  }

  Future<void> _restoreLastSessionOnce() async {
    if (_restoredSession) return;
    _restoredSession = true;
    if (!mounted) return;
    await context.read<AudioProvider>().restoreLastSession(_allSongs);
  }

  Future<void> _loadSongs() async {
    final songs = await _playlistService.getAllSongs(
      sortBy: _sortBy,
      ascending: _ascending,
    );
    setState(() => _allSongs = songs);
    _applyFilters();
  }

  void _applyFilters() {
    final query = _searchController.text.toLowerCase();

    List<SongModel> result = List.from(_allSongs);

    if (query.isNotEmpty) {
      result = result.where((s) =>
          s.title.toLowerCase().contains(query) ||
          s.artist.toLowerCase().contains(query) ||
          (s.album ?? '').toLowerCase().contains(query)).toList();
    }

    if (_selectedArtist != null) {
      result = result.where((s) => s.artist == _selectedArtist).toList();
    }

    if (_selectedAlbum != null) {
      result = result.where((s) => s.album == _selectedAlbum).toList();
    }

    setState(() => _displaySongs = result);
  }

Future<void> _showSortSheet() async {
  await showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.card,
    builder: (_) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Sort by',
                style: TextStyle(color: AppColors.text, fontSize: 16),
              ),
            ),
            _sortItem('Title', SongSortBy.title),
            _sortItem('Artist', SongSortBy.artist),
            _sortItem('Album', SongSortBy.album),
            _sortItem('Date Added', SongSortBy.dateAdded),
            const Divider(),
            SwitchListTile(
              title: const Text(
                'Ascending',
                style: TextStyle(color: AppColors.text),
              ),
              value: _ascending,
              onChanged: (v) async {
                setState(() => _ascending = v);
                Navigator.pop(context);
                await _loadSongs();
              },
            ),
          ],
        ),
      );
    },
  );
}

Widget _sortItem(String title, SongSortBy value) {
  final selected = _sortBy == value;

  return ListTile(
    title: Text(title, style: const TextStyle(color: AppColors.text)),
    trailing:
        selected ? const Icon(Icons.check, color: AppColors.primary) : null,
    onTap: () async {
      setState(() => _sortBy = value);
      Navigator.pop(context);
      await _loadSongs();
    },
  );
}
Future<void> _showFilterSheet() async {
  final artists = _playlistService.extractArtists(_allSongs);
  final albums = _playlistService.extractAlbums(_allSongs);

  await showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.card,
    isScrollControlled: true,
    builder: (_) {
      String? tempArtist = _selectedArtist;
      String? tempAlbum = _selectedAlbum;

      return StatefulBuilder(
        builder: (context, setModal) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Filter',
                  style: TextStyle(color: AppColors.text, fontSize: 16),
                ),
                const SizedBox(height: 12),

                /// Artist
                DropdownButtonFormField<String>(
                  value: tempArtist,
                  dropdownColor: AppColors.card,
                  decoration: const InputDecoration(
                    labelText: 'Artist',
                    labelStyle: TextStyle(color: AppColors.subtitle),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('All artists',
                          style: TextStyle(color: AppColors.text)),
                    ),
                    ...artists.map(
                      (a) => DropdownMenuItem(
                        value: a,
                        child: Text(a,
                            style:
                                const TextStyle(color: AppColors.text)),
                      ),
                    ),
                  ],
                  onChanged: (v) => setModal(() => tempArtist = v),
                ),

                const SizedBox(height: 12),

                /// Album
                DropdownButtonFormField<String>(
                  value: tempAlbum,
                  dropdownColor: AppColors.card,
                  decoration: const InputDecoration(
                    labelText: 'Album',
                    labelStyle: TextStyle(color: AppColors.subtitle),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('All albums',
                          style: TextStyle(color: AppColors.text)),
                    ),
                    ...albums.map(
                      (a) => DropdownMenuItem(
                        value: a,
                        child: Text(a,
                            style:
                                const TextStyle(color: AppColors.text)),
                      ),
                    ),
                  ],
                  onChanged: (v) => setModal(() => tempAlbum = v),
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() {
                            _selectedArtist = null;
                            _selectedAlbum = null;
                          });
                          _applyFilters();
                          Navigator.pop(context);
                        },
                        child: const Text('Clear'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _selectedArtist = tempArtist;
                            _selectedAlbum = tempAlbum;
                          });
                          _applyFilters();
                          Navigator.pop(context);
                        },
                        child: const Text('Apply'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : !_hasPermission
                      ? _buildPermissionDenied()
                      : _allSongs.isEmpty
                          ? _buildNoSongs()
                          : _buildContent(),
            ),
            Consumer<AudioProvider>(
              builder: (_, p, __) =>
                  p.currentSong == null ? const SizedBox() : const MiniPlayer(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Consumer<AudioProvider>(
      builder: (_, audioProvider, __) {
        final song = audioProvider.currentSong;

        return ListView(
          children: [
            _buildTopBar(),

            if (song != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                child: Container(
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.accent],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: MarqueeText(
                    text: song.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

            ..._displaySongs.map(
              (song) => SongTile(
                song: song,
                onTap: () {
                  final index =
                      _allSongs.indexWhere((s) => s.id == song.id);
                  if (index != -1) {
                    context.read<AudioProvider>()
                        .setPlaylist(_allSongs, index);
                  }
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'APP Tiến',
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.search, color: AppColors.accent),
                onPressed: () => setState(() => _isSearching = true),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
        ],
      ),
    );
  }

  Widget _buildPermissionDenied() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.music_off, size: 80, color: Colors.grey),
          const SizedBox(height: 20),
          const Text(
            'Permission Required',
            style: TextStyle(color: AppColors.text, fontSize: 20),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () async => openAppSettings(),
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  Widget _buildNoSongs() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.music_note, size: 80, color: Colors.grey),
          SizedBox(height: 20),
          Text(
            'No Music Found',
            style: TextStyle(color: AppColors.text, fontSize: 20),
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppColors.accent, size: 18),
              const SizedBox(width: 6),
              Text(label,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontWeight: FontWeight.w500,
                  )),
            ],
          ),
        ),
      ),
    );
  }
}
