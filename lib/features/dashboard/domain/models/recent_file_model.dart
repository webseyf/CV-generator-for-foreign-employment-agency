class RecentFile {
  final String id;
  final String applicantId;
  final String applicantName;
  final String filePath;
  final String fileType; // 'pdf' or 'png'
  final DateTime generatedAt;

  RecentFile({
    required this.id,
    required this.applicantId,
    required this.applicantName,
    required this.filePath,
    required this.fileType,
    required this.generatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'applicant_id': applicantId,
      'applicant_name': applicantName,
      'file_path': filePath,
      'file_type': fileType,
      'generated_at': generatedAt.toIso8601String(),
    };
  }

  factory RecentFile.fromMap(Map<String, dynamic> map) {
    return RecentFile(
      id: map['id'] as String? ?? '',
      applicantId: map['applicant_id'] as String? ?? '',
      applicantName: map['applicant_name'] as String? ?? '',
      filePath: map['file_path'] as String? ?? '',
      fileType: map['file_type'] as String? ?? 'pdf',
      generatedAt: map['generated_at'] != null 
          ? DateTime.parse(map['generated_at'] as String) 
          : DateTime.now(),
    );
  }
}
