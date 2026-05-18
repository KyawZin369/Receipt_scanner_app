import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../auth/auth_session_notifier.dart';
import '../constants/hive_constants.dart';
import '../network/dio_client.dart';
import '../network/network_info.dart';
import '../../data/datasources/local/auth_local_datasource.dart';
import '../../data/datasources/local/recipe_local_datasource.dart';
import '../../data/datasources/remote/auth_remote_datasource.dart';
import '../../data/datasources/remote/income_remote_datasource.dart';
import '../../data/datasources/remote/mart_remote_datasource.dart';
import '../../data/datasources/remote/receipt_scanner_remote_datasource.dart';
import '../../data/datasources/remote/recipe_remote_datasource.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/income_repository_impl.dart';
import '../../data/repositories/mart_repository_impl.dart';
import '../../data/repositories/receipt_scanner_repository_impl.dart';
import '../../data/repositories/recipe_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/income_repository.dart';
import '../../domain/repositories/mart_repository.dart';
import '../../domain/repositories/receipt_scanner_repository.dart';
import '../../domain/repositories/recipe_repository.dart';
import '../../domain/usecases/add_income_usecase.dart';
import '../../domain/usecases/create_mart_usecase.dart';
import '../../domain/usecases/get_income_summary_usecase.dart';
import '../../domain/usecases/get_incomes_usecase.dart';
import '../../domain/usecases/delete_recipe_usecase.dart';
import '../../domain/usecases/get_marts_usecase.dart';
import '../../domain/usecases/get_receipts_usecase.dart';
import '../../domain/usecases/get_saved_recipes_usecase.dart';
import '../../domain/usecases/save_recipe_usecase.dart';
import '../../domain/usecases/scan_receipt_image_usecase.dart';
import '../../domain/usecases/scan_recipe_usecase.dart';
import '../../domain/usecases/submit_expense_usecase.dart';
import '../../features/home/presentation/bloc/home_bloc.dart';
import '../../features/income/presentation/bloc/income_bloc.dart';
import '../../features/recipe_detail/presentation/bloc/recipe_detail_bloc.dart';
import '../../features/saved_recipes/presentation/bloc/saved_recipes_bloc.dart';
import '../../features/scanner/presentation/bloc/scanner_bloc.dart';

final GetIt sl = GetIt.instance;

Future<void> setupDependencies() async {
  // ── External ─────────────────────────────────────────────────────────────
  sl.registerLazySingleton<AuthSessionNotifier>(() => AuthSessionNotifier());

  sl.registerLazySingleton<Box<UserModel>>(
    () => Hive.box<UserModel>(HiveConstants.userBox),
  );

  sl.registerLazySingleton<Dio>(() => DioClient.create());
  sl.registerLazySingleton<Dio>(
    () => DioClient.createReceiptScannerClient(userBox: sl()),
    instanceName: 'receiptScannerDio',
  );

  // ── Core ──────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl());

  // ── Data Sources ─────────────────────────────────────────────────────────
  // Local datasource is a no-op stub until backend is wired; uses mock data.
  sl.registerLazySingleton<RecipeLocalDatasource>(
    () => RecipeLocalDatasourceStub(),
  );
  sl.registerLazySingleton<RecipeRemoteDatasource>(
    () => RecipeRemoteDatasourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<ReceiptScannerRemoteDatasource>(
    () => ReceiptScannerRemoteDatasourceImpl(
      dio: sl(instanceName: 'receiptScannerDio'),
    ),
  );
  sl.registerLazySingleton<MartRemoteDatasource>(
    () => MartRemoteDatasourceImpl(dio: sl(instanceName: 'receiptScannerDio')),
  );
  sl.registerLazySingleton<IncomeRemoteDatasource>(
    () =>
        IncomeRemoteDatasourceImpl(dio: sl(instanceName: 'receiptScannerDio')),
  );
  sl.registerLazySingleton<AuthLocalDatasource>(
    () => AuthLocalDatasourceImpl(sl()),
  );
  sl.registerLazySingleton<AuthRemoteDatasource>(
    () => AuthRemoteDatasourceImpl(dio: sl(instanceName: 'receiptScannerDio')),
  );

  // ── Repositories ─────────────────────────────────────────────────────────
  sl.registerLazySingleton<RecipeRepository>(
    () => RecipeRepositoryImpl(
      localDatasource: sl(),
      remoteDatasource: sl(),
      networkInfo: sl(),
    ),
  );
  sl.registerLazySingleton<ReceiptScannerRepository>(
    () =>
        ReceiptScannerRepositoryImpl(remoteDatasource: sl(), networkInfo: sl()),
  );
  sl.registerLazySingleton<MartRepository>(
    () => MartRepositoryImpl(remoteDatasource: sl(), networkInfo: sl()),
  );
  sl.registerLazySingleton<IncomeRepository>(
    () => IncomeRepositoryImpl(remoteDatasource: sl(), networkInfo: sl()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDatasource: sl(),
      localDatasource: sl(),
      networkInfo: sl(),
    ),
  );

  // ── Use Cases ────────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => GetSavedRecipesUseCase(sl()));
  sl.registerLazySingleton(() => SaveRecipeUseCase(sl()));
  sl.registerLazySingleton(() => DeleteRecipeUseCase(sl()));
  sl.registerLazySingleton(() => ScanRecipeUseCase(sl()));
  sl.registerLazySingleton(() => GetReceiptsUseCase(sl()));
  sl.registerLazySingleton(() => ScanReceiptImageUseCase(sl()));
  sl.registerLazySingleton(() => SubmitExpenseUseCase(sl()));
  sl.registerLazySingleton(() => GetMartsUseCase(sl()));
  sl.registerLazySingleton(() => CreateMartUseCase(sl()));
  sl.registerLazySingleton(() => GetIncomesUseCase(sl()));
  sl.registerLazySingleton(() => GetIncomeSummaryUseCase(sl()));
  sl.registerLazySingleton(() => AddIncomeUseCase(sl()));

  // ── BLoCs ────────────────────────────────────────────────────────────────
  sl.registerFactory(() => HomeBloc(getSavedRecipes: sl()));
  sl.registerFactory(() => SavedRecipesBloc(getReceipts: sl(), getMarts: sl()));
  sl.registerFactory(
    () => ScannerBloc(scanReceiptImage: sl(), submitExpense: sl()),
  );
  sl.registerFactory(() => IncomeBloc(getIncomes: sl(), getSummary: sl()));
  sl.registerFactory(
    () => RecipeDetailBloc(saveRecipe: sl(), deleteRecipe: sl()),
  );
}
