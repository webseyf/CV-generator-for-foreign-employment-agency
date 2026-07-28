class AgencySettings {
  final int? id;
  final String agencyName;
  final String agencyLogoPath;
  final String phone;
  final String email;
  final String address;
  final String defaultSaveFolder;
  final int pdfQuality;
  final int pngQuality;
  final String theme; // 'light', 'dark', 'system'
  final bool autoSave;
  final bool autoOpen;

  AgencySettings({
    this.id,
    required this.agencyName,
    required this.agencyLogoPath,
    required this.phone,
    required this.email,
    required this.address,
    required this.defaultSaveFolder,
    required this.pdfQuality,
    required this.pngQuality,
    required this.theme,
    required this.autoSave,
    required this.autoOpen,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'agency_name': agencyName,
      'agency_logo_path': agencyLogoPath,
      'phone': phone,
      'email': email,
      'address': address,
      'default_save_folder': defaultSaveFolder,
      'pdf_quality': pdfQuality,
      'png_quality': pngQuality,
      'theme': theme,
      'auto_save': autoSave ? 1 : 0,
      'auto_open': autoOpen ? 1 : 0,
    };
  }

  factory AgencySettings.fromMap(Map<String, dynamic> map) {
    return AgencySettings(
      id: map['id'] as int?,
      agencyName: map['agency_name'] as String? ?? '',
      agencyLogoPath: map['agency_logo_path'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      email: map['email'] as String? ?? '',
      address: map['address'] as String? ?? '',
      defaultSaveFolder: map['default_save_folder'] as String? ?? '',
      pdfQuality: map['pdf_quality'] as int? ?? 100,
      pngQuality: map['png_quality'] as int? ?? 100,
      theme: map['theme'] as String? ?? 'light',
      autoSave: (map['auto_save'] as int? ?? 1) == 1,
      autoOpen: (map['auto_open'] as int? ?? 1) == 1,
    );
  }

  AgencySettings copyWith({
    int? id,
    String? agencyName,
    String? agencyLogoPath,
    String? phone,
    String? email,
    String? address,
    String? defaultSaveFolder,
    int? pdfQuality,
    int? pngQuality,
    String? theme,
    bool? autoSave,
    bool? autoOpen,
  }) {
    return AgencySettings(
      id: id ?? this.id,
      agencyName: agencyName ?? this.agencyName,
      agencyLogoPath: agencyLogoPath ?? this.agencyLogoPath,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      defaultSaveFolder: defaultSaveFolder ?? this.defaultSaveFolder,
      pdfQuality: pdfQuality ?? this.pdfQuality,
      pngQuality: pngQuality ?? this.pngQuality,
      theme: theme ?? this.theme,
      autoSave: autoSave ?? this.autoSave,
      autoOpen: autoOpen ?? this.autoOpen,
    );
  }
}
