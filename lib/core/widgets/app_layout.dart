import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/settings/presentation/providers/settings_provider.dart';

class AppLayout extends ConsumerWidget {
  final Widget child;

  const AppLayout({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentRoute = GoRouterState.of(context).matchedLocation;
    final settingsAsync = ref.watch(settingsProvider);

    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          Container(
            width: 250,
            color: Theme.of(context).colorScheme.brightness == Brightness.light
                ? Colors.white
                : const Color(0xFF1E1E1E),
            child: Column(
              children: [
                // Agency Logo & Header Area
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.description_rounded,
                          color: Theme.of(context).colorScheme.primary,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: settingsAsync.when(
                          data: (settings) => Text(
                            settings.agencyName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          loading: () => const Text('Loading...'),
                          error: (_, __) => const Text('CV Generator'),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                const SizedBox(height: 16),

                // Navigation Items
                _buildNavItem(
                  context,
                  icon: Icons.dashboard_rounded,
                  label: 'Dashboard',
                  route: '/',
                  isSelected: currentRoute == '/',
                ),
                _buildNavItem(
                  context,
                  icon: Icons.people_rounded,
                  label: 'Applicants',
                  route: '/applicants',
                  isSelected: currentRoute.startsWith('/applicants') && !currentRoute.endsWith('/new'),
                ),
                _buildNavItem(
                  context,
                  icon: Icons.person_add_rounded,
                  label: 'New Applicant',
                  route: '/applicants/new',
                  isSelected: currentRoute == '/applicants/new',
                ),
                _buildNavItem(
                  context,
                  icon: Icons.settings_rounded,
                  label: 'Settings',
                  route: '/settings',
                  isSelected: currentRoute == '/settings',
                ),

                const Spacer(),
                const Divider(height: 1),

                // Agency Footer details
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      settingsAsync.when(
                        data: (settings) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              settings.phone,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                            ),
                            Text(
                              settings.email,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                            ),
                          ],
                        ),
                        loading: () => const SizedBox(),
                        error: (_, __) => const SizedBox(),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'v1.0.0 (Windows Active)',
                        style: TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const VerticalDivider(width: 1, thickness: 1),

          // Main Screen Content
          Expanded(
            child: Container(
              color: Theme.of(context).colorScheme.background,
              child: child,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String route,
    required bool isSelected,
  }) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        onTap: () => context.go(route),
        selected: isSelected,
        leading: Icon(
          icon,
          color: isSelected ? theme.colorScheme.primary : Colors.grey,
        ),
        title: Text(
          label,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? theme.colorScheme.primary : theme.textTheme.bodyLarge?.color,
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        selectedTileColor: theme.colorScheme.primary.withOpacity(0.08),
        dense: true,
      ),
    );
  }
}
