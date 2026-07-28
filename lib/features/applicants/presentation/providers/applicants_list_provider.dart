import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/applicants_repository.dart';
import '../../domain/models/applicant_model.dart';

class ApplicantsListNotifier extends StateNotifier<AsyncValue<List<Applicant>>> {
  final ApplicantsRepository _repository;
  String _searchQuery = '';

  ApplicantsListNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadApplicants();
  }

  String get searchQuery => _searchQuery;

  Future<void> loadApplicants({String? query}) async {
    _searchQuery = query ?? '';
    state = const AsyncValue.loading();
    try {
      final list = await _repository.getApplicants(query: _searchQuery);
      state = AsyncValue.data(list);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteApplicant(String id) async {
    try {
      await _repository.deleteApplicant(id);
      await loadApplicants(query: _searchQuery);
    } catch (e) {
      // Log/handle error
    }
  }

  Future<Applicant> duplicateApplicant(Applicant applicant) async {
    final duplicated = await _repository.duplicateApplicant(applicant);
    await loadApplicants(query: _searchQuery);
    return duplicated;
  }
}

final applicantsRepositoryProvider = Provider<ApplicantsRepository>((ref) => ApplicantsRepository());

final applicantsListProvider = StateNotifierProvider<ApplicantsListNotifier, AsyncValue<List<Applicant>>>((ref) {
  final repo = ref.watch(applicantsRepositoryProvider);
  return ApplicantsListNotifier(repo);
});
