import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:path/path.dart' as p;
import '../providers/dashboard_provider.dart';
import '../../../applicants/presentation/providers/applicant_form_provider.dart';
import '../../../applicants/domain/models/applicant_model.dart';
import '../../../../core/utils/file_utils.dart';

class DashboardView extends ConsumerStatefulWidget {
  const DashboardView({super.key});

  @override
  ConsumerState<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends ConsumerState<DashboardView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(dashboardProvider.notifier).loadDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dashboardAsync = ref.watch(dashboardProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Belqora Agency CV Engine', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: dashboardAsync.when(
        data: (data) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome banner
                Text(
                  'Welcome, Officer',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const Text(
                  'Manage applicant registration profiles and auto-generate clean job resumes.',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 24),

                // Top metric cards row
                Row(
                  children: [
                    _buildStatCard(
                      context,
                      icon: Icons.people_alt_rounded,
                      title: 'Total Registered Candidates',
                      value: '${data.totalApplicants}',
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 20),
                    _buildStatCard(
                      context,
                      icon: Icons.history_edu_rounded,
                      title: "Today's Generated CVs",
                      value: '${data.todayGeneratedCvs}',
                      color: Colors.teal,
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Container(
                        height: 120,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Theme.of(context).colorScheme.primary,
                              Theme.of(context).colorScheme.primary.withOpacity(0.8),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              ref.read(applicantFormProvider.notifier).reset();
                              context.go('/applicants/new');
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: const Padding(
                              padding: EdgeInsets.all(20),
                              child: Row(
                                children: [
                                  Icon(Icons.add_circle_outline_rounded, size: 48, color: Colors.white),
                                  SizedBox(width: 16),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'New Applicant CV',
                                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                                      ),
                                      Text(
                                        'Fill form and generate files in 2 mins',
                                        style: TextStyle(color: Colors.white70, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // Lower Layout Split
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Panel 1: Recent Applicants
                    Expanded(
                      flex: 4,
                      child: _buildRecentApplicantsPanel(context, data.recentApplicants),
                    ),
                    const SizedBox(width: 20),

                    // Panel 2: Recent Generated Files
                    Expanded(
                      flex: 3,
                      child: _buildRecentFilesPanel(context, data.recentFiles),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error loading dashboard: $err')),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(value, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                    Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey, overflow: TextOverflow.ellipsis)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentApplicantsPanel(BuildContext context, List<Applicant> list) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Recent Applicants', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                TextButton(
                  onPressed: () => context.go('/applicants'),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (list.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Text('No applicants registered yet.', style: TextStyle(color: Colors.grey)),
                ),
              )
            else
              Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: DataTable(
                  horizontalMargin: 8,
                  columnSpacing: 16,
                  columns: const [
                    DataColumn(label: Text('Name')),
                    DataColumn(label: Text('Passport')),
                    DataColumn(label: Text('Position')),
                    DataColumn(label: Text('Actions')),
                  ],
                  rows: list.map((applicant) {
                    return DataRow(
                      cells: [
                        DataCell(Text(applicant.fullName, style: const TextStyle(fontWeight: FontWeight.bold))),
                        DataCell(Text(applicant.passportNumber)),
                        DataCell(Text(applicant.position)),
                        DataCell(
                          IconButton(
                            icon: const Icon(Icons.edit, size: 16),
                            onPressed: () {
                              ref.read(applicantFormProvider.notifier).setApplicant(applicant);
                              context.go('/applicants/edit/${applicant.id}');
                            },
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentFilesPanel(BuildContext context, List<dynamic> list) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Recent Generated Files', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            if (list.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Text('No files generated recently.', style: TextStyle(color: Colors.grey)),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: list.length,
                separatorBuilder: (_, __) => const Divider(height: 12),
                itemBuilder: (context, index) {
                  final recent = list[index];
                  final isPdf = recent.fileType == 'pdf';
                  
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      isPdf ? Icons.picture_as_pdf : Icons.image,
                      color: isPdf ? Colors.red : Colors.blue,
                      size: 28,
                    ),
                    title: Text(
                      recent.applicantName,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    subtitle: Text(
                      'Generated ${DateFormat('HH:mm').format(recent.generatedAt)}',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Open File',
                          icon: const Icon(Icons.open_in_new, size: 16),
                          onPressed: () => FileUtils.openFile(recent.filePath),
                        ),
                        IconButton(
                          tooltip: 'Open Folder',
                          icon: const Icon(Icons.folder, size: 16),
                          onPressed: () => FileUtils.openFolder(p.dirname(recent.filePath)),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
