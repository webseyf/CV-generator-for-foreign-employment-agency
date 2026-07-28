import 'package:uuid/uuid.dart';

class Applicant {
  final String id;
  
  // Section 1: Personal Info
  final String fullName;
  final String address;
  final String nationality;
  final String religion;
  final String gender; // 'Male', 'Female'
  final int age;
  final DateTime dateOfBirth;
  final String maritalStatus; // 'Single', 'Married', 'Divorced', 'Widowed'
  final int numberOfChildren;
  final double height; // in cm
  final double weight; // in kg

  // Section 2: Passport
  final String passportNumber;
  final DateTime passportIssueDate;
  final DateTime passportExpiryDate;
  final String passportPlaceOfIssue;

  // Section 3: Employment
  final String position;
  final String monthlySalary;
  final String contractPeriod;

  // Section 4: Languages
  final String englishLevel; // 'Excellent', 'Very Good', 'Good', 'Fair', 'Poor', 'None'
  final String arabicLevel; // 'Excellent', 'Very Good', 'Good', 'Fair', 'Poor', 'None'

  // Section 5: Education
  final String educationLevel; // 'No Education', 'Primary', 'Secondary', 'High School', 'Diploma', 'Degree'

  // Section 6: Previous Employment
  final String prevCountry;
  final String prevPeriod;
  final String prevRemarks;

  // Section 7: Skills
  final bool washing;
  final bool cleaning;
  final bool cooking;
  final bool babySitting;
  final bool childrenCare;
  final bool ironing;
  final bool sewing;

  // Section 8: Photos
  final String fullBodyPhotoPath;
  final String passportPhotoPath;

  // Metadata
  final DateTime createdAt;
  final DateTime updatedAt;

  Applicant({
    required this.id,
    required this.fullName,
    required this.address,
    required this.nationality,
    required this.religion,
    required this.gender,
    required this.age,
    required this.dateOfBirth,
    required this.maritalStatus,
    required this.numberOfChildren,
    required this.height,
    required this.weight,
    required this.passportNumber,
    required this.passportIssueDate,
    required this.passportExpiryDate,
    required this.passportPlaceOfIssue,
    required this.position,
    required this.monthlySalary,
    required this.contractPeriod,
    required this.englishLevel,
    required this.arabicLevel,
    required this.educationLevel,
    required this.prevCountry,
    required this.prevPeriod,
    required this.prevRemarks,
    required this.washing,
    required this.cleaning,
    required this.cooking,
    required this.babySitting,
    required this.childrenCare,
    required this.ironing,
    required this.sewing,
    required this.fullBodyPhotoPath,
    required this.passportPhotoPath,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'full_name': fullName,
      'address': address,
      'nationality': nationality,
      'religion': religion,
      'gender': gender,
      'age': age,
      'date_of_birth': dateOfBirth.toIso8601String(),
      'marital_status': maritalStatus,
      'number_of_children': numberOfChildren,
      'height': height,
      'weight': weight,
      'passport_number': passportNumber,
      'passport_issue_date': passportIssueDate.toIso8601String(),
      'passport_expiry_date': passportExpiryDate.toIso8601String(),
      'passport_place_of_issue': passportPlaceOfIssue,
      'position': position,
      'monthly_salary': monthlySalary,
      'contract_period': contractPeriod,
      'english_level': englishLevel,
      'arabic_level': arabicLevel,
      'education_level': educationLevel,
      'prev_country': prevCountry,
      'prev_period': prevPeriod,
      'prev_remarks': prevRemarks,
      'washing': washing ? 1 : 0,
      'cleaning': cleaning ? 1 : 0,
      'cooking': cooking ? 1 : 0,
      'baby_sitting': babySitting ? 1 : 0,
      'children_care': childrenCare ? 1 : 0,
      'ironing': ironing ? 1 : 0,
      'sewing': sewing ? 1 : 0,
      'full_body_photo_path': fullBodyPhotoPath,
      'passport_photo_path': passportPhotoPath,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Applicant.fromMap(Map<String, dynamic> map) {
    return Applicant(
      id: map['id'] as String? ?? const Uuid().v4(),
      fullName: map['full_name'] as String? ?? '',
      address: map['address'] as String? ?? '',
      nationality: map['nationality'] as String? ?? '',
      religion: map['religion'] as String? ?? '',
      gender: map['gender'] as String? ?? 'Female',
      age: map['age'] as int? ?? 0,
      dateOfBirth: map['date_of_birth'] != null 
          ? DateTime.parse(map['date_of_birth'] as String) 
          : DateTime.now(),
      maritalStatus: map['marital_status'] as String? ?? 'Single',
      numberOfChildren: map['number_of_children'] as int? ?? 0,
      height: (map['height'] as num?)?.toDouble() ?? 0.0,
      weight: (map['weight'] as num?)?.toDouble() ?? 0.0,
      passportNumber: map['passport_number'] as String? ?? '',
      passportIssueDate: map['passport_issue_date'] != null 
          ? DateTime.parse(map['passport_issue_date'] as String) 
          : DateTime.now(),
      passportExpiryDate: map['passport_expiry_date'] != null 
          ? DateTime.parse(map['passport_expiry_date'] as String) 
          : DateTime.now(),
      passportPlaceOfIssue: map['passport_place_of_issue'] as String? ?? '',
      position: map['position'] as String? ?? '',
      monthlySalary: map['monthly_salary'] as String? ?? '',
      contractPeriod: map['contract_period'] as String? ?? '',
      englishLevel: map['english_level'] as String? ?? 'None',
      arabicLevel: map['arabic_level'] as String? ?? 'None',
      educationLevel: map['education_level'] as String? ?? 'No Education',
      prevCountry: map['prev_country'] as String? ?? '',
      prevPeriod: map['prev_period'] as String? ?? '',
      prevRemarks: map['prev_remarks'] as String? ?? '',
      washing: (map['washing'] as int? ?? 0) == 1,
      cleaning: (map['cleaning'] as int? ?? 0) == 1,
      cooking: (map['cooking'] as int? ?? 0) == 1,
      babySitting: (map['baby_sitting'] as int? ?? 0) == 1,
      childrenCare: (map['children_care'] as int? ?? 0) == 1,
      ironing: (map['ironing'] as int? ?? 0) == 1,
      sewing: (map['sewing'] as int? ?? 0) == 1,
      fullBodyPhotoPath: map['full_body_photo_path'] as String? ?? '',
      passportPhotoPath: map['passport_photo_path'] as String? ?? '',
      createdAt: map['created_at'] != null 
          ? DateTime.parse(map['created_at'] as String) 
          : DateTime.now(),
      updatedAt: map['updated_at'] != null 
          ? DateTime.parse(map['updated_at'] as String) 
          : DateTime.now(),
    );
  }

  Applicant copyWith({
    String? id,
    String? fullName,
    String? address,
    String? nationality,
    String? religion,
    String? gender,
    int? age,
    DateTime? dateOfBirth,
    String? maritalStatus,
    int? numberOfChildren,
    double? height,
    double? weight,
    String? passportNumber,
    DateTime? passportIssueDate,
    DateTime? passportExpiryDate,
    String? passportPlaceOfIssue,
    String? position,
    String? monthlySalary,
    String? contractPeriod,
    String? englishLevel,
    String? arabicLevel,
    String? educationLevel,
    String? prevCountry,
    String? prevPeriod,
    String? prevRemarks,
    bool? washing,
    bool? cleaning,
    bool? cooking,
    bool? babySitting,
    bool? childrenCare,
    bool? ironing,
    bool? sewing,
    String? fullBodyPhotoPath,
    String? passportPhotoPath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Applicant(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      address: address ?? this.address,
      nationality: nationality ?? this.nationality,
      religion: religion ?? this.religion,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      numberOfChildren: numberOfChildren ?? this.numberOfChildren,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      passportNumber: passportNumber ?? this.passportNumber,
      passportIssueDate: passportIssueDate ?? this.passportIssueDate,
      passportExpiryDate: passportExpiryDate ?? this.passportExpiryDate,
      passportPlaceOfIssue: passportPlaceOfIssue ?? this.passportPlaceOfIssue,
      position: position ?? this.position,
      monthlySalary: monthlySalary ?? this.monthlySalary,
      contractPeriod: contractPeriod ?? this.contractPeriod,
      englishLevel: englishLevel ?? this.englishLevel,
      arabicLevel: arabicLevel ?? this.arabicLevel,
      educationLevel: educationLevel ?? this.educationLevel,
      prevCountry: prevCountry ?? this.prevCountry,
      prevPeriod: prevPeriod ?? this.prevPeriod,
      prevRemarks: prevRemarks ?? this.prevRemarks,
      washing: washing ?? this.washing,
      cleaning: cleaning ?? this.cleaning,
      cooking: cooking ?? this.cooking,
      babySitting: babySitting ?? this.babySitting,
      childrenCare: childrenCare ?? this.childrenCare,
      ironing: ironing ?? this.ironing,
      sewing: sewing ?? this.sewing,
      fullBodyPhotoPath: fullBodyPhotoPath ?? this.fullBodyPhotoPath,
      passportPhotoPath: passportPhotoPath ?? this.passportPhotoPath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
