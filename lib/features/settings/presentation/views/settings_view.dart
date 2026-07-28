import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../providers/settings_provider.dart';
import '../../domain/models/settings_model.dart';
import '../../../../core/widgets/custom_text_field.dart';

class SettingsView extends ConsumerStatefulWidget {
  const SettingsView({super.key});

  @override
  ConsumerState<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends ConsumerState<SettingsView> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _addressController;
  late TextEditingController _folderController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _emailController = TextEditingController();
    _addressController = TextEditingController();
    _folderController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _folderController.dispose();
    super.dispose();
  }

  Future<void> _pickFolder() async {
    final path = await FilePicker.platform.getDirectoryPath();
    if (path != null) {
      setState(() {
        _folderController.text = path;
      });
    }
  }

  Future<void> _pickLogo(AgencySettings currentSettings) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );
    if (result != null && result.files.single.path != null) {
      final logoPath = result.files.single.path!;
      final updated = currentSettings.copyWith(agencyLogoPath: logoPath);
      ref.read(settingsProvider.notifier).updateSettings(updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Agency Settings', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: settingsAsync.when(
        data: (settings) {
          // Initialize controllers with database state once
          if (_nameController.text.isEmpty && settings.agencyName.isNotEmpty) {
            _nameController.text = settings.agencyName;
            _phoneController.text = settings.phone;
            _emailController.text = settings.email;
            _addressController.text = settings.address;
            _folderController.text = settings.defaultSaveFolder;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // SECTION 1: Agency Identity
                      Expanded(
                        flex: 2,
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Agency Identity',
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 20),
                                CustomTextField(
                                  controller: _nameController,
                                  labelText: 'Agency Name',
                                  validator: (v) => v == null || v.isEmpty ? 'Agency name is required' : null,
                                ),
                                const SizedBox(height: 16),
                                CustomTextField(
                                  controller: _phoneController,
                                  labelText: 'Phone Number',
                                ),
                                const SizedBox(height: 16),
                                CustomTextField(
                                  controller: _emailController,
                                  labelText: 'Email Address',
                                ),
                                const SizedBox(height: 16),
                                CustomTextField(
                                  controller: _addressController,
                                  labelText: 'Physical Address',
                                  maxLines: 2,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),

                      // SECTION 2: Logo Upload Card
                      Expanded(
                        flex: 1,
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                Text(
                                  'Agency Logo',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 20),
                                Container(
                                  width: 150,
                                  height: 150,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: Colors.grey.shade300),
                                  ),
                                  child: settings.agencyLogoPath.isNotEmpty && File(settings.agencyLogoPath).existsSync()
                                      ? ClipRRect(
                                          borderRadius: BorderRadius.circular(16),
                                          child: Image.file(
                                            File(settings.agencyLogoPath),
                                            fit: BoxFit.contain,
                                          ),
                                        )
                                      : const Icon(Icons.business, size: 64, color: Colors.grey),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: [
                                    ElevatedButton.icon(
                                      onPressed: () => _pickLogo(settings),
                                      icon: const Icon(Icons.upload),
                                      label: const Text('Upload'),
                                    ),
                                    if (settings.agencyLogoPath.isNotEmpty)
                                      IconButton(
                                        onPressed: () {
                                          final updated = settings.copyWith(agencyLogoPath: '');
                                          ref.read(settingsProvider.notifier).updateSettings(updated);
                                        },
                                        icon: const Icon(Icons.delete, color: Colors.red),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // SECTION 3: Storage & Preferences Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Preferences & File Storage',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: CustomTextField(
                                  controller: _folderController,
                                  labelText: 'Default Save Folder',
                                  readOnly: true,
                                ),
                              ),
                              const SizedBox(width: 12),
                              ElevatedButton.icon(
                                onPressed: _pickFolder,
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                icon: const Icon(Icons.folder_open_rounded),
                                label: const Text('Browse'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  value: settings.theme,
                                  decoration: const InputDecoration(labelText: 'Theme Mode'),
                                  items: const [
                                    DropdownMenuItem(value: 'light', child: Text('Light Mode')),
                                    DropdownMenuItem(value: 'dark', child: Text('Dark Mode')),
                                  ],
                                  onChanged: (val) {
                                    if (val != null) {
                                      final updated = settings.copyWith(theme: val);
                                      ref.read(settingsProvider.notifier).updateSettings(updated);
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('PDF Resolution Quality (${settings.pdfQuality}%)', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                    Slider(
                                      value: settings.pdfQuality.toDouble(),
                                      min: 50,
                                      max: 100,
                                      divisions: 10,
                                      label: '${settings.pdfQuality}%',
                                      onChanged: (val) {
                                        final updated = settings.copyWith(pdfQuality: val.round());
                                        ref.read(settingsProvider.notifier).updateSettings(updated);
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          SwitchListTile(
                            title: const Text('Automatically save generated files'),
                            subtitle: const Text('Saves documents to applicant folders upon generation'),
                            value: settings.autoSave,
                            onChanged: (val) {
                              final updated = settings.copyWith(autoSave: val);
                              ref.read(settingsProvider.notifier).updateSettings(updated);
                            },
                          ),
                          SwitchListTile(
                            title: const Text('Automatically open generated folder'),
                            subtitle: const Text('Triggers system file explorer after PDF creation completes'),
                            value: settings.autoOpen,
                            onChanged: (val) {
                              final updated = settings.copyWith(autoOpen: val);
                              ref.read(settingsProvider.notifier).updateSettings(updated);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Actions
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ElevatedButton(
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            final updated = settings.copyWith(
                              agencyName: _nameController.text,
                              phone: _phoneController.text,
                              email: _emailController.text,
                              address: _addressController.text,
                              defaultSaveFolder: _folderController.text,
                            );
                            await ref.read(settingsProvider.notifier).updateSettings(updated);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Settings saved successfully.')),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Save Configuration', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
