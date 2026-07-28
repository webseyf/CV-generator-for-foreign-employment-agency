import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../applicants/data/applicants_repository.dart';
import '../../../applicants/domain/models/applicant_model.dart';
import '../../../applicants/presentation/providers/applicants_list_provider.dart';
import '../../data/dashboard_repository.dart';
import '../../domain/models/recent_file_model.dart';

class DashboardData {
  final int totalApplicants;
  final int todayGeneratedCvs;
  final List<Applicant> recentApplicants;
  final List<RecentFile> recentFiles;

  DashboardData({
    required this.totalApplicants,
    required this.todayGeneratedCvs,
    required this.recentApplicants,
    required this.recentFiles,
  });
}

class DashboardNotifier extends StateNotifier<AsyncValue<DashboardData>> {
  final DashboardRepository _dashboardRepo;
  final ApplicantsRepository _applicantsRepo;

  DashboardNotifier(this._dashboardRepo, this._applicantsRepo) : super(const AsyncValue.loading()) {
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    try {
      final total = await _dashboardRepo.getTotalApplicantsCount();
      final today = await _dashboardRepo.getTodayGeneratedCvsCount();
      final allApplicants = await _applicantsRepo.getApplicants();
      final recentApps = allApplicants.take(5).toList();
      final files = await _dashboardRepo.getRecentFiles(limit: 5);

      state = AsyncValue.data(DashboardData(
        totalApplicants: total,
        todayGeneratedCvs: today,
        recentApplicants: recentApps,
        recentFiles: files,
      ));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) => DashboardRepository());

final dashboardProvider = StateNotifierProvider<DashboardNotifier, AsyncValue<DashboardData>>((ref) {
  final dbRepo = ref.watch(dashboardRepositoryProvider);
  final appRepo = ref.watch(applicantsRepositoryProvider);
  return DashboardNotifier(dbRepo, appRepo);
});
