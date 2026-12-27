import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';

/// Capstone Projects catalog powered by /api/projects.
class ProjectsScreen extends ConsumerStatefulWidget {
  const ProjectsScreen({super.key});

  @override
  ConsumerState<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends ConsumerState<ProjectsScreen> {
  List<CapstoneProjectItem> _projects = const [];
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
    final list = await api.getCapstoneProjects();
    if (!mounted) return;
    setState(() {
      _projects = list;
      _error = list.isEmpty ? api.lastErrorMessage : null;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('Đồ án Capstone', 'Capstone Projects')),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(AppTokens.spaceLg),
          children: [
            if (_loading && _projects.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null && _projects.isEmpty)
              DevCard(
                borderColor: AppTokens.warning,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.t('Không tải được danh sách đồ án.', 'Could not load projects.')),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _load,
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      label: Text(s.retry),
                    ),
                  ],
                ),
              )
            else if (_projects.isEmpty)
              DevCard(
                child: Text(s.t('Chưa có đồ án nào.', 'No capstone projects published yet.')),
              )
            else
              for (final p in _projects) ...[
                DevCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          DotBadge(label: p.level, dotColor: AppTokens.primary, compact: true),
                          const Spacer(),
                          Text(
                            '+${p.rewardXp} XP',
                            style: const TextStyle(
                              fontFamily: AppTokens.monoFontFamily,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppTokens.warning,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        p.title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(color: context.textPrimary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        p.shortDescription,
                        style: TextStyle(fontSize: 13, color: context.textSecondary, height: 1.4),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${p.techStack} • ~${p.estimatedHours}h • ${p.totalSubmissions} ${s.t('bài nộp', 'submissions')}',
                        style: TextStyle(
                          fontFamily: AppTokens.monoFontFamily,
                          fontSize: 11.5,
                          color: context.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
          ],
        ),
      ),
    );
  }
}
