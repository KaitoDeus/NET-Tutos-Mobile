import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';

/// Community Activity Feed view powered by /api/activity.
class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key});

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
  List<ActivityFeedEntry> _items = const [];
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
    final list = await api.getActivityFeed(limit: 25);
    if (!mounted) return;
    setState(() {
      _items = list;
      _error = list.isEmpty ? api.lastErrorMessage : null;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('Hoạt động cộng đồng', 'Activity Feed')),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(AppTokens.spaceLg),
          children: [
            if (_loading && _items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null && _items.isEmpty)
              DevCard(
                borderColor: AppTokens.warning,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.t('Không tải được hoạt động gần đây.', 'Could not load activity feed.')),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _load,
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      label: Text(s.retry),
                    ),
                  ],
                ),
              )
            else if (_items.isEmpty)
              DevCard(
                child: Text(s.t('Chưa có hoạt động nào.', 'No recent activity yet.')),
              )
            else
              for (final item in _items) ...[
                DevCard(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.bolt_rounded, size: 18, color: AppTokens.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.userDisplayName,
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(color: context.textPrimary),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.title,
                              style: TextStyle(fontSize: 13, color: context.textSecondary),
                            ),
                            if (item.timeAgo.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                item.timeAgo,
                                style: TextStyle(fontSize: 11.5, color: context.textMuted),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (item.xpEarned > 0)
                        DotBadge(
                          label: '+${item.xpEarned} XP',
                          dotColor: AppTokens.warning,
                          compact: true,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
          ],
        ),
      ),
    );
  }
}
