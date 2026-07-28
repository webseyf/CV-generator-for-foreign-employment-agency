import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../../domain/models/applicant_model.dart';
import '../providers/applicants_list_provider.dart';
import '../providers/applicant_form_provider.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../providers/cv_pdf_generator.dart';
import '../providers/cv_png_generator.dart';
import '../../../dashboard/data/dashboard_repository.dart';
import '../../../dashboard/domain/models/recent_file_model.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';

import '../../../../core/utils/file_utils.dart';
import '../../../../core/utils/shortcut_handler.dart';


class ApplicantsListView extends ConsumerStatefulWidget {
  const ApplicantsListView({super.key});

  @override
  ConsumerState<ApplicantsListView> createState() => _ApplicantsListViewState();
}

class _ApplicantsListViewState extends ConsumerState<ApplicantsListView> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(applicantsListProvider.notifier).loadApplicants();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _triggerSearchFocus() {
    _searchFocusNode.requestFocus();
  }

  Future<void> _deleteConfirm(BuildContext context, Applicant applicant) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Applicant Profile?'),
        content: Text('Are you sure you want to delete the profile of "${applicant.fullName}"? This will permanently remove their records from the local database.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(applicantsListProvider.notifier).deleteApplicant(applicant.id);
      // Refresh dashboard stats
      ref.read(dashboardProvider.notifier).loadDashboard();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Applicant deleted successfully.')),
        );
      }
    }
  }

  Future<void> _duplicate(Applicant applicant) async {
    final dup = await ref.read(applicantsListProvider.notifier).duplicateApplicant(applicant);
    ref.read(dashboardProvider.notifier).loadDashboard();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Duplicated profile into "${dup.fullName}"')),
      );
    }
  }

  Future<void> _openFolder(Applicant applicant) async {
    final settings = ref.read(settingsProvider).value;
    if (settings == null) return;
    final docDir = settings.defaultSaveFolder.isNotEmpty 
        ? settings.defaultSaveFolder
        : p.join((await getApplicationDocumentsDirectory()).path, 'CV Generator', 'Applicants');
    final applicantDir = p.join(docDir, applicant.fullName.replaceAll(' ', '_'));
    await FileUtils.openFolder(applicantDir);
  }

  Future<void> _generateFiles(Applicant applicant) async {
    final settings = ref.read(settingsProvider);
    settings.whenData((settings) async {
      try {
        final pdfBytes = await CvPdfGenerator.generate(applicant, settings);

        final docDir = settings.defaultSaveFolder.isNotEmpty 
            ? Directory(settings.defaultSaveFolder)
            : Directory(p.join((await getApplicationDocumentsDirectory()).path, 'CV Generator', 'Applicants'));

        final applicantDir = Directory(p.join(docDir.path, applicant.fullName.replaceAll(' ', '_')));
        if (!await applicantDir.exists()) {
          await applicantDir.create(recursive: true);
        }

        // Write PDF
        final pdfPath = p.join(applicantDir.path, 'CV.pdf');
        await File(pdfPath).writeAsBytes(pdfBytes);

        // Track in Recent Files
        final dashboardRepo = DashboardRepository();
        await dashboardRepo.addRecentFile(RecentFile(
          id: p.basename(pdfPath) + applicant.id,
          applicantId: applicant.id,
          applicantName: applicant.fullName,
          filePath: pdfPath,
          fileType: 'pdf',
          generatedAt: DateTime.now(),
        ));

        // Write PNG
        final pngPaths = await CvPngGenerator.generatePngs(pdfBytes, applicantDir.path);
        if (pngPaths.isNotEmpty) {
          await dashboardRepo.addRecentFile(RecentFile(
            id: p.basename(pngPaths.first) + applicant.id,
            applicantId: applicant.id,
            applicantName: applicant.fullName,
            filePath: pngPaths.first,
            fileType: 'png',
            generatedAt: DateTime.now(),
          ));
        }

        // Refresh lists & dashboard
        ref.read(dashboardProvider.notifier).loadDashboard();
        ref.read(applicantsListProvider.notifier).loadApplicants();

        if (settings.autoOpen) {
          await FileUtils.openFolder(applicantDir.path);
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Generated files successfully under: ${applicantDir.path}')),
          );
        }
      } catch (e) {
        if (mounted) {
          final isLocked = e.toString().contains('used by another process') ||
              e.toString().contains('OS Error: 32') ||
              e.toString().contains('FileSystemException') ||
              e.toString().contains('PathAccessException');
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text(isLocked ? 'File is Busy / Locked' : 'Generation Error'),
              content: Text(isLocked 
                ? 'The PDF or image file you are trying to overwrite is currently open in another program (like Kingsoft PDF Reader, Adobe Acrobat, or Photo Viewer).\n\nPlease close the PDF file in that program and try generating again.'
                : 'Failed to compile files. Detail: $e'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
              ],
            ),
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final listAsync = ref.watch(applicantsListProvider);

    return GlobalShortcutHandler(
      onSearch: _triggerSearchFocus,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Applicants Catalog', style: TextStyle(fontWeight: FontWeight.bold)),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: ElevatedButton.icon(
                onPressed: () {
                  ref.read(applicantFormProvider.notifier).reset();
                  context.go('/applicants/new');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.add),
                label: const Text('New Profile'),
              ),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Search bar
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.search, color: Colors.grey),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          focusNode: _searchFocusNode,
                          decoration: const InputDecoration(
                            hintText: 'Search by candidate Name, Passport Number, Nationality or Position...',
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            fillColor: Colors.transparent,
                            filled: false,
                          ),
                          onChanged: (val) {
                            ref.read(applicantsListProvider.notifier).loadApplicants(query: val);
                          },
                        ),
                      ),
                      if (_searchController.text.isNotEmpty)
                        IconButton(
                          onPressed: () {
                            _searchController.clear();
                            ref.read(applicantsListProvider.notifier).loadApplicants();
                          },
                          icon: const Icon(Icons.clear),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Data Catalog
              Expanded(
                child: Card(
                  child: listAsync.when(
                    data: (list) {
                      if (list.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.person_search, size: 72, color: Colors.grey.shade400),
                              const SizedBox(height: 16),
                              Text(
                                _searchController.text.isEmpty
                                    ? 'No applicant records found'
                                    : 'No records matched your search query',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.grey),
                              ),
                              const SizedBox(height: 10),
                              if (_searchController.text.isEmpty)
                                ElevatedButton(
                                  onPressed: () => context.go('/applicants/new'),
                                  child: const Text('Create First Applicant'),
                                ),
                            ],
                          ),
                        );
                      }

                      return SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                        child: Theme(
                          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                          child: DataTable(
                            horizontalMargin: 20,
                            columnSpacing: 24,
                            headingTextStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            dataRowMaxHeight: 65,
                            dataRowMinHeight: 55,
                            columns: const [
                              DataColumn(label: Text('Photo')),
                              DataColumn(label: Text('Candidate Name')),
                              DataColumn(label: Text('Passport No.')),
                              DataColumn(label: Text('Position')),
                              DataColumn(label: Text('Nationality')),
                              DataColumn(label: Text('Date Created')),
                              DataColumn(label: Text('Actions')),
                            ],
                            rows: list.map((applicant) {
                              final hasPhoto = applicant.fullBodyPhotoPath.isNotEmpty && File(applicant.fullBodyPhotoPath).existsSync();
                              
                              return DataRow(
                                cells: [
                                  // Photo thumbnail
                                  DataCell(
                                    Container(
                                      width: 42,
                                      height: 52,
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade200,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(color: Colors.grey.shade300),
                                        image: hasPhoto
                                            ? DecorationImage(
                                                image: FileImage(File(applicant.fullBodyPhotoPath)),
                                                fit: BoxFit.cover,
                                              )
                                            : null,
                                      ),
                                      child: !hasPhoto
                                          ? const Icon(Icons.person, size: 24, color: Colors.grey)
                                          : null,
                                    ),
                                  ),

                                  // Name
                                  DataCell(
                                    Text(
                                      applicant.fullName,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                  ),

                                  // Passport
                                  DataCell(
                                    Text(
                                      applicant.passportNumber,
                                      style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                                    ),
                                  ),

                                  // Position
                                  DataCell(
                                    Chip(
                                      label: Text(applicant.position, style: const TextStyle(fontSize: 11)),
                                      padding: EdgeInsets.zero,
                                      visualDensity: VisualDensity.compact,
                                    ),
                                  ),

                                  // Nationality
                                  DataCell(Text(applicant.nationality)),

                                  // Date Created
                                  DataCell(
                                    Text(
                                      DateFormat('yyyy-MM-dd HH:mm').format(applicant.createdAt),
                                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                                    ),
                                  ),

                                  // Actions
                                  DataCell(
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          tooltip: 'Edit Profile',
                                          icon: const Icon(Icons.edit, size: 18),
                                          onPressed: () {
                                            ref.read(applicantFormProvider.notifier).setApplicant(applicant);
                                            context.go('/applicants/edit/${applicant.id}');
                                          },
                                        ),
                                        IconButton(
                                          tooltip: 'Duplicate',
                                          icon: const Icon(Icons.copy, size: 18),
                                          onPressed: () => _duplicate(applicant),
                                        ),
                                        IconButton(
                                          tooltip: 'Generate PDF & PNG',
                                          icon: const Icon(Icons.picture_as_pdf, color: Colors.indigo, size: 18),
                                          onPressed: () => _generateFiles(applicant),
                                        ),
                                        IconButton(
                                          tooltip: 'Open Folder Location',
                                          icon: const Icon(Icons.folder_open, color: Colors.teal, size: 18),
                                          onPressed: () => _openFolder(applicant),
                                        ),
                                        IconButton(
                                          tooltip: 'Delete Profile',
                                          icon: const Icon(Icons.delete, color: Colors.red, size: 18),
                                          onPressed: () => _deleteConfirm(context, applicant),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (err, _) => Center(child: Text('Error loading catalog: $err')),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
