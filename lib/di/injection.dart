import 'package:get_it/get_it.dart';

// ── Auth ──────────────────────────────────────────────────────────────
import '../features/auth/data/datasources/auth_remote_datasource.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/domain/usecases/get_current_user.dart';
import '../features/auth/domain/usecases/login.dart';
import '../features/auth/domain/usecases/logout.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';

// ── Home ──────────────────────────────────────────────────────────────
import '../features/home/data/datasources/plan_remote_datasource.dart';
import '../features/home/data/repositories/plan_repository_impl.dart';
import '../features/home/domain/repositories/plan_repository.dart';
import '../features/home/domain/usecases/get_active_plan.dart';
import '../features/home/domain/usecases/toggle_stop.dart';
import '../features/home/domain/usecases/toggle_packing_item.dart';
import '../features/home/domain/usecases/add_expense.dart';
import '../features/home/presentation/cubit/home_cubit.dart';

// ── Explore ───────────────────────────────────────────────────────────
import '../features/explore/data/datasources/guide_remote_datasource.dart';
import '../features/explore/data/repositories/guide_repository_impl.dart';
import '../features/explore/domain/repositories/guide_repository.dart';
import '../features/explore/domain/usecases/get_guides.dart';
import '../features/explore/domain/usecases/get_guide_detail.dart';
import '../features/explore/domain/usecases/get_comments.dart';
import '../features/explore/presentation/cubit/explore_cubit.dart';
import '../features/explore/presentation/cubit/guide_detail_cubit.dart';

// ── Companion ─────────────────────────────────────────────────────────
import '../features/companion/data/datasources/team_remote_datasource.dart';
import '../features/companion/data/repositories/team_repository_impl.dart';
import '../features/companion/domain/repositories/team_repository.dart';
import '../features/companion/domain/usecases/get_teams.dart';
import '../features/companion/domain/usecases/get_team_detail.dart';
import '../features/companion/domain/usecases/apply_to_join.dart';
import '../features/companion/presentation/cubit/companion_cubit.dart';
import '../features/companion/presentation/cubit/recruitment_detail_cubit.dart';

// ── Profile ───────────────────────────────────────────────────────────
import '../features/profile/presentation/cubit/profile_cubit.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  // ════════════════════════════════════════════════════════════════════
  //  Auth
  // ════════════════════════════════════════════════════════════════════
  getIt.registerLazySingleton(() => AuthRemoteDataSource());
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(getIt()),
  );
  getIt.registerFactory(() => GetCurrentUser(getIt()));
  getIt.registerFactory(() => Login(getIt()));
  getIt.registerFactory(() => Logout(getIt()));
  getIt.registerFactory(() => AuthCubit(
        getCurrentUser: getIt(),
        login: getIt(),
        logout: getIt(),
      ));

  // ════════════════════════════════════════════════════════════════════
  //  Home
  // ════════════════════════════════════════════════════════════════════
  getIt.registerLazySingleton(() => PlanRemoteDataSource());
  getIt.registerLazySingleton<PlanRepository>(
    () => PlanRepositoryImpl(getIt()),
  );
  getIt.registerFactory(() => GetActivePlan(getIt()));
  getIt.registerFactory(() => ToggleStop(getIt()));
  getIt.registerFactory(() => TogglePackingItem(getIt()));
  getIt.registerFactory(() => AddExpense(getIt()));
  getIt.registerFactory(() => HomeCubit(
        getActivePlan: getIt(),
        toggleStop: getIt(),
        togglePackingItem: getIt(),
        addExpense: getIt(),
      ));

  // ════════════════════════════════════════════════════════════════════
  //  Explore
  // ════════════════════════════════════════════════════════════════════
  getIt.registerLazySingleton(() => GuideRemoteDataSource());
  getIt.registerLazySingleton<GuideRepository>(
    () => GuideRepositoryImpl(getIt()),
  );
  getIt.registerFactory(() => GetGuides(getIt()));
  getIt.registerFactory(() => GetGuideDetail(getIt()));
  getIt.registerFactory(() => GetComments(getIt()));
  getIt.registerFactory(() => ExploreCubit(
        getGuides: getIt(),
        repository: getIt(),
      ));
  getIt.registerFactory(() => GuideDetailCubit(
        getGuideDetail: getIt(),
        getComments: getIt(),
      ));

  // ════════════════════════════════════════════════════════════════════
  //  Companion
  // ════════════════════════════════════════════════════════════════════
  getIt.registerLazySingleton(() => TeamRemoteDataSource());
  getIt.registerLazySingleton<TeamRepository>(
    () => TeamRepositoryImpl(getIt()),
  );
  getIt.registerFactory(() => GetTeams(getIt()));
  getIt.registerFactory(() => GetTeamDetail(getIt()));
  getIt.registerFactory(() => ApplyToJoin(getIt()));
  getIt.registerFactory(() => CompanionCubit(getTeams: getIt()));
  getIt.registerFactory(() => RecruitmentDetailCubit(
        getTeamDetail: getIt(),
        applyToJoin: getIt(),
      ));

  // ════════════════════════════════════════════════════════════════════
  //  Profile
  // ════════════════════════════════════════════════════════════════════
  getIt.registerFactory(() => ProfileCubit(getCurrentUser: getIt()));
}
