import 'dart:async';

import 'package:anitec_mobile_app_flutter/app.dart';
import 'package:anitec_mobile_app_flutter/app_container.dart';
import 'package:anitec_mobile_app_flutter/core/config/app_config.dart';
import 'package:anitec_mobile_app_flutter/core/session/session_store.dart';
import 'package:anitec_mobile_app_flutter/features/auth/domain/auth_repository.dart';
import 'package:anitec_mobile_app_flutter/features/auth/domain/registration_repository.dart';
import 'package:anitec_mobile_app_flutter/features/auth/presentation/login_screen.dart';
import 'package:anitec_mobile_app_flutter/features/auth/presentation/register_screen.dart';
import 'package:anitec_mobile_app_flutter/features/auth/presentation/verify_email_screen.dart';
import 'package:anitec_mobile_app_flutter/features/auth/presentation/welcome_screen.dart';
import 'package:anitec_mobile_app_flutter/features/linking/presentation/vet_home_screen.dart';
import 'package:anitec_mobile_app_flutter/features/livestock/presentation/rancher_home_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

const _accountId = '11111111-1111-4111-8111-111111111111';
const _email = 'fixture@example.invalid';
const _password = 'Fixture-Only123';

class _MemorySessionStore implements SessionStore {
  SessionRecord? record;

  @override
  Future<SessionRecord?> read() async => record;

  @override
  Future<void> write(SessionRecord value) async => record = value;

  @override
  Future<InvalidationResult> invalidate() async {
    await clear();
    return const InvalidationResult(Absence.verified, Absence.verified);
  }

  @override
  Future<void> clear() async => record = null;
}

Response<dynamic> _response(
  RequestOptions request,
  int status, {
  Object? data,
  String? errorCode,
}) => Response(
  requestOptions: request,
  statusCode: status,
  data: {
    'success': status < 400,
    'message': 'Fixture',
    'timestamp': '2035-06-01T14:30:00Z',
    'data': data,
    'errorCode': errorCode,
  },
);

Dio _dio(FutureOr<Response<dynamic>> Function(RequestOptions) reply) =>
    Dio(BaseOptions(baseUrl: 'https://example.invalid/api/v1/'))
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) async =>
              handler.resolve(await reply(request)),
        ),
      );

Future<void> _openApp(WidgetTester tester, AppContainer container) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(414, 896);
  tester.binding.platformDispatcher.localeTestValue = const Locale('en');
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.binding.platformDispatcher.clearLocaleTestValue);
  addTearDown(container.dispose);
  await tester.pumpWidget(AnitecApp(container: container));
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpAndSettle();
}

Future<void> _openLogin(WidgetTester tester) async {
  final welcome = tester.element(find.byType(WelcomeScreen));
  GoRouter.of(welcome).go('/login');
  await tester.pumpAndSettle();
}

Finder get _privateBar => find.byKey(const ValueKey('private_bottom_navigation'));

Finder _tab(String label) => find.descendant(of: _privateBar, matching: find.text(label));

Finder _selectedTab(String label) => find.ancestor(
  of: _tab(label),
  matching: find.byWidgetPredicate(
    (widget) => widget is Semantics && widget.properties.selected == true,
  ),
);

void main() {
  testWidgets(
    'rancher detail and observation routes share the active livestock model',
    (tester) async {
      const animalId = '22222222-2222-4222-8222-222222222222';
      const farmId = '33333333-3333-4333-8333-333333333333';
      const speciesId = '44444444-4444-4444-8444-444444444444';
      var observationReads = 0;
      final store = _MemorySessionStore()
        ..record = SessionRecord(
          accountId: _accountId,
          email: _email,
          role: Role.GANADERO.name,
          access: 'fixture-access',
          refresh: 'fixture-refresh',
          expiresAt: DateTime.now()
              .add(const Duration(minutes: 5))
              .millisecondsSinceEpoch,
          persistent: true,
        );
      final dio = _dio((request) {
        if (request.path == 'animals/$animalId/observations') {
          observationReads++;
        }
        return _response(
          request,
          200,
          data: switch (request.path) {
            'account/me' => {
              'id': _accountId,
              'email': _email,
              'role': Role.GANADERO.name,
              'name': 'QA',
              'lastName': 'Fixture',
              'emailVerified': true,
            },
            'animals/$animalId' => {
              'id': animalId,
              'code': 'QA-01',
              'name': 'Luna QA',
              'species': 'Bovino',
              'speciesId': speciesId,
              'sex': 'HEMBRA',
              'status': 'ACTIVO',
              'farmId': farmId,
              'farmName': 'Finca QA',
              'version': 1,
            },
            'farms/$farmId' => {
              'id': farmId,
              'name': 'Finca QA',
              'ownerId': _accountId,
              'createdAt': '2035-06-01T14:30:00Z',
            },
            'animals/$animalId/observations' => [
              {
                'id': _accountId,
                'text': 'Synthetic observation',
                'date': '2026-12-02',
              },
            ],
            _ => const <Object>[],
          },
        );
      });
      await _openApp(tester, AppContainer(dio: dio, sessionStore: store));
      final router = GoRouter.of(
        tester.element(find.byType(RancherHomeScreen)),
      );
      router.push<void>('/rancher/animal/$animalId');
      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 4),
      );
      expect(find.text('Luna QA'), findsOneWidget);
      expect(find.text('Synthetic observation'), findsOneWidget);
      expect(tester.takeException(), isNull);

      final beforeList = observationReads;
      router.push<void>('/rancher/animal/$animalId/observations');
      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 4),
      );
      expect(find.text('Synthetic observation'), findsOneWidget);
      expect(observationReads, beforeList + 1);

      await tester.tap(find.text('Add observation'));
      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 4),
      );
      expect(find.byKey(const ValueKey('observation_text')), findsOneWidget);
      expect(_selectedTab('Livestock'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('observation_text')), findsNothing);
      expect(find.text('Synthetic observation'), findsOneWidget);
      expect(_selectedTab('Livestock'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'startup shows preparation, times out, and ignores the previous late result',
    (tester) async {
      final oldRequest = Completer<void>();
      final store = _MemorySessionStore()
        ..record = SessionRecord(
          accountId: _accountId,
          email: _email,
          role: Role.GANADERO.name,
          access: 'fixture-access',
          refresh: 'fixture-refresh',
          expiresAt: DateTime.now()
              .add(const Duration(minutes: 5))
              .millisecondsSinceEpoch,
          persistent: true,
        );
      var requests = 0;
      final dio = _dio((request) async {
        if (request.path != 'account/me') {
          return _response(request, 200, data: const <Object>[]);
        }
        requests++;
        if (requests == 1) await oldRequest.future;
        return _response(
          request,
          200,
          data: {
            'id': _accountId,
            'email': _email,
            'role': Role.GANADERO.name,
            'name': 'QA',
            'lastName': 'Fixture',
            'emailVerified': true,
          },
        );
      });
      final container = AppContainer(dio: dio, sessionStore: store);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(414, 896);
      tester.binding.platformDispatcher.localeTestValue = const Locale('en');
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.binding.platformDispatcher.clearLocaleTestValue);
      addTearDown(container.dispose);
      await tester.pumpWidget(AnitecApp(container: container));
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('Getting ANITEC ready'), findsOneWidget);

      await tester.pump(const Duration(seconds: 73));
      expect(find.text('Could not connect to ANITEC'), findsOneWidget);
      oldRequest.complete();
      await tester.pumpAndSettle();
      expect(container.profile.value, isNull);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(requests, 2);
      expect(container.profile.value?.role, Role.GANADERO);
      expect(find.byType(RancherHomeScreen), findsOneWidget);
    },
  );

  testWidgets('login renders pending and rejected states', (tester) async {
    final reply = Completer<void>();
    final dio = _dio((request) async {
      await reply.future;
      return _response(request, 401, errorCode: 'INVALID_CREDENTIALS');
    });
    await _openApp(
      tester,
      AppContainer(dio: dio, sessionStore: _MemorySessionStore()),
    );
    await _openLogin(tester);

    tester
        .widget<LoginScreen>(find.byType(LoginScreen))
        .onLogin(_email, _password, false);
    await tester.pump();
    expect(tester.widget<LoginScreen>(find.byType(LoginScreen)).busy, isTrue);

    reply.complete();
    await tester.pumpAndSettle();
    expect(tester.widget<LoginScreen>(find.byType(LoginScreen)).busy, isFalse);
    expect(find.textContaining('Incorrect email or password'), findsOneWidget);
  });

  testWidgets('an unverified login opens OTP for the same account', (
    tester,
  ) async {
    final dio = _dio(
      (request) => _response(request, 401, errorCode: 'EMAIL_NOT_VERIFIED'),
    );
    await _openApp(
      tester,
      AppContainer(dio: dio, sessionStore: _MemorySessionStore()),
    );
    await _openLogin(tester);

    tester
        .widget<LoginScreen>(find.byType(LoginScreen))
        .onLogin(_email, _password, false);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Continue verification'));
    await tester.tap(find.text('Continue verification'));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<VerifyEmailScreen>(find.byType(VerifyEmailScreen))
          .state
          .email,
      _email,
    );
  });

  testWidgets('registration opens OTP and verified account returns to login', (
    tester,
  ) async {
    final paths = <String>[];
    final dio = _dio((request) {
      paths.add(request.path);
      if (request.path == 'auth/register') {
        return _response(
          request,
          201,
          data: {
            'accountId': _accountId,
            'email': _email,
            'emailDelivery': 'UNCONFIRMED',
          },
        );
      }
      return _response(request, 200);
    });
    await _openApp(
      tester,
      AppContainer(dio: dio, sessionStore: _MemorySessionStore()),
    );
    GoRouter.of(tester.element(find.byType(WelcomeScreen))).go('/register');
    await tester.pumpAndSettle();

    tester
        .widget<RegisterScreen>(find.byType(RegisterScreen))
        .onSubmit(
          const RegistrationForm(
            name: 'QA',
            lastName: 'Fixture',
            email: _email,
            password: _password,
            confirmation: _password,
            role: Role.GANADERO,
            terms: true,
          ),
        );
    await tester.pumpAndSettle();
    tester
        .widget<VerifyEmailScreen>(find.byType(VerifyEmailScreen))
        .onVerify('001234');
    await tester.pumpAndSettle();

    expect(paths, ['auth/register', 'auth/verify']);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Email verified. Sign in to continue.'), findsOneWidget);
  });

  for (final role in Role.values) {
    testWidgets('${role.name} cannot enter routes of the other role', (
      tester,
    ) async {
      final store = _MemorySessionStore()
        ..record = SessionRecord(
          accountId: _accountId,
          email: _email,
          role: role.name,
          access: 'fixture-access',
          refresh: 'fixture-refresh',
          expiresAt: DateTime.now()
              .add(const Duration(minutes: 5))
              .millisecondsSinceEpoch,
          persistent: true,
        );
      final dio = _dio(
        (request) => _response(
          request,
          200,
          data: request.path == 'account/me'
              ? {
                  'id': _accountId,
                  'email': _email,
                  'role': role.name,
                  'name': 'QA',
                  'lastName': 'Fixture',
                  'emailVerified': true,
                }
              : <Object>[],
        ),
      );
      final rancher = role == Role.GANADERO;
      final home = rancher
          ? find.byType(RancherHomeScreen)
          : find.byType(VeterinaryHome);
      await _openApp(tester, AppContainer(dio: dio, sessionStore: store));
      final router = GoRouter.of(tester.element(home));
      router.go(rancher ? '/vet/invitations' : '/rancher/new-animal');
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/home');
      expect(home, findsOneWidget);
      expect(_selectedTab('Home'), findsOneWidget);

      router.push<void>(rancher ? '/rancher/invite' : '/vet/agenda/new');
      await tester.pumpAndSettle();
      expect(_privateBar, findsOneWidget);
      expect(_selectedTab(rancher ? 'Veterinarians' : 'Schedule'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(home, findsOneWidget);
      expect(_selectedTab('Home'), findsOneWidget);

      final nextTab = rancher ? 'Livestock' : 'Farmers';
      await tester.tap(_tab(nextTab));
      await tester.pumpAndSettle();
      expect(_selectedTab(nextTab), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(home, findsOneWidget);
      expect(_selectedTab('Home'), findsOneWidget);
    });
  }

  test(
    'successful rotation clears the pending operation in memory and storage',
    () async {
      final store = _MemorySessionStore()
        ..record = SessionRecord(
          accountId: _accountId,
          email: _email,
          role: Role.GANADERO.name,
          access: 'fixture-access',
          refresh: 'fixture-refresh',
          expiresAt: 0,
          persistent: true,
        );
      var rotations = 0;
      final dio = _dio((request) {
        if (request.path == 'auth/refresh-token') {
          rotations++;
          return _response(
            request,
            200,
            data: {
              'accessToken': 'fixture-renewed-access',
              'refreshToken': 'fixture-renewed-refresh',
              'expiresIn': 300,
            },
          );
        }
        if (request.path == 'account/me') {
          return _response(
            request,
            200,
            data: {
              'id': _accountId,
              'email': _email,
              'role': Role.GANADERO.name,
              'name': 'QA',
              'lastName': 'Fixture',
              'emailVerified': true,
            },
          );
        }
        return _response(request, 200, data: const <Object>[]);
      });
      final container = AppContainer(dio: dio, sessionStore: store);
      addTearDown(container.dispose);

      await container.auth.restore();
      await container.auth.execute((bearer) => dio.get('farms'));

      expect(rotations, 1);
      expect(store.record?.pendingId, isNull);
      expect(store.record?.pendingSince, isNull);
    },
  );

  test(
    'development URL normalizes the API prefix and rejects invalid origins',
    () {
      expect(
        AppConfig.validateDevelopmentUrl('https://example.invalid/api/v1'),
        'https://example.invalid/api/v1/',
      );
      for (final url in [
        'http://10.0.2.2:18080/api/v1/',
        'https://example.invalid/',
        'https://name@example.invalid/api/v1/',
        'https://example.invalid/api/v1/?key=fixture',
      ]) {
        expect(
          () => AppConfig.validateDevelopmentUrl(url),
          throwsFormatException,
        );
      }
    },
  );
}
