import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:local_lens/services/llm/llm_client.dart';
import 'package:local_lens/modules/chat/domain/repositories/chat_repository.dart';
import 'package:local_lens/modules/chat/data/repositories/chat_repository_impl.dart';
import 'package:local_lens/modules/chat/presentation/bloc/chat_bloc.dart';
import 'package:local_lens/modules/discovery/data/remote/landmark_service.dart';
import 'package:local_lens/modules/discovery/domain/repositories/discovery_repository.dart';
import 'package:local_lens/modules/discovery/data/repositories/discovery_repository_impl.dart';
import 'package:local_lens/modules/discovery/presentation/bloc/discovery_bloc.dart';

import 'package:local_lens/modules/trips/domain/repositories/trip_repository.dart';
import 'package:local_lens/modules/trips/data/repositories/trip_repository_impl.dart';
import 'package:local_lens/modules/trips/presentation/bloc/trips_bloc.dart';
import 'package:local_lens/modules/profile/domain/repositories/profile_repository.dart';
import 'package:local_lens/modules/profile/data/repositories/profile_repository_impl.dart';
import 'package:local_lens/modules/profile/presentation/bloc/profile_bloc.dart';

final GetIt sl = GetIt.instance;

Future<void> init() async {
  // Services
  sl.registerLazySingleton(() => Dio());
  sl.registerLazySingleton(() => LLMClient(sl()));
  sl.registerLazySingleton(() => LandmarkService());

  // Repositories
  sl.registerLazySingleton<ChatRepository>(() => ChatRepositoryImpl(sl()));
  sl.registerLazySingleton<DiscoveryRepository>(
    () => DiscoveryRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<TripRepository>(() => TripRepositoryImpl());
  sl.registerLazySingleton<ProfileRepository>(() => ProfileRepositoryImpl());

  // BLoCs
  sl.registerFactory(() => ChatBloc(sl()));
  sl.registerFactory(() => DiscoveryBloc(sl()));
  sl.registerFactory(() => TripsBloc(sl()));
  sl.registerFactory(() => ProfileBloc(sl()));
}
