import 'dart:async';

import 'package:anitec_mobile_app_flutter/features/auth/domain/auth_repository.dart';
import 'package:anitec_mobile_app_flutter/features/auth/presentation/registration_view_model.dart';
import 'package:anitec_mobile_app_flutter/features/auth/presentation/verify_email_screen.dart';
import 'package:anitec_mobile_app_flutter/features/linking/domain/linking_repository.dart';
import 'package:anitec_mobile_app_flutter/features/linking/presentation/care_view_models.dart';
import 'package:anitec_mobile_app_flutter/features/linking/presentation/civil_date_picker.dart';
import 'package:anitec_mobile_app_flutter/features/linking/presentation/linking_view_model.dart';
import 'package:anitec_mobile_app_flutter/features/livestock/domain/livestock_repository.dart';
import 'package:anitec_mobile_app_flutter/features/livestock/presentation/livestock_visuals.dart';
import 'package:anitec_mobile_app_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'view_model_test.dart' show FakeLinking;

class _ControlledLinking extends FakeLinking {
  int linkCalls = 0;
  int recentCalls = 0;
  Completer<List<VetLink>>? blockedLinks;
  Completer<RecentCarePage>? blockedRecent;
  AuthFailure? recentError;
  bool accepted = false;

  static const invitation = PendingInvitation(
    id: 'qa-invite',
    farmerName: 'QA',
    sentDate: '2026-12-02',
  );

  @override
  Future<List<VetLink>> links() async {
    linkCalls++;
    return blockedLinks?.future ?? super.links();
  }

  @override
  Future<List<PendingInvitation>> pending() async =>
      accepted ? [] : [invitation];

  @override
  Future<Invitation> respond(String id, bool accept) async {
    accepted = accept;
    return Invitation(
      id: id,
      email: 'fixture@example.invalid',
      status: 'ACEPTADA',
      delivery: 'UNCONFIRMED',
      sentAt: '2026-12-02T12:00:00Z',
    );
  }

  @override
  bool get recentCareEnabled => true;

  @override
  Future<RecentCarePage> recentCare(int page, int size) async {
    recentCalls++;
    if (recentError case final error?) throw error;
    return blockedRecent?.future ??
        const RecentCarePage(entries: [], hasNext: false);
  }
}

const _entry = RecentCare(
  animalId: 'animal',
  animalName: 'Luna QA',
  summary: CareSummary(
    id: 'care',
    title: 'QA',
    vetName: 'QA',
    date: '2026-12-02',
    summary: 'QA',
  ),
);

Widget _screen(Widget child, {double textScale = 1}) => MaterialApp(
  locale: const Locale('es'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, nested) => MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(textScaler: TextScaler.linear(textScale)),
    child: nested!,
  ),
  home: Scaffold(body: child),
);

void main() {
  for (final width in [320.0, 360.0, 448.0, 600.0]) {
    for (final scale in [1.0, 1.45]) {
      testWidgets(
        'OTP preserves the six centered slots at ${width.toInt()} dp /$scale',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(width, 900);
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          var submitted = false;
          await tester.pumpWidget(
            _screen(
              VerifyEmailScreen(
                state: const RegistrationUiState(
                  step: RegistrationStep.verify,
                  email: 'fixture@example.invalid',
                ),
                onVerify: (value) => submitted = value == '001234',
                onChangeEmailClick: () {},
                onResend: (_) {},
                onLogin: () {},
                passwordDraft: () => '',
                onPasswordChange: (_) {},
                onDismissPassword: () {},
              ),
              textScale: scale,
            ),
          );
          final field = find.byKey(const ValueKey('verification_otp'));
          await tester.ensureVisible(field);
          await tester.tap(field);
          await tester.enterText(field, '001234');
          await tester.pump();
          for (var index = 0; index < 6; index++) {
            final cell = tester.getRect(
              find.byKey(ValueKey('otp_cell_$index')),
            );
            final digit = tester.getRect(
              find.byKey(ValueKey('otp_digit_$index')),
            );
            expect(digit.center.dx, closeTo(cell.center.dx, 0.1));
            expect(digit.center.dy, closeTo(cell.center.dy, 0.1));
            expect(cell.contains(digit.center), isTrue);
          }
          final editor = tester.widget<TextField>(field);
          expect(editor.showCursor, isFalse);
          expect(editor.obscureText, isTrue);
          final caret = tester.getRect(
            find.byKey(const ValueKey('otp_cursor')),
          );
          final lastCell = tester.getRect(
            find.byKey(const ValueKey('otp_cell_5')),
          );
          expect(lastCell.contains(caret.center), isTrue);
          tester
              .widget<VerifyEmailScreen>(find.byType(VerifyEmailScreen))
              .onVerify(editor.controller!.text);
          expect(submitted, isTrue);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('time picker starts blank and validates literal 24-hour input', (
    tester,
  ) async {
    String? selected;
    await tester.pumpWidget(
      _screen(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                selected = await showCivilTimePicker(context, ''),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final hour = find.byKey(const ValueKey('vis_hour'));
    final minute = find.byKey(const ValueKey('vis_minute'));
    final choose = find.byKey(const ValueKey('vis_time_choose'));
    expect(tester.widget<TextField>(hour).controller!.text, isEmpty);
    expect(tester.widget<TextField>(minute).decoration!.hintText, 'MM');
    expect(tester.widget<LsAction>(choose).onPressed, isNull);
    await tester.enterText(hour, '24');
    await tester.enterText(minute, '60');
    await tester.pump();
    expect(tester.widget<LsAction>(choose).onPressed, isNull);
    await tester.enterText(hour, '0');
    await tester.enterText(minute, '59');
    await tester.pump();
    await tester.tap(choose);
    await tester.pumpAndSettle();
    expect(selected, '00:59');
  });

  test(
    'refresh joins ordinary reads and schedules one refresh after acceptance',
    () async {
      final repo = _ControlledLinking();
      final vm = LinkingViewModel(repo, Role.VETERINARIO);
      addTearDown(vm.dispose);
      await vm.refresh();
      expect(vm.state.pending.value!.length, 1);

      final gate = Completer<List<VetLink>>();
      repo.blockedLinks = gate;
      final first = vm.refresh();
      final repeated = vm.refresh();
      expect(identical(first, repeated), isTrue);
      await Future<void>.delayed(Duration.zero);
      expect(repo.linkCalls, 2);
      final accepted = vm.respond(_ControlledLinking.invitation.id, true);
      await Future<void>.delayed(Duration.zero);
      expect(vm.state.pending.value, isEmpty);
      expect(vm.state.notice, isNull);

      repo.blockedLinks = null;
      gate.complete([]);
      await Future.wait([first, accepted]);
      expect(repo.linkCalls, 3);
      expect(vm.state.pending.value, isEmpty);
      expect(vm.state.notice, isNull);
    },
  );

  test('recent-care coalesces page zero, queues focus refresh and keeps stale data on network failure', () async {
    final repo = _ControlledLinking();
    final vm = RecentCareViewModel(repo);
    addTearDown(vm.dispose);
    final gate = Completer<RecentCarePage>();
    repo.blockedRecent = gate;
    final first = vm.load();
    await Future<void>.delayed(Duration.zero);
    final repeated = vm.load();
    final resumed = vm.load(reloadAfterCurrent: true);
    expect(identical(first, repeated), isTrue);
    expect(identical(first, resumed), isTrue);
    expect(repo.recentCalls, 1);
    gate.complete(const RecentCarePage(entries: [_entry], hasNext: false));
    await first;
    expect(repo.recentCalls, 2);
    expect(vm.state.entries, [_entry]);
    repo.recentError = AuthFailure(AuthProblem.network);
    await vm.load();
    expect(vm.state.entries, [_entry]);
    expect(vm.state.error?.problem, AuthProblem.network);
  });
}
