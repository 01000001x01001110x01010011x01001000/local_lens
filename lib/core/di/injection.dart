import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:local_lens/services/llm/llm_client.dart';

final GetIt sl = GetIt.instance;

Future<void> init() async {
  // Register singletons / factories
  // sl.registerLazySingleton<YourRepository>(() => YourRepositoryImpl());
  // sl.registerFactory(() => DiscoveryBloc(...));
  // injection.dart
  sl.registerLazySingleton(() => Dio());
  sl.registerLazySingleton(() => LLMClient(sl()));
}
