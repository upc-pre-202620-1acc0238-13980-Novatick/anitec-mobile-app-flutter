import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'core/network/api_client.dart';
import 'core/session/secure_session_store.dart';
import 'core/session/session_store.dart';
import 'features/auth/domain/auth_repository.dart';
import 'features/auth/infrastructure/auth_api.dart';
import 'features/auth/infrastructure/auth_repository_impl.dart';
import 'features/auth/infrastructure/registration_repository_impl.dart';
import 'features/linking/infrastructure/linking_api.dart';
import 'features/linking/infrastructure/linking_repository_impl.dart';
import 'features/livestock/infrastructure/livestock_api.dart';
import 'features/livestock/infrastructure/livestock_repository_impl.dart';

/// Port of the Compose `AuthContainer`; manual DI for the whole app.
class AppContainer {
  AppContainer({Dio? dio, SessionStore? sessionStore}) {
    api = ApiClient(dio: dio);
    store = sessionStore ?? SecureSessionStore();
    authApi = AuthApi(api.dio);
    auth = AuthRepositoryImpl(authApi, store);
    registration = RegistrationRepositoryImpl(authApi);
    livestockApi = LivestockApi(api.dio);
    livestock = LivestockRepositoryImpl(
      livestockApi,
      auth,
      () => auth.profile.value?.id,
    );
    linkingApi = LinkingApi(api.dio);
    linking = LinkingRepositoryImpl(
      linkingApi,
      auth,
      livestockApi,
      profile: () => auth.profile.value,
    );
  }

  late final ApiClient api;
  late final SessionStore store;
  late final AuthApi authApi;
  late final AuthRepositoryImpl auth;
  late final RegistrationRepositoryImpl registration;
  late final LivestockApi livestockApi;
  late final LivestockRepositoryImpl livestock;
  late final LinkingApi linkingApi;
  late final LinkingRepositoryImpl linking;

  ValueListenable<Profile?> get profile => auth.profile;

  void dispose() {
    api.dio.close(force: true);
  }
}
