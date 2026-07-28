import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../../domain/models/applicant_model.dart';
import '../providers/applicant_form_provider.dart';
import '../providers/applicants_list_provider.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../providers/cv_pdf_generator.dart';
import '../providers/cv_png_generator.dart';
import '../../../dashboard/data/dashboard_repository.dart';
import '../../../dashboard/domain/models/recent_file_model.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';


import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/utils/shortcut_handler.dart';
import '../../../../core/utils/file_utils.dart';

import 'package:printing/printing.dart';

class ApplicantFormView extends ConsumerStatefulWidget {
  final String? id; // Null for "New", non-null for "Edit"

  const ApplicantFormView({super.key, this.id});

  @override
  ConsumerState<ApplicantFormView> createState() => _ApplicantFormViewState();
}

class _ApplicantFormViewState extends ConsumerState<ApplicantFormView> {
  final _formKey = GlobalKey<FormState>();

  // Text Controllers to bind local UI state
  late TextEditingController _nameController;
  late TextEditingController _addressController;
  late TextEditingController _regionController;
  late TextEditingController _ageController;
  late TextEditingController _childrenController;
  late TextEditingController _heightController;
  late TextEditingController _weightController;
  late TextEditingController _passportNoController;
  late TextEditingController _placeIssueController;
  late TextEditingController _positionController;
  late TextEditingController _salaryController;
  late TextEditingController _contractController;
  late TextEditingController _prevCountryController;
  late TextEditingController _prevPeriodController;
  late TextEditingController _prevRemarksController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _addressController = TextEditingController();
    _regionController = TextEditingController();
    _ageController = TextEditingController();
    _childrenController = TextEditingController();
    _heightController = TextEditingController();
    _weightController = TextEditingController();
    _passportNoController = TextEditingController();
    _placeIssueController = TextEditingController();
    _positionController = TextEditingController();
    _salaryController = TextEditingController();
    _contractController = TextEditingController();
    _prevCountryController = TextEditingController();
    _prevPeriodController = TextEditingController();
    _prevRemarksController = TextEditingController();

    // Schedule post-frame loading of existing applicant if editing
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.id != null) {
        _loadApplicantData();
      } else {
        ref.read(applicantFormProvider.notifier).reset();
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _regionController.dispose();
    _ageController.dispose();
    _childrenController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _passportNoController.dispose();
    _placeIssueController.dispose();
    _positionController.dispose();
    _salaryController.dispose();
    _contractController.dispose();
    _prevCountryController.dispose();
    _prevPeriodController.dispose();
    _prevRemarksController.dispose();
    super.dispose();
  }

  Future<void> _loadApplicantData() async {
    final repo = ref.read(applicantsRepositoryProvider);
    final applicant = await repo.getApplicantById(widget.id!);
    if (applicant != null) {
      ref.read(applicantFormProvider.notifier).setApplicant(applicant);
      _syncControllersToModel(applicant);
    }
  }

  void _syncControllersToModel(dynamic applicant) {
    setState(() {
      _nameController.text = applicant.fullName;
      _addressController.text = applicant.address;
      _regionController.text = applicant.religion; // database religion is mapped
      _ageController.text = '${applicant.age}';
      _childrenController.text = '${applicant.numberOfChildren}';
      _heightController.text = '${applicant.height.round()}';
      _weightController.text = '${applicant.weight.round()}';
      _passportNoController.text = applicant.passportNumber;
      _placeIssueController.text = applicant.passportPlaceOfIssue;
      _positionController.text = applicant.position;
      _salaryController.text = applicant.monthlySalary;
      _contractController.text = applicant.contractPeriod;
      _prevCountryController.text = applicant.prevCountry;
      _prevPeriodController.text = applicant.prevPeriod;
      _prevRemarksController.text = applicant.prevRemarks;
    });
  }

  Future<void> _selectDate(BuildContext context, DateTime initialDate, Function(DateTime) onSelected) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      onSelected(picked);
    }
  }

  Future<void> _handlePhotoUpload(bool isFullBody) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );
    if (result != null && result.files.single.path != null) {
      final pickedPath = result.files.single.path!;
      
      ref.read(applicantFormProvider.notifier).updateField((app) {
        return isFullBody
            ? app.copyWith(fullBodyPhotoPath: pickedPath)
            : app.copyWith(passportPhotoPath: pickedPath);
      });
    }
  }

  Future<void> _triggerSave() async {
    if (_formKey.currentState!.validate()) {
      final currentForm = ref.read(applicantFormProvider);

      // Copy values from controllers to model
      final updated = currentForm.copyWith(
        fullName: _nameController.text,
        address: _addressController.text,
        religion: _regionController.text,
        age: int.tryParse(_ageController.text) ?? 26,
        numberOfChildren: int.tryParse(_childrenController.text) ?? 0,
        height: double.tryParse(_heightController.text) ?? 165.0,
        weight: double.tryParse(_weightController.text) ?? 60.0,
        passportNumber: _passportNoController.text,
        passportPlaceOfIssue: _placeIssueController.text,
        position: _positionController.text,
        monthlySalary: _salaryController.text,
        contractPeriod: _contractController.text,
        prevCountry: _prevCountryController.text,
        prevPeriod: _prevPeriodController.text,
        prevRemarks: _prevRemarksController.text,
      );

      ref.read(applicantFormProvider.notifier).setApplicant(updated);
      await ref.read(applicantFormProvider.notifier).save();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Applicant information saved successfully.')),
        );
      }
    }
  }

  Future<void> _triggerGenerate({bool triggerPrint = false, bool triggerPng = true}) async {
    // Force save first to ensure DB is in sync
    await _triggerSave();

    final applicant = ref.read(applicantFormProvider);
    final settingsAsync = ref.read(settingsProvider);

    if (applicant.fullName.isEmpty || applicant.passportNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: Name and Passport Number are required to generate CV.')),
      );
      return;
    }

    settingsAsync.whenData((settings) async {
      try {
        final pdfBytes = await CvPdfGenerator.generate(applicant, settings);

        // Save folders structure
        final docDir = settings.defaultSaveFolder.isNotEmpty 
            ? Directory(settings.defaultSaveFolder)
            : Directory(p.join((await getApplicationDocumentsDirectory()).path, 'CV Generator', 'Applicants'));

        final applicantDir = Directory(p.join(docDir.path, applicant.fullName.replaceAll(' ', '_')));
        if (!await applicantDir.exists()) {
          await applicantDir.create(recursive: true);
        }

        // Copy cropped images to primary applicant storage
        String localFullBodyPath = applicant.fullBodyPhotoPath;
        String localPassportPath = applicant.passportPhotoPath;

        if (applicant.fullBodyPhotoPath.isNotEmpty && File(applicant.fullBodyPhotoPath).existsSync()) {
          final dest = p.join(applicantDir.path, 'FullBody.jpg');
          await File(applicant.fullBodyPhotoPath).copy(dest);
          localFullBodyPath = dest;
        }
        if (applicant.passportPhotoPath.isNotEmpty && File(applicant.passportPhotoPath).existsSync()) {
          final dest = p.join(applicantDir.path, 'Passport.jpg');
          await File(applicant.passportPhotoPath).copy(dest);
          localPassportPath = dest;
        }

        // Update Paths inside database to local permanent ones
        final updatedModel = applicant.copyWith(
          fullBodyPhotoPath: localFullBodyPath,
          passportPhotoPath: localPassportPath,
        );
        ref.read(applicantFormProvider.notifier).setApplicant(updatedModel);
        await ref.read(applicantFormProvider.notifier).save();

        // Save PDF to Folder
        final pdfPath = p.join(applicantDir.path, 'CV.pdf');
        await File(pdfPath).writeAsBytes(pdfBytes);

        // Save generated file in Recent Files db
        final dashboardRepo = DashboardRepository();
        await dashboardRepo.addRecentFile(RecentFile(
          id: p.basename(pdfPath) + applicant.id,
          applicantId: applicant.id,
          applicantName: applicant.fullName,
          filePath: pdfPath,
          fileType: 'pdf',
          generatedAt: DateTime.now(),
        ));

        // Generate high-resolution PNG
        if (triggerPng) {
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
        }

        // Refresh stats
        ref.read(dashboardProvider.notifier).loadDashboard();

        // Handle Direct Printing
        if (triggerPrint) {
          await Printing.layoutPdf(
            onLayout: (PdfPageFormat format) async => pdfBytes,
            name: 'CV_${applicant.fullName.replaceAll(' ', '_')}',
          );
        }

        // Trigger Folder Opening
        if (settings.autoOpen) {
          await FileUtils.openFolder(applicantDir.path);
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Generated CV successfully! Saved in: ${applicantDir.path}')),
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
    final applicant = ref.watch(applicantFormProvider);

    return GlobalShortcutHandler(
      onSave: _triggerSave,
      onGenerate: _triggerGenerate,
      onPrint: () => _triggerGenerate(triggerPrint: true),
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.id == null ? 'Create New CV Profile' : 'Edit CV Profile', style: const TextStyle(fontWeight: FontWeight.bold)),
          actions: [
            if (applicant.fullBodyPhotoPath.isNotEmpty || applicant.passportPhotoPath.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: TextButton.icon(
                  onPressed: () async {
                    final settings = ref.read(settingsProvider).value;
                    if (settings == null) return;
                    final docDir = settings.defaultSaveFolder.isNotEmpty 
                        ? settings.defaultSaveFolder
                        : p.join((await getApplicationDocumentsDirectory()).path, 'CV Generator', 'Applicants');
                    final applicantDir = p.join(docDir, applicant.fullName.replaceAll(' ', '_'));
                    await FileUtils.openFolder(applicantDir);
                  },
                  icon: const Icon(Icons.folder_open),
                  label: const Text('Open Folder'),
                ),
              ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Left Panel: Personal details & Passport
                          Expanded(
                            flex: 2,
                            child: Column(
                              children: [
                                _buildPersonalCard(applicant),
                                const SizedBox(height: 16),
                                _buildPassportCard(applicant),
                                const SizedBox(height: 16),
                                _buildEmploymentCard(),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),

                          // Right Panel: Languages, Education, Skills, Photos
                          Expanded(
                            flex: 2,
                            child: Column(
                              children: [
                                _buildLanguageAndEducationCard(applicant),
                                const SizedBox(height: 16),
                                _buildSkillsCard(applicant),
                                const SizedBox(height: 16),
                                _buildPhotosCard(applicant),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom Actions Panel
              Container(
                color: Theme.of(context).cardColor,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Row(
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        ref.read(applicantFormProvider.notifier).reset();
                        _syncControllersToModel(ref.read(applicantFormProvider));
                      },
                      icon: const Icon(Icons.clear_all),
                      label: const Text('Clear Form'),
                    ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: () => context.go('/applicants'),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _triggerSave,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueGrey,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      ),
                      icon: const Icon(Icons.save),
                      label: const Text('Save Draft'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: () => _triggerGenerate(triggerPrint: true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      ),
                      icon: const Icon(Icons.print),
                      label: const Text('Print CV'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _triggerGenerate,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      ),
                      icon: const Icon(Icons.cloud_upload),
                      label: const Text('Generate files'),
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

  // Personal Info Form Card
  Widget _buildPersonalCard(Applicant applicant) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('1. Personal Information', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _nameController,
              labelText: 'Full Name',
              validator: (v) => v == null || v.isEmpty ? 'Full Name is required' : null,
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: _addressController,
              labelText: 'Address',
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: applicant.nationality.isEmpty ? null : applicant.nationality,
                    decoration: const InputDecoration(labelText: 'Nationality'),
                    items: const [
                      DropdownMenuItem(value: 'ETHIOPIAN', child: Text('Ethiopian')),
                      DropdownMenuItem(value: 'INDIAN', child: Text('Indian')),
                      DropdownMenuItem(value: 'SRI LANKAN', child: Text('Sri Lankan')),
                      DropdownMenuItem(value: 'FILIPINO', child: Text('Filipino')),
                      DropdownMenuItem(value: 'NEPALESE', child: Text('Nepalese')),
                    ],
                    validator: (v) => v == null || v.isEmpty ? 'Nationality is required' : null,
                    onChanged: (val) {
                      if (val != null) {
                        ref.read(applicantFormProvider.notifier).updateField((app) => app.copyWith(nationality: val));
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomTextField(
                    controller: _regionController,
                    labelText: 'Religion',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: applicant.gender,
                    decoration: const InputDecoration(labelText: 'Gender'),
                    items: const [
                      DropdownMenuItem(value: 'Male', child: Text('Male')),
                      DropdownMenuItem(value: 'Female', child: Text('Female')),
                    ],
                    validator: (v) => v == null || v.isEmpty ? 'Gender is required' : null,
                    onChanged: (val) {
                      if (val != null) {
                        ref.read(applicantFormProvider.notifier).updateField((app) => app.copyWith(gender: val));
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomTextField(
                    controller: _ageController,
                    labelText: 'Age',
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: TextEditingController(text: DateFormat('yyyy-MM-dd').format(applicant.dateOfBirth)),
                    labelText: 'Date of Birth',
                    readOnly: true,
                    onTap: () => _selectDate(context, applicant.dateOfBirth, (picked) {
                      ref.read(applicantFormProvider.notifier).updateField((app) => app.copyWith(dateOfBirth: picked));
                    }),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: applicant.maritalStatus,
                    decoration: const InputDecoration(labelText: 'Marital Status'),
                    items: const [
                      DropdownMenuItem(value: 'Single', child: Text('Single')),
                      DropdownMenuItem(value: 'Married', child: Text('Married')),
                      DropdownMenuItem(value: 'Divorced', child: Text('Divorced')),
                      DropdownMenuItem(value: 'Widowed', child: Text('Widowed')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        ref.read(applicantFormProvider.notifier).updateField((app) => app.copyWith(maritalStatus: val));
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: _childrenController,
                    labelText: 'No. of Children',
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomTextField(
                    controller: _heightController,
                    labelText: 'Height (cm)',
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomTextField(
                    controller: _weightController,
                    labelText: 'Weight (kg)',
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Passport Form Card
  Widget _buildPassportCard(Applicant applicant) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('2. Passport Information', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _passportNoController,
              labelText: 'Passport Number',
              validator: (v) => v == null || v.isEmpty ? 'Passport Number is required' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: TextEditingController(text: DateFormat('yyyy-MM-dd').format(applicant.passportIssueDate)),
                    labelText: 'Issue Date',
                    readOnly: true,
                    onTap: () => _selectDate(context, applicant.passportIssueDate, (picked) {
                      ref.read(applicantFormProvider.notifier).updateField((app) => app.copyWith(passportIssueDate: picked));
                    }),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomTextField(
                    controller: TextEditingController(text: DateFormat('yyyy-MM-dd').format(applicant.passportExpiryDate)),
                    labelText: 'Expiry Date',
                    readOnly: true,
                    onTap: () => _selectDate(context, applicant.passportExpiryDate, (picked) {
                      ref.read(applicantFormProvider.notifier).updateField((app) => app.copyWith(passportExpiryDate: picked));
                    }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: _placeIssueController,
              labelText: 'Place of Issue',
            ),
          ],
        ),
      ),
    );
  }

  // Employment Form Card
  Widget _buildEmploymentCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('3. Employment Details', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: _positionController,
                    labelText: 'Requested Position (e.g. HOUSE MAID)',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomTextField(
                    controller: _salaryController,
                    labelText: 'Monthly Salary (e.g. 120 JD)',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: _contractController,
              labelText: 'Contract Period (e.g. 2 YEARS)',
            ),
          ],
        ),
      ),
    );
  }

  // Language & Education Card
  Widget _buildLanguageAndEducationCard(Applicant applicant) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('4. Education & Languages', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: applicant.englishLevel,
                    decoration: const InputDecoration(labelText: 'English Level'),
                    items: const [
                      DropdownMenuItem(value: 'Excellent', child: Text('Excellent')),
                      DropdownMenuItem(value: 'Very Good', child: Text('Very Good')),
                      DropdownMenuItem(value: 'Good', child: Text('Good')),
                      DropdownMenuItem(value: 'Fair', child: Text('Fair')),
                      DropdownMenuItem(value: 'Poor', child: Text('Poor')),
                      DropdownMenuItem(value: 'None', child: Text('None')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        ref.read(applicantFormProvider.notifier).updateField((app) => app.copyWith(englishLevel: val));
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: applicant.arabicLevel,
                    decoration: const InputDecoration(labelText: 'Arabic Level'),
                    items: const [
                      DropdownMenuItem(value: 'Excellent', child: Text('Excellent')),
                      DropdownMenuItem(value: 'Very Good', child: Text('Very Good')),
                      DropdownMenuItem(value: 'Good', child: Text('Good')),
                      DropdownMenuItem(value: 'Fair', child: Text('Fair')),
                      DropdownMenuItem(value: 'Poor', child: Text('Poor')),
                      DropdownMenuItem(value: 'None', child: Text('None')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        ref.read(applicantFormProvider.notifier).updateField((app) => app.copyWith(arabicLevel: val));
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: applicant.educationLevel,
              decoration: const InputDecoration(labelText: 'Education Level'),
              items: const [
                DropdownMenuItem(value: 'No Education', child: Text('No Education')),
                DropdownMenuItem(value: 'Primary', child: Text('Primary')),
                DropdownMenuItem(value: 'Secondary', child: Text('Secondary')),
                DropdownMenuItem(value: 'High School', child: Text('High School')),
                DropdownMenuItem(value: 'Diploma', child: Text('Diploma')),
                DropdownMenuItem(value: 'Degree', child: Text('Degree')),
              ],
              onChanged: (val) {
                if (val != null) {
                  ref.read(applicantFormProvider.notifier).updateField((app) => app.copyWith(educationLevel: val));
                }
              },
            ),
            const SizedBox(height: 20),
            Text('Previous Employment Abroad', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: _prevCountryController,
                    labelText: 'Country (e.g. SAUDI ARABIA)',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomTextField(
                    controller: _prevPeriodController,
                    labelText: 'Period (e.g. 6 Months)',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: _prevRemarksController,
              labelText: 'Remarks',
            ),
          ],
        ),
      ),
    );
  }

  // Skills Card
  Widget _buildSkillsCard(Applicant applicant) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('5. Skills (Switches)', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 24,
              runSpacing: 12,
              children: [
                _buildSkillSwitch('Washing', applicant.washing, (val) => ref.read(applicantFormProvider.notifier).updateField((app) => app.copyWith(washing: val))),
                _buildSkillSwitch('Cleaning', applicant.cleaning, (val) => ref.read(applicantFormProvider.notifier).updateField((app) => app.copyWith(cleaning: val))),
                _buildSkillSwitch('Cooking', applicant.cooking, (val) => ref.read(applicantFormProvider.notifier).updateField((app) => app.copyWith(cooking: val))),
                _buildSkillSwitch('Baby Sitting', applicant.babySitting, (val) => ref.read(applicantFormProvider.notifier).updateField((app) => app.copyWith(babySitting: val))),
                _buildSkillSwitch('Children Care', applicant.childrenCare, (val) => ref.read(applicantFormProvider.notifier).updateField((app) => app.copyWith(childrenCare: val))),
                _buildSkillSwitch('Ironing', applicant.ironing, (val) => ref.read(applicantFormProvider.notifier).updateField((app) => app.copyWith(ironing: val))),
                _buildSkillSwitch('Sewing', applicant.sewing, (val) => ref.read(applicantFormProvider.notifier).updateField((app) => app.copyWith(sewing: val))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkillSwitch(String label, bool value, ValueChanged<bool> onChanged) {
    return SizedBox(
      width: 170,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  // Photos Card
  Widget _buildPhotosCard(Applicant applicant) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('6. Upload Photos (Required for Generating)', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildPhotoBox(
                    title: 'Full Body Photo (3:4)',
                    imagePath: applicant.fullBodyPhotoPath,
                    isFullBody: true,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildPhotoBox(
                    title: 'Passport Photo (Landscape)',
                    imagePath: applicant.passportPhotoPath,
                    isFullBody: false,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoBox({
    required String title,
    required String imagePath,
    required bool isFullBody,
  }) {
    final hasImage = imagePath.isNotEmpty && File(imagePath).existsSync();

    return Column(
      children: [
        Container(
          height: 180,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          clipBehavior: Clip.antiAlias,
          child: hasImage
              ? Image.file(
                  File(imagePath),
                  fit: BoxFit.cover,
                )
              : const Center(
                  child: Icon(Icons.image, size: 48, color: Colors.grey),
                ),
        ),
        const SizedBox(height: 10),
        Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            TextButton.icon(
              onPressed: () => _handlePhotoUpload(isFullBody),
              icon: Icon(hasImage ? Icons.sync : Icons.upload_file),
              label: Text(hasImage ? 'Replace' : 'Upload'),
            ),
            if (hasImage)
              IconButton(
                onPressed: () {
                  ref.read(applicantFormProvider.notifier).updateField((app) {
                    return isFullBody
                        ? app.copyWith(fullBodyPhotoPath: '')
                        : app.copyWith(passportPhotoPath: '');
                  });
                },
                icon: const Icon(Icons.delete, color: Colors.red),
              ),
          ],
        ),
      ],
    );
  }
}
