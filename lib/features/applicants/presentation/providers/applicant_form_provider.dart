import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/applicants_repository.dart';
import '../../domain/models/applicant_model.dart';
import 'applicants_list_provider.dart';

class ApplicantFormNotifier extends StateNotifier<Applicant> {
  final ApplicantsRepository _repository;
  final Ref _ref;

  ApplicantFormNotifier(this._repository, this._ref) : super(_createDefaultApplicant());

  static Applicant _createDefaultApplicant() {
    final now = DateTime.now();
    return Applicant(
      id: const Uuid().v4(),
      fullName: '',
      address: '',
      nationality: '',
      religion: '',
      gender: 'Female',
      age: 26, // default matches template
      dateOfBirth: DateTime(2000, 9, 24), // default matches template 24 SEP 00
      maritalStatus: 'Single',
      numberOfChildren: 0,
      height: 165.0, // default matches template
      weight: 60.0, // default matches template
      passportNumber: '',
      passportIssueDate: now,
      passportExpiryDate: now.add(const Duration(days: 365 * 10)),
      passportPlaceOfIssue: '',
      position: '',
      monthlySalary: '',
      contractPeriod: '2 YEARS',
      englishLevel: 'None',
      arabicLevel: 'None',
      educationLevel: 'No Education',
      prevCountry: '',
      prevPeriod: '',
      prevRemarks: '',
      washing: false,
      cleaning: false,
      cooking: false,
      babySitting: false,
      childrenCare: false,
      ironing: false,
      sewing: false,
      fullBodyPhotoPath: '',
      passportPhotoPath: '',
      createdAt: now,
      updatedAt: now,
    );
  }

  void reset() {
    state = _createDefaultApplicant();
  }

  void setApplicant(Applicant applicant) {
    state = applicant;
  }

  void updateField(Applicant Function(Applicant) updater) {
    state = updater(state);
  }

  Future<void> save() async {
    final updated = state.copyWith(updatedAt: DateTime.now());
    await _repository.saveApplicant(updated);
    // Refresh lists
    _ref.read(applicantsListProvider.notifier).loadApplicants();
  }
}

final applicantFormProvider = StateNotifierProvider<ApplicantFormNotifier, Applicant>((ref) {
  final repo = ref.watch(applicantsRepositoryProvider);
  return ApplicantFormNotifier(repo, ref);
});
