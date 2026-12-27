import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';

/// 1v1 Coding Arena rooms and ELO leaderboard view powered by /api/arena/*.
class ArenaScreen extends ConsumerStatefulWidget {
  const ArenaScreen({super.key});

  @override
  ConsumerState<ArenaScreen> createState() => _ArenaScreenState();
}

class _ArenaScreenState extends ConsumerState<ArenaScreen> {
  List<ArenaRoomItem> _rooms = const [];
  List<ArenaLeaderboardItem> _leaders = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final api = ref.read(apiClientProvider);
    final results = await Future.wait([
      api.getArenaRooms(),
      api.getArenaLeaderboard(top: 10),
    ]);
    if (!mounted) return;
    setState(() {
      _rooms = results[0] as List<ArenaRoomItem>;
      _leaders = results[1] as List<ArenaLeaderboardItem>;
      _error = _rooms.isEmpty ? api.lastErrorMessage : null;
      _loading = false;
    });
  }

  Future<void> _joinRoom(ArenaRoomItem room) async {
    final auth = ref.read(authProvider);
    final s = ref.read(stringsProvider);
    final playerName = auth.user?.username.trim().isNotEmpty == true
        ? auth.user!.username.trim()
        : 'Guest-${DateTime.now().millisecondsSinceEpoch % 1000}';
    final ok = await ref.read(apiClientProvider).joinArenaRoom(
          roomCode: room.roomCode,
          playerName: playerName,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? s.t('Đã vào phòng ${room.roomCode} ($playerName)', 'Joined ${room.roomCode} ($playerName)')
              : s.t('Không thể vào phòng lúc này.', 'Could not join room right now.'),
        ),
      ),
    );
    if (ok) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('Đấu trường Code 1v1', 'Coding Arena')),
        actions: [
          IconButton(
            tooltip: s.retry,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _load,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(AppTokens.spaceLg),
          children: [
            if (_loading && _rooms.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null && _rooms.isEmpty)
              DevCard(
                borderColor: AppTokens.warning,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.t('Chưa kết nối được Đấu trường.', 'Could not load Coding Arena.'),
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(_error!, style: TextStyle(fontSize: 12, color: context.textSecondary)),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _load,
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      label: Text(s.retry),
                    ),
                  ],
                ),
              )
            else ...[
              Text(
                s.t('Phòng thi đấu đang mở', 'Active Rooms'),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(color: context.textPrimary),
              ),
              const SizedBox(height: 8),
              for (final room in _rooms) ...[
                DevCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          DotBadge(
                            label: room.roomCode,
                            dotColor: room.status.toLowerCase().contains('finish')
                                ? AppTokens.success
                                : AppTokens.primary,
                            compact: true,
                          ),
                          const Spacer(),
                          Text(
                            '${room.playerCount} ${s.t('người', 'players')}',
                            style: TextStyle(fontSize: 12, color: context.textSecondary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        room.title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(color: context.textPrimary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${room.difficulty} • ${room.status}',
                        style: TextStyle(fontSize: 12, color: context.textMuted),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => _joinRoom(room),
                          icon: const Icon(Icons.login_rounded, size: 16),
                          label: Text(s.t('Vào phòng', 'Join Room')),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
              if (_leaders.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  s.t('Bảng xếp hạng ELO', 'ELO Leaderboard'),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(color: context.textPrimary),
                ),
                const SizedBox(height: 8),
                DevCard(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    children: [
                      for (var i = 0; i < _leaders.length; i++) ...[
                        if (i > 0) Divider(height: 1, color: context.borderSubtle),
                        ListTile(
                          dense: true,
                          leading: Text(
                            '#${i + 1}',
                            style: TextStyle(
                              fontFamily: AppTokens.monoFontFamily,
                              fontWeight: FontWeight.w700,
                              color: i == 0 ? AppTokens.warning : context.textSecondary,
                            ),
                          ),
                          title: Text(_leaders[i].playerName, maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text('${_leaders[i].wins}W / ${_leaders[i].losses}L'),
                          trailing: Text(
                            '${_leaders[i].eloRating} ELO',
                            style: TextStyle(
                              fontFamily: AppTokens.monoFontFamily,
                              fontWeight: FontWeight.w700,
                              color: context.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
